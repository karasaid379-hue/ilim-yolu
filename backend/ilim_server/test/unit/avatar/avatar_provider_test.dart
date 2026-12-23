import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilim_server/src/assistant/llm/anthropic_provider.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/spend/pricing.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/avatar/avatar_config.dart';
import 'package:test/test.dart';

/// B6-D5: bağdaştırıcının göreve göre parametreleri. Varsayılanlar Akıllı
/// Rehber'in gövdesini ve davranışını aynen korur.
void main() {
  const schema = {
    'type': 'object',
    'properties': {
      'a': {
        'type': 'array',
        'maxItems': 2,
        'items': {
          'type': 'string',
          'enum': ['x'],
        },
      },
    },
  };

  /// B6 öncesi kodun ürettiği gövde (bayt bayt).
  const before =
      '{"model":"claude-haiku-5-5","max_tokens":1024,"system":[{"type":"text",'
      '"text":"S","cache_control":{"type":"ephemeral"}}],"messages":[{"role":'
      '"user","content":"U"}],"output_config":{"effort":"low","format":{"type":'
      '"json_schema","schema":{"type":"object","properties":{"a":{"type":'
      '"array","items":{"type":"string","enum":["x"]},"description":'
      '"en çok 2 öğe"}},"additionalProperties":false}}},'
      '"thinking":{"type":"disabled"}}';

  http.Response ok() => http.Response(
    jsonEncode({
      'stop_reason': 'end_turn',
      'content': [
        {'type': 'text', 'text': '{}'},
      ],
      'usage': {'input_tokens': 1, 'output_tokens': 1},
    }),
    200,
  );

  test('varsayılan gövde değişmedi', () {
    expect(
      jsonEncode(
        AnthropicProvider.buildBody(
          modelId: 'claude-haiku-5-5',
          systemPrompt: 'S',
          userText: 'U',
          jsonSchema: schema,
          disableThinking: true,
        ),
      ),
      before,
    );
  });

  test(
    'özgün sağlayıcı ve görev görünümü: yalnız max_tokens ayrışır',
    () async {
      final bodies = <String>[];
      final headers = <Map<String, String>>[];
      final base = AnthropicProvider(
        apiKey: 'sentetik',
        modelId: 'claude-haiku-5-5',
        disableThinking: true,
        client: MockClient((request) async {
          bodies.add(request.body);
          headers.add(request.headers);
          return ok();
        }),
      );
      final task = base.forTask(
        maxOutputTokens: 700,
        connectTimeout: AvatarLimits.connectTimeout,
      );
      for (final provider in [base, task, base]) {
        await provider.structuredCompletion(
          systemPrompt: 'S',
          userText: 'U',
          jsonSchema: schema,
          timeout: const Duration(seconds: 1),
        );
      }
      expect(bodies[0], before);
      expect(bodies[1], before.replaceFirst('1024', '700'));
      expect(bodies[2], before);
      expect(headers[1], headers[0]);
      expect(task.requestSettings, base.requestSettings);
      expect(
        base.requestSettings,
        'thinking=low;disableThinking=true;format=json_schema',
      );
      expect(task.id, base.id);
      expect(task.displayName, base.displayName);
      expect(base.maxOutputTokens, kMaxOutputTokens);
      expect(base.connectTimeout, isNull);
    },
  );

  test('istemci verilmemişse görünüm bağlantı süresini uygular', () {
    final base = AnthropicProvider(
      apiKey: 'sentetik',
      modelId: 'claude-haiku-5-5',
    );
    final task = base.forTask(
      maxOutputTokens: AvatarLimits.maxOutputTokens,
      connectTimeout: AvatarLimits.connectTimeout,
    );
    addTearDown(() {
      base.close();
      task.close();
    });
    expect(task.connectTimeout, const Duration(milliseconds: 1500));
    expect(base.connectTimeout, isNull);
  });

  test('defter: varsayılan rezervasyon değişmez, görev sınırı uygulanır', () {
    SpendLedger ledger() => SpendLedger(
      tier: LedgerTier.paid,
      limitNanoUsd: 1000000000,
      pricing: ModelPricing.claudeHaiku55,
    );
    final plain = ledger().reserve(inputTokenEstimate: 100) as SpendReserved;
    expect(plain.reservation.tokens, 100 + kMaxOutputTokens);
    final task = ledger().reserve(
      inputTokenEstimate: 100,
      maxOutputTokens: 500,
    ) as SpendReserved;
    expect(task.reservation.tokens, 600);
    expect(
      task.reservation.amountNanoUsd,
      lessThan(plain.reservation.amountNanoUsd),
    );
  });

  test('sahte sağlayıcı avatar şemasına katalogdan üç öneri döner', () async {
    final fake = FakeLlmProvider();
    Future<String> ask(Map<String, Object?> jsonSchema) async =>
        (await fake.structuredCompletion(
          systemPrompt: 'S',
          userText: 'U',
          jsonSchema: jsonSchema,
          timeout: const Duration(seconds: 1),
        )).text;
    expect(await ask(schema), contains('"unclear"'));
    final avatar = jsonDecode(
      await ask(const {
        'properties': {
          'relevant': {'type': 'boolean'},
          'suggestions': {
            'items': {
              'properties': {
                'motifId': {
                  'type': 'string',
                  'enum': ['motif.a', 'motif.b', 'motif.c'],
                },
              },
            },
          },
        },
      }),
    ) as Map<String, Object?>;
    expect(avatar['relevant'], isTrue);
    expect(avatar['suggestions'], [
      {'motifId': 'motif.a'},
      {'motifId': 'motif.b'},
      {'motifId': 'motif.c'},
    ]);
  });
}
