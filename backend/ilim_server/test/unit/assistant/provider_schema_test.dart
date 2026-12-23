import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_registry.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_snapshot.dart';
import 'package:ilim_server/src/assistant/provider/provider_schema.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/paths.dart';

/// B5 görev 10: sağlayıcı yanıt şeması (ADR 0022 §3).
void main() {
  late CatalogSnapshot catalog;
  late Map<String, Object?> source;
  late Map<String, Object?> schema;

  setUpAll(() async {
    final root = await serverRoot();
    catalog = CatalogRegistry.load(
      Directory(p.join(root.path, 'assets', 'katalog')),
    ).current;
    source = jsonDecode(
      File(
        p.join(root.path, '..', '..', 'content', 'schema', 'niyet.schema.json'),
      ).readAsStringSync(),
    ) as Map<String, Object?>;
    schema = buildIntentResponseSchema(catalog);
  });

  Map<String, Object?> prop(Map<String, Object?> s, String key) =>
      (s['properties']! as Map<String, Object?>)[key]! as Map<String, Object?>;

  void collectKeys(Object? node, Set<String> into, {bool inProps = false}) {
    if (node is Map<String, Object?>) {
      for (final entry in node.entries) {
        if (!inProps) into.add(entry.key);
        collectKeys(entry.value, into, inProps: entry.key == 'properties');
      }
    } else if (node is List) {
      for (final item in node) {
        collectKeys(item, into);
      }
    }
  }

  test('yalnız desteklenen şema anahtarları kullanılır', () {
    final keys = <String>{};
    collectKeys(schema, keys);
    expect(keys.difference(kProviderSchemaKeywords), isEmpty);
    expect(keys, isNot(contains('allOf')));
    expect(keys, isNot(contains('multipleOf')));
  });

  test('altı alanın hepsi zorunlu, ek alan yasak', () {
    expect(schema['required'], IntentJsonKeys.all);
    expect(schema['required'], source['required']);
    expect(schema['additionalProperties'], false);
    expect(
      (schema['properties']! as Map).keys,
      unorderedEquals(IntentJsonKeys.all),
    );
  });

  test('anyOf yanında type yok', () {
    void walk(Object? node) {
      if (node is Map<String, Object?>) {
        if (node.containsKey('anyOf')) {
          expect(node.containsKey('type'), isFalse);
        }
        node.values.forEach(walk);
      } else if (node is List) {
        node.forEach(walk);
      }
    }

    walk(schema);
  });

  test('sabit değer listeleri niyet.schema.json ile aynı', () {
    for (final key in ['intent', 'difficulty', 'time_mode', 'refusal_reason']) {
      expect(
        prop(schema, key)['enum'],
        unorderedEquals(prop(source, key)['enum']! as List),
        reason: key,
      );
    }
  });

  test('soru sayısı sınırları şemayla aynı', () {
    final count = prop(schema, 'question_count');
    final src = prop(source, 'question_count');
    expect(count['type'], src['type']);
    expect(count['minimum'], src['minimum']);
    expect(count['maximum'], src['maximum']);
  });

  test('konu dizisi yalnız katalog kimliklerini kabul eder', () {
    final options = (prop(schema, 'topics')['anyOf']! as List)
        .cast<Map<String, Object?>>();
    expect(options.map((o) => o['type']), ['null', 'string', 'array']);
    expect(options[1]['enum'], ['mixed']);
    final array = options[2];
    expect(array['minItems'], 1);
    expect(array['maxItems'], 12);
    final items = array['items']! as Map<String, Object?>;
    expect(items['enum'], unorderedEquals(catalog.allIds));
    final pattern = RegExp(r'^[a-z_]+(\.[a-z_]+)?$');
    for (final id in catalog.allIds) {
      expect(pattern.hasMatch(id), isTrue, reason: id);
    }
  });

  test('şema JSON olarak kodlanabilir ve kararlıdır', () {
    expect(
      jsonEncode(buildIntentResponseSchema(catalog)),
      jsonEncode(schema),
    );
  });
}
