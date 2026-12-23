/// Avatar hattının kendi örnekleri ve başlangıç denetimi (B6-D2; plan §8.2).
///
/// Hız sınırı, IP çözücü, eşzamanlılık kapısı ve devre kesici Akıllı
/// Rehber'inkilerden **ayrı** örneklerdir; sağlayıcı ve harcama defteri
/// paylaşılır (B6-D6).
library;

import '../assistant/assistant_config.dart';
import '../assistant/limits/circuit_breaker.dart';
import '../assistant/limits/client_ip.dart';
import '../assistant/limits/concurrency_gate.dart';
import '../assistant/limits/rate_limiter.dart';
import '../assistant/util/clock.dart';
import '../assistant/util/hmac_keyer.dart';
import 'auth/caller_authorizer.dart';
import 'avatar_config.dart';
import 'avatar_events.dart';
import 'consent/consent_grant.dart';
import 'consent/consent_store.dart';
import 'limits/counter_store.dart';

/// Uzak kipte, özellik açıkken gerçek trafiğe uygun olmayan bileşen varsa
/// [AvatarConfigException] fırlatır. Yapılandırma kilidinden bağımsızdır:
/// kilit bir gün açılsa da bu denetim kalır.
void verifyAvatarComponents({
  required String runMode,
  required bool enabled,
  required CallerAuthorizer authorizer,
  required ConsentStore consentStore,
  required CounterStore counterStore,
  required bool hasSigner,
}) {
  if (!enabled || !AssistantConfig.isRemoteMode(runMode)) return;
  if (!authorizer.isProductionGrade) {
    throw const AvatarConfigException('avatar_authorizer_closed');
  }
  if (!hasSigner) {
    throw const AvatarConfigException('consent_key_missing');
  }
  if (!consentStore.isShared) {
    throw const AvatarConfigException('avatar_consent_store_in_memory');
  }
  if (!counterStore.isShared) {
    throw const AvatarConfigException('avatar_counter_store_in_memory');
  }
}

/// Avatar hattının durum taşıyan parçaları.
final class AvatarComponents {
  /// Yapılandırmaya göre kurar ve [verifyAvatarComponents] ile denetler.
  /// [authorizer], [consentStore] ve [counterStore] verilmezse yapılandırmadan
  /// kurulur (B1 kendi yetkisini ve paylaşılan depoları buradan verir).
  factory AvatarComponents.create(
    AvatarConfig config, {
    CallerAuthorizer? authorizer,
    ConsentStore? consentStore,
    CounterStore? counterStore,
    Clock clock = systemClock,
    MonotonicClock monotonic = monotonicNow,
    AvatarEventLog? events,
  }) {
    final token = config.devAccessToken;
    final keys = config.signingKeys;
    final caller =
        authorizer ??
        (config.isRemote || token == null
            ? const ClosedAuthorizer()
            : DevTokenAuthorizer(token));
    final consents = consentStore ?? InMemoryConsentStore(clock: clock);
    final counters = counterStore ?? InMemoryCounterStore(clock: clock);
    verifyAvatarComponents(
      runMode: config.runMode,
      enabled: config.enabled,
      authorizer: caller,
      consentStore: consents,
      counterStore: counters,
      hasSigner: keys != null,
    );
    return AvatarComponents._(
      config: config,
      authorizer: caller,
      signer: keys == null
          ? null
          : ConsentGrantSigner(
              activeKey: keys.active,
              previousKey: keys.previous,
              clock: clock,
            ),
      consentStore: consents,
      counterStore: counters,
      rateLimiter: RateLimiter(
        keyer: HmacKeyer.random(),
        clock: clock,
        installLimit: AvatarLimits.perInstall,
        ipLimit: AvatarLimits.perIp,
      ),
      ipResolver: ClientIpResolver(config.trustedProxies),
      concurrency: ConcurrencyGate(limit: AvatarLimits.concurrency),
      breaker: CircuitBreaker(clock: monotonic),
      events: events ?? AvatarEventLog(),
    );
  }

  AvatarComponents._({
    required this.config,
    required this.authorizer,
    required this.signer,
    required this.consentStore,
    required this.counterStore,
    required this.rateLimiter,
    required this.ipResolver,
    required this.concurrency,
    required this.breaker,
    required this.events,
  });

  /// Yapılandırma.
  final AvatarConfig config;

  /// Yetki denetimi.
  final CallerAuthorizer authorizer;

  /// İmzalayıcı; anahtar yoksa `null`.
  final ConsentGrantSigner? signer;

  /// İptal deposu.
  final ConsentStore consentStore;

  /// Günlük sayaçlar.
  final CounterStore counterStore;

  /// Hız sınırı.
  final RateLimiter rateLimiter;

  /// İstemci IP çözücü.
  final ClientIpResolver ipResolver;

  /// Eşzamanlılık kapısı.
  final ConcurrencyGate concurrency;

  /// Devre kesici.
  final CircuitBreaker breaker;

  /// Olay sayaçları.
  final AvatarEventLog events;
}
