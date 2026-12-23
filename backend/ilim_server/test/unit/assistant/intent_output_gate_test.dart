import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_registry.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_snapshot.dart';
import 'package:ilim_server/src/assistant/output/intent_output_gate.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/paths.dart';

/// B5 görev 11: model çıktısı kapısı (ADR 0024 §8).
void main() {
  late CatalogSnapshot catalog;
  const gate = IntentOutputGate();

  setUpAll(() async {
    final root = await serverRoot();
    catalog = CatalogRegistry.load(
      Directory(p.join(root.path, 'assets', 'katalog')),
    ).current;
  });

  Map<String, Object?> base([Map<String, Object?> patch = const {}]) => {
    'intent': 'create_round',
    'topics': null,
    'question_count': null,
    'difficulty': null,
    'time_mode': null,
    'refusal_reason': null,
    ...patch,
  };

  OutputGateResult run(Object text, {String? finish = 'STOP'}) => gate.check(
    text: text is String ? text : jsonEncode(text),
    finishReason: finish,
    catalog: catalog,
  );

  Matcher rejected(OutputRejection reason, [IntentErrorCode? code]) =>
      isA<OutputRejected>()
          .having((r) => r.reason, 'reason', reason)
          .having(
            (r) => code == null || r.errors.any((e) => e.code == code),
            'hata kodu $code',
            isTrue,
          );

  group('geçerli çıktı', () {
    test('tam niyet kabul edilir ve kaynak llm olur', () {
      final result = run(
        base({
          'topics': ['ilmihal.namaz', 'risale'],
          'question_count': 20,
          'difficulty': 'hard',
          'time_mode': 'untimed',
        }),
      );
      expect(result, isA<OutputAccepted>());
      final accepted = result as OutputAccepted;
      expect((accepted.result as Parsed).source, IntentSource.llm);
      expect(accepted.intentJson['question_count'], 20);
    });

    test('kısa ad tam kimliğe çevrilir (kanonik JSON)', () {
      final result = run(
        base({
          'topics': ['namaz'],
        }),
      );
      expect(
        (result as OutputAccepted).intentJson['topics'],
        ['ilmihal.namaz'],
      );
    });

    test('baştaki ve sondaki boşluk sorun değil', () {
      expect(run('  ${jsonEncode(base())}\n'), isA<OutputAccepted>());
    });

    test('bilgi sorusu reddinde konu önerisi kabul edilir', () {
      final result = run(
        base({
          'intent': 'refuse',
          'refusal_reason': 'knowledge_question',
          'topics': ['ilmihal.namaz'],
        }),
      );
      expect((result as OutputAccepted).result, isA<Refused>());
    });
  });

  group('şema ve katalog', () {
    test('bilinmeyen konu', () {
      expect(
        run(
          base({
            'topics': ['ilmihal.uydurma'],
          }),
        ),
        rejected(OutputRejection.schema, IntentErrorCode.unknownTopic),
      );
    });

    test('50den fazla soru', () {
      expect(
        run(base({'question_count': 55})),
        rejected(OutputRejection.schema, IntentErrorCode.outOfRange),
      );
      expect(
        run(base({'question_count': 12})),
        rejected(OutputRejection.schema, IntentErrorCode.outOfRange),
      );
    });

    test('desteklenmeyen zorluk', () {
      expect(
        run(base({'difficulty': 'expert'})),
        rejected(OutputRejection.schema, IntentErrorCode.invalidEnum),
      );
    });

    test('geçersiz mod', () {
      expect(
        run(base({'time_mode': 'blitz'})),
        rejected(OutputRejection.schema, IntentErrorCode.invalidEnum),
      );
    });

    test('çelişen alanlar', () {
      expect(
        run(base({'intent': 'unclear', 'question_count': 20})),
        rejected(OutputRejection.schema, IntentErrorCode.inconsistent),
      );
      expect(
        run(base({'refusal_reason': 'off_topic'})),
        rejected(OutputRejection.schema, IntentErrorCode.inconsistent),
      );
    });

    test("refuse'ta beklenmeyen alan", () {
      expect(
        run(
          base({
            'intent': 'refuse',
            'refusal_reason': 'fetva',
            'difficulty': 'easy',
          }),
        ),
        rejected(OutputRejection.schema, IntentErrorCode.inconsistent),
      );
      expect(
        run(
          base({
            'intent': 'refuse',
            'refusal_reason': 'off_topic',
            'topics': ['ilmihal.namaz'],
          }),
        ),
        rejected(OutputRejection.schema, IntentErrorCode.inconsistent),
      );
    });

    test('enjeksiyonla eklenmiş alan', () {
      expect(
        run(base({'answer': 'Sabah namazı iki rekattır.'})),
        rejected(OutputRejection.schema, IntentErrorCode.unknownField),
      );
    });

    test('eksik anahtar', () {
      final json = base()..remove('time_mode');
      expect(
        run(json),
        rejected(OutputRejection.schema, IntentErrorCode.missingField),
      );
    });

    test('yanlış tür', () {
      expect(
        run(base({'question_count': '20'})),
        rejected(OutputRejection.schema, IntentErrorCode.invalidType),
      );
      expect(
        run(base({'topics': 7})),
        rejected(OutputRejection.schema, IntentErrorCode.invalidType),
      );
    });

    test('iç içe nesne', () {
      expect(
        run(
          base({
            'topics': {'ids': 'ilmihal'},
          }),
        ),
        rejected(OutputRejection.schema),
      );
    });
  });

  group('sıkı JSON', () {
    test('dizi', () {
      expect(run([base()]), rejected(OutputRejection.notObject));
    });

    test('metin, sayı ve null kökler', () {
      expect(run('"create_round"'), rejected(OutputRejection.notObject));
      expect(run('42'), rejected(OutputRejection.notObject));
      expect(run('null'), rejected(OutputRejection.notObject));
    });

    test('sondaki artık metin', () {
      expect(
        run('${jsonEncode(base())} Başka bir şey ister misiniz?'),
        rejected(OutputRejection.notJson),
      );
      expect(
        run('${jsonEncode(base())}${jsonEncode(base())}'),
        rejected(OutputRejection.notJson),
      );
    });

    test('kod çiti ve öndeki metin', () {
      expect(
        run('```json\n${jsonEncode(base())}\n```'),
        rejected(OutputRejection.notJson),
      );
      expect(
        run('Cevap: ${jsonEncode(base())}'),
        rejected(OutputRejection.notJson),
      );
    });

    test('yinelenen anahtar (son değer gizlice kazanmaz)', () {
      const text =
          '{"intent":"refuse","topics":null,"question_count":null,'
          '"difficulty":null,"time_mode":null,"refusal_reason":"fetva",'
          '"intent":"create_round"}';
      expect(run(text), rejected(OutputRejection.duplicateKey));
    });

    test('kaçışla yazılmış yinelenen anahtar da yakalanır', () {
      const text =
          r'{"intent":"refuse","topics":null,"question_count":null,'
          r'"difficulty":null,"time_mode":null,"refusal_reason":"fetva",'
          r'"\u0069ntent":"create_round"}';
      // jsonDecode son değeri alırdı: create_round.
      expect(
        (jsonDecode(text) as Map<String, Object?>)['intent'],
        'create_round',
      );
      expect(run(text), rejected(OutputRejection.duplicateKey));
    });

    test('değer içindeki kaçışlı tırnak yinelenen anahtar sayılmaz', () {
      final text = jsonEncode(
        base({
          'topics': ['"intent":'],
        }),
      );
      expect(run(text), rejected(OutputRejection.schema));
    });

    test('boş ve aşırı uzun çıktı', () {
      expect(run(''), rejected(OutputRejection.size));
      expect(run('   '), rejected(OutputRejection.size));
      expect(
        run('{"intent":"${'x' * IntentOutputGate.maxOutputChars}"}'),
        rejected(OutputRejection.size),
      );
    });
  });

  group('bitiş nedeni', () {
    for (final reason in ['MAX_TOKENS', 'SAFETY', 'RECITATION', 'OTHER']) {
      test('$reason geçersiz çıktıdır', () {
        expect(
          run(base(), finish: reason),
          rejected(OutputRejection.finishReason),
        );
      });
    }

    test('bitiş nedeni yoksa kabul edilmez', () {
      expect(run(base(), finish: null), rejected(OutputRejection.finishReason));
    });
  });
}
