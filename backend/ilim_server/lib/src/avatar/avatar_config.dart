/// Yapay zekâ avatarı sunucu yapılandırması ve başlangıç kilitleri
/// (B6-D2; plan §2.1, §3.2, §8.5, §9).
///
/// Akıllı Rehber yapılandırmasıyla (`AssistantConfig`) aynı kalıptadır:
/// değerler ortam değişkenlerinden, gizli değerler ortam değişkeninden ya da
/// Serverpod `getPassword` ile gelir. Doğrulama hatası yalnız kısa, değer
/// içermeyen bir kod taşır; sunucu bu durumda **başlamaz**.
library;

import 'dart:convert';

import '../assistant/assistant_config.dart';
import '../assistant/limits/rate_limiter.dart';

/// Gerçek trafik kilidi (plan §9). `true` yapmak, §9'daki şartların hepsi
/// sağlandıktan sonra **ayrı** bir değişiklik gerektirir;
/// `avatar_config_test` bu değeri sabitler.
const bool kAvatarRealTrafficCleared = false;

/// Güncel avatar bilgilendirme sürümü (B5 bilgilendirmesinden ayrıdır).
const int kAvatarDisclosureVersion = 1;

/// Güncel veri işleme politikası sürümü.
const int kAvatarProcessingPolicyVersion = 1;

/// Her avatar bilgilendirme sürümünün adını verdiği sağlayıcılar. Sağlayıcı
/// ya da görünen ad değişirse **yeni sürüm** eklenir (ADR 0023 §2, plan
/// §3.3); yayımlanmış satır değiştirilmez.
const Map<int, Map<String, String>> kAvatarDisclosureProvidersByVersion = {
  1: {
    'anthropic': 'Anthropic Claude',
    'fake': 'Sahte sağlayıcı (geliştirme)',
  },
};

/// Güncel avatar bilgilendirmesi bu sağlayıcıyı kapsıyor mu.
bool isAvatarDisclosedProvider({
  required String id,
  required String displayName,
}) =>
    kAvatarDisclosureProvidersByVersion[kAvatarDisclosureVersion]?[id] ==
    displayName;

/// Ortam değişkeni adları. Geliştirici belirteci ve güvenilir vekiller Akıllı
/// Rehber'inkilerle ortaktır ([AssistantEnv]).
abstract final class AvatarEnv {
  /// Özellik açık mı (varsayılan: geliştirme ve testte `true`).
  static const String enabled = 'AVATAR_ENABLED';

  /// Günlük sağlayıcı çağrısı denemesi sınırı.
  static const String dailyProviderCallLimit =
      'AVATAR_DAILY_PROVIDER_CALL_LIMIT';

  /// Günlük token tavanı.
  static const String dailyTokenLimit = 'AVATAR_DAILY_TOKEN_LIMIT';
}

/// `passwords.yaml` anahtarları (Serverpod `getPassword`).
abstract final class AvatarPasswords {
  /// Onay yetkisinin etkin imza anahtarı.
  static const String consentSigningKey = 'avatarConsentSigningKey';

  /// Anahtar değişiminde en çok 15 dk tutulan önceki anahtar.
  static const String consentSigningKeyPrevious =
      'avatarConsentSigningKeyPrevious';
}

/// Operasyon sınırları (plan §8.5).
abstract final class AvatarLimits {
  /// Kurulum sınırı.
  static const RateLimit perInstall = RateLimit(perMinute: 3, perDay: 20);

  /// IP sınırı.
  static const RateLimit perIp = RateLimit(perMinute: 15, perDay: 200);

  /// Varsayılan günlük sağlayıcı çağrısı sınırı.
  static const int defaultDailyProviderCallLimit = 1000;

  /// Varsayılan günlük token tavanı.
  static const int defaultDailyTokenLimit = 1000000;

  /// Eşzamanlı sağlayıcı çağrısı.
  static const int concurrency = 2;

  /// İstekteki `max_tokens` (düşünme dahil). Başlangıç değeri; ölçülecek.
  static const int maxOutputTokens = 1024;

  /// Sunucunun toplam son süresi.
  static const Duration serverDeadline = Duration(milliseconds: 8500);

  /// Sağlayıcı bağlantı zaman aşımı.
  static const Duration connectTimeout = Duration(milliseconds: 1500);

  /// Sağlayıcı yanıt okuma süresi (kalan toplam süreyi aşamaz).
  static const Duration readTimeout = Duration(seconds: 7);
}

/// Onay yetkisi imza anahtarları. `toString` anahtar içermez.
final class AvatarSigningKeys {
  /// Anahtarlar.
  const AvatarSigningKeys({required this.active, this.previous});

  /// Etkin anahtar.
  final String active;

  /// Önceki anahtar.
  final String? previous;

  @override
  String toString() => 'AvatarSigningKeys()';
}

/// Geçersiz yapılandırma. [code] değer içermez; loga güvenle yazılabilir.
final class AvatarConfigException implements Exception {
  /// Bir hata oluşturur.
  const AvatarConfigException(this.code);

  /// Kısa makine kodu.
  final String code;

  @override
  String toString() => 'AvatarConfigException($code)';
}

/// Doğrulanmış avatar yapılandırması.
final class AvatarConfig {
  const AvatarConfig._({
    required this.runMode,
    required this.enabled,
    required this.devAccessToken,
    required this.signingKeys,
    required this.trustedProxies,
    required this.dailyProviderCallLimit,
    required this.dailyTokenLimit,
  });

  /// İmza anahtarının en kısa uzunluğu (UTF-8 bayt).
  static const int minSigningKeyBytes = 32;

  /// Serverpod çalışma kipi.
  final String runMode;

  /// Özellik açık mı (anahtar ve sağlayıcı ayrıca gerekir).
  final bool enabled;

  /// Geliştirici erişim belirteci; yalnız geliştirme ve test kipinde olabilir.
  final String? devAccessToken;

  /// İmza anahtarları; yoksa ya da kısaysa `null` (uç `disabled`).
  final AvatarSigningKeys? signingKeys;

  /// `X-Forwarded-For` başlığına güvenilen vekil adresleri.
  final Set<String> trustedProxies;

  /// Günlük sağlayıcı çağrısı sınırı.
  final int dailyProviderCallLimit;

  /// Günlük token tavanı.
  final int dailyTokenLimit;

  /// Kip uzak mı (tanınmayan kip de uzak sayılır).
  bool get isRemote => AssistantConfig.isRemoteMode(runMode);

  /// Yapılandırmayı okur ve doğrular; [password] Serverpod `getPassword`
  /// karşılığıdır.
  static AvatarConfig parse({
    required String runMode,
    required Map<String, String> environment,
    required String? Function(String key) password,
  }) {
    final remote = AssistantConfig.isRemoteMode(runMode);
    String? env(String name) {
      final value = environment[name]?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    String? secret(String key) {
      final value = password(key)?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    final enabled = switch (env(AvatarEnv.enabled)) {
      null => !remote,
      'true' => true,
      'false' => false,
      _ => throw const AvatarConfigException('enabled_invalid'),
    };

    int limit(String name, int fallback) {
      final text = env(name);
      if (text == null) return fallback;
      if (!RegExp(r'^\d{1,12}$').hasMatch(text)) {
        throw const AvatarConfigException('daily_limit_invalid');
      }
      return int.parse(text);
    }

    final calls = limit(
      AvatarEnv.dailyProviderCallLimit,
      AvatarLimits.defaultDailyProviderCallLimit,
    );
    final tokens = limit(
      AvatarEnv.dailyTokenLimit,
      AvatarLimits.defaultDailyTokenLimit,
    );

    final devToken =
        env(AssistantEnv.devAccessToken) ??
        secret(AssistantPasswords.devAccessToken);
    if (remote && devToken != null) {
      throw const AvatarConfigException('dev_token_remote');
    }
    if (devToken != null &&
        devToken.length < AssistantConfig.minDevTokenLength) {
      throw const AvatarConfigException('dev_token_weak');
    }

    final active = secret(AvatarPasswords.consentSigningKey);
    final previous = secret(AvatarPasswords.consentSigningKeyPrevious);
    bool tooShort(String? key) =>
        key != null && utf8.encode(key).length < minSigningKeyBytes;
    final weak = tooShort(active) || tooShort(previous);
    // Uzak kipte kısa anahtar her durumda, eksik anahtar özellik istenmişse
    // sunucuyu durdurur. Geliştirmede uç `disabled` döner.
    if (remote && weak) {
      throw const AvatarConfigException('consent_key_weak');
    }
    if (remote && enabled && active == null) {
      throw const AvatarConfigException('consent_key_missing');
    }
    final others = {
      devToken,
      for (final key in const [
        'serviceSecret',
        'database',
        AssistantPasswords.geminiApiKey,
        AssistantPasswords.anthropicApiKey,
        AssistantPasswords.selfHostedApiKey,
      ])
        secret(key),
    }..remove(null);
    if (others.contains(active) || others.contains(previous)) {
      throw const AvatarConfigException('consent_key_reused');
    }
    if (active != null && active == previous) {
      throw const AvatarConfigException('consent_key_previous_same');
    }

    // Plan §2.1, §9: gerçek trafik kilidi.
    if (remote && enabled && !kAvatarRealTrafficCleared) {
      throw const AvatarConfigException('avatar_real_traffic_blocked');
    }

    return AvatarConfig._(
      runMode: runMode,
      enabled: enabled,
      devAccessToken: devToken,
      signingKeys: active == null || weak
          ? null
          : AvatarSigningKeys(active: active, previous: previous),
      trustedProxies: Set.unmodifiable(
        (env(AssistantEnv.trustedProxies) ?? '')
            .split(',')
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty),
      ),
      dailyProviderCallLimit: calls,
      dailyTokenLimit: tokens,
    );
  }

  @override
  String toString() =>
      'AvatarConfig($runMode, enabled: $enabled, '
      'signing: ${signingKeys != null})';
}
