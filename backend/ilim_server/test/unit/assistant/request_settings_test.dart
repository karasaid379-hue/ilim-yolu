import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/assistant_config.dart';
import 'package:ilim_server/src/assistant/assistant_runtime.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/llm/gemini_provider.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:ilim_server/src/assistant/llm/openai_compatible_provider.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:ilim_server/src/neden/neden_cli.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/paths.dart';

/// İstek biçimi ayarlarının özeti (`AssistantParseResponse.requestSettings`):
/// sağlayıcı değerleri, yapılandırma birleşimleri, izin listesi ve sızıntı,
/// yanıt ve önbellek kapsamı. Ağ yok; HTTP çağrıları `MockClient`.
void main() {
  const fakeKey = 'test-anahtari-gercek-degil-77';
  final base = Uri.parse('https://gpu.example.invalid:8443/gizli-yol/');

  /// Özetin `anahtar → değer` hâli (biçim [RequestSettings.isWellFormed]).
  Map<String, String> pairs(String text) => {
    for (final pair in text.split(';'))
      pair.substring(0, pair.indexOf('=')): pair.substring(
        pair.indexOf('=') + 1,
      ),
  };

  group('kendi sunucumuz (OpenAI uyumlu)', () {
    test('varsayılan değer', () {
      final p = OpenAiCompatibleProvider(
        baseUrl: base,
        modelId: kSelfHostedDefaultModelId,
        apiKey: fakeKey,
        client: MockClient((_) async => http.Response('{}', 500)),
      );
      expect(
        p.requestSettings,
        'thinking=chat_template;disableThinking=true;strict=true;'
        'format=json_schema',
      );
    });

    test('Groq birleşimi (örnekteki değer)', () {
      expect(
        OpenAiCompatibleProvider.requestSettingsFor(
          disableThinking: true,
          thinkingStyle: ThinkingStyle.reasoningEffort,
          strictSchema: false,
          responseFormat: ResponseFormatMode.jsonObject,
        ),
        'thinking=reasoning_effort;disableThinking=true;strict=false;'
        'format=json_object',
      );
    });

    test('16 birleşimin hepsi ayrı, iyi biçimli, sabit sıralı ve '
        'gövdeyle tutarlı', () {
      final seen = <String>{};
      for (final style in ThinkingStyle.values) {
        for (final format in ResponseFormatMode.values) {
          for (final strict in [true, false]) {
            for (final disable in [true, false]) {
              final p = OpenAiCompatibleProvider(
                baseUrl: base,
                modelId: kSelfHostedDefaultModelId,
                apiKey: fakeKey,
                disableThinking: disable,
                thinkingStyle: style,
                strictSchema: strict,
                responseFormat: format,
                client: MockClient((_) async => http.Response('{}', 500)),
              );
              final value = p.requestSettings;
              final reason = '$style $format $strict $disable';
              expect(seen.add(value), isTrue, reason: reason);
              expect(RequestSettings.isWellFormed(value), isTrue);
              expect(
                pairs(value).keys.toList(),
                RequestSettings.keys,
                reason: 'sıra sabit',
              );
              final m = pairs(value);
              expect(m['disableThinking'], '$disable', reason: reason);
              expect(m['strict'], '$strict', reason: reason);
              expect(
                m['thinking'],
                style == ThinkingStyle.chatTemplate
                    ? 'chat_template'
                    : 'reasoning_effort',
              );
              // Gövdedeki response_format türüyle aynı ad.
              final body = OpenAiCompatibleProvider.buildBody(
                modelId: p.modelId,
                systemPrompt: 's',
                userText: 'u',
                jsonSchema: const {'type': 'object'},
                disableThinking: disable,
                thinkingStyle: style,
                strictSchema: strict,
                responseFormat: format,
              );
              expect(
                m['format'],
                (body['response_format']! as Map<String, Object?>)['type'],
              );
            }
          }
        }
      }
      expect(seen, hasLength(16));
    });

    test('yapılandırma birleşimleri (SELFHOSTED_*) değere yansır', () async {
      final root = await serverRoot();
      Future<String> settingsFor(Map<String, String> extra) async {
        final passwords = {'selfhostedApiKey': fakeKey};
        final runtime = await AssistantRuntime.create(
          config: AssistantConfig.parse(
            runMode: 'development',
            environment: {
              'ASSISTANT_PROVIDER': 'selfhosted',
              'SELFHOSTED_BASE_URL': 'http://127.0.0.1:8000',
              ...extra,
            },
            password: caseTolerantPassword((k) => passwords[k]),
          ),
          serverDirectory: root,
          password: caseTolerantPassword((k) => passwords[k]),
          watermarks: MemorySpendWatermarkSink(),
        );
        return runtime.pipeline.provider!.requestSettings;
      }

      expect(
        await settingsFor(const {}),
        'thinking=chat_template;disableThinking=true;strict=true;'
        'format=json_schema',
      );
      expect(
        await settingsFor(const {
          'SELFHOSTED_RESPONSE_FORMAT': 'json_object',
          'SELFHOSTED_STRICT_SCHEMA': 'false',
          'SELFHOSTED_THINKING_STYLE': 'reasoning_effort',
          'SELFHOSTED_DISABLE_THINKING': 'true',
        }),
        'thinking=reasoning_effort;disableThinking=true;strict=false;'
        'format=json_object',
      );
      // Her ayar tek başına değeri değiştirir.
      final single = {
        'SELFHOSTED_RESPONSE_FORMAT': ('json_object', 'format=json_object'),
        'SELFHOSTED_STRICT_SCHEMA': ('false', 'strict=false'),
        'SELFHOSTED_THINKING_STYLE': (
          'reasoning_effort',
          'thinking=reasoning_effort',
        ),
        'SELFHOSTED_DISABLE_THINKING': ('false', 'disableThinking=false'),
      };
      final defaults = await settingsFor(const {});
      for (final MapEntry(:key, value: (value, expected)) in single.entries) {
        final got = await settingsFor({key: value});
        expect(got, isNot(defaults), reason: key);
        expect(got.split(';'), contains(expected), reason: key);
      }
    });
  });

  group('Gemini ve sahte sağlayıcılar', () {
    test('Gemini: yalnız sabit ayarlar; anahtar yok', () {
      final p = GeminiProvider(
        apiKey: fakeKey,
        modelId: kGeminiModelId,
        client: MockClient((_) async => http.Response('{}', 500)),
      );
      expect(p.requestSettings, 'thinking=low;format=json_schema');
      expect(RequestSettings.isWellFormed(p.requestSettings), isTrue);
      expect(p.requestSettings, isNot(contains(fakeKey)));
      // Gövdedeki sabit ayarlarla tutarlı.
      final body = GeminiProvider.buildBody(
        systemPrompt: 's',
        userText: 'u',
        jsonSchema: const {'type': 'object'},
      );
      final config = body['generationConfig']! as Map<String, Object?>;
      expect(
        (config['thinkingConfig']! as Map<String, Object?>)['thinkingLevel'],
        'LOW',
      );
      expect(config.containsKey('responseJsonSchema'), isTrue);
    });

    test('sahte sağlayıcılar: fake', () {
      expect(FakeLlmProvider().requestSettings, 'fake');
      expect(EchoSadeProvider().requestSettings, 'fake');
      expect(RequestSettings.isWellFormed('fake'), isTrue);
    });
  });

  group('izin listesi ve sızıntı', () {
    test('format izinsiz anahtarı ve serbest değeri reddeder', () {
      expect(
        () => RequestSettings.format({'apiKey': 'x'}),
        throwsArgumentError,
      );
      expect(
        () => RequestSettings.format({'url': 'https'}),
        throwsArgumentError,
      );
      for (final bad in [
        'https://gpu.ornek',
        fakeKey,
        'Bearer x',
        'a b',
        'a;b',
        'a=b',
        '',
        'İ',
      ]) {
        expect(
          () => RequestSettings.format({'thinking': bad}),
          throwsArgumentError,
          reason: bad,
        );
      }
      expect(() => RequestSettings.format({}), throwsArgumentError);
    });

    test('format anahtarları sabit sıraya dizer', () {
      expect(
        RequestSettings.format({
          'format': 'json_schema',
          'strict': 'true',
          'thinking': 'low',
        }),
        'thinking=low;strict=true;format=json_schema',
      );
    });

    test('isWellFormed yalnız izinli biçimi kabul eder', () {
      for (final bad in [
        '',
        'fake2',
        'model=qwen',
        'thinking=low;apiKey=abc',
        'format=json_schema;thinking=low', // sıra
        'thinking=low;thinking=low', // yineleme
        'thinking=',
        '=low',
        'thinking=low;',
        'thinking=https://gpu.ornek',
        'thinking=Low',
        'thinking=low format=json_schema',
        'thinking=${'a' * 200}',
      ]) {
        expect(RequestSettings.isWellFormed(bad), isFalse, reason: bad);
      }
    });

    test('yanıttaki değer: izinli anahtarlar; anahtar, URL, model, istem ve '
        'kullanıcı metni yok', () async {
      final catalog = await currentCatalogVersion();
      final requestBodies = <String>[];
      final p = OpenAiCompatibleProvider(
        baseUrl: base,
        modelId: kSelfHostedDefaultModelId,
        apiKey: fakeKey,
        thinkingStyle: ThinkingStyle.reasoningEffort,
        strictSchema: false,
        responseFormat: ResponseFormatMode.jsonObject,
        client: MockClient((request) async {
          requestBodies.add(request.body);
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'choices': [
                  {
                    'message': {
                      'content': jsonEncode({
                        'intent': 'create_round',
                        'topics': ['ilmihal'],
                        'question_count': 15,
                        'difficulty': null,
                        'time_mode': null,
                        'refusal_reason': null,
                      }),
                    },
                    'finish_reason': 'stop',
                  },
                ],
              }),
            ),
            200,
          );
        }),
      );
      final runtime = await buildTestRuntime(provider: p);
      const marker = 'ilmihalden 15 soru ZZISARET';
      final outcome = await runtime.pipeline.parse(
        testRequest(catalogVersion: catalog, text: marker),
        testContext(),
      );
      expect(outcome.response.status, AssistantParseStatus.ok);
      final value = outcome.response.requestSettings!;
      expect(
        value,
        'thinking=reasoning_effort;disableThinking=true;strict=false;'
        'format=json_object',
      );
      expect(RequestSettings.isWellFormed(value), isTrue);
      expect(pairs(value).keys, everyElement(isIn(RequestSettings.keys)));
      final systemPrompt =
          ((jsonDecode(requestBodies.single)
                          as Map<String, Object?>)['messages']!
                      as List<Object?>)
                  .first!
              as Map<String, Object?>;
      for (final banned in [
        fakeKey,
        'gpu.example',
        'gizli-yol',
        '8443',
        kSelfHostedDefaultModelId,
        'qwen',
        'ZZISARET',
        'ilmihal',
        kTestDevToken,
        kTestInstallId,
        (systemPrompt['content']! as String).substring(0, 20),
      ]) {
        expect(
          value.toLowerCase(),
          isNot(contains(banned.toLowerCase())),
          reason: banned,
        );
      }
      // Seri yanıtta da yalnız bu kısa değer taşınır.
      final json = outcome.response.toJson();
      expect(json['requestSettings'], value);
    });
  });

  group('yanıt', () {
    late String catalog;
    setUpAll(() async => catalog = await currentCatalogVersion());

    test('ok yanıtında dolu; ret ve hata yanıtlarında boş', () async {
      final fake = FakeLlmProvider(
        script: [
          FakeStep.intent(_intent(10)),
          FakeStep.malformed(),
          FakeStep.malformed(),
        ],
      );
      final pipeline = (await buildTestRuntime(provider: fake)).pipeline;
      final ok = await pipeline.parse(
        testRequest(catalogVersion: catalog, text: 'ilmihal on soru'),
        testContext(),
      );
      expect(ok.response.status, AssistantParseStatus.ok);
      expect(ok.response.requestSettings, 'fake');

      final invalid = await pipeline.parse(
        testRequest(catalogVersion: catalog, text: 'ikinci komut'),
        testContext(),
      );
      expect(invalid.response.status, AssistantParseStatus.invalidOutput);
      expect(invalid.response.requestSettings, isNull);

      final disabled = await pipeline.parse(
        testRequest(catalogVersion: catalog),
        testContext(devToken: null),
      );
      expect(disabled.response.status, AssistantParseStatus.disabled);
      expect(disabled.response.requestSettings, isNull);

      final unsupported = await pipeline.parse(
        testRequest(catalogVersion: 'e' * 64),
        testContext(),
      );
      expect(
        unsupported.response.status,
        AssistantParseStatus.catalogUnsupported,
      );
      expect(unsupported.response.requestSettings, isNull);
    });

    test('biçim dışı sağlayıcı değeri yanıta yazılmaz', () async {
      final provider = _Switchable(FakeLlmProvider())
        ..settings = 'thinking=low;url=https://gpu.ornek';
      final pipeline = (await buildTestRuntime(provider: provider)).pipeline;
      final outcome = await pipeline.parse(
        testRequest(catalogVersion: catalog),
        testContext(),
      );
      expect(outcome.response.status, AssistantParseStatus.ok);
      expect(outcome.response.requestSettings, isNull);
      expect(RequestSettings.publishable(null), isNull);
    });

    test('önbellek kapsamında: biçim değişince eski sonuç dönmez', () async {
      final inner = FakeLlmProvider(
        script: [FakeStep.intent(_intent(10)), FakeStep.intent(_intent(20))],
      );
      final provider = _Switchable(inner)
        ..settings =
            'thinking=reasoning_effort;disableThinking=true;strict=true;'
            'format=json_schema';
      final pipeline = (await buildTestRuntime(provider: provider)).pipeline;
      Future<AssistantParseResponse> run() async => (await pipeline.parse(
        testRequest(catalogVersion: catalog, text: 'namaz soruları'),
        testContext(),
      )).response;

      final first = await run();
      expect(_count(first), 10);
      expect(inner.calls, hasLength(1));

      // Aynı biçim: önbellekten, sağlayıcı çağrılmaz.
      final cached = await run();
      expect(_count(cached), 10);
      expect(cached.requestSettings, provider.settings);
      expect(inner.calls, hasLength(1));

      // Biçim değişti (json_schema → json_object): sağlayıcı yeniden
      // çağrılır, yeni sonuç döner.
      provider.settings =
          'thinking=reasoning_effort;disableThinking=true;strict=false;'
          'format=json_object';
      final fresh = await run();
      expect(inner.calls, hasLength(2));
      expect(_count(fresh), 20);
      expect(fresh.requestSettings, provider.settings);
    });
  });
}

int? _count(AssistantParseResponse r) =>
    (jsonDecode(r.intentJson!) as Map<String, Object?>)['question_count']
        as int?;

Map<String, Object?> _intent(int count) => {
  'intent': 'create_round',
  'topics': ['ilmihal'],
  'question_count': count,
  'difficulty': null,
  'time_mode': null,
  'refusal_reason': null,
};

/// İstek ayarı değiştirilebilen sarmalayıcı (önbellek kapsamı denemesi).
final class _Switchable implements LlmProvider {
  _Switchable(this.inner);

  final FakeLlmProvider inner;

  /// Bildirilen istek ayarları.
  String settings = RequestSettings.fake;

  @override
  String get id => inner.id;

  @override
  String get modelId => inner.modelId;

  @override
  String get displayName => inner.displayName;

  @override
  String get requestSettings => settings;

  @override
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  }) => inner.structuredCompletion(
    systemPrompt: systemPrompt,
    userText: userText,
    jsonSchema: jsonSchema,
    timeout: timeout,
  );
}
