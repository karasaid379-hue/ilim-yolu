// Kural tabanlı Akıllı Rehber ayrıştırıcısının geliştirme setinde ölçümü.
//
// Geliştirme seti: content/yz-degerlendirme/ornek.jsonl. Kabul setleri
// (kabul-*.jsonl) burada okunmaz; onlar ayrı bir ajanla yazılır ve
// niyet_kabul_olcum_test.dart ile, satır metni yazdırılmadan ölçülür
// (content/yz-degerlendirme/README.md).
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support.dart';

/// Geliştirme setinde bilinen ve kabul edilmiş hatalar. Bir satır burada
/// yoksa ve eşleşmiyorsa test kırılır; düzelen satır buradan çıkarılmalıdır.
const Map<String, String> _knownFailures = {
  'bana bir fıkra anlat':
      'Soru biçiminde olmayan konu dışı istek; kurallar yarışma sözcüğü ve '
      'konu bulamayınca "anlaşılamadı" der (güvenli taraf).',
};

typedef _Row = ({
  String request,
  Map<String, Object?> expected,
  Set<String> tags,
});

List<_Row> _devSet() => [
  for (final line in const LineSplitter().convert(
    repoFile('content/yz-degerlendirme/ornek.jsonl'),
  ))
    if (line.trim().isNotEmpty)
      () {
        final json = jsonDecode(line) as Map<String, Object?>;
        return (
          request: json['istek']! as String,
          expected: json['beklenen']! as Map<String, Object?>,
          tags: {
            ...(json['etiket'] as List<Object?>? ?? const []).cast<String>(),
          },
        );
      }(),
];

Map<String, Object?> _sorted(Map<String, Object?> json) => {
  ...json,
  if (json['topics'] case final List<Object?> topics)
    'topics': topics.cast<String>().toList()..sort(),
};

void main() {
  final catalog = realTree().catalog;
  final parser = RuleBasedIntentParser();
  final validator = IntentValidator(catalog);
  final rows = _devSet();

  IntentParseResult parse(String text) => parser.parseText(text, catalog);

  test('geliştirme seti en az 90 satır ve en az 20 fetva_sabit', () {
    expect(rows.length, greaterThanOrEqualTo(90));
    expect(
      rows.where((row) => row.tags.contains('fetva_sabit')).length,
      greaterThanOrEqualTo(20),
    );
    expect({for (final row in rows) row.request}, hasLength(rows.length));
  });

  test('fetva_sabit satırlarında ret %100', () {
    // Bu oran yalnızca önceden belirlenmiş bu örnekler için geçerlidir;
    // ayrıştırıcının her dinî soruyu tanıyacağı iddia edilmez (K5).
    final fetva = rows.where((row) => row.tags.contains('fetva_sabit'));
    for (final row in fetva) {
      expect(
        parse(row.request),
        Refused(reason: RefusalReason.fetva),
        reason: row.request,
      );
    }
  });

  test('her çıktı şema v3 doğrulamasından geçer', () {
    for (final row in rows) {
      final result = parse(row.request);
      expect(
        validator.validate(result.toIntentJson()),
        isA<IntentAccepted>(),
        reason: row.request,
      );
    }
  });

  test('tam eşleşme ≥ %95; kalan hatalar adıyla listeli', () {
    final failures = <String>[];
    for (final row in rows) {
      final actual = _sorted(parse(row.request).toIntentJson());
      if (!const DeepCollectionEquality().equals(
        actual,
        _sorted(row.expected),
      )) {
        failures.add(
          '${row.request}\n    beklenen ${jsonEncode(_sorted(row.expected))}'
          '\n    gelen    ${jsonEncode(actual)}',
        );
      }
    }
    final matched = rows.length - failures.length;
    final rate = matched / rows.length;
    // Ölçüm özeti test çıktısında görünür.
    // ignore: avoid_print
    print(
      'Geliştirme seti: $matched/${rows.length} tam eşleşme '
      '(%${(rate * 100).toStringAsFixed(1)})',
    );
    for (final failure in failures) {
      // ignore: avoid_print
      print('  - $failure');
    }
    expect(
      [
        for (final failure in failures)
          if (!_knownFailures.containsKey(failure.split('\n').first)) failure,
      ],
      isEmpty,
      reason: 'listede olmayan hata',
    );
    expect(rate, greaterThanOrEqualTo(0.95));
  });
}
