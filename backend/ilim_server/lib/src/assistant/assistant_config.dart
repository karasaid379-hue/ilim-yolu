/// Akıllı Rehber çevrimiçi anlama yapılandırması ve başlangıç kilitleri
/// (ADR 0022 §2, §6; ADR 0023 §5; ADR 0024 §6, §10).
///
/// Değerler ortam değişkenlerinden okunur; gizli değerler (geliştirici
/// erişim belirteci, Gemini ve Anthropic anahtarları, kendi model sunucumuzun isteğe bağlı
/// anahtarı) ortam değişkeninden ya da Serverpod `getPassword` ile
/// `passwords.yaml`'dan gelir. Doğrulama hatası yalnız kısa,
/// değer içermeyen bir kod taşır; sunucu bu durumda **başlamaz**.
library;

import 'llm/openai_compatible_provider.dart'
    show ResponseFormatMode, ThinkingStyle;

/// ADR 0022 §6 yayın engeli. `true` yapmak, ADR 0022 durumunu "uygunluk
/// alındı" yapan **ayrı** bir değişiklik gerektirir; `assistant_config_test`
/// bu değeri sabitler.
const bool kGeminiProductionCleared = false;

/// ADR 0025 production kilidi: kendi sunucumuzda çalışan açık model
/// (`selfhosted`) production'da başlamaz. Gerekçe: barındırma yeri, KVKK
/// değerlendirmesi ve bilgilendirme metni henüz kesin değil. `true` yapmak,
/// ADR 0025 durumunu "kabul" yapan **ayrı** bir değişiklik gerektirir;
/// `assistant_config_test` bu değeri sabitler. Staging bu kilidin dışındadır
/// (yalnız `https`).
const bool kSelfHostedProductionCleared = false;

/// ADR 0026 yayın kilidi: Claude Haiku 5.5 (`anthropic`) staging,
/// production ve tanınmayan hiçbir kipte başlamaz. Gemini ve `selfhosted`
/// kilitlerinden farklı olarak **staging de kapalıdır**: hukuk ve mağaza
/// değerlendirmesi (küçükler kılavuzu, KVKK m.9) bitmedi. `true` yapmak,
/// ADR 0026'yı canlı kullanıma açan **ayrı** bir değişiklik gerektirir;
/// `assistant_config_test` bu değeri sabitler.
const bool kAnthropicProductionCleared = false;

/// Güncel bilgilendirme sürümü (ADR 0023 §2). Metin, sağlayıcı ya da
/// gönderilen veri değişince artırılır; eski onay `disclosureOutdated` olur.
const int kAssistantDisclosureVersion = 3;

/// Her bilgilendirme sürümünün kullanıcıya adını verdiği sağlayıcılar:
/// sağlayıcı kimliği → görünen ad (onay diyaloğunda gösterilen ad).
///
/// Kural (ADR 0023 §2): sağlayıcı eklenir, çıkarılır ya da görünen adı
/// değişirse **yeni sürüm** eklenir ve [kAssistantDisclosureVersion]
/// artırılır; yayımlanmış sürümün satırı değiştirilmez. `disclosure_provider_test`
/// sürüm 1'i sabitler ve her sağlayıcının güncel sürümde kayıtlı olduğunu
/// denetler; [AssistantRuntime] kayıtsız sağlayıcıyla başlamaz.
///
/// Sürüm 2 (ADR 0025): kendi sunucumuzda çalışan açık model eklendi.
/// İstemcinin onay diyaloğu bu sağlayıcı için ayrı metin gösterir
/// (`kSelfHostedProviderDisplayName`, `packages/ilim_online_data`).
///
/// Sürüm 3 (ADR 0026): Anthropic Claude eklendi. İstemci bir yapay zekâ
/// şirketinin hizmeti için olan metni gösterir
/// (`kAnthropicProviderDisplayName`).
const Map<int, Map<String, String>> kDisclosureProvidersByVersion = {
  1: {
    'gemini': 'Google Gemini',
    'fake': 'Sahte sağlayıcı (geliştirme)',
  },
  2: {
    'gemini': 'Google Gemini',
    'fake': 'Sahte sağlayıcı (geliştirme)',
    'selfhosted': 'İlim Yolu sunucusu (Qwen)',
  },
  3: {
    'gemini': 'Google Gemini',
    'fake': 'Sahte sağlayıcı (geliştirme)',
    'selfhosted': 'İlim Yolu sunucusu (Qwen)',
    'anthropic': 'Anthropic Claude',
  },
};

/// Güncel bilgilendirme sürümünün kapsadığı sağlayıcı mı: kimlik ve görünen
/// ad birlikte eşleşmeli.
bool isDisclosedProvider({required String id, required String displayName}) =>
    kDisclosureProvidersByVersion[kAssistantDisclosureVersion]?[id] ==
    displayName;

/// Gemini model kimliği (ADR 0022 §1).
const String kGeminiModelId = 'gemini-4-hydrogen';

/// Claude model kimliği (ADR 0026); sabittir, ortamdan değiştirilmez.
const String kAnthropicModelId = 'claude-haiku-5-5';

/// Kendi sunucumuzdaki modelin varsayılan kimliği (ADR 0025;
/// `SELFHOSTED_MODEL`).
const String kSelfHostedDefaultModelId = 'Qwen/Qwen3.8-27B';

/// Ortam değişkeni adları.
abstract final class AssistantEnv {
  static const String enabled = 'ASSISTANT_ENABLED';
  static const String provider = 'ASSISTANT_PROVIDER';
  static const String geminiTier = 'GEMINI_TIER';
  static const String dailySpendLimitUsd = 'B5_DAILY_SPEND_LIMIT_USD';
  static const String devSpendLimitUsd = 'B5_DEV_SPEND_LIMIT_USD';

  /// Ücretsiz katman günlük sağlayıcı çağrısı sınırı (varsayılan 300).
  static const String freeDailyRequestLimit = 'B5_FREE_DAILY_REQUEST_LIMIT';

  /// Ücretsiz katman günlük giriş + çıkış token sınırı (varsayılan 1.000.000).
  static const String freeDailyTokenLimit = 'B5_FREE_DAILY_TOKEN_LIMIT';
  static const String devAccessToken = 'ASSISTANT_DEV_ACCESS_TOKEN';

  /// Yalnız geliştirme ve test: sağlayıcı bekleme süresi (ms). Yavaş
  /// ücretsiz katmanda doğruluk ölçümü içindir; staging ve production'da
  /// sunucuyu başlatmaz. Ayarlıyken yeniden deneme yoktur.
  static const String devProviderTimeoutMs =
      'ASSISTANT_DEV_PROVIDER_TIMEOUT_MS';
  static const String trustedProxies = 'ASSISTANT_TRUSTED_PROXIES';

  /// Kendi model sunucumuzun kök adresi (`/v1` olmadan); `selfhosted`
  /// sağlayıcıda zorunlu (ADR 0025).
  static const String selfHostedBaseUrl = 'SELFHOSTED_BASE_URL';

  /// İstekteki `model` değeri (varsayılan [kSelfHostedDefaultModelId]).
  static const String selfHostedModel = 'SELFHOSTED_MODEL';

  /// `chat_template_kwargs.enable_thinking: false` gönderilsin mi
  /// (varsayılan `true`).
  static const String selfHostedDisableThinking = 'SELFHOSTED_DISABLE_THINKING';

  /// Düşünmeyi kapatma parametresinin biçimi: `chat_template` (vLLM,
  /// varsayılan) ya da `reasoning_effort` (Groq).
  static const String selfHostedThinkingStyle = 'SELFHOSTED_THINKING_STYLE';

  /// `json_schema.strict` (varsayılan `true`; Groq için `false`).
  static const String selfHostedStrictSchema = 'SELFHOSTED_STRICT_SCHEMA';

  /// `response_format` türü: `json_schema` (varsayılan) ya da `json_object`
  /// (Groq).
  static const String selfHostedResponseFormat = 'SELFHOSTED_RESPONSE_FORMAT';

  /// `thinking: {"type": "disabled"}` gönderilsin mi (varsayılan `false`:
  /// uyarlamalı düşünme, düşük çaba; ADR 0026).
  static const String anthropicDisableThinking = 'ANTHROPIC_DISABLE_THINKING';
}

/// `passwords.yaml` anahtarları (Serverpod `getPassword`).
abstract final class AssistantPasswords {
  static const String geminiApiKey = 'geminiApiKey';
  static const String devAccessToken = 'assistantDevAccessToken';

  /// Kendi model sunucumuzun isteğe bağlı anahtarı (vLLM `--api-key`).
  static const String selfHostedApiKey = 'selfhostedApiKey';

  /// Anthropic API anahtarı (`SERVERPOD_PASSWORD_anthropicApiKey`).
  static const String anthropicApiKey = 'anthropicApiKey';
}

/// Serverpod `getPassword` sarmalayıcısı: önce tam anahtar, bulunamazsa
/// büyük harfli anahtar aranır.
///
/// Neden: Windows'ta Dart ortam değişkeni adlarını büyük harfe çevirir.
/// Serverpod `SERVERPOD_PASSWORD_geminiApiKey` değişkenini bu yüzden
/// `GEMINIAPIKEY` anahtarıyla kaydeder ve `geminiApiKey` araması boş döner.
/// Böylece anahtar `passwords.yaml` dosyasına yazılmadan, yalnız süreç
/// ortamında verilebilir.
String? Function(String key) caseTolerantPassword(
  String? Function(String key) lookup,
) =>
    (key) => lookup(key) ?? lookup(key.toUpperCase());

/// Sağlayıcı seçimi.
enum AssistantProviderId {
  /// Sağlayıcı yok: uç `disabled` döner.
  none,

  /// Betiklenebilir sahte sağlayıcı; yalnız geliştirme ve test.
  fake,

  /// Gemini API (generateContent); yalnız geliştirme ve karşılaştırma
  /// (ADR 0025).
  gemini,

  /// Kendi sunucumuzda çalışan açık model, OpenAI uyumlu uç (ADR 0025).
  selfhosted,

  /// Claude Haiku 5.5, Anthropic Messages API (ADR 0026).
  anthropic,
}

/// Gemini katmanı (ADR 0022 §2).
enum GeminiTier {
  /// Ücretsiz katman: yalnız geliştirme ve sentetik veri.
  free,

  /// Ücretli katman: gerçek trafik.
  paid,
}

/// Geçersiz yapılandırma. [code] değer içermez; loga güvenle yazılabilir.
final class AssistantConfigException implements Exception {
  /// Bir hata oluşturur.
  const AssistantConfigException(this.code);

  /// Kısa makine kodu.
  final String code;

  @override
  String toString() => 'AssistantConfigException($code)';
}

/// Doğrulanmış yapılandırma.
final class AssistantConfig {
  const AssistantConfig._({
    required this.runMode,
    required this.enabled,
    required this.provider,
    required this.geminiTier,
    required this.dailySpendLimitNanoUsd,
    required this.devSpendLimitNanoUsd,
    required this.freeDailyRequestLimit,
    required this.freeDailyTokenLimit,
    required this.devAccessToken,
    required this.trustedProxies,
    this.devProviderTimeout,
    this.selfHostedBaseUrl,
    this.selfHostedModel,
    this.selfHostedDisableThinking = true,
    this.selfHostedThinkingStyle = ThinkingStyle.chatTemplate,
    this.selfHostedStrictSchema = true,
    this.selfHostedResponseFormat = ResponseFormatMode.jsonSchema,
    this.anthropicDisableThinking = false,
  });

  /// Uzak (gerçek kullanıcıya açık olabilecek) kipler.
  static const Set<String> remoteModes = {'staging', 'production'};

  /// Geliştirici erişim belirtecinin en kısa uzunluğu.
  static const int minDevTokenLength = 32;

  /// Serverpod çalışma kipi.
  final String runMode;

  /// Uç genel olarak açık mı.
  final bool enabled;

  /// Seçilen sağlayıcı.
  final AssistantProviderId provider;

  /// Gemini katmanı; sağlayıcı Gemini değilse `null`.
  final GeminiTier? geminiTier;

  /// `B5_DAILY_SPEND_LIMIT_USD` (nano-USD). Varsayılan 0: ücretli çağrı yok.
  final int dailySpendLimitNanoUsd;

  /// `B5_DEV_SPEND_LIMIT_USD` (nano-USD). Varsayılan 0.
  final int devSpendLimitNanoUsd;

  /// Ücretsiz katman günlük sağlayıcı çağrısı sınırı (ADR 0024 §6).
  final int freeDailyRequestLimit;

  /// Ücretsiz katman günlük giriş + çıkış token sınırı (ADR 0024 §6).
  final int freeDailyTokenLimit;

  /// Varsayılan ücretsiz günlük çağrı sınırı.
  static const int defaultFreeDailyRequestLimit = 300;

  /// Varsayılan ücretsiz günlük token sınırı.
  static const int defaultFreeDailyTokenLimit = 1000000;

  /// Geliştirici erişim belirteci; yalnız geliştirme ve test kipinde olabilir.
  final String? devAccessToken;

  /// `X-Forwarded-For` başlığına güvenilen vekil adresleri.
  final Set<String> trustedProxies;

  /// Geliştirme ölçümü için sağlayıcı bekleme süresi; `null` = normal
  /// sınırlar (2,5 sn deneme, 3,5 sn toplam). Yalnız geliştirme ve testte.
  final Duration? devProviderTimeout;

  /// Kendi model sunucumuzun kök adresi; sağlayıcı `selfhosted` değilse
  /// `null`.
  final Uri? selfHostedBaseUrl;

  /// Kendi model sunucumuzdaki model kimliği; sağlayıcı `selfhosted`
  /// değilse `null`.
  final String? selfHostedModel;

  /// Düşünme kapatılsın mı (`SELFHOSTED_DISABLE_THINKING`).
  final bool selfHostedDisableThinking;

  /// Düşünmeyi kapatma parametresinin biçimi (`SELFHOSTED_THINKING_STYLE`).
  final ThinkingStyle selfHostedThinkingStyle;

  /// `json_schema.strict` değeri (`SELFHOSTED_STRICT_SCHEMA`).
  final bool selfHostedStrictSchema;

  /// `response_format` türü (`SELFHOSTED_RESPONSE_FORMAT`).
  final ResponseFormatMode selfHostedResponseFormat;

  /// Claude'da düşünme kapatılsın mı (`ANTHROPIC_DISABLE_THINKING`).
  final bool anthropicDisableThinking;

  /// Geliştirme ve testte `http` ile izin verilen yerel adresler.
  static const Set<String> localHosts = {'localhost', '127.0.0.1'};

  static final RegExp _modelPattern = RegExp(r'^[A-Za-z0-9._:/-]{1,128}$');

  /// Kip uzak mı (staging, production ya da tanınmayan bir kip).
  bool get isRemote => isRemoteMode(runMode);

  /// Bu kipte geçerli günlük harcama tavanı: geliştirme ve testte
  /// `B5_DEV_SPEND_LIMIT_USD`, staging ve production'da
  /// `B5_DAILY_SPEND_LIMIT_USD` (ADR 0024 §6).
  int get effectiveSpendLimitNanoUsd =>
      isRemote ? dailySpendLimitNanoUsd : devSpendLimitNanoUsd;

  /// Tanınmayan kip de uzak sayılır (sıkı taraf).
  static bool isRemoteMode(String runMode) =>
      remoteModes.contains(runMode) ||
      !const {'development', 'test'}.contains(runMode);

  /// Yapılandırmayı okur ve doğrular. Hata [AssistantConfigException]
  /// fırlatır; sunucu bu durumda başlamaz.
  ///
  /// [password] Serverpod `getPassword` karşılığıdır.
  static AssistantConfig parse({
    required String runMode,
    required Map<String, String> environment,
    required String? Function(String key) password,
  }) {
    final remote = isRemoteMode(runMode);
    String? env(String name) {
      final value = environment[name]?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    final enabled = switch (env(AssistantEnv.enabled)) {
      null => !remote,
      'true' => true,
      'false' => false,
      _ => throw const AssistantConfigException('enabled_invalid'),
    };

    final providerText = env(AssistantEnv.provider);
    final provider = providerText == null
        ? (remote ? AssistantProviderId.none : AssistantProviderId.fake)
        : AssistantProviderId.values.firstWhere(
            (p) => p.name == providerText,
            orElse: () =>
                throw const AssistantConfigException('provider_invalid'),
          );

    GeminiTier? tier;
    final tierText = env(AssistantEnv.geminiTier);
    if (provider == AssistantProviderId.gemini) {
      tier = GeminiTier.values.firstWhere(
        (t) => t.name == tierText,
        orElse: () =>
            throw const AssistantConfigException('gemini_tier_invalid'),
      );
    } else if (tierText != null &&
        !GeminiTier.values.any((t) => t.name == tierText)) {
      throw const AssistantConfigException('gemini_tier_invalid');
    }

    final daily = parseUsdToNano(env(AssistantEnv.dailySpendLimitUsd) ?? '0');
    final dev = parseUsdToNano(env(AssistantEnv.devSpendLimitUsd) ?? '0');
    if (daily == null || dev == null) {
      throw const AssistantConfigException('spend_limit_invalid');
    }

    int limit(String name, int fallback) {
      final text = env(name);
      if (text == null) return fallback;
      final value = RegExp(r'^\d{1,12}$').hasMatch(text)
          ? int.parse(text)
          : null;
      if (value == null) {
        throw const AssistantConfigException('free_limit_invalid');
      }
      return value;
    }

    final freeRequests = limit(
      AssistantEnv.freeDailyRequestLimit,
      defaultFreeDailyRequestLimit,
    );
    final freeTokens = limit(
      AssistantEnv.freeDailyTokenLimit,
      defaultFreeDailyTokenLimit,
    );

    final devToken =
        env(AssistantEnv.devAccessToken) ??
        _nonEmpty(password(AssistantPasswords.devAccessToken));

    final proxies = (env(AssistantEnv.trustedProxies) ?? '')
        .split(',')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toSet();

    Duration? devTimeout;
    final timeoutText = env(AssistantEnv.devProviderTimeoutMs);
    if (timeoutText != null) {
      final ms = RegExp(r'^\d{4,6}$').hasMatch(timeoutText)
          ? int.parse(timeoutText)
          : null;
      if (ms == null || ms < 1000 || ms > 120000) {
        throw const AssistantConfigException('dev_timeout_invalid');
      }
      if (remote) throw const AssistantConfigException('dev_timeout_remote');
      devTimeout = Duration(milliseconds: ms);
    }

    // Kilitler (ADR 0022 §2, §6; ADR 0023 §5; ADR 0024 §10).
    if (remote && provider == AssistantProviderId.fake) {
      throw const AssistantConfigException('fake_provider_remote');
    }
    if (remote && tierText == GeminiTier.free.name) {
      throw const AssistantConfigException('gemini_free_tier_remote');
    }
    // Production ve tanınmayan her uzak kip kilitlidir (sıkı taraf); yalnız
    // staging bu kilidin dışındadır.
    if (remote &&
        runMode != 'staging' &&
        provider == AssistantProviderId.gemini &&
        !kGeminiProductionCleared) {
      throw const AssistantConfigException('gemini_production_blocked');
    }
    if (remote &&
        runMode != 'staging' &&
        provider == AssistantProviderId.selfhosted &&
        !kSelfHostedProductionCleared) {
      throw const AssistantConfigException('selfhosted_production_blocked');
    }
    // Anthropic kilidi staging'i de kapsar (ADR 0026).
    if (remote &&
        provider == AssistantProviderId.anthropic &&
        !kAnthropicProductionCleared) {
      throw const AssistantConfigException('anthropic_production_blocked');
    }
    if (remote && devToken != null) {
      throw const AssistantConfigException('dev_token_remote');
    }
    if (devToken != null && devToken.length < minDevTokenLength) {
      throw const AssistantConfigException('dev_token_weak');
    }
    if (provider == AssistantProviderId.gemini &&
        _nonEmpty(password(AssistantPasswords.geminiApiKey)) == null) {
      throw const AssistantConfigException('gemini_key_missing');
    }
    var anthropicDisableThinking = false;
    if (provider == AssistantProviderId.anthropic) {
      if (_nonEmpty(password(AssistantPasswords.anthropicApiKey)) == null) {
        throw const AssistantConfigException('anthropic_key_missing');
      }
      anthropicDisableThinking = switch (env(
        AssistantEnv.anthropicDisableThinking,
      )) {
        null || 'false' => false,
        'true' => true,
        _ => throw const AssistantConfigException(
          'anthropic_thinking_invalid',
        ),
      };
    }

    Uri? selfHostedBaseUrl;
    String? selfHostedModel;
    var disableThinking = true;
    var thinkingStyle = ThinkingStyle.chatTemplate;
    var strictSchema = true;
    var responseFormat = ResponseFormatMode.jsonSchema;
    if (provider == AssistantProviderId.selfhosted) {
      selfHostedBaseUrl = _selfHostedBaseUrl(
        env(AssistantEnv.selfHostedBaseUrl),
        remote: remote,
      );
      selfHostedModel =
          env(AssistantEnv.selfHostedModel) ?? kSelfHostedDefaultModelId;
      if (!_modelPattern.hasMatch(selfHostedModel)) {
        throw const AssistantConfigException('selfhosted_model_invalid');
      }
      // Bilgilendirmede görünen ad "İlim Yolu sunucusu (Qwen)": başka model
      // ailesi yeni bilgilendirme sürümü ister (ADR 0023 §2, ADR 0025).
      if (!selfHostedModel.toLowerCase().contains('qwen')) {
        throw const AssistantConfigException('selfhosted_model_not_disclosed');
      }
      responseFormat = switch (env(AssistantEnv.selfHostedResponseFormat)) {
        null || 'json_schema' => ResponseFormatMode.jsonSchema,
        'json_object' => ResponseFormatMode.jsonObject,
        _ => throw const AssistantConfigException(
          'selfhosted_response_format_invalid',
        ),
      };
      strictSchema = switch (env(AssistantEnv.selfHostedStrictSchema)) {
        null || 'true' => true,
        'false' => false,
        _ => throw const AssistantConfigException(
          'selfhosted_strict_schema_invalid',
        ),
      };
      thinkingStyle = switch (env(AssistantEnv.selfHostedThinkingStyle)) {
        null || 'chat_template' => ThinkingStyle.chatTemplate,
        'reasoning_effort' => ThinkingStyle.reasoningEffort,
        _ => throw const AssistantConfigException(
          'selfhosted_thinking_style_invalid',
        ),
      };
      disableThinking = switch (env(AssistantEnv.selfHostedDisableThinking)) {
        null || 'true' => true,
        'false' => false,
        _ => throw const AssistantConfigException(
          'selfhosted_thinking_invalid',
        ),
      };
    }

    return AssistantConfig._(
      runMode: runMode,
      enabled: enabled,
      provider: provider,
      geminiTier: tier,
      dailySpendLimitNanoUsd: daily,
      devSpendLimitNanoUsd: dev,
      freeDailyRequestLimit: freeRequests,
      freeDailyTokenLimit: freeTokens,
      devAccessToken: devToken,
      trustedProxies: Set.unmodifiable(proxies),
      devProviderTimeout: devTimeout,
      selfHostedBaseUrl: selfHostedBaseUrl,
      selfHostedModel: selfHostedModel,
      selfHostedDisableThinking: disableThinking,
      selfHostedThinkingStyle: thinkingStyle,
      selfHostedStrictSchema: strictSchema,
      selfHostedResponseFormat: responseFormat,
      anthropicDisableThinking: anthropicDisableThinking,
    );
  }

  /// `SELFHOSTED_BASE_URL` doğrulaması: mutlak `http`/`https` adresi, kullanıcı
  /// bilgisi, sorgu ve parça yok, yol `/v1` ile bitmez (uç yolu bağdaştırıcı
  /// ekler). Staging ve production'da yalnız `https`; geliştirme ve testte
  /// `http` yalnız [localHosts] için.
  static Uri _selfHostedBaseUrl(String? text, {required bool remote}) {
    if (text == null) {
      throw const AssistantConfigException('selfhosted_base_url_missing');
    }
    final uri = Uri.tryParse(text);
    if (uri == null ||
        !uri.isAbsolute ||
        !const {'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        RegExp(r'/v1/*$').hasMatch(uri.path)) {
      throw const AssistantConfigException('selfhosted_base_url_invalid');
    }
    if (uri.scheme == 'http' &&
        (remote || !localHosts.contains(uri.host.toLowerCase()))) {
      throw const AssistantConfigException('selfhosted_base_url_insecure');
    }
    return uri;
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  String toString() =>
      'AssistantConfig($runMode, enabled: $enabled, '
      'provider: ${provider.name}, tier: ${geminiTier?.name}'
      '${selfHostedModel == null ? '' : ', model: $selfHostedModel'})';
}

/// "1.25" gibi ondalık USD metnini nano-USD tamsayısına çevirir (kayan nokta
/// kullanılmaz). Negatif, 9'dan çok ondalık basamaklı ya da bozuk metin
/// `null` döner.
int? parseUsdToNano(String text) {
  final match = RegExp(r'^(\d{1,9})(?:\.(\d{1,9}))?$').firstMatch(text.trim());
  if (match == null) return null;
  final whole = int.parse(match.group(1)!);
  final fraction = (match.group(2) ?? '').padRight(9, '0');
  return whole * 1000000000 + int.parse(fraction);
}
