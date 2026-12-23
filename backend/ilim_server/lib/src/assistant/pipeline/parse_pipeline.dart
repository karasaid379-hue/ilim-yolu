/// Akıllı Rehber çevrimiçi anlama hattı (B5 görev 19; ADR 0024 §2).
///
/// Sıra (her adım bir sonrakine geçmeden durumu belirler):
///  1. Geliştirici erişim belirteci → `disabled`
///  2. Uç açık mı, sağlayıcı var mı → `disabled`
///  3. Sorgu dizgisi, alan ve sürüm denetimi → `badRequest`
///  4. Bilgilendirme sürümü → `disclosureOutdated`
///  5. Koruma: uzunluk, kişisel bilgi, uygunsuz sözcük
///  6. Hız sınırı (kurulum ve IP) → `rateLimited`
///  7. Katalog → `catalogUnsupported`
///  8. Önbellek → isabet varsa `ok`
///  9. Devre kesici, eşzamanlılık, bütçe → `busy` / `budgetExhausted`
/// 10. Sağlayıcı (yeniden deneme kuralı) → `providerUnavailable`
/// 11. Çıktı kapısı → `invalidOutput` ya da `ok`
///
/// Kullanıcı metni hiçbir log, istisna ya da kayıt alanına girmez.
/// Pipeline Serverpod'a bağımlı değildir. Durum sayaçları istek başına
/// yazılmaz: çağıran [ParseOutcome.usage]'ı bellekteki deftere ekler ve
/// toplu yazar. Harcama, sağlayıcı çağrısından önce kalıcı filigranla
/// ([watermarks]) korunur; filigran yazılamazsa sağlayıcı çağrılmaz.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io' show stderr;

import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import '../assistant_config.dart';
import '../cache/intent_cache.dart';
import '../catalog/catalog_registry.dart';
import '../feedback/parse_request_ids.dart';
import '../guard/inappropriate_filter.dart';
import '../guard/server_pii_guard.dart';
import '../limits/circuit_breaker.dart';
import '../limits/client_ip.dart';
import '../limits/concurrency_gate.dart';
import '../limits/rate_limiter.dart';
import '../limits/retry_policy.dart';
import '../llm/llm_provider.dart';
import '../output/intent_output_gate.dart';
import '../prompt/prompt_builder.dart';
import '../provider/provider_schema.dart';
import '../spend/pricing.dart';
import '../spend/spend_ledger.dart';
import '../spend/spend_watermark.dart';
import '../util/clock.dart';
import 'request_context.dart';

/// Bir isteğin kalıcı sayaca gidecek özeti. Kişisel veri ve metin yoktur.
final class UsageEvent {
  /// Bir özet oluşturur.
  UsageEvent({
    required this.day,
    required this.providerId,
    required this.modelId,
    required this.tier,
    required this.status,
  });

  /// UTC günü.
  final DateTime day;

  /// Sağlayıcı (`none` = sağlayıcıya ulaşılmadı ya da yok).
  final String providerId;

  /// Model.
  final String modelId;

  /// Katman (`free`, `paid`, `none`).
  final String tier;

  /// Sonuç durumu.
  AssistantParseStatus status;

  /// Sağlayıcı çağrısı (yeniden deneme dahil).
  int providerCalls = 0;

  /// Giriş token.
  int promptTokens = 0;

  /// Yanıt token.
  int candidatesTokens = 0;

  /// Düşünme token.
  int thoughtsTokens = 0;

  /// Rezervasyon toplamı (nano-USD).
  int reservedNanoUsd = 0;

  /// Bütçeden düşülen (nano-USD).
  int chargedNanoUsd = 0;
}

/// Hattın sonucu.
final class ParseOutcome {
  /// Bir sonuç oluşturur.
  const ParseOutcome(this.response, this.usage);

  /// İstemciye giden yanıt.
  final AssistantParseResponse response;

  /// Kalıcı sayaç özeti.
  final UsageEvent usage;
}

/// Sabit zamanlı karşılaştırma (uzunluk farkı da sabit zamanda işlenir).
bool constantTimeEquals(String a, String b) {
  final x = utf8.encode(a);
  final y = utf8.encode(b);
  final length = x.length > y.length ? x.length : y.length;
  var diff = x.length ^ y.length;
  for (var i = 0; i < length; i++) {
    final p = i < x.length ? x[i] : 0;
    final q = i < y.length ? y[i] : 0;
    diff |= p ^ q;
  }
  return diff == 0;
}

/// Anlama hattı.
final class ParsePipeline {
  /// Bir hat oluşturur.
  ParsePipeline({
    required this.config,
    required this.provider,
    required this.tier,
    required this.catalogs,
    required this.promptBuilder,
    required this.piiGuard,
    required this.inappropriate,
    required this.rateLimiter,
    required this.ipResolver,
    required this.cache,
    required this.ledger,
    required this.concurrency,
    required this.breaker,
    required this.parseIds,
    required this.watermarks,
    this.clock = systemClock,
    this.monotonic = monotonicNow,
  });

  /// Veri içermeyen kısa tanı kodu yazıcısı (varsayılan stderr). Yalnız
  /// sağlayıcı hata türü ve HTTP kodu yazılır; metin, gövde ya da ileti
  /// asla yazılmaz (ADR 0024 §11). Testler yakalamak için değiştirir.
  void Function(String code) diagnostic = _stderrDiagnostic;

  static void _stderrDiagnostic(String code) => stderr.writeln(code);

  /// Yapılandırma.
  final AssistantConfig config;

  /// Sağlayıcı (`none` ise null).
  final LlmProvider? provider;

  /// Sayaç katmanı.
  final LedgerTier tier;

  /// Katalog sürümleri.
  final CatalogRegistry catalogs;

  /// İstem kurucu.
  final PromptBuilder promptBuilder;

  /// Kişisel bilgi koruması.
  final ServerPiiGuard piiGuard;

  /// Uygunsuz sözcük filtresi.
  final InappropriateFilter inappropriate;

  /// Hız sınırı.
  final RateLimiter rateLimiter;

  /// İstemci IP çözücü.
  final ClientIpResolver ipResolver;

  /// Niyet önbelleği.
  final IntentCache cache;

  /// Harcama defteri.
  final SpendLedger ledger;

  /// Eşzamanlılık kapısı.
  final ConcurrencyGate concurrency;

  /// Devre kesici.
  final CircuitBreaker breaker;

  /// Tek kullanımlık yanıt kimlikleri.
  final ParseRequestIdStore parseIds;

  /// Kalıcı harcama filigranı.
  final SpendWatermarkSink watermarks;

  /// Filigran yazmasının en uzun süresi; aşılırsa sağlayıcı çağrılmaz.
  static const Duration watermarkWriteTimeout = Duration(seconds: 1);

  Future<bool>? _leaseInFlight;

  /// Duvar saati.
  final Clock clock;

  /// Monotonik saat (süre bütçesi).
  final MonotonicClock monotonic;

  static const IntentOutputGate _gate = IntentOutputGate();
  static final RegExp _installIdPattern = RegExp(r'^[A-Za-z0-9_-]{16,128}$');
  static final RegExp _catalogPattern = RegExp(r'^[0-9a-f]{64}$');

  /// Geliştirici belirteci geçerli mi. Sunucuda belirteç yoksa uç kapalıdır.
  bool devAccessGranted(String? presented) {
    final expected = config.devAccessToken;
    if (expected == null || presented == null) return false;
    return constantTimeEquals(presented, expected);
  }

  /// Uç bu çağrı için açık mı (belirteç, yapılandırma, sağlayıcı).
  bool isOpenFor(String? presentedToken) =>
      devAccessGranted(presentedToken) && config.enabled && provider != null;

  /// İsteği işler.
  Future<ParseOutcome> parse(
    AssistantParseRequest request,
    RequestContext context,
  ) async {
    final usage = UsageEvent(
      day: utcDay(clock()),
      providerId: provider?.id ?? 'none',
      modelId: provider?.modelId ?? 'none',
      tier: tier.name,
      status: AssistantParseStatus.disabled,
    );
    ParseOutcome done(
      AssistantParseStatus status, {
      String? intentJson,
      String? parseRequestId,
      bool withVersions = false,
      String? currentCatalog,
    }) {
      usage.status = status;
      return ParseOutcome(
        AssistantParseResponse(
          status: status,
          intentJson: intentJson,
          parseRequestId: parseRequestId,
          promptVersion: withVersions ? promptBuilder.template.version : null,
          modelId: withVersions ? provider?.modelId : null,
          providerId: withVersions ? provider?.id : null,
          intentSchemaVersion: kIntentSchemaVersion,
          currentCatalogVersion: currentCatalog,
          requestSettings: withVersions
              ? RequestSettings.publishable(provider)
              : null,
        ),
        usage,
      );
    }

    // 1-2. Erişim ve açıklık.
    if (!isOpenFor(context.devToken)) {
      return done(AssistantParseStatus.disabled);
    }

    // 3. İstek biçimi.
    if (!_wellFormed(request, context)) {
      return done(AssistantParseStatus.badRequest);
    }

    // 4. Bilgilendirme sürümü.
    if (request.disclosureVersion < kAssistantDisclosureVersion) {
      return done(AssistantParseStatus.disclosureOutdated);
    }

    // 5. Koruma. Metin korumalardan ÖNCE normalleştirilir (biçim
    // karakterleri, tam genişlikli rakamlar, NFD Türkçe harfler); sonraki
    // her adım ve sağlayıcıya giden metin normalleştirilmiş metindir.
    final text = normalizeAssistantText(request.text);
    switch (piiGuard.check(text)) {
      case PiiVerdict.empty:
        return done(AssistantParseStatus.badRequest);
      case PiiVerdict.tooLong:
        return done(AssistantParseStatus.rejectedTooLong);
      case PiiVerdict.pii:
        return done(AssistantParseStatus.rejectedPii);
      case PiiVerdict.ok:
        break;
    }
    if (inappropriate.matches(text)) {
      return done(AssistantParseStatus.rejectedInappropriate);
    }

    // 6. Hız sınırı.
    final ip = ipResolver.resolve(
      remoteAddress: context.remoteAddress,
      forwardedFor: context.forwardedFor,
    );
    if (rateLimiter.acquire(installId: request.installId, ip: ip)
        is RateLimited) {
      return done(AssistantParseStatus.rateLimited);
    }

    // 7. Katalog.
    final catalog = catalogs.lookup(request.catalogVersion);
    if (catalog == null) {
      return done(
        AssistantParseStatus.catalogUnsupported,
        currentCatalog: catalogs.currentVersion,
      );
    }

    final llm = provider!;
    final scope = IntentCacheScope(
      providerId: llm.id,
      modelId: llm.modelId,
      promptVersion: promptBuilder.template.version,
      requestSettings: llm.requestSettings,
      catalogVersion: catalog.fingerprint,
      intentSchemaVersion: kIntentSchemaVersion,
    );
    ParseOutcome success(String intentJson) => done(
      AssistantParseStatus.ok,
      intentJson: intentJson,
      parseRequestId: parseIds.issue(
        ParseRequestRecord(
          providerId: llm.id,
          modelId: llm.modelId,
          promptVersion: promptBuilder.template.version,
          catalogVersion: catalog.fingerprint,
          intentSchemaVersion: kIntentSchemaVersion,
        ),
      ),
      withVersions: true,
      currentCatalog: catalogs.currentVersion,
    );

    // 8. Önbellek.
    final cached = cache.get(text, scope);
    if (cached != null) return success(cached);

    // 9. Devre kesici ve eşzamanlılık.
    final pass = breaker.tryPass();
    if (pass == null) return done(AssistantParseStatus.busy);
    final permit = concurrency.tryAcquire();
    if (permit == null) {
      breaker.abandonTrial(pass);
      return done(AssistantParseStatus.busy);
    }

    try {
      final prompt = promptBuilder.build(
        cleanText: text,
        catalog: catalog,
      );
      final schema = buildIntentResponseSchema(catalog);
      final estimate = conservativeInputTokenEstimate([
        utf8.encode(prompt.systemPrompt).length,
        utf8.encode(prompt.userBlock).length,
        utf8.encode(jsonEncode(schema)).length,
      ]);
      // Geliştirme ölçümü: yavaş ücretsiz katman için tek uzun deneme.
      final devTimeout = config.devProviderTimeout;
      final budget = devTimeout == null
          ? TimeBudget(clock: monotonic)
          : TimeBudget(total: devTimeout * 6, clock: monotonic);
      var timeout = devTimeout ?? RetryPolicy.firstAttemptTimeout(budget);
      var retries = 0;
      var providerAnswered = false;

      while (true) {
        // Bütçe rezervasyonu (ikinci deneme de rezervasyon ister). Kalıcı
        // filigran yetmiyorsa önce filigran yazılır.
        var reserved = ledger.reserve(inputTokenEstimate: estimate);
        var leaseAttempts = 0;
        while (reserved is SpendDenied &&
            reserved.reason == SpendDenial.leaseNeeded) {
          if (leaseAttempts++ >= 3 || !await extendSpendLease(estimate)) {
            if (!providerAnswered) breaker.abandonTrial(pass);
            return done(AssistantParseStatus.providerUnavailable);
          }
          reserved = ledger.reserve(inputTokenEstimate: estimate);
        }
        if (reserved is SpendDenied) {
          if (!providerAnswered) breaker.abandonTrial(pass);
          return done(
            retries == 0
                ? AssistantParseStatus.budgetExhausted
                : AssistantParseStatus.providerUnavailable,
          );
        }
        final reservation = (reserved as SpendReserved).reservation;
        // Filigran yazması süre bütçesinden yediyse deneme süresi kırpılır;
        // hiç süre kalmadıysa çağrı yapılmaz ve rezervasyon geri alınır.
        // İkinci denemede (kod incelemesi küçük 4) filigran yazımından sonra
        // da bütçe sonundan 0,2 sn pay bırakılır: min(2,5, kalan − 0,2).
        final left = retries == 0
            ? budget.remaining
            : budget.remaining - RetryPolicy.retryMargin;
        if (left <= Duration.zero) {
          ledger.cancel(reservation);
          if (!providerAnswered) breaker.abandonTrial(pass);
          return done(AssistantParseStatus.providerUnavailable);
        }
        if (left < timeout) timeout = left;
        usage
          ..providerCalls += 1
          ..reservedNanoUsd += reservation.amountNanoUsd;

        ProviderFailureKind failure;
        try {
          final completion = await llm.structuredCompletion(
            systemPrompt: prompt.systemPrompt,
            userText: prompt.userBlock,
            jsonSchema: schema,
            timeout: timeout,
          );
          providerAnswered = true;
          breaker.recordSuccess(pass);
          _settle(reservation, completion.usage, usage);
          final gate = _gate.check(
            text: completion.text,
            finishReason: completion.finishReason,
            catalog: catalog,
          );
          if (gate is OutputAccepted) {
            cache.put(text, scope, gate);
            return success(jsonEncode(gate.intentJson));
          }
          final rejection = (gate as OutputRejected).reason;
          if (rejection != OutputRejection.notJson) {
            return done(AssistantParseStatus.invalidOutput);
          }
          failure = ProviderFailureKind.malformedJson;
        } on LlmProviderException catch (e) {
          failure = e.kind;
          diagnostic(
            'assistant_provider_failure ${e.kind.name}'
            '${e.statusCode == null ? '' : ' ${e.statusCode}'}',
          );
          _settle(reservation, e.usage, usage);
          if (failure == ProviderFailureKind.malformedJson ||
              failure == ProviderFailureKind.safetyBlocked) {
            providerAnswered = true;
            breaker.recordSuccess(pass);
          } else if (failure == ProviderFailureKind.rateLimited &&
              devTimeout != null) {
            // Geliştirme ölçümü: dakikalık kota devreyi açmasın; aşağıda
            // bekleyip yeniden denenir.
            breaker.abandonTrial(pass);
          } else if (failure == ProviderFailureKind.rateLimited) {
            // Dakikalık ya da ayırt edilemeyen 429: kısa soğuma (60 sn).
            breaker.trip(pass);
          } else if (devTimeout != null) {
            // Geliştirme ölçümü: yavaş sağlayıcı devreyi açmasın.
            breaker.abandonTrial(pass);
          } else {
            breaker.recordFailure(pass);
          }
          if (failure == ProviderFailureKind.dailyQuota) {
            ledger.lockProviderQuota();
          }
        } on Object {
          // Sağlayıcı katmanının sınıflandırmadığı hata (ör. TLS el
          // sıkışması): temizliksiz çıkılmaz. Rezervasyon tam tutarla
          // kapatılır (kullanım bilinmiyor; tutucu), devre kesici hata sayar
          // (yarı açık deneme jetonu serbest kalır), kullanım kaydı her
          // zamanki çıkıştan yazılır. İleti loglanmaz (gövde taşıyabilir).
          failure = ProviderFailureKind.connectionReset;
          diagnostic('assistant_provider_failure unclassified');
          _settle(reservation, null, usage);
          breaker.recordFailure(pass);
        }

        Duration? next;
        if (devTimeout != null) {
          // Geliştirme ölçümü: geçici hatada (503, zaman aşımı...) bekleyip
          // en çok 3 kez yeniden dene; üretim kuralı (RetryPolicy) değişmez.
          final minuteLimit = failure == ProviderFailureKind.rateLimited;
          final transient =
              RetryPolicy.retryable.contains(failure) ||
              failure == ProviderFailureKind.timeout ||
              minuteLimit;
          if (transient && retries < 3) {
            await Future<void>.delayed(
              Duration(seconds: minuteLimit ? 20 : 4),
            );
            next = devTimeout;
          }
        } else {
          next = RetryPolicy.retryTimeout(
            failure: failure,
            remaining: budget.remaining,
            retriesDone: retries,
          );
        }
        if (next == null || breaker.state == CircuitState.open) {
          return done(_statusFor(failure));
        }
        retries++;
        timeout = next;
      }
    } finally {
      permit.release();
    }
  }

  /// Filigranı bir blok ileri alır. Aynı anda tek yazma yapılır; bekleyen
  /// yazma varsa onun sonucu paylaşılır (çağıran yeniden rezerve eder).
  /// Avatar hattı da harcama defterini paylaştığı için bunu çağırır (B6).
  Future<bool> extendSpendLease(
    int inputTokenEstimate, {
    int maxOutputTokens = kMaxOutputTokens,
  }) {
    final pending = _leaseInFlight;
    if (pending != null) return pending;
    final request = ledger.leaseRequest(
      inputTokenEstimate: inputTokenEstimate,
      maxOutputTokens: maxOutputTokens,
    );
    final llm = provider!;
    final completer = Completer<bool>();
    _leaseInFlight = completer.future;
    unawaited(() async {
      var ok = false;
      try {
        await watermarks
            .raise(
              day: request.day,
              providerId: llm.id,
              modelId: llm.modelId,
              tier: tier.name,
              watermark: request.watermark,
            )
            .timeout(watermarkWriteTimeout);
        ledger.applyLease(request.day, request.watermark);
        ok = true;
      } on Object {
        ok = false;
      }
      _leaseInFlight = null;
      completer.complete(ok);
    }());
    return completer.future;
  }

  void _settle(
    SpendReservation reservation,
    TokenUsage? tokens,
    UsageEvent usage,
  ) {
    final charged = ledger.settle(reservation, usage: tokens);
    usage.chargedNanoUsd += charged;
    if (tokens != null) {
      usage
        ..promptTokens += tokens.totalInputTokens
        ..candidatesTokens += tokens.candidatesTokens
        ..thoughtsTokens += tokens.thoughtsTokens;
    }
  }

  static AssistantParseStatus _statusFor(ProviderFailureKind failure) =>
      switch (failure) {
        ProviderFailureKind.malformedJson ||
        ProviderFailureKind.safetyBlocked ||
        ProviderFailureKind.maxTokens => AssistantParseStatus.invalidOutput,
        _ => AssistantParseStatus.providerUnavailable,
      };

  bool _wellFormed(AssistantParseRequest request, RequestContext context) {
    if (context.hasUrlQuery || context.extraParameters.isNotEmpty) {
      return false;
    }
    final keys = context.requestKeys;
    if (keys != null &&
        !(keys.length == kAssistantParseRequestFields.length &&
            keys.containsAll(kAssistantParseRequestFields))) {
      return false;
    }
    return request.intentSchemaVersion == kIntentSchemaVersion &&
        _installIdPattern.hasMatch(request.installId) &&
        _catalogPattern.hasMatch(request.catalogVersion) &&
        AppVersion.tryParse(request.appVersion) != null &&
        request.disclosureVersion >= 0 &&
        request.disclosureVersion <= kAssistantDisclosureVersion;
  }
}
