/// Claude Haiku 5.5 bağdaştırıcısı (B5; ADR 0026).
///
/// - Messages API (`POST /v1/messages`), `package:http`; Dart için resmî SDK
///   yoktur.
/// - Anahtar `x-api-key` başlığında; URL'ye konmaz. Anahtar Serverpod
///   `getPassword` ile (`anthropicApiKey`) okunur ve çağıran verir.
/// - Yapılandırılmış çıktı: `output_config.format` (`json_schema`); şema
///   [toAnthropicSchema] ile indirgenir. `output_config.effort: low`;
///   `max_tokens` [kMaxOutputTokens] (düşünme buna dahildir).
/// - `temperature`, `top_p`, `top_k`, asistan ön doldurması, `fallbacks` ve
///   `inference_geo` gönderilmez.
/// - Göreve göre değişenler parametredir (B6): şema ve süre çağrıda,
///   `max_tokens` ile bağlantı zaman aşımı [AnthropicProvider.forTask]
///   görünümünde. Varsayılanlar Akıllı Rehber'in gövdesini ve davranışını
///   aynen korur. Yeniden deneme bağdaştırıcıda değil, çağıran hattadır.
/// - İstem önbelleği: değişmeyen sistem istemi (şablon + katalog)
///   `cache_control` ile işaretlenir; rastgele ayraçlı kullanıcı bloğu
///   `messages` içindedir ve önbellek önekine girmez.
/// - Gövdede kurulum kimliği, IP, yaş, ad, profil yok (`metadata.user_id`
///   dahil). Yönlendirme izlenmez (gövde ve anahtar başka adrese gitmez).
/// - Hata iletilerinde istek ya da yanıt gövdesi yoktur; yalnız tür ve kod.
/// - Bitiş nedeni çıktı kapısının diline çevrilir: `end_turn` → `STOP`,
///   `max_tokens` → `MAX_TOKENS` (kapı reddeder: `invalidOutput`); `refusal`
///   güvenlik reddidir (`safetyBlocked`, yeniden denenmez); öteki değerler
///   büyük harfle iletilir ve kapıda reddedilir.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../limits/retry_policy.dart';
import '../output/intent_output_gate.dart';
import '../provider/anthropic_schema.dart';
import '../spend/pricing.dart';
import 'llm_provider.dart';

/// Anthropic Messages API sağlayıcısı.
final class AnthropicProvider implements LlmProvider {
  /// Bir sağlayıcı oluşturur. [client] testte `MockClient` olur.
  AnthropicProvider({
    required String apiKey,
    required this.modelId,
    this.disableThinking = false,
    this.maxOutputTokens = kMaxOutputTokens,
    this.connectTimeout,
    http.Client? client,
  }) : _apiKey = apiKey.trim(),
       _injected = client,
       _client = client ?? _newClient(connectTimeout),
       _closesClient = true {
    if (_apiKey.isEmpty) throw ArgumentError('apiKey boş');
    if (modelId.trim().isEmpty) throw ArgumentError('modelId boş');
    if (maxOutputTokens < 1) throw ArgumentError('maxOutputTokens');
  }

  AnthropicProvider._shared(
    AnthropicProvider base, {
    required this.maxOutputTokens,
  }) : _apiKey = base._apiKey,
       _injected = base._injected,
       _client = base._client,
       _closesClient = false,
       modelId = base.modelId,
       disableThinking = base.disableThinking,
       connectTimeout = base.connectTimeout;

  static http.Client _newClient(Duration? connectTimeout) =>
      connectTimeout == null
      ? http.Client()
      : IOClient(HttpClient()..connectionTimeout = connectTimeout);

  /// Aynı anahtar, model ve ayarlarla göreve özgü bir görünüm (B6). Bağlantı
  /// zaman aşımı HTTP istemcisinin ayarı olduğundan görünüm kendi istemcisini
  /// açar; istemci dışarıdan verildiyse (test) o paylaşılır. Özgün sağlayıcı
  /// değişmez.
  AnthropicProvider forTask({
    required int maxOutputTokens,
    required Duration connectTimeout,
  }) => _injected != null
      ? AnthropicProvider._shared(this, maxOutputTokens: maxOutputTokens)
      : AnthropicProvider(
          apiKey: _apiKey,
          modelId: modelId,
          disableThinking: disableThinking,
          maxOutputTokens: maxOutputTokens,
          connectTimeout: connectTimeout,
        );

  /// Sağlayıcı kimliği (yapılandırma, sayaç, fiyat ve bilgilendirme
  /// eşlemesi).
  static const String providerId = 'anthropic';

  /// Kullanıcıya gösterilen ad (ADR 0026; bilgilendirme sürüm 3).
  static const String providerDisplayName = 'Anthropic Claude';

  /// Anahtar başlığı.
  static const String apiKeyHeader = 'x-api-key';

  /// API sürümü başlığı.
  static const String versionHeader = 'anthropic-version';

  /// API sürümü.
  static const String apiVersion = '2026-10-21';

  /// Çaba düzeyi: küçük sınıflandırma ve dar süre bütçesi (ADR 0024 §5).
  static const String effort = 'low';

  /// Aylık harcama sınırı dolduğunda 429 gövdesindeki
  /// `error.details.error_code`.
  static const String spendLimitErrorCode = 'enforced_spend_limit_reached';

  /// Uç adres.
  static final Uri endpoint = Uri.parse(
    'https://api.anthropic.com/v1/messages',
  );

  final String _apiKey;
  final http.Client? _injected;
  final http.Client _client;
  final bool _closesClient;

  /// İstek gövdesindeki `max_tokens` (düşünme dahil).
  final int maxOutputTokens;

  /// Bağlantı zaman aşımı; null ise istemci varsayılanı.
  final Duration? connectTimeout;

  @override
  final String modelId;

  /// Düşünme kapatılsın mı (`ANTHROPIC_DISABLE_THINKING`). Kapalıyken
  /// `thinking: {"type": "disabled"}` gönderilir; değilse alan gönderilmez
  /// (model varsayılanı: uyarlamalı düşünme).
  final bool disableThinking;

  @override
  String get id => providerId;

  @override
  String get displayName => providerDisplayName;

  /// Gövdeyi değiştiren ayarlar: `thinking` çaba düzeyidir ([effort]),
  /// `disableThinking` düşünmenin kapatılıp kapatılmadığı.
  @override
  String get requestSettings => RequestSettings.format({
    'thinking': effort,
    'disableThinking': '$disableThinking',
    'format': 'json_schema',
  });

  /// İstek gövdesi (test bunu doğrudan da denetler).
  static Map<String, Object?> buildBody({
    required String modelId,
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    bool disableThinking = false,
    int maxOutputTokens = kMaxOutputTokens,
  }) => {
    'model': modelId,
    'max_tokens': maxOutputTokens,
    'system': [
      {
        'type': 'text',
        'text': systemPrompt,
        'cache_control': {'type': 'ephemeral'},
      },
    ],
    'messages': [
      {'role': 'user', 'content': userText},
    ],
    'output_config': {
      'effort': effort,
      'format': {
        'type': 'json_schema',
        'schema': toAnthropicSchema(jsonSchema),
      },
    },
    if (disableThinking) 'thinking': {'type': 'disabled'},
  };

  @override
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  }) async {
    final abort = Completer<void>();
    final request = http.AbortableRequest(
      'POST',
      endpoint,
      abortTrigger: abort.future,
    )..followRedirects = false;
    request.headers['content-type'] = 'application/json; charset=utf-8';
    request.headers[apiKeyHeader] = _apiKey;
    request.headers[versionHeader] = apiVersion;
    request.body = jsonEncode(
      buildBody(
        modelId: modelId,
        systemPrompt: systemPrompt,
        userText: userText,
        jsonSchema: jsonSchema,
        disableThinking: disableThinking,
        maxOutputTokens: maxOutputTokens,
      ),
    );

    final int status;
    final String body;
    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      status = response.statusCode;
      body = utf8.decode(response.bodyBytes, allowMalformed: true);
    } on TimeoutException {
      if (!abort.isCompleted) abort.complete();
      throw const LlmProviderException(ProviderFailureKind.timeout);
    } on http.ClientException {
      throw const LlmProviderException(ProviderFailureKind.connectionReset);
    } on IOException {
      // SocketException, HttpException, HandshakeException, TlsException …
      throw const LlmProviderException(ProviderFailureKind.connectionReset);
    } on Object {
      // Son çare: sınıflandırılmamış hata çağırana ham çıkmaz (ileti gövde
      // taşıyabilir; devre kesici ve rezervasyon temizliği tipli hata ister).
      if (!abort.isCompleted) abort.complete();
      throw const LlmProviderException(ProviderFailureKind.connectionReset);
    }

    if (status != 200) {
      throw LlmProviderException(
        classifyError(status, body),
        statusCode: status,
      );
    }
    return parseSuccess(body);
  }

  /// HTTP hata kodunu türe çevirir.
  ///
  /// - 429: hız sınırı (`rateLimited`, kısa soğuma); gövdedeki hata kodu
  ///   [spendLimitErrorCode] ise aylık harcama sınırı (`spendCap`; beklemek
  ///   çözmez, yeniden denenmez).
  /// - 529 (`overloaded_error`) ve 503 geçicidir (`unavailable`), 500 de
  ///   (`internalError`). 504 ve öteki 5xx geçici arızadır ama ADR 0024 §5
  ///   gereği aynı istekte yeniden denenmez.
  /// - 402 `paymentRequired`; öteki kodlar (400, 401, 403, 404, 413 …)
  ///   kalıcıdır (`clientError`).
  ///
  /// Gövde yalnız sınıflandırmak için okunur; saklanmaz ve loglanmaz.
  static ProviderFailureKind classifyError(int status, String body) {
    switch (status) {
      case 429:
        return _errorCode(body) == spendLimitErrorCode
            ? ProviderFailureKind.spendCap
            : ProviderFailureKind.rateLimited;
      case 402:
        return ProviderFailureKind.paymentRequired;
      case 500:
        return ProviderFailureKind.internalError;
      case 503 || 529:
        return ProviderFailureKind.unavailable;
      case 504:
        return ProviderFailureKind.gatewayTimeout;
    }
    if (status >= 500) return ProviderFailureKind.serverError;
    return ProviderFailureKind.clientError;
  }

  /// `error.details.error_code`; yoksa ya da gövde bozuksa null.
  static Object? _errorCode(String body) {
    try {
      final json = jsonDecode(body);
      final error = json is Map ? json['error'] : null;
      final details = error is Map ? error['details'] : null;
      return details is Map ? details['error_code'] : null;
    } on FormatException {
      return null;
    }
  }

  /// Başarılı yanıtı çözer. Zarf JSON değilse ya da `content` dizi değilse
  /// bozuk JSON; `refusal` güvenlik reddi. İçerik blokları sıraya göre değil
  /// `type` ile okunur (başta `thinking` bloğu olabilir); JSON son `text`
  /// bloğundadır.
  static LlmCompletion parseSuccess(String body) {
    final Object? json;
    try {
      json = jsonDecode(body);
    } on FormatException {
      throw const LlmProviderException(ProviderFailureKind.malformedJson);
    }
    if (json is! Map<String, Object?>) {
      throw const LlmProviderException(ProviderFailureKind.malformedJson);
    }
    final usage = _usage(json['usage']);
    final stop = json['stop_reason'];
    if (stop == 'refusal') {
      throw LlmProviderException(
        ProviderFailureKind.safetyBlocked,
        usage: usage,
      );
    }
    final content = json['content'];
    if (content is! List) {
      throw LlmProviderException(
        ProviderFailureKind.malformedJson,
        usage: usage,
      );
    }
    var text = '';
    for (final block in content.whereType<Map<Object?, Object?>>()) {
      if (block['type'] != 'text') continue;
      final value = block['text'];
      if (value is String) text = value;
    }
    return LlmCompletion(
      text: text,
      finishReason: stop is String ? normalizeStopReason(stop) : null,
      usage: usage,
    );
  }

  /// `stop_reason` değerini çıktı kapısının diline çevirir. Yalnız
  /// `end_turn` başarılıdır.
  static String normalizeStopReason(String reason) => switch (reason) {
    'end_turn' => IntentOutputGate.finishStop,
    'max_tokens' => 'MAX_TOKENS',
    // Kapının başarı değeriyle karışmasın diye önekle iletilir.
    final other => 'ANTHROPIC_${other.toUpperCase()}',
  };

  /// `input_tokens` önbelleğe girmeyen girdidir; önbellek yazma ve okuma
  /// ayrı alanlardadır (çift sayım yok). Düşünme `output_tokens` içindedir,
  /// ayrıca sayılmaz.
  ///
  /// `input_tokens` ya da `output_tokens` yoksa null döner: kullanım
  /// bilinmiyorsa rezervasyonun tamamı düşülür (tutucu).
  static TokenUsage? _usage(Object? usage) {
    if (usage is! Map) return null;
    int? count(String key) {
      final value = usage[key];
      return value is int && value >= 0 ? value : null;
    }

    final input = count('input_tokens');
    final output = count('output_tokens');
    if (input == null || output == null) return null;
    return TokenUsage(
      promptTokens: input,
      candidatesTokens: output,
      cacheWriteTokens: count('cache_creation_input_tokens') ?? 0,
      cacheReadTokens: count('cache_read_input_tokens') ?? 0,
    );
  }

  /// HTTP istemcisini kapatır (paylaşılan görünümde etkisizdir).
  void close() {
    if (_closesClient) _client.close();
  }
}
