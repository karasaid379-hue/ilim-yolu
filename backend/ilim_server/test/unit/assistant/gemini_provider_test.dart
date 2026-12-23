import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilim_server/src/assistant/limits/retry_policy.dart';
import 'package:ilim_server/src/assistant/llm/gemini_provider.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:test/test.dart';

/// B5 görev 18: Gemini bağdaştırıcısı (ADR 0022). GERÇEK ANAHTAR YOK;
/// bütün istekler `MockClient` ile yakalanır, ağa çıkılmaz.
void main() {
  const fakeKey = 'test-anahtari-gercek-degil';
  const schema = {'type': 'object'};

  late List<http.Request> captured;

  GeminiProvider provider(
    FutureOr<http.Response> Function(http.Request) handler,
  ) {
    captured = [];
    return GeminiProvider(
      apiKey: fakeKey,
      modelId: 'gemini-4-hydrogen',
      client: MockClient((request) async {
        captured.add(request);
        return handler(request);
      }),
    );
  }

  Future<LlmCompletion> call(GeminiProvider p, {Duration? timeout}) =>
      p.structuredCompletion(
        systemPrompt: 'SISTEM',
        userText: '<<<VERI-ab>>>\nnamaz\n<<<SON-ab>>>',
        jsonSchema: schema,
        timeout: timeout ?? const Duration(seconds: 2),
      );

  http.Response ok({
    String text = '{"intent":"unclear"}',
    String finish = 'STOP',
    Map<String, Object?>? usage,
    List<Map<String, Object?>>? parts,
  }) => http.Response.bytes(
    utf8.encode(
      jsonEncode({
        'candidates': [
          {
            'content': {
              'role': 'model',
              'parts':
                  parts ??
                  [
                    {'text': text},
                  ],
            },
            'finishReason': finish,
          },
        ],
        'usageMetadata':
            usage ??
            {
              'promptTokenCount': 3000,
              'candidatesTokenCount': 80,
              'thoughtsTokenCount': 400,
              'totalTokenCount': 99999,
            },
      }),
    ),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Matcher failure(ProviderFailureKind kind) =>
      throwsA(isA<LlmProviderException>().having((e) => e.kind, 'kind', kind));

  group('istek', () {
    test('uç adres, anahtar başlıkta, URL de sorgu yok', () async {
      await call(provider((_) => ok()));
      final request = captured.single;
      expect(request.method, 'POST');
      expect(
        request.url.toString(),
        'https://generativelanguage.googleapis.com/v1beta/models/'
        'gemini-4-hydrogen:generateContent',
      );
      expect(request.url.query, isEmpty);
      expect(request.url.toString(), isNot(contains(fakeKey)));
      expect(request.headers[GeminiProvider.apiKeyHeader], fakeKey);
      expect(request.headers['content-type'], startsWith('application/json'));
    });

    test(
      'gövde: store false, şema, düşünme LOW, 1024, örnekleme yok',
      () async {
        await call(provider((_) => ok()));
        final body = jsonDecode(captured.single.body) as Map<String, Object?>;
        expect(
          body.keys,
          unorderedEquals([
            'contents',
            'systemInstruction',
            'generationConfig',
            'store',
          ]),
        );
        expect(body['store'], isFalse);
        final config = body['generationConfig']! as Map<String, Object?>;
        expect(
          config.keys,
          unorderedEquals([
            'responseMimeType',
            'responseJsonSchema',
            'maxOutputTokens',
            'thinkingConfig',
          ]),
        );
        expect(config['responseMimeType'], 'application/json');
        expect(config['responseJsonSchema'], schema);
        expect(config['maxOutputTokens'], 1024);
        expect(config['thinkingConfig'], {'thinkingLevel': 'LOW'});
        final raw = captured.single.body;
        for (final banned in [
          'temperature',
          'topP',
          'topK',
          'responseSchema"',
          'responseFormat',
        ]) {
          expect(raw, isNot(contains(banned)), reason: banned);
        }
        expect(jsonEncode(body['systemInstruction']), contains('SISTEM'));
        final contents = body['contents']! as List;
        expect(contents, hasLength(1));
        expect(jsonEncode(contents), contains('<<<VERI-ab>>>'));
        expect(raw, isNot(contains(fakeKey)));
      },
    );
  });

  group('yanıt', () {
    test('metin, bitiş nedeni ve kullanım (toplam okunmaz)', () async {
      final result = await call(provider((_) => ok(text: '{"a":1}')));
      expect(result.text, '{"a":1}');
      expect(result.finishReason, 'STOP');
      expect(result.usage!.promptTokens, 3000);
      expect(result.usage!.billedOutputTokens, 480);
    });

    test('düşünce parçaları metne girmez', () async {
      final result = await call(
        provider(
          (_) => ok(
            parts: [
              {'text': 'düşünüyorum', 'thought': true},
              {'text': '{"x":'},
              {'text': '1}'},
            ],
          ),
        ),
      );
      expect(result.text, '{"x":1}');
    });

    test('MAX_TOKENS bitiş nedeni çıktı kapısına iletilir', () async {
      final result = await call(provider((_) => ok(finish: 'MAX_TOKENS')));
      expect(result.finishReason, 'MAX_TOKENS');
    });

    test('istem güvenlik bloğu: güvenlik reddi', () async {
      await expectLater(
        call(
          provider(
            (_) => http.Response(
              jsonEncode({
                'promptFeedback': {'blockReason': 'SAFETY'},
                'usageMetadata': {'promptTokenCount': 10},
              }),
              200,
            ),
          ),
        ),
        failure(ProviderFailureKind.safetyBlocked),
      );
    });

    test('bozuk zarf ve adaysız yanıt: bozuk JSON', () async {
      await expectLater(
        call(provider((_) => http.Response('<html>', 200))),
        failure(ProviderFailureKind.malformedJson),
      );
      await expectLater(
        call(provider((_) => http.Response('{"candidates":[]}', 200))),
        failure(ProviderFailureKind.malformedJson),
      );
    });
  });

  group('hatalar', () {
    http.Response quota(List<String> ids) => http.Response(
      jsonEncode({
        'error': {
          'code': 429,
          'status': 'RESOURCE_EXHAUSTED',
          'details': [
            {
              '@type': 'type.googleapis.com/google.rpc.QuotaFailure',
              'violations': [
                for (final id in ids) {'quotaId': id},
              ],
            },
          ],
        },
      }),
      429,
    );

    test('429 dakikalık: kısa soğuma (rateLimited)', () async {
      await expectLater(
        call(provider((_) => quota(['GenerateRequestsPerMinutePerProject']))),
        failure(ProviderFailureKind.rateLimited),
      );
    });

    test('429 açıkça PerDay içeriyor: günlük kota', () async {
      await expectLater(
        call(
          provider(
            (_) => quota([
              'GenerateRequestsPerMinutePerProject',
              'GenerateRequestsPerDayPerProjectPerModel-FreeTier',
            ]),
          ),
        ),
        failure(ProviderFailureKind.dailyQuota),
      );
      await expectLater(
        call(provider((_) => quota(['GenerateContentInputTokensPerDay']))),
        failure(ProviderFailureKind.dailyQuota),
      );
    });

    test('429 ayırt edilemiyor: günlük kilit değil, kısa soğuma', () async {
      for (final response in [
        http.Response('{"error":{"code":429}}', 429),
        http.Response('bozuk', 429),
        http.Response('', 429),
        quota([]),
        quota(['GenerateRequestsPerProject']),
        quota(['GenerateRequestsPerMinutePerProject', 'BilinmeyenKota']),
      ]) {
        await expectLater(
          call(provider((_) => response)),
          failure(ProviderFailureKind.rateLimited),
          reason: response.body,
        );
      }
    });

    test('PerDay yalnız QuotaFailure ayrıntısında sayılır', () async {
      // Ayrıntı türü QuotaFailure değilse quotaId okunmaz.
      final response = http.Response(
        jsonEncode({
          'error': {
            'code': 429,
            'message': 'GenerateRequestsPerDay',
            'details': [
              {
                '@type': 'type.googleapis.com/google.rpc.Help',
                'violations': [
                  {'quotaId': 'GenerateRequestsPerDay'},
                ],
              },
            ],
          },
        }),
        429,
      );
      await expectLater(
        call(provider((_) => response)),
        failure(ProviderFailureKind.rateLimited),
      );
    });

    test('durum kodları', () async {
      final cases = {
        500: ProviderFailureKind.internalError,
        503: ProviderFailureKind.unavailable,
        504: ProviderFailureKind.gatewayTimeout,
        502: ProviderFailureKind.serverError,
        402: ProviderFailureKind.paymentRequired,
        400: ProviderFailureKind.clientError,
        403: ProviderFailureKind.clientError,
        404: ProviderFailureKind.clientError,
      };
      for (final entry in cases.entries) {
        await expectLater(
          call(provider((_) => http.Response('{}', entry.key))),
          failure(entry.value),
          reason: '${entry.key}',
        );
      }
    });

    test('hata iletisinde gövde, metin ve anahtar yok', () async {
      Object? caught;
      try {
        await call(
          provider(
            (_) => http.Response('GIZLI-GOVDE namaz $fakeKey', 400),
          ),
        );
      } on Object catch (e) {
        caught = e;
      }
      final text = caught.toString();
      expect(text, isNot(contains('GIZLI-GOVDE')));
      expect(text, isNot(contains('namaz')));
      expect(text, isNot(contains(fakeKey)));
      expect(text, contains('400'));
    });

    test('zaman aşımı', () async {
      await expectLater(
        call(
          provider((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 300));
            return ok();
          }),
          timeout: const Duration(milliseconds: 50),
        ),
        failure(ProviderFailureKind.timeout),
      );
    });

    test('bağlantı hatası: geçici', () async {
      await expectLater(
        call(provider((_) => throw http.ClientException('reset'))),
        failure(ProviderFailureKind.connectionReset),
      );
    });

    test('TLS ve diğer G/Ç hataları ile sınıflandırılmamış hata: tipli '
        'connectionReset (ham çıkmaz)', () async {
      for (final error in <Object>[
        const HandshakeException('el sıkışma'),
        const TlsException('tls'),
        const SocketException('soket'),
        const HttpException('http'),
        StateError('beklenmeyen'),
        'dize hatası',
      ]) {
        await expectLater(
          call(provider((_) => throw error)),
          failure(ProviderFailureKind.connectionReset),
          reason: '$error',
        );
      }
    });
  });

  test('boş anahtar kabul edilmez', () {
    expect(
      () => GeminiProvider(apiKey: ' ', modelId: 'm'),
      throwsArgumentError,
    );
  });
}
