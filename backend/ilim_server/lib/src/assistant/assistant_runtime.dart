/// Akıllı Rehber çalışma zamanı: yapılandırmadan bütün parçaları kurar
/// (B5 görev 19, 22).
///
/// Sunucu başlarken (`server.dart`) bir kez kurulur ve bugünün harcama ve
/// ücretsiz sayaç toplamları `assistant_daily_usage` ve
/// `assistant_spend_watermark` tablolarından geri yüklenir (büyük olan;
/// tutucu). Testler kendi yapılandırmalarıyla [install] eder.
///
/// Durum sayaçları bellekte ([UsageJournal]) toplanır; en çok 60 sn'de bir
/// ve kapanışta toplu yazılır ([startBackground]). İstek başına veritabanı
/// yazması yoktur (ADR 0024 §6).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:serverpod/serverpod.dart';

import 'assistant_config.dart';
import 'cache/intent_cache.dart';
import 'catalog/catalog_registry.dart';
import 'feedback/parse_request_ids.dart';
import 'guard/inappropriate_filter.dart';
import 'guard/server_pii_guard.dart';
import 'limits/circuit_breaker.dart';
import 'limits/client_ip.dart';
import 'limits/concurrency_gate.dart';
import 'limits/rate_limiter.dart';
import 'llm/anthropic_provider.dart';
import 'llm/fake_llm_provider.dart';
import 'llm/gemini_provider.dart';
import 'llm/llm_provider.dart';
import 'llm/openai_compatible_provider.dart';
import 'output/intent_output_gate.dart';
import 'persistence/assistant_store.dart';
import 'persistence/usage_journal.dart';
import 'pipeline/parse_pipeline.dart';
import 'prompt/prompt_builder.dart';
import 'prompt/prompt_template.dart';
import 'spend/pricing.dart';
import 'spend/spend_ledger.dart';
import 'spend/spend_watermark.dart';
import 'util/clock.dart';
import 'util/hmac_keyer.dart';

/// Kurulmuş Rehber.
final class AssistantRuntime {
  AssistantRuntime._(this.pipeline);

  /// Anlama hattı.
  final ParsePipeline pipeline;

  /// Bellekteki durum sayaçları (toplu yazılır).
  final UsageJournal journal = UsageJournal();

  Future<void>? _flushing;

  static AssistantRuntime? _current;
  static Future<AssistantRuntime>? _pending;

  /// Yapılandırmadan kurar. [restore] verilirse bugünün toplamları
  /// tablodan geri yüklenir. [watermarks] harcama filigranının yazıldığı
  /// yerdir (sunucuda veritabanı: [DatabaseSpendWatermarkSink]).
  /// [providerOverride] ve [tierOverride] yalnız testte kullanılır.
  static Future<AssistantRuntime> create({
    required AssistantConfig config,
    required Directory serverDirectory,
    required String? Function(String key) password,
    required SpendWatermarkSink watermarks,
    Session? restore,
    LlmProvider? providerOverride,
    LedgerTier? tierOverride,
    Clock clock = systemClock,
    MonotonicClock monotonic = monotonicNow,
  }) async {
    final LlmProvider? provider =
        providerOverride ??
        switch (config.provider) {
          AssistantProviderId.none => null,
          AssistantProviderId.fake => FakeLlmProvider(),
          AssistantProviderId.gemini => GeminiProvider(
            apiKey: password(AssistantPasswords.geminiApiKey)!,
            modelId: kGeminiModelId,
          ),
          AssistantProviderId.selfhosted => OpenAiCompatibleProvider(
            baseUrl: config.selfHostedBaseUrl!,
            modelId: config.selfHostedModel!,
            apiKey: password(AssistantPasswords.selfHostedApiKey),
            disableThinking: config.selfHostedDisableThinking,
            thinkingStyle: config.selfHostedThinkingStyle,
            strictSchema: config.selfHostedStrictSchema,
            responseFormat: config.selfHostedResponseFormat,
          ),
          AssistantProviderId.anthropic => AnthropicProvider(
            apiKey: password(AssistantPasswords.anthropicApiKey)!,
            modelId: kAnthropicModelId,
            disableThinking: config.anthropicDisableThinking,
          ),
        };
    // Bilgilendirmede adı geçmeyen sağlayıcıyla başlanmaz (ADR 0023 §2):
    // sağlayıcı değişirse bilgilendirme sürümü artar ve onay yenilenir.
    if (provider != null &&
        !isDisclosedProvider(
          id: provider.id,
          displayName: provider.displayName,
        )) {
      throw const AssistantConfigException('provider_not_disclosed');
    }
    final tier =
        tierOverride ??
        switch (provider?.id) {
          'gemini' =>
            config.geminiTier == GeminiTier.free
                ? LedgerTier.free
                : LedgerTier.paid,
          // Yalnız ücretli: harcama tavanı 0 iken çağrı yapılmaz (ADR 0026).
          AnthropicProvider.providerId => LedgerTier.paid,
          _ => LedgerTier.none,
        };

    var restored = RestoredUsage.zero;
    if (restore != null && provider != null) {
      restored = await AssistantStore.restoreDay(
        restore,
        day: clock(),
        providerId: provider.id,
        modelId: provider.modelId,
        tier: tier.name,
      );
    }

    String path(List<String> parts) =>
        [serverDirectory.path, ...parts].join(Platform.pathSeparator);
    final keyer = HmacKeyer.random();
    final pipeline = ParsePipeline(
      config: config,
      provider: provider,
      tier: tier,
      catalogs: CatalogRegistry.load(Directory(path(['assets', 'katalog']))),
      promptBuilder: PromptBuilder(
        PromptTemplate.load(
          Directory(path(['prompts'])),
          kQuizIntentPromptVersion,
        ),
      ),
      piiGuard: const ServerPiiGuard(),
      inappropriate: InappropriateFilter.load(
        File(path(['assets', 'guard', 'uygunsuz-tr.txt'])),
      ),
      rateLimiter: RateLimiter(keyer: keyer, clock: clock),
      ipResolver: ClientIpResolver(config.trustedProxies),
      cache: IntentCache(keyer: keyer, clock: clock),
      ledger: SpendLedger(
        tier: tier,
        limitNanoUsd: config.effectiveSpendLimitNanoUsd,
        // Kendi sunucumuzdaki model token başına ücretlenmez (ADR 0025);
        // katmanı `none` olduğundan USD tavanı da uygulanmaz.
        pricing: ModelPricing.forProvider(provider?.id ?? 'none'),
        freeRequestLimit: config.freeDailyRequestLimit,
        freeTokenLimit: config.freeDailyTokenLimit,
        clock: clock,
        restoredChargedNanoUsd: restored.chargedNanoUsd,
        restoredProviderCalls: restored.providerCalls,
        restoredTokens: restored.tokens,
        requireLease: tier != LedgerTier.none,
        restoredLease: restored.lease,
      ),
      concurrency: ConcurrencyGate(),
      breaker: CircuitBreaker(clock: monotonic),
      parseIds: ParseRequestIdStore(clock: clock),
      watermarks: watermarks,
      clock: clock,
      monotonic: monotonic,
    );
    return AssistantRuntime._(pipeline);
  }

  /// Etkin çalışma zamanı; yoksa sunucu yapılandırmasından kurulur.
  static Future<AssistantRuntime> obtain(Session session) => obtainWith(() {
    final pod = session.serverpod;
    return create(
      config: AssistantConfig.parse(
        runMode: pod.runMode,
        environment: Platform.environment,
        password: caseTolerantPassword(pod.getPassword),
      ),
      serverDirectory: pod.serverDirectory,
      password: caseTolerantPassword(pod.getPassword),
      watermarks: DatabaseSpendWatermarkSink(pod),
      restore: session,
    );
  });

  /// [obtain]'in çekirdeği: eşzamanlı istekler tek kurulumu paylaşır.
  /// Kurulum düşerse başarısız sonuç **saklanmaz**: bekleyen kurulum
  /// sıfırlanır ve sonraki istek yeniden dener (kod incelemesi küçük 13).
  static Future<AssistantRuntime> obtainWith(
    Future<AssistantRuntime> Function() build,
  ) {
    final current = _current;
    if (current != null) return Future.value(current);
    final existing = _pending;
    if (existing != null) return existing;
    late final Future<AssistantRuntime> pending;
    pending = () async {
      try {
        final runtime = await Future.sync(build);
        _current = runtime;
        return runtime;
      } finally {
        if (identical(_pending, pending)) _pending = null;
      }
    }();
    return _pending = pending;
  }

  /// Çalışma zamanını yerleştirir (sunucu başlangıcı ve testler).
  static void install(AssistantRuntime? runtime) {
    _current = runtime;
    _pending = null;
  }

  /// Etkin çalışma zamanı (yoksa null; test ve gözlem).
  static AssistantRuntime? get current => _current;

  static Timer? _maintenance;
  static Timer? _flushTimer;

  /// Kapanış görevinin kimliği.
  static const String shutdownTaskId = 'assistant_usage_flush';

  /// Varlıkları (katalog, istem, uygunsuz sözcük listesi) yükleyerek
  /// denetler; eksik ya da bozuksa hata fırlatır. Sunucu başlamadan önce
  /// çağrılır: staging/production'da hata sunucuyu durdurur, geliştirme ve
  /// testte uç `disabled` olur (ADR 0024 §10).
  static void verifyAssets(Directory serverDirectory) {
    String path(List<String> parts) =>
        [serverDirectory.path, ...parts].join(Platform.pathSeparator);
    CatalogRegistry.load(Directory(path(['assets', 'katalog'])));
    PromptTemplate.load(Directory(path(['prompts'])), kQuizIntentPromptVersion);
    InappropriateFilter.load(
      File(path(['assets', 'guard', 'uygunsuz-tr.txt'])),
    );
  }

  /// Varlık ya da kurulum hatası bu kipte sunucuyu durdurur mu
  /// (staging/production: evet; geliştirme/test: hayır, uç kapalı).
  static bool startupFailureIsFatal(String runMode) =>
      AssistantConfig.isRemoteMode(runMode);

  /// Arka plan işlerini başlatır (ADR 0024 §6, §7):
  /// - saklama temizliği: hemen bir kez, sonra 24 saatte bir (12 aydan eski
  ///   günlük toplamlar ve filigranlar silinir; Rehber kapalı olsa da);
  /// - durum sayaçlarının toplu yazımı: [kUsageFlushInterval] aralıkla;
  /// - kapanışta son toplu yazma (Serverpod kapanış görevi; istek alan
  ///   sunucular kapandıktan sonra, veritabanı oturumu kapanmadan önce).
  static void startBackground(Serverpod pod, {Clock clock = systemClock}) {
    _maintenance?.cancel();
    _flushTimer?.cancel();
    Future<void> cleanup() async {
      final session = await pod.createSession(enableLogging: false);
      try {
        await AssistantStore.cleanup(session, clock());
      } on Object {
        stderr.writeln('assistant_cleanup_failed');
      } finally {
        await session.close();
      }
    }

    unawaited(cleanup());
    _maintenance = Timer.periodic(const Duration(hours: 24), (_) => cleanup());
    _flushTimer = Timer.periodic(
      kUsageFlushInterval,
      (_) => unawaited(flushCurrent(pod)),
    );
    pod.experimental.shutdownTasks
      ..removeTask(shutdownTaskId)
      ..addTask(shutdownTaskId, () async {
        stopBackground();
        await flushCurrent(pod);
      });
  }

  /// Arka plan zamanlayıcılarını durdurur (kapanış ve testler).
  static void stopBackground() {
    _maintenance?.cancel();
    _flushTimer?.cancel();
    _maintenance = null;
    _flushTimer = null;
  }

  /// Etkin çalışma zamanının bekleyen sayaçlarını loglanmayan bir oturumla
  /// yazar (zamanlayıcı ve kapanış görevi).
  static Future<void> flushCurrent(Serverpod pod) async {
    final runtime = _current;
    if (runtime == null || runtime.journal.isEmpty) return;
    final session = await pod.createSession(enableLogging: false);
    try {
      await runtime.flushUsage(session);
    } finally {
      await session.close();
    }
  }

  /// İsteğin özetini bellekteki deftere ekler (veritabanı yazması yok).
  void recordUsage(UsageEvent usage) => journal.record(usage);

  /// Bellekteki sayaçları toplu yazar. Aynı anda tek yazma yapılır. Yazma
  /// düşerse toplamlar deftere geri konur (sonraki yazmada denenir) ve yalnız
  /// kısa bir kod loglanır.
  Future<void> flushUsage(Session session) async {
    while (_flushing != null) {
      await _flushing;
    }
    if (journal.isEmpty) return;
    final batch = journal.drain();
    final done = Completer<void>();
    _flushing = done.future;
    try {
      await AssistantStore.recordUsageBatch(session, batch);
    } on Object {
      journal.restore(batch);
      stderr.writeln('assistant_usage_write_failed');
    } finally {
      _flushing = null;
      done.complete();
    }
  }

  /// Politika (ADR 0023 §4).
  AssistantPolicy policy(String? devToken) => AssistantPolicy(
    enabled: pipeline.isOpenFor(devToken),
    audience: kAssistantAudienceAdults18,
    disclosureVersion: kAssistantDisclosureVersion,
    providerDisplayName: pipeline.provider?.displayName ?? '',
    catalogVersion: pipeline.catalogs.currentVersion,
  );

  /// "Yanlış anladı" bildirimi. Sonuç her durumda aynıdır (kimliğin
  /// geçerli olup olmadığı ele verilmez). Geçerliyse günlük toplam artar.
  Future<void> report(
    Session session,
    MisunderstandingReport report,
    String? devToken,
  ) async {
    if (!pipeline.isOpenFor(devToken)) return;
    if (!isDayPrecisionUtc(report.reportedAt) ||
        report.intentSchemaVersion != kIntentSchemaVersion ||
        AppVersion.tryParse(report.appVersion) == null ||
        report.intentJson.length > IntentOutputGate.maxOutputChars) {
      return;
    }
    final record = pipeline.parseIds.consume(report.parseRequestId);
    if (record == null ||
        record.modelId != report.modelId ||
        record.promptVersion != report.promptVersion ||
        record.intentSchemaVersion != report.intentSchemaVersion) {
      return;
    }
    final catalog = pipeline.catalogs.lookup(record.catalogVersion);
    if (catalog == null) return;
    final gate = const IntentOutputGate().check(
      text: report.intentJson,
      finishReason: IntentOutputGate.finishStop,
      catalog: catalog,
    );
    if (gate is! OutputAccepted) return;
    final intentJson = gate.intentJson;
    try {
      await AssistantStore.recordFeedback(
        session,
        day: pipeline.clock(),
        providerId: record.providerId,
        modelId: record.modelId,
        promptVersion: record.promptVersion,
        intentSchemaVersion: record.intentSchemaVersion,
        intentKind: intentJson['intent']! as String,
        intentJson: jsonEncode(intentJson),
      );
    } on Object {
      stderr.writeln('assistant_feedback_write_failed');
    }
  }
}

/// Harcama filigranını veritabanına yazar (her yazmada kısa ömürlü,
/// loglanmayan bir oturum açar; yazma blok başına bir kez olur).
final class DatabaseSpendWatermarkSink implements SpendWatermarkSink {
  /// Bir yazıcı oluşturur.
  DatabaseSpendWatermarkSink(this._pod);

  final Serverpod _pod;

  @override
  Future<void> raise({
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    required SpendWatermark watermark,
  }) async {
    final session = await _pod.createSession(enableLogging: false);
    try {
      await AssistantStore.raiseWatermark(
        session,
        day: day,
        providerId: providerId,
        modelId: modelId,
        tier: tier,
        watermark: watermark,
      );
    } on Object {
      stderr.writeln('assistant_watermark_write_failed');
      rethrow;
    } finally {
      await session.close();
    }
  }
}
