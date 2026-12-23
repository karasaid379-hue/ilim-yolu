import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/assistant_config.dart';
import 'package:ilim_server/src/assistant/assistant_runtime.dart';
import 'package:ilim_server/src/assistant/limits/retry_policy.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:ilim_server/src/assistant/llm/openai_compatible_provider.dart';
import 'package:ilim_server/src/assistant/output/intent_output_gate.dart';
import 'package:ilim_server/src/assistant/spend/pricing.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/paths.dart';

/// ADR 0025: kendi sunucumuzdaki açık model için OpenAI uyumlu bağdaştırıcı.
/// GERÇEK MODEL SUNUCUSU YOK; bütün istekler `MockClient` ile yakalanır,
/// ağa çıkılmaz.
void main() {
  group('Groq uyumu (reasoning_effort, günlük kota)', () {
    Map<String, Object?> body(ThinkingStyle style, {bool disable = true}) =>
        OpenAiCompatibleProvider.buildBody(
          modelId: 'qwen/qwen3.8-27b',
          systemPrompt: 's',
          userText: 'u',
          jsonSchema: const {'type': 'object'},
          disableThinking: disable,
          thinkingStyle: style,
        );

    test('reasoning_effort biçimi chat_template_kwargs göndermez', () {
      final b = body(ThinkingStyle.reasoningEffort);
      expect(b['reasoning_effort'], 'none');
      expect(b.containsKey('chat_template_kwargs'), isFalse);
    });

    test('chat_template biçimi eskisi gibi; düşünme açıkken ikisi de yok', () {
      final a = body(ThinkingStyle.chatTemplate);
      expect(a['chat_template_kwargs'], {'enable_thinking': false});
      expect(a.containsKey('reasoning_effort'), isFalse);
      final c = body(ThinkingStyle.reasoningEffort, disable: false);
      expect(c.containsKey('reasoning_effort'), isFalse);
      expect(c.containsKey('chat_template_kwargs'), isFalse);
    });

    test('strict ayarı gövdeye yansır (varsayılan true)', () {
      Map<String, Object?> strictOf(bool? v) {
        final b = v == null
            ? OpenAiCompatibleProvider.buildBody(
                modelId: 'm',
                systemPrompt: 's',
                userText: 'u',
                jsonSchema: const {'type': 'object'},
                disableThinking: true,
              )
            : OpenAiCompatibleProvider.buildBody(
                modelId: 'm',
                systemPrompt: 's',
                userText: 'u',
                jsonSchema: const {'type': 'object'},
                disableThinking: true,
                strictSchema: v,
              );
        return (b['response_format']! as Map<String, Object?>)['json_schema']!
            as Map<String, Object?>;
      }

      expect(strictOf(null)['strict'], isTrue);
      expect(strictOf(true)['strict'], isTrue);
      expect(strictOf(false)['strict'], isFalse);
    });

    test('json_object biçimi şema göndermez; varsayılan json_schema', () {
      Map<String, Object?> format(ResponseFormatMode? m) {
        final b = m == null
            ? OpenAiCompatibleProvider.buildBody(
                modelId: 'm',
                systemPrompt: 's',
                userText: 'u',
                jsonSchema: const {'type': 'object'},
                disableThinking: true,
              )
            : OpenAiCompatibleProvider.buildBody(
                modelId: 'm',
                systemPrompt: 's',
                userText: 'u',
                jsonSchema: const {'type': 'object'},
                disableThinking: true,
                responseFormat: m,
              );
        return b['response_format']! as Map<String, Object?>;
      }

      expect(format(null)['type'], 'json_schema');
      expect(
        format(ResponseFormatMode.jsonSchema).containsKey('json_schema'),
        isTrue,
      );
      final obj = format(ResponseFormatMode.jsonObject);
      expect(obj, {'type': 'json_object'});
    });

    test('429 iletisinde "per day" varsa günlük kota, yoksa kısa soğuma', () {
      expect(
        OpenAiCompatibleProvider.classifyErrorWithBody(
          429,
          'Rate limit reached ... tokens per day (TPD): Limit 200000',
        ),
        ProviderFailureKind.dailyQuota,
      );
      expect(
        OpenAiCompatibleProvider.classifyErrorWithBody(
          429,
          'Rate limit reached ... tokens per minute (TPM)',
        ),
        ProviderFailureKind.rateLimited,
      );
      expect(
        OpenAiCompatibleProvider.classifyErrorWithBody(503, 'per day'),
        ProviderFailureKind.unavailable,
      );
    });
  });

  const fakeKey = 'test-anahtari-gercek-degil';
  const schema = {'type': 'object'};
  final base = Uri.parse('https://gpu.example.invalid/');

  late List<http.Request> captured;

  OpenAiCompatibleProvider provider(
    FutureOr<http.Response> Function(http.Request) handler, {
    String? apiKey = fakeKey,
    bool disableThinking = true,
    Uri? baseUrl,
  }) {
    captured = [];
    return OpenAiCompatibleProvider(
      baseUrl: baseUrl ?? base,
      modelId: kSelfHostedDefaultModelId,
      apiKey: apiKey,
      disableThinking: disableThinking,
      client: MockClient((request) async {
        captured.add(request);
        return handler(request);
      }),
    );
  }

  Future<LlmCompletion> call(
    OpenAiCompatibleProvider p, {
    Duration? timeout,
    String userText = '<<<VERI-ab>>>\nnamaz\n<<<SON-ab>>>',
  }) => p.structuredCompletion(
    systemPrompt: 'SISTEM',
    userText: userText,
    jsonSchema: schema,
    timeout: timeout ?? const Duration(seconds: 2),
  );

  http.Response ok({
    Object? content = '{"intent":"unclear"}',
    String? finish = 'stop',
    Map<String, Object?>? usage,
    Map<String, Object?> extraMessage = const {},
  }) => http.Response.bytes(
    utf8.encode(
      jsonEncode({
        'id': 'chatcmpl-1',
        'object': 'chat.completion',
        'model': kSelfHostedDefaultModelId,
        'choices': [
          {
            'index': 0,
            'message': {
              'role': 'assistant',
              'content': content,
              ...extraMessage,
            },
            'finish_reason': finish,
          },
        ],
        'usage':
            usage ??
            {
              'prompt_tokens': 2100,
              'completion_tokens': 45,
              'total_tokens': 99999,
            },
      }),
    ),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Matcher failure(ProviderFailureKind kind) =>
      throwsA(isA<LlmProviderException>().having((e) => e.kind, 'kind', kind));

  test('kimlik, görünen ad ve model', () {
    final p = provider((_) => ok());
    expect(p.id, 'selfhosted');
    expect(p.displayName, 'İlim Yolu sunucusu (Qwen)');
    expect(p.modelId, 'Qwen/Qwen3.8-27B');
    expect(
      isDisclosedProvider(id: p.id, displayName: p.displayName),
      isTrue,
    );
  });

  group('uç adres', () {
    test('kökten /v1/chat/completions; sondaki eğik çizgiler yok sayılır', () {
      for (final (input, expected) in [
        ('https://gpu.ornek', 'https://gpu.ornek/v1/chat/completions'),
        ('https://gpu.ornek/', 'https://gpu.ornek/v1/chat/completions'),
        (
          'https://gpu.ornek:8443/qwen//',
          'https://gpu.ornek:8443/qwen/v1/chat/completions',
        ),
        ('http://localhost:8000', 'http://localhost:8000/v1/chat/completions'),
      ]) {
        expect(
          OpenAiCompatibleProvider.chatCompletionsUri(
            Uri.parse(input),
          ).toString(),
          expected,
          reason: input,
        );
      }
    });
  });

  group('istek', () {
    test(
      'POST, sorgu yok, metin ve anahtar URL de yok, Bearer başlığı',
      () async {
        await call(provider((_) => ok()));
        final request = captured.single;
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'https://gpu.example.invalid/v1/chat/completions',
        );
        expect(request.url.query, isEmpty);
        expect(request.url.toString(), isNot(contains('namaz')));
        expect(request.url.toString(), isNot(contains(fakeKey)));
        expect(request.headers['authorization'], 'Bearer $fakeKey');
        expect(request.headers['content-type'], startsWith('application/json'));
        expect(request.followRedirects, isFalse);
        expect(request.body, isNot(contains(fakeKey)));
      },
    );

    test(
      'anahtar yoksa ya da boşsa Authorization başlığı gönderilmez',
      () async {
        for (final key in [null, '', '   ']) {
          final p = provider((_) => ok(), apiKey: key);
          expect(p.sendsApiKey, isFalse);
          await call(p);
          final headers = captured.single.headers.keys.map(
            (k) => k.toLowerCase(),
          );
          expect(headers, isNot(contains('authorization')), reason: '$key');
        }
      },
    );

    test('gövde: model, mesajlar, json_schema strict, 1024, sıcaklık 0, '
        'düşünme kapalı', () async {
      await call(provider((_) => ok()));
      final body = jsonDecode(captured.single.body) as Map<String, Object?>;
      expect(
        body.keys,
        unorderedEquals([
          'model',
          'messages',
          'response_format',
          'max_tokens',
          'temperature',
          'chat_template_kwargs',
        ]),
      );
      expect(body['model'], 'Qwen/Qwen3.8-27B');
      expect(body['messages'], [
        {'role': 'system', 'content': 'SISTEM'},
        {'role': 'user', 'content': '<<<VERI-ab>>>\nnamaz\n<<<SON-ab>>>'},
      ]);
      expect(body['response_format'], {
        'type': 'json_schema',
        'json_schema': {
          'name': 'quiz_intent',
          'schema': schema,
          'strict': true,
        },
      });
      expect(body['max_tokens'], kMaxOutputTokens);
      expect(body['max_tokens'], 1024);
      expect(body['temperature'], 0);
      expect(body['chat_template_kwargs'], {'enable_thinking': false});
    });

    test('düşünme kapatma yapılandırmayla gönderilmeyebilir', () async {
      await call(provider((_) => ok(), disableThinking: false));
      final body = jsonDecode(captured.single.body) as Map<String, Object?>;
      expect(body, isNot(contains('chat_template_kwargs')));
      expect(captured.single.body, isNot(contains('enable_thinking')));
    });

    test('gövdede ad, yaş, kurulum kimliği, IP ve profil yok', () async {
      await call(provider((_) => ok()));
      final raw = captured.single.body;
      for (final banned in [
        'installId',
        'install_id',
        'age',
        'yas',
        'profile',
        'user"',
        'ip',
        'appVersion',
        'disclosureVersion',
        'store',
        'stream',
        'top_p',
        'top_k',
      ]) {
        expect(
          (jsonDecode(raw) as Map).keys,
          isNot(contains(banned)),
          reason: banned,
        );
      }
    });
  });

  group('yanıt', () {
    test('metin, STOP ve kullanım (total_tokens okunmaz)', () async {
      final result = await call(provider((_) => ok(content: '{"a":1}')));
      expect(result.text, '{"a":1}');
      expect(result.finishReason, IntentOutputGate.finishStop);
      expect(result.usage!.promptTokens, 2100);
      expect(result.usage!.candidatesTokens, 45);
      expect(result.usage!.thoughtsTokens, 0);
      expect(result.usage!.billedInputTokens, 2100);
      expect(result.usage!.billedOutputTokens, 45);
    });

    test('kullanım yoksa null; bozuk sayılar 0', () async {
      final none = await call(
        provider(
          (_) => http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': '{}'},
                  'finish_reason': 'stop',
                },
              ],
            }),
            200,
          ),
        ),
      );
      expect(none.usage, isNull);
      final bad = await call(
        provider(
          (_) => ok(
            usage: {'prompt_tokens': -5, 'completion_tokens': 'çok'},
          ),
        ),
      );
      expect(bad.usage!.promptTokens, 0);
      expect(bad.usage!.candidatesTokens, 0);
    });

    test('düşünme alanı (reasoning_content) metne girmez', () async {
      final result = await call(
        provider(
          (_) => ok(
            content: '{"x":1}',
            extraMessage: {'reasoning_content': 'düşünüyorum'},
          ),
        ),
      );
      expect(result.text, '{"x":1}');
    });

    test('length → MAX_TOKENS; çıktı kapısı reddeder', () async {
      final result = await call(provider((_) => ok(finish: 'length')));
      expect(result.finishReason, 'MAX_TOKENS');
      expect(result.finishReason, isNot(IntentOutputGate.finishStop));
    });

    test('bitiş nedeni eşlemesi', () {
      expect(OpenAiCompatibleProvider.normalizeFinishReason('stop'), 'STOP');
      expect(OpenAiCompatibleProvider.normalizeFinishReason('STOP'), 'STOP');
      expect(
        OpenAiCompatibleProvider.normalizeFinishReason('length'),
        'MAX_TOKENS',
      );
      expect(
        OpenAiCompatibleProvider.normalizeFinishReason('content_filter'),
        'SAFETY',
      );
      expect(
        OpenAiCompatibleProvider.normalizeFinishReason('tool_calls'),
        'TOOL_CALLS',
      );
    });

    test('bitiş nedeni yoksa null (kapı kabul etmez)', () async {
      final result = await call(provider((_) => ok(finish: null)));
      expect(result.finishReason, isNull);
    });

    test('içerik null ise boş metin (kapı boyut reddi)', () async {
      final result = await call(provider((_) => ok(content: null)));
      expect(result.text, isEmpty);
    });

    test('bozuk zarf, choices yok ya da boş: bozuk JSON', () async {
      for (final body in [
        '<html>',
        '[]',
        '{}',
        '{"choices":[]}',
        '{"choices":["x"]}',
      ]) {
        await expectLater(
          call(provider((_) => http.Response(body, 200))),
          failure(ProviderFailureKind.malformedJson),
          reason: body,
        );
      }
    });

    test('bozuk JSON zarfında kullanım yine sayılır', () async {
      try {
        await call(
          provider(
            (_) => http.Response(
              jsonEncode({
                'choices': <Object?>[],
                'usage': {'prompt_tokens': 10, 'completion_tokens': 2},
              }),
              200,
            ),
          ),
        );
        fail('beklenen hata yok');
      } on LlmProviderException catch (e) {
        expect(e.kind, ProviderFailureKind.malformedJson);
        expect(e.usage!.promptTokens, 10);
      }
    });
  });

  group('hatalar', () {
    test('durum kodu tablosu', () async {
      final cases = {
        429: ProviderFailureKind.rateLimited,
        500: ProviderFailureKind.internalError,
        502: ProviderFailureKind.serverError,
        503: ProviderFailureKind.unavailable,
        504: ProviderFailureKind.gatewayTimeout,
        507: ProviderFailureKind.serverError,
        400: ProviderFailureKind.clientError,
        401: ProviderFailureKind.clientError,
        402: ProviderFailureKind.clientError,
        403: ProviderFailureKind.clientError,
        404: ProviderFailureKind.clientError,
        422: ProviderFailureKind.clientError,
        301: ProviderFailureKind.clientError,
        201: ProviderFailureKind.clientError,
      };
      for (final entry in cases.entries) {
        await expectLater(
          call(provider((_) => http.Response('{}', entry.key))),
          throwsA(
            isA<LlmProviderException>()
                .having((e) => e.kind, 'kind', entry.value)
                .having((e) => e.statusCode, 'statusCode', entry.key),
          ),
          reason: '${entry.key}',
        );
      }
    });

    test('429 gövdesi ne derse desin günlük kota sayılmaz', () async {
      await expectLater(
        call(
          provider(
            (_) => http.Response(
              '{"error":{"message":"RequestsPerDay exceeded"}}',
              429,
            ),
          ),
        ),
        failure(ProviderFailureKind.rateLimited),
      );
    });

    test('hata iletisinde gövde, metin ve anahtar yok', () async {
      Object? caught;
      try {
        await call(
          provider((_) => http.Response('GIZLI-GOVDE namaz $fakeKey', 400)),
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

    test(
      'bağlantı, TLS, G/Ç ve sınıflandırılmamış hata: connectionReset',
      () async {
        for (final error in <Object>[
          http.ClientException('reset'),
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
      },
    );
  });

  test('boş model kimliği kabul edilmez', () {
    expect(
      () => OpenAiCompatibleProvider(baseUrl: base, modelId: ' '),
      throwsArgumentError,
    );
  });

  group('fiyat (ADR 0025: token fiyatı 0)', () {
    final usage = TokenUsage(promptTokens: 3000, candidatesTokens: 80);

    test('selfhosted maliyetsiz; gemini ve tanınmayan ücretli Standard', () {
      expect(ModelPricing.forProvider('selfhosted').cost(usage), 0);
      expect(
        ModelPricing.forProvider('selfhosted').reservation(
          inputTokenEstimate: 5000,
          maxOutputTokens: kMaxOutputTokens,
        ),
        0,
      );
      expect(
        ModelPricing.forProvider('gemini'),
        same(ModelPricing.geminiStandard),
      );
      expect(
        ModelPricing.forProvider('bilinmeyen'),
        same(ModelPricing.geminiStandard),
      );
      expect(
        ModelPricing.forProvider('fake'),
        same(ModelPricing.geminiStandard),
        reason: 'sahte sağlayıcının varsayımsal sayacı değişmez',
      );
    });
  });

  group('çalışma zamanı kurulumu (yapılandırmadan)', () {
    Future<AssistantRuntime> build(Map<String, String> passwords) async {
      final config = AssistantConfig.parse(
        runMode: 'development',
        environment: const {
          'ASSISTANT_PROVIDER': 'selfhosted',
          'SELFHOSTED_BASE_URL': 'http://127.0.0.1:8000',
        },
        password: caseTolerantPassword((k) => passwords[k]),
      );
      return AssistantRuntime.create(
        config: config,
        serverDirectory: await serverRoot(),
        password: caseTolerantPassword((k) => passwords[k]),
        watermarks: MemorySpendWatermarkSink(),
      );
    }

    test(
      'sağlayıcı, model, katman none, maliyet 0; anahtar isteğe bağlı',
      () async {
        final runtime = await build(const {});
        final p = runtime.pipeline.provider! as OpenAiCompatibleProvider;
        expect(p.id, 'selfhosted');
        expect(p.modelId, kSelfHostedDefaultModelId);
        expect(p.disableThinking, isTrue);
        expect(p.sendsApiKey, isFalse);
        expect(
          p.endpoint.toString(),
          'http://127.0.0.1:8000/v1/chat/completions',
        );
        expect(runtime.pipeline.tier, LedgerTier.none);
        expect(runtime.pipeline.ledger.pricing, same(ModelPricing.selfHosted));
        final policy = runtime.policy(null);
        expect(policy.providerDisplayName, 'İlim Yolu sunucusu (Qwen)');
        expect(policy.disclosureVersion, kAssistantDisclosureVersion);
        expect(policy.audience, kAssistantAudienceAdults18);
      },
    );

    test('anahtar getPassword ile (Windows büyük harfli ad da)', () async {
      for (final key in ['selfhostedApiKey', 'SELFHOSTEDAPIKEY']) {
        final runtime = await build({key: fakeKey});
        final p = runtime.pipeline.provider! as OpenAiCompatibleProvider;
        expect(p.sendsApiKey, isTrue, reason: key);
        expect(runtime.toString(), isNot(contains(fakeKey)));
      }
    });
  });

  group('hat üzerinden (sahte HTTP)', () {
    late String catalog;
    setUpAll(() async => catalog = await currentCatalogVersion());

    Map<String, Object?> intent(int count) => {
      'intent': 'create_round',
      'topics': ['ilmihal'],
      'question_count': count,
      'difficulty': null,
      'time_mode': null,
      'refusal_reason': null,
    };

    test('yakalanan gövde: kimlik ve IP yok; 503 sonrası bir yeniden deneme; '
        'model kimliği yanıtta; maliyet 0', () async {
      final bodies = <String>[];
      final urls = <Uri>[];
      final responses = [
        http.Response('{}', 503),
        ok(content: jsonEncode(intent(15))),
      ];
      final p = OpenAiCompatibleProvider(
        baseUrl: base,
        modelId: kSelfHostedDefaultModelId,
        client: MockClient((request) async {
          bodies.add(request.body);
          urls.add(request.url);
          return responses.removeAt(0);
        }),
      );
      final runtime = await buildTestRuntime(provider: p);
      final outcome = await runtime.pipeline.parse(
        testRequest(
          catalogVersion: catalog,
          text: 'ilmihalden 15 soru',
          installId: 'kurulum-ISARET-KIMLIK-01',
        ),
        testContext(
          remoteAddress: '198.51.100.77',
          forwardedFor: ['192.0.2.99'],
        ),
      );
      expect(outcome.response.status, AssistantParseStatus.ok);
      expect(jsonDecode(outcome.response.intentJson!), intent(15));
      expect(outcome.response.providerId, 'selfhosted');
      expect(outcome.response.modelId, 'Qwen/Qwen3.8-27B');
      expect(outcome.usage.modelId, 'Qwen/Qwen3.8-27B');
      expect(outcome.usage.providerId, 'selfhosted');
      expect(outcome.usage.tier, 'none');
      expect(bodies, hasLength(2), reason: '503 sonrası bir yeniden deneme');
      for (final body in bodies) {
        for (final banned in [
          'ISARET',
          'KIMLIK',
          '198.51.100.77',
          '192.0.2.99',
          kTestDevToken,
          'installId',
          'appVersion',
          'disclosureVersion',
        ]) {
          expect(body, isNot(contains(banned)), reason: banned);
        }
        expect(body, contains('ilmihalden 15 soru'));
      }
      for (final url in urls) {
        expect(url.query, isEmpty);
        expect(url.toString(), isNot(contains('ilmihal')));
      }
      expect(outcome.usage.promptTokens, 2100);
      expect(outcome.usage.chargedNanoUsd, 0);
    });

    test('length ve bozuk JSON: invalidOutput; 429: yeniden deneme yok, '
        'devre kısa soğuma', () async {
      var calls = 0;
      final script = <http.Response>[
        ok(content: '{"intent":', finish: 'length'),
        ok(content: '{"intent": "create_round",'),
        ok(content: '{"intent": "create_round",'),
        http.Response('{}', 429),
      ];
      final p = OpenAiCompatibleProvider(
        baseUrl: base,
        modelId: kSelfHostedDefaultModelId,
        client: MockClient((request) async {
          calls++;
          return script.removeAt(0);
        }),
      );
      final pipeline = (await buildTestRuntime(provider: p)).pipeline;
      Future<AssistantParseStatus> run(String text) async =>
          (await pipeline.parse(
            testRequest(catalogVersion: catalog, text: text),
            testContext(),
          )).response.status;
      expect(await run('bir'), AssistantParseStatus.invalidOutput);
      expect(calls, 1, reason: 'length yeniden denenmez');
      expect(await run('iki'), AssistantParseStatus.invalidOutput);
      expect(calls, 3, reason: 'bozuk JSON bir kez yeniden denenir');
      expect(await run('üç'), AssistantParseStatus.providerUnavailable);
      expect(calls, 4, reason: '429 yeniden denenmez');
      expect(await run('dört'), AssistantParseStatus.busy);
      expect(calls, 4);
    });

    test('işaret metni stdout, stderr, print ve tanı kodlarında yok', () async {
      const marker = 'ZZISARETMETNIQ';
      final out = StringBuffer();
      final codes = <String>[];
      final responses = <http.Response>[
        http.Response('$marker yanki', 400),
        http.Response(marker, 500),
        http.Response(marker, 500),
        http.Response('<$marker>', 200),
        http.Response('<$marker>', 200),
        ok(content: '{"$marker": 1}'),
      ];
      final p = OpenAiCompatibleProvider(
        baseUrl: base,
        modelId: kSelfHostedDefaultModelId,
        apiKey: fakeKey,
        client: MockClient((_) async => responses.removeAt(0)),
      );
      final pipeline = (await buildTestRuntime(provider: p)).pipeline;
      pipeline.diagnostic = codes.add;
      final sink = _CaptureStdout(out);
      await IOOverrides.runZoned(
        () => runZoned(
          () async {
            for (final text in [
              '$marker 20 soru',
              '$marker 30',
              '$marker 40',
              '$marker 50',
            ]) {
              final outcome = await pipeline.parse(
                testRequest(
                  catalogVersion: catalog,
                  text: text,
                  installId: 'kurulum-$marker-0001',
                ),
                testContext(),
              );
              expect(
                jsonEncode(outcome.response.toJson()),
                isNot(contains(marker)),
              );
            }
          },
          zoneSpecification: ZoneSpecification(
            print: (_, _, _, line) => out.writeln(line),
          ),
        ),
        stdout: () => sink,
        stderr: () => sink,
      );
      await sink.close();
      expect(responses, isEmpty, reason: 'bütün senaryolar koştu');
      expect(codes, isNotEmpty, reason: 'tanı kodları yakalandı');
      final all = '$out${codes.join('\n')}';
      expect(all, isNot(contains(marker)));
      expect(all, isNot(contains(fakeKey)));
      expect(all, isNot(contains('soru')));
    });
  });
}

/// stdout/stderr yerine geçen yakalayıcı.
final class _CaptureStdout implements Stdout {
  _CaptureStdout(this._buffer);

  final StringBuffer _buffer;

  @override
  void write(Object? object) => _buffer.write(object);

  @override
  void writeln([Object? object = '']) => _buffer.writeln(object);

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) =>
      _buffer.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => _buffer.writeCharCode(charCode);

  @override
  void add(List<int> data) => _buffer.write(utf8.decode(data));

  @override
  Future<void> close() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
