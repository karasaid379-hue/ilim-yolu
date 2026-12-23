import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../../support/paths.dart';

/// B5 görev 14: Rehber tabloları kişisel veri taşımaz (ADR 0024 §6, §7).
void main() {
  late Directory root;

  setUpAll(() async => root = await serverRoot());

  Map<Object?, Object?> model(String name) => loadYaml(
    File(
      p.join(root.path, 'lib', 'src', 'models', '$name.spy.yaml'),
    ).readAsStringSync(),
  ) as Map<Object?, Object?>;

  // Kişisel veri ya da serbest metin çağrıştıran sütun adları.
  final forbidden = RegExp(
    'install|ip|address|text|name|age|birth|profile|account|user|email|'
    'phone|token(?!s)|session|device|location|answer|history',
    caseSensitive: false,
  );

  for (final name in [
    'assistant_daily_usage',
    'assistant_feedback_daily',
    'assistant_spend_watermark',
  ]) {
    group(name, () {
      test('yalnız sunucuda (serverOnly) ve tablolu', () {
        final m = model(name);
        expect(m['serverOnly'], isTrue);
        expect(m['table'], name);
      });

      test('kişisel veri sütunu yok', () {
        final fields = (model(name)['fields']! as Map).keys.cast<String>();
        for (final field in fields) {
          expect(forbidden.hasMatch(field), isFalse, reason: field);
        }
      });

      test('günlük toplam için benzersiz indeks var', () {
        final indexes = model(name)['indexes']! as Map;
        expect(indexes.values.single, containsPair('unique', true));
        final fields = (indexes.values.single as Map)['fields'] as String;
        expect(fields, startsWith('day,'));
      });
    });
  }
}
