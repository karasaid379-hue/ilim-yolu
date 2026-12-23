/// Gemini 4 Hydrogen bağdaştırıcısı (B5 görev 18; ADR 0022).
///
/// - generateContent REST, `package:http`; SDK yok.
/// - Anahtar `x-goog-api-key` başlığında; URL sorgu dizgisine konmaz.
///   Anahtar Serverpod `getPassword` ile okunur ve çağıran verir.
/// - Her istekte **`store: false`** (yeniden deneme dahil; ADR 0022 §4.2).
/// - `responseMimeType: application/json` + `responseJsonSchema`;
///   `thinkingConfig.thinkingLevel: LOW`; `maxOutputTokens: 1024`.
///   `temperature`, `topP`, `topK` gönderilmez.
/// - Gövdede yalnız sistem istemi, ayraçlı kullanıcı metni, şema ve model
///   ayarları vardır. Kurulum kimliği, IP, yaş, ad, profil yok.
/// - Hata iletilerinde istek ya da yanıt gövdesi yoktur; yalnız tür ve kod.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../limits/retry_policy.dart';
import '../spend/pricing.dart';
import 'llm_provider.dart';

/// Gemini API (generateContent) sağlayıcısı.
final class GeminiProvider implements LlmProvider {
  /// Bir sağlayıcı oluşturur. [client] testte `MockClient` olur.
  GeminiProvider({
    required String apiKey,
    required this.modelId,
    http.Client? client,
    Uri? baseUri,
  }) : _apiKey = apiKey,
       _client = client ?? http.Client(),
       _baseUri =
           baseUri ??
           Uri.parse('https://generativelanguage.googleapis.com/v1beta/') {
    if (apiKey.trim().isEmpty) throw ArgumentError('apiKey boş');
  }

  final String _apiKey;
  final http.Client _client;
  final Uri _baseUri;

  @override
  final String modelId;

  @override
  String get id => 'gemini';

  @override
  String get displayName => 'Google Gemini';

  /// Gövdedeki sabit biçim ayarları ([buildBody]): `thinkingLevel: LOW` ve
  /// `responseJsonSchema`. Gemini'de bunlar yapılandırılamaz.
  @override
  String get requestSettings => fixedRequestSettings;

  /// [requestSettings] değeri.
  static final String fixedRequestSettings = RequestSettings.format({
    'thinking': 'low',
    'format': 'json_schema',
  });

  /// Anahtar başlığı.
  static const String apiKeyHeader = 'x-goog-api-key';

  /// Uç adres.
  Uri get endpoint => _baseUri.resolve('models/$modelId:generateContent');

  /// İstek gövdesi (test bunu doğrudan da denetler).
  static Map<String, Object?> buildBody({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
  }) => {
    'contents': [
      {
        'role': 'user',
        'parts': [
          {'text': userText},
        ],
      },
    ],
    'systemInstruction': {
      'parts': [
        {'text': systemPrompt},
      ],
    },
    'generationConfig': {
      'responseMimeType': 'application/json',
      'responseJsonSchema': jsonSchema,
      'maxOutputTokens': kMaxOutputTokens,
      'thinkingConfig': {'thinkingLevel': 'LOW'},
    },
    'store': false,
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
    );
    request.headers['content-type'] = 'application/json; charset=utf-8';
    request.headers[apiKeyHeader] = _apiKey;
    request.body = jsonEncode(
      buildBody(
        systemPrompt: systemPrompt,
        userText: userText,
        jsonSchema: jsonSchema,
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
      // taşıyabilir; ayrıca devre kesici ve rezervasyon temizliği için
      // tipli hata gerekir).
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

  /// HTTP hata kodunu türe çevirir. 429'da yalnız hata ayrıntısındaki
  /// `QuotaFailure.violations[].quotaId` açıkça `PerDay` içeriyorsa günlük
  /// kota sayılır (Pasifik gece yarısına dek kilit). Dakikalık ya da ayırt
  /// edilemeyen 429 kısa soğumadır (`rateLimited`: 60 sn devre açılır,
  /// yeniden denenmez; ADR 0022 §3, ADR 0024 §5).
  static ProviderFailureKind classifyError(int status, String body) {
    switch (status) {
      case 429:
        return _classify429(body);
      case 402:
        return ProviderFailureKind.paymentRequired;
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

  static ProviderFailureKind _classify429(String body) {
    final quotaIds = <String>[];
    try {
      final json = jsonDecode(body);
      final error = json is Map ? json['error'] : null;
      final details = error is Map ? error['details'] : null;
      if (details is List) {
        for (final detail in details.whereType<Map<Object?, Object?>>()) {
          final type = detail['@type'];
          if (type is! String || !type.endsWith('google.rpc.QuotaFailure')) {
            continue;
          }
          final violations = detail['violations'];
          if (violations is! List) continue;
          for (final v in violations.whereType<Map<Object?, Object?>>()) {
            final id = v['quotaId'];
            if (id is String) quotaIds.add(id.toLowerCase());
          }
        }
      }
    } on FormatException {
      return ProviderFailureKind.rateLimited;
    }
    if (quotaIds.any((id) => id.contains('perday'))) {
      return ProviderFailureKind.dailyQuota;
    }
    return ProviderFailureKind.rateLimited;
  }

  /// Başarılı yanıtı çözer. Zarf JSON değilse bozuk JSON; istem güvenlik
  /// nedeniyle engellendiyse güvenlik reddi.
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
    final usage = _usage(json['usageMetadata']);
    final feedback = json['promptFeedback'];
    if (feedback is Map && feedback['blockReason'] != null) {
      throw LlmProviderException(
        ProviderFailureKind.safetyBlocked,
        usage: usage,
      );
    }
    final candidates = json['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw LlmProviderException(
        ProviderFailureKind.malformedJson,
        usage: usage,
      );
    }
    final first = candidates.first;
    if (first is! Map) {
      throw LlmProviderException(
        ProviderFailureKind.malformedJson,
        usage: usage,
      );
    }
    final finish = first['finishReason'];
    final content = first['content'];
    final parts = content is Map ? content['parts'] : null;
    final text = StringBuffer();
    if (parts is List) {
      for (final part in parts.whereType<Map<Object?, Object?>>()) {
        if (part['thought'] == true) continue;
        final value = part['text'];
        if (value is String) text.write(value);
      }
    }
    return LlmCompletion(
      text: text.toString(),
      finishReason: finish is String ? finish : null,
      usage: usage,
    );
  }

  static TokenUsage? _usage(Object? metadata) {
    if (metadata is! Map) return null;
    int count(String key) {
      final value = metadata[key];
      return value is int && value >= 0 ? value : 0;
    }

    // totalTokenCount bilerek okunmaz (ADR 0022 §8).
    return TokenUsage(
      promptTokens: count('promptTokenCount'),
      candidatesTokens: count('candidatesTokenCount'),
      thoughtsTokens: count('thoughtsTokenCount'),
      toolUsePromptTokens: count('toolUsePromptTokenCount'),
    );
  }

  /// HTTP istemcisini kapatır.
  void close() => _client.close();
}
