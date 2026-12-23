/// OpenAI uyumlu `/v1/chat/completions` bağdaştırıcısı: kendi sunucumuzda
/// çalışan açık ağırlıklı model (ADR 0025; vLLM ya da llama.cpp
/// `llama-server`).
///
/// - `package:http`; SDK yok.
/// - İsteğe bağlı anahtar `Authorization: Bearer` başlığındadır (vLLM
///   `--api-key`); URL'ye konmaz. Anahtar yoksa başlık gönderilmez. Anahtar
///   Serverpod `getPassword` ile (`selfhostedApiKey`) okunur ve çağıran verir.
/// - Gövde: `model`, `messages` (sistem istemi + ayraçlı kullanıcı bloğu),
///   `response_format` (`json_schema`, `strict: true`), `max_tokens`
///   ([kMaxOutputTokens]), `temperature: 0` ve düşünme kapalıyken
///   `chat_template_kwargs: {"enable_thinking": false}`.
/// - Gövdede kurulum kimliği, IP, yaş, ad, profil yok. Kullanıcı metni URL'de
///   taşınmaz; yönlendirme izlenmez (gövde başka adrese gitmez).
/// - Hata iletilerinde istek ya da yanıt gövdesi yoktur; yalnız tür ve kod.
/// - Bitiş nedeni çıktı kapısının diline çevrilir: `stop` → `STOP`,
///   `length` → `MAX_TOKENS` (kapı reddeder: `invalidOutput`),
///   `content_filter` → `SAFETY`; öteki değerler büyük harfle iletilir.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../limits/retry_policy.dart';
import '../output/intent_output_gate.dart';
import '../spend/pricing.dart';
import 'llm_provider.dart';

/// Düşünmeyi kapatan istek parametresinin biçimi.
enum ThinkingStyle {
  /// vLLM ve llama.cpp: `chat_template_kwargs.enable_thinking: false`.
  chatTemplate,

  /// Groq: `reasoning_effort: "none"` (`chat_template_kwargs` 400 verir).
  reasoningEffort,
}

/// İstekteki `response_format` türü.
enum ResponseFormatMode {
  /// `json_schema` (vLLM ve llama.cpp: şema kısıtlı üretim).
  jsonSchema,

  /// `json_object` (Groq: şema kısıtlı modda model `".intent"` gibi bozuk
  /// anahtarlar üretiyor; şemasız modda doğru anahtarlar geliyor). Şema
  /// gönderilmez; çıktıyı sunucunun çıktı kapısı sıkı doğrular.
  jsonObject,
}

/// Kendi sunucumuzdaki OpenAI uyumlu model sunucusu.
final class OpenAiCompatibleProvider implements LlmProvider {
  /// Bir sağlayıcı oluşturur. [baseUrl] `/v1` içermeyen kök adrestir
  /// (`https://gpu.ornek/`); uç `{baseUrl}/v1/chat/completions` olur.
  /// [apiKey] boş ya da null ise `Authorization` başlığı gönderilmez.
  /// [client] testte `MockClient` olur.
  OpenAiCompatibleProvider({
    required Uri baseUrl,
    required this.modelId,
    String? apiKey,
    this.disableThinking = true,
    this.thinkingStyle = ThinkingStyle.chatTemplate,
    this.strictSchema = true,
    this.responseFormat = ResponseFormatMode.jsonSchema,
    http.Client? client,
  }) : _apiKey = _nonEmpty(apiKey),
       _client = client ?? http.Client(),
       endpoint = chatCompletionsUri(baseUrl) {
    if (modelId.trim().isEmpty) throw ArgumentError('modelId boş');
  }

  /// Sağlayıcı kimliği (yapılandırma, sayaç ve bilgilendirme eşlemesi).
  static const String providerId = 'selfhosted';

  /// Kullanıcıya gösterilen ad (ADR 0025; bilgilendirme sürüm 2).
  static const String providerDisplayName = 'İlim Yolu sunucusu (Qwen)';

  /// Yanıt şemasının adı (`response_format.json_schema.name`).
  static const String schemaName = 'quiz_intent';

  final String? _apiKey;
  final http.Client _client;

  /// Uç adres.
  final Uri endpoint;

  @override
  final String modelId;

  /// Düşünme kapatılsın mı (`chat_template_kwargs.enable_thinking: false`).
  final bool disableThinking;

  /// Düşünmeyi kapatma parametresinin biçimi.
  final ThinkingStyle thinkingStyle;

  /// İstekteki `response_format` türü.
  final ResponseFormatMode responseFormat;

  /// `response_format.json_schema.strict` değeri. Groq'ta `true` bizim
  /// şemamızla 400 verir ("Failed to validate JSON"); `false` çalışır.
  /// Çıktıyı her durumda sunucunun çıktı kapısı doğrular.
  final bool strictSchema;

  /// Anahtar gönderilecek mi (yalnız test ve gözlem; değer açığa çıkmaz).
  bool get sendsApiKey => _apiKey != null;

  @override
  String get id => providerId;

  @override
  String get displayName => providerDisplayName;

  /// İstek gövdesini değiştiren dört ayar (`SELFHOSTED_THINKING_STYLE`,
  /// `SELFHOSTED_DISABLE_THINKING`, `SELFHOSTED_STRICT_SCHEMA`,
  /// `SELFHOSTED_RESPONSE_FORMAT`), ör.
  /// `thinking=reasoning_effort;disableThinking=true;strict=false;format=json_object`.
  /// `json_object`'te `strict` gövdeye girmez ama yapılandırmayı tam
  /// yansıtmak için yine yazılır. Anahtar ve adres girmez.
  @override
  String get requestSettings => requestSettingsFor(
    disableThinking: disableThinking,
    thinkingStyle: thinkingStyle,
    strictSchema: strictSchema,
    responseFormat: responseFormat,
  );

  /// [requestSettings] değerini ayarlardan kurar (test de kullanır).
  static String requestSettingsFor({
    required bool disableThinking,
    required ThinkingStyle thinkingStyle,
    required bool strictSchema,
    required ResponseFormatMode responseFormat,
  }) => RequestSettings.format({
    'thinking': switch (thinkingStyle) {
      ThinkingStyle.chatTemplate => 'chat_template',
      ThinkingStyle.reasoningEffort => 'reasoning_effort',
    },
    'disableThinking': '$disableThinking',
    'strict': '$strictSchema',
    'format': switch (responseFormat) {
      ResponseFormatMode.jsonSchema => 'json_schema',
      ResponseFormatMode.jsonObject => 'json_object',
    },
  });

  /// `{baseUrl}/v1/chat/completions`. Sondaki eğik çizgiler yok sayılır;
  /// sorgu ve parça taşınmaz.
  static Uri chatCompletionsUri(Uri baseUrl) {
    var path = baseUrl.path;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    return Uri(
      scheme: baseUrl.scheme,
      host: baseUrl.host,
      port: baseUrl.hasPort ? baseUrl.port : null,
      path: '$path/v1/chat/completions',
    );
  }

  /// İstek gövdesi (test bunu doğrudan da denetler).
  static Map<String, Object?> buildBody({
    required String modelId,
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required bool disableThinking,
    ThinkingStyle thinkingStyle = ThinkingStyle.chatTemplate,
    bool strictSchema = true,
    ResponseFormatMode responseFormat = ResponseFormatMode.jsonSchema,
  }) => {
    'model': modelId,
    'messages': [
      {'role': 'system', 'content': systemPrompt},
      {'role': 'user', 'content': userText},
    ],
    'response_format': switch (responseFormat) {
      ResponseFormatMode.jsonSchema => {
        'type': 'json_schema',
        'json_schema': {
          'name': schemaName,
          'schema': jsonSchema,
          'strict': strictSchema,
        },
      },
      ResponseFormatMode.jsonObject => {'type': 'json_object'},
    },
    'max_tokens': kMaxOutputTokens,
    'temperature': 0,
    if (disableThinking && thinkingStyle == ThinkingStyle.chatTemplate)
      'chat_template_kwargs': {'enable_thinking': false},
    if (disableThinking && thinkingStyle == ThinkingStyle.reasoningEffort)
      'reasoning_effort': 'none',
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
    final key = _apiKey;
    if (key != null) request.headers['authorization'] = 'Bearer $key';
    request.body = jsonEncode(
      buildBody(
        modelId: modelId,
        systemPrompt: systemPrompt,
        userText: userText,
        jsonSchema: jsonSchema,
        disableThinking: disableThinking,
        thinkingStyle: thinkingStyle,
        strictSchema: strictSchema,
        responseFormat: responseFormat,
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
        classifyErrorWithBody(status, body),
        statusCode: status,
      );
    }
    return parseSuccess(body);
  }

  /// HTTP hata kodunu türe çevirir. Kendi sunucumuzda günlük kota yoktur:
  /// 429 her zaman kısa soğumadır (`rateLimited`: devre 60 sn açılır,
  /// yeniden denenmez). Ücret kavramı olmadığından 402 de `clientError`dır.
  static ProviderFailureKind classifyError(int status) {
    switch (status) {
      case 429:
        return ProviderFailureKind.rateLimited;
      case 500:
        return ProviderFailureKind.internalError;
      case 503:
        return ProviderFailureKind.unavailable;
      case 504:
        return ProviderFailureKind.gatewayTimeout;
    }
    if (status >= 500) return ProviderFailureKind.serverError;
    return ProviderFailureKind.clientError;
  }

  /// [classifyError] gibi; ek olarak barındırılan hizmetlerin (ör. Groq)
  /// günlük kota 429'unu ayırır: iletide "per day" geçiyorsa `dailyQuota`.
  /// Gövde yalnız sınıflandırmak için okunur; saklanmaz ve loglanmaz.
  static ProviderFailureKind classifyErrorWithBody(int status, String body) {
    if (status == 429 && body.toLowerCase().contains('per day')) {
      return ProviderFailureKind.dailyQuota;
    }
    return classifyError(status);
  }

  /// Başarılı yanıtı çözer. Zarf JSON değilse ya da `choices` yoksa bozuk
  /// JSON. Yalnız `message.content` okunur; düşünme alanı
  /// (`reasoning_content`) metne girmez.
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
    final choices = json['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map) {
      throw LlmProviderException(
        ProviderFailureKind.malformedJson,
        usage: usage,
      );
    }
    final first = choices.first as Map<Object?, Object?>;
    final message = first['message'];
    final content = message is Map ? message['content'] : null;
    final finish = first['finish_reason'];
    return LlmCompletion(
      text: content is String ? content : '',
      finishReason: finish is String ? normalizeFinishReason(finish) : null,
      usage: usage,
    );
  }

  /// OpenAI bitiş nedenini çıktı kapısının diline çevirir.
  static String normalizeFinishReason(String reason) =>
      switch (reason.toLowerCase()) {
        'stop' => IntentOutputGate.finishStop,
        'length' => 'MAX_TOKENS',
        'content_filter' => 'SAFETY',
        final other => other.toUpperCase(),
      };

  static TokenUsage? _usage(Object? usage) {
    if (usage is! Map) return null;
    int count(String key) {
      final value = usage[key];
      return value is int && value >= 0 ? value : 0;
    }

    // total_tokens bilerek okunmaz (tek formül: girdi + tamamlama).
    return TokenUsage(
      promptTokens: count('prompt_tokens'),
      candidatesTokens: count('completion_tokens'),
    );
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// HTTP istemcisini kapatır.
  void close() => _client.close();
}
