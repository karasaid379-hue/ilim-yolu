import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/assistant_config.dart';
import 'package:ilim_server/src/assistant/assistant_runtime.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_registry.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_snapshot.dart';
import 'package:ilim_server/src/assistant/limits/circuit_breaker.dart';
import 'package:ilim_server/src/assistant/limits/retry_policy.dart';
import 'package:ilim_server/src/assistant/llm/anthropic_provider.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:ilim_server/src/assistant/prompt/prompt_builder.dart';
import 'package:ilim_server/src/assistant/prompt/prompt_template.dart';
import 'package:ilim_server/src/assistant/provider/anthropic_schema.dart';
import 'package:ilim_server/src/assistant/provider/provider_schema.dart';
import 'package:ilim_server/src/assistant/spend/pricing.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/paths.dart';

/// Claude Haiku 5.5 bağdaştırıcısı (ADR 0026). GERÇEK ANAHTAR YOK; bütün
/// istekler `MockClient` ile yakalanır, ağa çıkılmaz.
void main() {
  const fakeKey = 'test-anahtari-gercek-degil-26';
  const schema = {'type': 'object'};

  late List<http.Request> captured;

  AnthropicProvider provider(
    FutureOr<http.Response> Function(http.Request) handler, {
    bool disableThinking = false,
  }) {
    captured = [];
    return AnthropicProvider(
      apiKey: fakeKey,
      modelId: kAnthropicModelId,
      disableThinking: disableThinking,
      client: MockClient((request) async {
        captured.add(request);
        return handler(request);
      }),
    );
  }

  Future<LlmCompletion> call(LlmProvider llm, {Duration? timeout}) =>
      llm.structuredCompletion(
        systemPrompt: 'SISTEM',
        userText: '<<<VERI-ab>>>\nnamaz\n<<<SON-ab>>>',
        jsonSchema: schema,
        timeout: timeout ?? const Duration(seconds: 2),
      );

  http.Response ok({
    String text = '{"intent":"unclear"}',
    String? stop = 'end_turn',
    Object? usage = const {
      'input_tokens': 60,
      'cache_creation_input_tokens': 0,
      'cache_read_input_tokens': 3000,
      'output_tokens': 120,
    },
    List<Map<String, Object?>>? content,
  }) => http.Response.bytes(
    utf8.encode(
      jsonEncode({
        'id': 'msg_test',
        'type': 'message',
        'role': 'assistant',
        'model': kAnthropicModelId,
        'content':
            content ??
            [
              {'type': 'thinking', 'thinking': '', 'signature': 'imza'},
              {'type': 'text', 'text': text},
            ],
        'stop_reason': stop,
        'usage': usage,
      }),
    ),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  http.Response error(int status, String type, {String? code}) => http.Response(
    jsonEncode({
      'type': 'error',
      'error': {
        'type': type,
        'message': 'ileti',
        if (code != null) 'details': {'error_code': code},
      },
      'request_id': 'req_test',
    }),
    status,
    headers: {'retry-after': '30'},
  );

  Matcher failure(ProviderFailureKind kind) =>
      throwsA(isA<LlmProviderException>().having((e) => e.kind, 'kind', kind));

  Future<CatalogSnapshot> currentCatalog() async {
    final registry = CatalogRegistry.load(
      Directory(p.join((await serverRoot()).path, 'assets', 'katalog')),
    );
    return registry.lookup(registry.currentVersion)!;
  }

  group('istek', () {
    test('uç adres ve başlıklar; anahtar yalnız x-api-key', () async {
      await call(provider((_) => ok()));
      final request = captured.single;
      expect(request.method, 'POST');
      expect(request.url.toString(), 'https://api.anthropic.com/v1/messages');
      expect(request.headers['x-api-key'], fakeKey);
      expect(request.headers['anthropic-version'], '2026-10-21');
      expect(request.headers['content-type'], startsWith('application/json'));
      expect(request.headers.keys, isNot(contains('authorization')));
      expect(request.headers.keys, isNot(contains('anthropic-beta')));
      expect(request.followRedirects, isFalse);
      expect(request.body, isNot(contains(fakeKey)));
    });

    test('gövde: model, düşük çaba, şema, 1024; yasak alan yok', () async {
      await call(provider((_) => ok()));
      final raw = captured.single.body;
      expect(jsonDecode(raw), {
        'model': 'claude-haiku-5-5',
        'max_tokens': 1024,
        'system': [
          {
            'type': 'text',
            'text': 'SISTEM',
            'cache_control': {'type': 'ephemeral'},
          },
        ],
        'messages': [
          {'role': 'user', 'content': '<<<VERI-ab>>>\nnamaz\n<<<SON-ab>>>'},
        ],
        'output_config': {
          'effort': 'low',
          'format': {
            'type': 'json_schema',
            'schema': {'type': 'object', 'additionalProperties': false},
          },
        },
      });
      for (final banned in [
        'temperature',
        'top_p',
        'top_k',
        'fallbacks',
        'inference_geo',
        'budget_tokens',
        'metadata',
        '"assistant"',
      ]) {
        expect(raw, isNot(contains(banned)), reason: banned);
      }
    });

    test('düşünme kapatılınca yalnız thinking alanı eklenir', () async {
      await call(provider((_) => ok()));
      final open = jsonDecode(captured.single.body) as Map<String, Object?>;
      await call(provider((_) => ok(), disableThinking: true));
      final closed = jsonDecode(captured.single.body) as Map<String, Object?>;
      expect(closed.remove('thinking'), {'type': 'disabled'});
      expect(closed, open);
    });

    test('önbellek öneki istekten isteğe aynı; ayraç yalnız messages '
        'içinde', () async {
      final root = await serverRoot();
      final catalog = await currentCatalog();
      final builder = PromptBuilder(
        PromptTemplate.load(
          Directory(p.join(root.path, 'prompts')),
          kQuizIntentPromptVersion,
        ),
      );
      final responseSchema = buildIntentResponseSchema(catalog);
      Map<String, Object?> body(String text) {
        final prompt = builder.build(cleanText: text, catalog: catalog);
        return AnthropicProvider.buildBody(
          modelId: kAnthropicModelId,
          systemPrompt: prompt.systemPrompt,
          userText: prompt.userBlock,
          jsonSchema: responseSchema,
        );
      }

      final first = body('namazdan 20 soru');
      final second = body('oruçtan 10 soru');
      expect(jsonEncode(first['system']), jsonEncode(second['system']));
      expect(
        jsonEncode(first['output_config']),
        jsonEncode(second['output_config']),
      );
      expect(
        jsonEncode(first['messages']),
        isNot(jsonEncode(second['messages'])),
      );
      expect(jsonEncode(first['system']), isNot(contains('namazdan 20 soru')));

      // Fiyat tablosu 100.000 token altı içindir: bayt sayısı (token
      // sayısının üst sınırı) bunun altında kalmalı.
      expect(utf8.encode(jsonEncode(first)).length, lessThan(100000));
    });
  });

  group('şema indirgeme', () {
    void walk(Object? node, void Function(Map<String, Object?>) visit) {
      if (node is List) {
        for (final item in node) {
          walk(item, visit);
        }
      }
      if (node is! Map<String, Object?>) return;
      visit(node);
      for (final MapEntry(:key, :value) in node.entries) {
        if (key == 'properties') {
          for (final child in (value! as Map<String, Object?>).values) {
            walk(child, visit);
          }
        } else if (key == 'items' || key == 'anyOf') {
          walk(value, visit);
        }
      }
    }

    test('gerçek şema yalnız desteklenen anahtarları içerir', () async {
      final source = buildIntentResponseSchema(await currentCatalog());
      final before = jsonEncode(source);
      final schema = toAnthropicSchema(source);
      var nodes = 0;
      walk(schema, (node) {
        nodes++;
        expect(kAnthropicSchemaKeywords, containsAll(node.keys));
        if (node['type'] == 'object') {
          expect(node['additionalProperties'], isFalse);
        }
        // null olabilen enum anyOf ile yazılır.
        if (node['enum'] case final List<Object?> values) {
          expect(values, isNot(contains(null)));
          expect(node['type'], 'string');
        }
      });
      expect(nodes, greaterThan(10));
      expect(jsonEncode(source), before, reason: 'girdi değişmez');
      expect(jsonEncode(toAnthropicSchema(source)), jsonEncode(schema));
    });

    test(
      'alanlar, zorunluluk ve değerler korunur; sınırlar açıklamada',
      () async {
        final catalog = await currentCatalog();
        final source = buildIntentResponseSchema(catalog);
        final schema = toAnthropicSchema(source);
        expect(schema['required'], source['required']);
        final fields = schema['properties']! as Map<String, Object?>;
        expect(fields.keys, (source['properties']! as Map).keys);
        expect(fields['intent'], {
          'type': 'string',
          'enum': ['create_round', 'review_mistakes', 'unclear', 'refuse'],
        });
        expect(fields['difficulty'], {
          'anyOf': [
            {
              'type': 'string',
              'enum': ['easy', 'medium', 'hard', 'mixed'],
            },
            {'type': 'null'},
          ],
        });
        expect(fields['question_count'], {
          'type': ['integer', 'null'],
          'description': '5 adımlı, en az 10, en çok 50',
        });
        final topics =
            (fields['topics']! as Map<String, Object?>)['anyOf']! as List;
        expect(topics.first, {'type': 'null'});
        final list = topics.last as Map<String, Object?>;
        expect(list['description'], startsWith('en az 1 öğe, en çok '));
        expect(
          (list['items']! as Map<String, Object?>)['enum'],
          unorderedEquals(catalog.allIds),
        );
      },
    );
  });

  group('yanıt', () {
    test('düşünme bloğu atlanır, kullanım ayrı ayrı okunur', () async {
      final result = await call(provider((_) => ok(text: '{"a":1}')));
      expect(result.text, '{"a":1}');
      expect(result.finishReason, 'STOP');
      final usage = result.usage!;
      expect(usage.promptTokens, 60);
      expect(usage.cacheReadTokens, 3000);
      expect(usage.cacheWriteTokens, 0);
      expect(usage.candidatesTokens, 120);
      expect(usage.thoughtsTokens, 0, reason: 'output_tokens içinde');
      expect(usage.totalInputTokens, 3060);
    });

    test('JSON son text bloğundadır', () async {
      final result = await call(
        provider(
          (_) => ok(
            content: [
              {'type': 'text', 'text': 'önce'},
              {'type': 'thinking', 'thinking': 'x', 'signature': 's'},
              {'type': 'text', 'text': '{"x":1}'},
            ],
          ),
        ),
      );
      expect(result.text, '{"x":1}');
    });

    test('yalnız end_turn STOP olur', () async {
      final cases = {
        'end_turn': 'STOP',
        'max_tokens': 'MAX_TOKENS',
        'stop_sequence': 'ANTHROPIC_STOP_SEQUENCE',
        'schema_enforcement_failed': 'ANTHROPIC_SCHEMA_ENFORCEMENT_FAILED',
        'stop': 'ANTHROPIC_STOP',
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        final result = await call(provider((_) => ok(stop: key)));
        expect(result.finishReason, value, reason: key);
      }
      final missing = await call(provider((_) => ok(stop: null)));
      expect(missing.finishReason, isNull);
    });

    test('refusal: güvenlik reddi, kullanım taşınır', () async {
      await expectLater(
        call(provider((_) => ok(stop: 'refusal', content: const []))),
        throwsA(
          isA<LlmProviderException>()
              .having((e) => e.kind, 'kind', ProviderFailureKind.safetyBlocked)
              .having((e) => e.usage?.candidatesTokens, 'usage', 120),
        ),
      );
    });

    test('bozuk zarf: bozuk JSON', () async {
      for (final body in ['<html>', '[]', '{}', '{"content":"x"}']) {
        await expectLater(
          call(provider((_) => http.Response(body, 200))),
          failure(ProviderFailureKind.malformedJson),
          reason: body,
        );
      }
    });

    test('kullanım eksikse null (rezervasyon tam düşülür)', () async {
      for (final usage in <Object?>[
        null,
        'x',
        {'input_tokens': 5},
        {'output_tokens': 5},
        {'input_tokens': -1, 'output_tokens': 5},
      ]) {
        final result = await call(provider((_) => ok(usage: usage)));
        expect(result.usage, isNull, reason: '$usage');
      }
    });
  });

  group('hatalar', () {
    test('durum kodları', () async {
      final cases = {
        400: ProviderFailureKind.clientError,
        401: ProviderFailureKind.clientError,
        402: ProviderFailureKind.paymentRequired,
        403: ProviderFailureKind.clientError,
        404: ProviderFailureKind.clientError,
        413: ProviderFailureKind.clientError,
        429: ProviderFailureKind.rateLimited,
        500: ProviderFailureKind.internalError,
        502: ProviderFailureKind.serverError,
        503: ProviderFailureKind.unavailable,
        504: ProviderFailureKind.gatewayTimeout,
        529: ProviderFailureKind.unavailable,
        302: ProviderFailureKind.clientError,
      };
      for (final entry in cases.entries) {
        await expectLater(
          call(provider((_) => error(entry.key, 'x'))),
          failure(entry.value),
          reason: '${entry.key}',
        );
      }
    });

    test('429 aylık harcama sınırı ayrılır; ileti metni okunmaz', () async {
      await expectLater(
        call(
          provider(
            (_) => error(
              429,
              'rate_limit_error',
              code: 'enforced_spend_limit_reached',
            ),
          ),
        ),
        failure(ProviderFailureKind.spendCap),
      );
      for (final response in [
        error(429, 'rate_limit_error', code: 'baska'),
        http.Response('enforced_spend_limit_reached', 429),
        http.Response('', 429),
        http.Response('{"error":"enforced_spend_limit_reached"}', 429),
      ]) {
        await expectLater(
          call(provider((_) => response)),
          failure(ProviderFailureKind.rateLimited),
          reason: response.body,
        );
      }
    });

    test('yeniden deneme kuralı: 529 ve 500 geçici; öteki kodlar değil', () {
      bool retried(int status) => RetryPolicy.retryable.contains(
        AnthropicProvider.classifyError(status, '{}'),
      );
      expect([500, 503, 529].every(retried), isTrue);
      expect([400, 401, 402, 403, 404, 429, 504].any(retried), isFalse);
      expect(
        RetryPolicy.retryable,
        isNot(contains(ProviderFailureKind.safetyBlocked)),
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
      for (final banned in ['GIZLI-GOVDE', 'namaz', fakeKey]) {
        expect(text, isNot(contains(banned)));
      }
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

    test('ağ hataları ve sınıflandırılmamış hata: connectionReset', () async {
      for (final thrown in <Object>[
        http.ClientException('reset'),
        const HandshakeException('el sıkışma'),
        const SocketException('soket'),
        StateError('beklenmeyen'),
        'dize hatası',
      ]) {
        await expectLater(
          call(provider((_) => throw thrown)),
          failure(ProviderFailureKind.connectionReset),
          reason: '$thrown',
        );
      }
    });
  });

  test('boş anahtar ve model kabul edilmez', () {
    expect(
      () => AnthropicProvider(apiKey: ' ', modelId: 'm'),
      throwsArgumentError,
    );
    expect(
      () => AnthropicProvider(apiKey: 'k', modelId: ' '),
      throwsArgumentError,
    );
  });

  group('maliyet (ADR 0026)', () {
    const pricing = ModelPricing.claudeHaiku55;

    test('USD/MTok: 0,10 girdi, 0,50 çıktı, 0,125 yazma, 0,01 okuma', () {
      // nano-USD/token × 1e6 token = USD/MTok × 1e9.
      expect(pricing.inputNanoUsdPerToken * 1000000, 100000000);
      expect(pricing.outputNanoUsdPerToken * 1000000, 500000000);
      expect(pricing.cacheWriteNanoUsdPerToken * 1000000, 125000000);
      expect(pricing.cacheReadNanoUsdPerToken * 1000000, 10000000);
      expect(ModelPricing.forProvider('anthropic'), same(pricing));
    });

    test('dört sayı ayrı fiyatla, her biri bir kez', () async {
      final result = await call(
        provider(
          (_) => ok(
            usage: {
              'input_tokens': 7,
              'cache_creation_input_tokens': 1000,
              'cache_read_input_tokens': 2000,
              // TTL kırılımı ve düşünme ayrıntısı toplama katılmaz.
              'cache_creation': {
                'ephemeral_5m_input_tokens': 1000,
                'ephemeral_1h_input_tokens': 0,
              },
              'output_tokens': 300,
              'output_tokens_details': {'thinking_tokens': 250},
            },
          ),
        ),
      );
      expect(
        pricing.cost(result.usage!),
        7 * 100 + 1000 * 125 + 2000 * 10 + 300 * 500,
      );
    });

    test('rezervasyon bütün girdinin önbelleğe yazılmasını karşılar', () {
      final reserved = pricing.reservation(
        inputTokenEstimate: 4000,
        maxOutputTokens: kMaxOutputTokens,
      );
      expect(reserved, 4000 * 125 + 1024 * 500);
      expect(
        reserved,
        greaterThanOrEqualTo(
          pricing.cost(
            TokenUsage(
              promptTokens: 0,
              cacheWriteTokens: 4000,
              candidatesTokens: kMaxOutputTokens,
            ),
          ),
        ),
      );
    });

    test('önbellek fiyatı olmayan sağlayıcıların hesabı değişmedi', () {
      const gemini = ModelPricing.geminiStandard;
      expect(gemini.cacheReadNanoUsdPerToken, gemini.inputNanoUsdPerToken);
      expect(
        gemini.reservation(inputTokenEstimate: 10, maxOutputTokens: 1),
        10 * 1500 + 7500,
      );
    });

    test('defter: önbellek token\'ları sayaca bir kez girer', () {
      final ledger = SpendLedger(
        tier: LedgerTier.paid,
        limitNanoUsd: 1000000000,
        pricing: pricing,
      );
      final reserved =
          ledger.reserve(inputTokenEstimate: 9000) as SpendReserved;
      final charged = ledger.settle(
        reserved.reservation,
        usage: TokenUsage(
          promptTokens: 60,
          cacheReadTokens: 3000,
          candidatesTokens: 120,
        ),
      );
      expect(charged, 60 * 100 + 3000 * 10 + 120 * 500);
      expect(ledger.today.chargedNanoUsd, charged);
      expect(ledger.today.promptTokens, 3060);
      expect(ledger.today.usedTokens, 3180);
      expect(ledger.today.openReservedNanoUsd, 0);
    });
  });

  group('hat ve çalışma zamanı', () {
    const intent = {
      'intent': 'create_round',
      'topics': ['ilmihal'],
      'question_count': 20,
      'difficulty': null,
      'time_mode': null,
      'refusal_reason': null,
    };
    const spend = {AssistantEnv.devSpendLimitUsd: '1'};

    Future<(ParseOutcomeView, AssistantRuntime)> parse(
      AnthropicProvider llm, {
      Map<String, String> env = spend,
      List<String>? diagnostics,
    }) async {
      final runtime = await buildTestRuntime(provider: llm, env: env);
      runtime.pipeline.diagnostic = (diagnostics ?? []).add;
      final outcome = await runtime.pipeline.parse(
        testRequest(catalogVersion: await currentCatalogVersion()),
        testContext(),
      );
      return (
        (response: outcome.response, charged: outcome.usage.chargedNanoUsd),
        runtime,
      );
    }

    test('ok: kimlikler, ayar özeti, ücretli katman, gerçek maliyet', () async {
      final (outcome, runtime) = await parse(
        provider((_) => ok(text: jsonEncode(intent))),
      );
      final response = outcome.response;
      expect(response.status, AssistantParseStatus.ok);
      expect(jsonDecode(response.intentJson!), intent);
      expect(response.providerId, 'anthropic');
      expect(response.modelId, 'claude-haiku-5-5');
      expect(
        response.requestSettings,
        'thinking=low;disableThinking=false;format=json_schema',
      );
      expect(runtime.pipeline.tier, LedgerTier.paid);
      expect(outcome.charged, 60 * 100 + 3000 * 10 + 120 * 500);
      expect(
        runtime.policy(kTestDevToken).providerDisplayName,
        'Anthropic Claude',
      );
    });

    test('harcama tavanı 0 (varsayılan): hiç istek yok', () async {
      final llm = provider((_) => ok(text: jsonEncode(intent)));
      final (outcome, _) = await parse(llm, env: const {});
      expect(outcome.response.status, AssistantParseStatus.budgetExhausted);
      expect(outcome.charged, 0);
      expect(captured, isEmpty);
    });

    test('max_tokens ve şema dışı çıktı: invalidOutput, tek istek', () async {
      for (final response in [
        ok(text: jsonEncode(intent), stop: 'max_tokens'),
        ok(text: jsonEncode({...intent, 'topics': <String>[]})),
        ok(text: jsonEncode({...intent, 'question_count': 500})),
        ok(content: const []),
      ]) {
        final (outcome, _) = await parse(provider((_) => response));
        expect(outcome.response.status, AssistantParseStatus.invalidOutput);
        expect(captured, hasLength(1));
      }
    });

    test('refusal: invalidOutput, yeniden denenmez, devre açılmaz', () async {
      final (outcome, runtime) = await parse(
        provider((_) => ok(stop: 'refusal', content: const [])),
      );
      expect(outcome.response.status, AssistantParseStatus.invalidOutput);
      expect(captured, hasLength(1));
      expect(runtime.pipeline.breaker.state, CircuitState.closed);
    });

    test('529 bir kez yeniden denenir; 401 denenmez; tanı yalnız tür ve '
        'kod', () async {
      var calls = 0;
      final log = <String>[];
      final (recovered, _) = await parse(
        provider(
          (_) => calls++ == 0
              ? error(529, 'overloaded_error')
              : ok(text: jsonEncode(intent)),
        ),
        diagnostics: log,
      );
      expect(recovered.response.status, AssistantParseStatus.ok);
      expect(captured, hasLength(2));

      final (denied, _) = await parse(
        provider((_) => error(401, 'authentication_error')),
        diagnostics: log,
      );
      expect(denied.response.status, AssistantParseStatus.providerUnavailable);
      expect(captured, hasLength(1));
      expect(log, [
        'assistant_provider_failure unavailable 529',
        'assistant_provider_failure clientError 401',
      ]);
    });

    test(
      'yapılandırmadan kurulum: anahtar büyük harfli ortam adıyla',
      () async {
        Future<AssistantRuntime> build(Map<String, String> extra) async {
          final password = caseTolerantPassword(
            (key) => const {'ANTHROPICAPIKEY': fakeKey}[key],
          );
          return AssistantRuntime.create(
            config: AssistantConfig.parse(
              runMode: 'development',
              environment: {
                AssistantEnv.provider: 'anthropic',
                AssistantEnv.devSpendLimitUsd: '1',
                ...extra,
              },
              password: password,
            ),
            serverDirectory: await serverRoot(),
            password: password,
            watermarks: MemorySpendWatermarkSink(),
          );
        }

        final runtime = await build(const {});
        final llm = runtime.pipeline.provider!;
        expect(llm, isA<AnthropicProvider>());
        expect(llm.modelId, 'claude-haiku-5-5');
        expect(runtime.pipeline.tier, LedgerTier.paid);
        expect(runtime.pipeline.ledger.limitNanoUsd, 1000000000);
        expect(
          runtime.pipeline.ledger.pricing,
          same(ModelPricing.claudeHaiku55),
        );
        final closed = await build(const {
          AssistantEnv.anthropicDisableThinking: 'true',
        });
        expect(
          closed.pipeline.provider!.requestSettings,
          'thinking=low;disableThinking=true;format=json_schema',
        );
      },
    );
  });
}

/// Hat sonucunun testte bakılan iki parçası.
typedef ParseOutcomeView = ({AssistantParseResponse response, int charged});
