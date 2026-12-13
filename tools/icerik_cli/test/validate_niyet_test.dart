import 'package:icerik_cli/icerik_cli.dart';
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
  test('gerçek değerlendirme setinin 31 satırı temiz', () {
    final result = _validate(repoFile('content/yz-degerlendirme/ornek.jsonl'));
    expect(result.lines, 31);
    expect(result.diagnostics, isEmpty);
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

  test('satır biçimi denetlenir', () {
    final result = _validate(
      '[1]\n'
      '{"istek": "", "beklenen": 3, "etiket": [1], "fazla": true}\n'
      '{"istek": "kukla", "beklenen": {"intent": "start_quiz"}}\n',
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
