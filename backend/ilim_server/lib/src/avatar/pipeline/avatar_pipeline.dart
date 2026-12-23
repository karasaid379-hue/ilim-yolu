/// `avatar.suggest` işlem hattı (B6-D6; plan §8.1, §8.5).
///
/// Adım 1–13 [AvatarAdmission]'dadır. Burada:
/// 14. Hız sınırı (kurulum ve IP) → `rateLimited`; günlük sağlayıcı çağrısı
///     sayacı → `budgetExhausted`
/// 15. Katalog sürümü → `catalogUnsupported`
/// 16. Devre kesici ve eşzamanlılık → `busy`
/// 17. Günlük token tavanı ve harcama defteri rezervasyonu →
///     `budgetExhausted`
/// 18. [PreSendCheck] → `rejectedPii`; onay yetkisinin iptali sağlayıcı
///     çağrısından hemen önce yeniden denetlenir → `consentInvalid`
/// 19. Sağlayıcı çağrısı, yeniden deneme yok → `providerUnavailable` (bozuk
///     ya da reddedilmiş yanıt `invalidOutput`)
/// 20. [AvatarOutputGate] → `rejectedOffTopic` / `invalidOutput` / `ok`
///
/// **Bırakma kuralı:** sağlayıcı çağrılmadan çıkılırsa harcama rezervasyonu,
/// token rezervasyonu ve günlük çağrı sayacı geri verilir, devre kesicinin
/// deneme hakkı bırakılır. Kurulum ve IP hız sınırı iade edilmez.
///
/// Önbellek yoktur. Kullanıcı metni, yetki, kurulum kimliği ve model yanıtı
/// hiçbir log, istisna ya da sayaca girmez; istek nesnesi metne çevrilmez.
/// Hat dışarı istisna bırakmaz.
library;

import 'dart:convert';
import 'dart:io' show stderr;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import '../../assistant/limits/circuit_breaker.dart';
import '../../assistant/limits/concurrency_gate.dart';
import '../../assistant/limits/rate_limiter.dart';
import '../../assistant/limits/retry_policy.dart';
import '../../assistant/llm/llm_provider.dart';
import '../../assistant/pipeline/request_context.dart';
import '../../assistant/spend/pricing.dart';
import '../../assistant/spend/spend_ledger.dart';
import '../../assistant/util/clock.dart';
import '../avatar_components.dart';
import '../avatar_config.dart';
import '../avatar_events.dart';
import '../limits/counter_store.dart';
import '../output/avatar_output_gate.dart';
import '../output/avatar_schema.dart';
import '../prompt/avatar_prompt.dart';
import 'avatar_admission.dart';
import 'pre_send_check.dart';

/// Sağlayıcı erişimi: örnek ve harcama defteri Akıllı Rehber ile paylaşılır.
final class AvatarBackend {
  /// Bir erişim oluşturur.
  const AvatarBackend({
    required this.provider,
    required this.ledger,
    required this.extendLease,
  });

  /// Avatar görevine göre ayarlanmış sağlayıcı.
  final LlmProvider provider;

  /// Paylaşılan harcama defteri.
  final SpendLedger ledger;

  /// Kalıcı harcama filigranını ileri alır; yazılamazsa `false`.
  final Future<bool> Function(int inputTokenEstimate, int maxOutputTokens)
  extendLease;
}

/// Metin taşımayan bellek içi sayaçlar.
final class AvatarStats {
  /// Hatta giren istek.
  int requests = 0;

  /// En az bir taslakla biten istek.
  int successes = 0;
}

/// Sayaç ya da defter hatası (olay zaten kaydedildi).
final class _LedgerFailure implements Exception {
  const _LedgerFailure();
}

/// Öneri hattı.
final class AvatarPipeline {
  /// Bir hat oluşturur. [backend] sağlayıcı yoksa `null` (özellik kapalı).
  AvatarPipeline({
    required this.admission,
    required this.components,
    required this.backend,
    required this.prompts,
    this.monotonic = monotonicNow,
    AvatarApiStatus? Function(String userBlock)? preSend,
  }) : preSend = preSend ?? PreSendCheck(admission.guard).check;

  /// Gönderim öncesi son denetim (adım 18); varsayılan [PreSendCheck].
  final AvatarApiStatus? Function(String userBlock) preSend;

  /// Adım 1–13.
  final AvatarAdmission admission;

  /// Sınırlayıcılar, sayaçlar ve olay defteri.
  final AvatarComponents components;

  /// Sağlayıcı erişimi.
  final AvatarBackend? backend;

  /// İstem kurucu.
  final AvatarPromptBuilder prompts;

  /// Monotonik saat (son süre).
  final MonotonicClock monotonic;

  /// Metinsiz sayaçlar.
  final AvatarStats stats = AvatarStats();

  /// Yalnız sağlayıcı hata türü ve HTTP kodu yazılır. Testler değiştirir.
  void Function(String code) diagnostic = _stderrDiagnostic;

  static void _stderrDiagnostic(String code) => stderr.writeln(code);

  static const AvatarOutputGate _gate = AvatarOutputGate();

  /// İsteği işler. İstisna fırlatmaz.
  Future<AvatarSuggestResponse> suggest(
    AvatarSuggestRequest request,
    RequestContext context,
  ) async {
    final budget = TimeBudget(
      total: AvatarLimits.serverDeadline,
      clock: monotonic,
    );
    stats.requests++;
    try {
      return await _suggest(request, context, budget);
    } on _LedgerFailure {
      return _status(AvatarApiStatus.providerUnavailable);
    } on Object {
      // İstisna nesnesi yazılmaz (istek içeriği taşıyabilir).
      components.events.operation(AvatarOperationError.internalError);
      return _status(AvatarApiStatus.providerUnavailable);
    }
  }

  static AvatarSuggestResponse _status(AvatarApiStatus status) =>
      AvatarSuggestResponse(status: status);

  Future<T> _ledger<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on Object {
      components.events.operation(AvatarOperationError.ledgerError);
      throw const _LedgerFailure();
    }
  }

  Future<AvatarSuggestResponse> _suggest(
    AvatarSuggestRequest request,
    RequestContext context,
    TimeBudget budget,
  ) async {
    // 1-13.
    final admitted = await admission.admit(request, context);
    if (admitted is AvatarRejected) return _status(admitted.status);
    final AvatarAdmitted(:cleanText, :consent) = admitted as AvatarAdmitted;
    final backend = this.backend;
    if (backend == null) return _status(AvatarApiStatus.disabled);

    // 14. Hız sınırı ve günlük çağrı sayacı.
    final ip = components.ipResolver.resolve(
      remoteAddress: context.remoteAddress,
      forwardedFor: context.forwardedFor,
    );
    if (components.rateLimiter.acquire(installId: request.installId, ip: ip)
        is RateLimited) {
      return _status(AvatarApiStatus.rateLimited);
    }
    final calls = await _ledger(
      () => components.counterStore.tryReserve(
        AvatarCounter.providerCalls,
        1,
        limit: components.config.dailyProviderCallLimit,
      ),
    );
    if (calls == null) return _status(AvatarApiStatus.budgetExhausted);

    var sent = false;
    CounterReservation? tokens;
    SpendReservation? spend;
    CircuitPass? pass;
    ConcurrencyPermit? permit;
    try {
      // 15. Katalog sürümü.
      final catalog =
          kSupportedAvatarCatalogVersions.contains(request.catalogVersion)
          ? AvatarCatalog.forVersion(request.catalogVersion)
          : null;
      if (catalog == null) {
        return AvatarSuggestResponse(
          status: AvatarApiStatus.catalogUnsupported,
          currentCatalogVersion: kAvatarCatalogVersion,
        );
      }

      // 16. Devre kesici ve eşzamanlılık.
      final circuit = pass = components.breaker.tryPass();
      if (circuit == null) return _status(AvatarApiStatus.busy);
      permit = components.concurrency.tryAcquire();
      if (permit == null) return _status(AvatarApiStatus.busy);

      final kind = switch (request.kind) {
        AvatarKindDto.character => AvatarKind.character,
        AvatarKindDto.emblem => AvatarKind.emblem,
      };
      final prompt = prompts.build(
        cleanText: cleanText,
        kind: kind,
        catalog: catalog,
      );
      final schema = buildAvatarResponseSchema(kind, catalog);
      final estimate = conservativeInputTokenEstimate([
        utf8.encode(prompt.systemPrompt).length,
        utf8.encode(prompt.userBlock).length,
        utf8.encode(jsonEncode(schema)).length,
      ]);

      // 17. Token tavanı ve harcama rezervasyonu.
      tokens = await _ledger(
        () => components.counterStore.tryReserve(
          AvatarCounter.tokens,
          estimate + AvatarLimits.maxOutputTokens,
          limit: components.config.dailyTokenLimit,
        ),
      );
      if (tokens == null) return _status(AvatarApiStatus.budgetExhausted);
      final reserved = await _ledger(() => _reserve(backend, estimate));
      // Filigran yazılamadı: sağlayıcı çağrılmaz.
      if (reserved == null) {
        return _status(AvatarApiStatus.providerUnavailable);
      }
      if (reserved is SpendDenied) {
        return _status(AvatarApiStatus.budgetExhausted);
      }
      final reservation = spend = (reserved as SpendReserved).reservation;

      // 18. Gönderim öncesi son denetim.
      final blocked = preSend(prompt.userBlock);
      if (blocked != null) return _status(blocked);
      // Kabulden bu yana geri çekildiyse metin gönderilmez.
      if (await admission.consent.store.isRevoked(consent.grantId)) {
        components.events.security(AvatarSecurityEvent.consentRevokedUsed);
        return _status(AvatarApiStatus.consentInvalid);
      }

      // 19. Sağlayıcı. Son süre dolduysa çağrı yapılmaz.
      final left = budget.remaining;
      if (left <= Duration.zero) {
        return _status(AvatarApiStatus.providerUnavailable);
      }
      final timeout = left < AvatarLimits.readTimeout
          ? left
          : AvatarLimits.readTimeout;
      sent = true;
      final LlmCompletion completion;
      try {
        completion = await backend.provider
            .structuredCompletion(
              systemPrompt: prompt.systemPrompt,
              userText: prompt.userBlock,
              jsonSchema: schema,
              timeout: timeout,
            )
            // Süreye uymayan bir sağlayıcı da son süreyi aşamaz.
            .timeout(
              timeout,
              onTimeout: () => throw const LlmProviderException(
                ProviderFailureKind.timeout,
              ),
            );
      } on LlmProviderException catch (e) {
        diagnostic(
          'avatar_provider_failure ${e.kind.name}'
          '${e.statusCode == null ? '' : ' ${e.statusCode}'}',
        );
        await _settle(backend, reservation, tokens, e.usage);
        _recordFailure(backend, circuit, e.kind);
        return _status(switch (e.kind) {
          ProviderFailureKind.malformedJson ||
          ProviderFailureKind.safetyBlocked ||
          ProviderFailureKind.maxTokens => AvatarApiStatus.invalidOutput,
          _ => AvatarApiStatus.providerUnavailable,
        });
      } on Object {
        // Sınıflandırılmamış hata: tutucu kapatma, ileti yazılmaz.
        components.events.operation(AvatarOperationError.providerCrash);
        await _settle(backend, reservation, tokens, null);
        components.breaker.recordFailure(circuit);
        return _status(AvatarApiStatus.providerUnavailable);
      }
      components.breaker.recordSuccess(circuit);
      await _settle(backend, reservation, tokens, completion.usage);

      // 20. Çıktı kapısı.
      switch (_gate.check(
        text: completion.text,
        finishReason: completion.finishReason,
        kind: kind,
        catalog: catalog,
      )) {
        case AvatarOutputRejected(:final status):
          return _status(status);
        case AvatarDraftsAccepted(:final drafts):
          stats.successes++;
          return AvatarSuggestResponse(
            status: AvatarApiStatus.ok,
            drafts: [for (final d in drafts) AvatarCodec.encodeDraft(d)],
            promptVersion: prompt.version,
            modelId: backend.provider.modelId,
            providerId: backend.provider.id,
          );
      }
    } finally {
      permit?.release();
      if (!sent) {
        if (spend != null) backend.ledger.cancel(spend);
        if (pass != null) components.breaker.abandonTrial(pass);
        await _quietly(calls.release);
        final held = tokens;
        if (held != null) await _quietly(held.release);
      }
    }
  }

  /// Harcama rezervasyonu; filigran gerekiyorsa yazılır. Filigran
  /// yazılamazsa `null`.
  Future<ReserveResult?> _reserve(AvatarBackend backend, int estimate) async {
    ReserveResult attempt() => backend.ledger.reserve(
      inputTokenEstimate: estimate,
      maxOutputTokens: AvatarLimits.maxOutputTokens,
    );
    var reserved = attempt();
    var leaseAttempts = 0;
    while (reserved is SpendDenied &&
        reserved.reason == SpendDenial.leaseNeeded) {
      if (leaseAttempts++ >= 3 ||
          !await backend.extendLease(estimate, AvatarLimits.maxOutputTokens)) {
        return null;
      }
      reserved = attempt();
    }
    return reserved;
  }

  /// Sayaç hatası sonucu değiştirmez; yalnız sınıfı kaydedilir.
  Future<void> _quietly(Future<void> Function() operation) async {
    try {
      await operation();
    } on Object {
      components.events.operation(AvatarOperationError.ledgerError);
    }
  }

  Future<void> _settle(
    AvatarBackend backend,
    SpendReservation reservation,
    CounterReservation tokens,
    TokenUsage? usage,
  ) async {
    await _quietly(() async {
      backend.ledger.settle(reservation, usage: usage);
    });
    await _quietly(
      () => tokens.settle(
        usage == null
            ? tokens.amount
            : usage.totalInputTokens + usage.billedOutputTokens,
      ),
    );
  }

  void _recordFailure(
    AvatarBackend backend,
    CircuitPass pass,
    ProviderFailureKind failure,
  ) {
    switch (failure) {
      case ProviderFailureKind.malformedJson ||
          ProviderFailureKind.safetyBlocked:
        components.breaker.recordSuccess(pass);
      case ProviderFailureKind.rateLimited:
        components.breaker.trip(pass);
      case ProviderFailureKind.dailyQuota:
        components.breaker.recordFailure(pass);
        backend.ledger.lockProviderQuota();
      case _:
        components.breaker.recordFailure(pass);
    }
  }
}
