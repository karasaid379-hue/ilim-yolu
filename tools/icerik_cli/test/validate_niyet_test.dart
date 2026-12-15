import 'dart:convert';

import 'package:icerik_cli/icerik_cli.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support.dart';

({int lines, List<Diagnostic> diagnostics}) _validate(String source) =>
    validateIntentJsonl(
      source,
      'x.jsonl',
      schema: schema('niyet.schema.json'),
      catalog: realTree().catalog,
    );

void main() {
  test('gerçek geliştirme setinin her satırı temiz', () {
    final source = repoFile('content/yz-degerlendirme/ornek.jsonl');
    final rows = const LineSplitter()
        .convert(source)
        .where((line) => line.trim().isNotEmpty)
        .length;
    // README hedefi: geliştirme seti en az 90 satır.
    expect(rows, greaterThanOrEqualTo(90));
    final result = _validate(source);
    expect(result.lines, rows);
    expect(result.diagnostics, isEmpty);
  });

  test('IntentValidator gerçek konu ağacıyla her satırı kabul eder', () {
    final validator = IntentValidator(realTree().catalog);
    final lines = const LineSplitter()
        .convert(repoFile('content/yz-degerlendirme/ornek.jsonl'))
        .where((line) => line.trim().isNotEmpty);
    for (final line in lines) {
      final row = jsonDecode(line) as Map<String, Object?>;
      expect(
        validator.validate(row['beklenen']),
        isA<IntentAccepted>(),
        reason: row['istek'] as String?,
      );
    }
  });

  test('bozuk satırlar satır numarasıyla yakalanır', () {
    final result = _validate(fixture('niyet/bozuk.jsonl'));
    expect(result.lines, 5);
    expect(result.diagnostics.map((d) => (d.line, d.code)), [
      (2, 'json-sozdizimi'),
      (3, 'gecersiz-deger'),
      (5, 'red-nedeni'),
      (6, 'bilinmeyen-konu'),
    ]);
    final messages = result.diagnostics.map((d) => d.message).toList();
    expect(messages[0], contains('geçerli JSON değil'));
    expect(messages[1], contains("'beklenen.question_count'"));
    expect(messages[1], contains('5 sayısının katı'));
    expect(messages[2], contains("'beklenen.refusal_reason' dolu olmalı"));
    expect(messages[3], contains("'ilmihal.kukla'"));
    expect(result.diagnostics.every((d) => d.isError), isTrue);
  });

  test('şema v3: eksik anahtar, karışık ve tutarlılık kuralları', () {
    String line(String expected) => '{"istek": "kukla", "beklenen": $expected}';
    const nulls =
        '"question_count": null, "difficulty": null, "time_mode": null, '
        '"refusal_reason": null';
    final result = _validate(
      [
        // 1: geçerli, açıkça karışık.
        line('{"intent": "create_round", "topics": "mixed", $nulls}'),
        // 2: topics anahtarı eksik (null'dan ayrı).
        line(
          '{"intent": "create_round", "question_count": null, '
          '"difficulty": null, "time_mode": null, "refusal_reason": null}',
        ),
        // 3: boş dizi artık geçersiz.
        line('{"intent": "create_round", "topics": [], $nulls}'),
        // 4: "mixed" dışında metin geçersiz.
        line('{"intent": "create_round", "topics": "karisik", $nulls}'),
        // 5: v2 adı geçersiz.
        line('{"intent": "start_quiz", "topics": null, $nulls}'),
        // 6: unclear iken konu olamaz.
        line('{"intent": "unclear", "topics": ["risale"], $nulls}'),
        // 7: v2'deki mode anahtarı tanımsız.
        line(
          '{"intent": "create_round", "topics": null, "question_count": null, '
          '"difficulty": null, "mode": null, "time_mode": null, '
          '"refusal_reason": null}',
        ),
      ].join('\n'),
    );
    expect(result.lines, 7);
    expect(result.diagnostics.map((d) => (d.line, d.code)), [
      (2, 'zorunlu-alan'),
      (3, 'gecersiz-deger'),
      (4, 'gecersiz-deger'),
      (5, 'gecersiz-deger'),
      (6, 'gecersiz-deger'),
      (7, 'gecersiz-deger'),
    ]);
    expect(result.diagnostics[0].message, contains("'beklenen.topics'"));
    expect(result.diagnostics[1].message, contains('en az 1 öğe'));
    expect(result.diagnostics[2].message, contains("'mixed' olmalı"));
    expect(result.diagnostics[4].message, contains("'beklenen.topics'"));
    expect(result.diagnostics[5].message, contains("'beklenen.mode'"));
  });

  test('satır biçimi denetlenir', () {
    final result = _validate(
      '[1]\n'
      '{"istek": "", "beklenen": 3, "etiket": [1], "fazla": true}\n'
      '{"istek": "kukla", "beklenen": {"intent": "create_round"}}\n',
    );
    expect(result.diagnostics.where((d) => d.line == 1).single.code, 'tur');
    expect(result.diagnostics.where((d) => d.line == 2).map((d) => d.code), [
      'fazla-alan',
      'zorunlu-alan',
      'tur',
      'zorunlu-alan',
    ]);
    expect(
      result.diagnostics.where((d) => d.line == 3).map((d) => d.code).toSet(),
      {'zorunlu-alan'},
    );
  });
}
