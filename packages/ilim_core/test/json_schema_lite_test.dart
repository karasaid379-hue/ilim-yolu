import 'package:ilim_core/json_schema_lite.dart';
import 'package:test/test.dart';

import 'support/repo.dart';

List<String> _keywords(Map<String, Object?> rules, Object? value) => [
  for (final error in JsonSchema(rules).validate(value)) error.keyword,
];

void main() {
  test('gerçek şemalarda desteklenmeyen sözcük yok', () {
    expect(schema('soru.schema.json').unsupported, isEmpty);
    expect(schema('niyet.schema.json').unsupported, isEmpty);
  });

  test('desteklenmeyen sözcük, biçim, tür ve başvuru bildirilir', () {
    final found = JsonSchema({
      'anyOf': <Object?>[],
      'properties': <String, Object?>{
        'a': <String, Object?>{'format': 'email'},
        'b': <String, Object?>{r'$ref': 'https://example.org/x.json'},
        'c': <String, Object?>{r'$ref': r'#/$defs/yok'},
        'd': <String, Object?>{'type': 'tarih'},
        'e': <String, Object?>{
          'items': <Object?>[<String, Object?>{}],
        },
      },
      'allOf': <Object?>[
        <String, Object?>{'dependentRequired': <String, Object?>{}},
      ],
    }).unsupported;
    expect(found, hasLength(7));
    expect(found, contains('#: anyOf'));
    expect(found, contains('#/allOf/0: dependentRequired'));
    expect(found, contains('#/properties/a: format email'));
  });

  test('desteklenen sözcükte yanlış değer türü bildirilir', () {
    final rules = <String, Object?>{
      // jsonDecode "4.0" için double verir; kural sessizce atlanmamalı.
      'maxItems': 4.0,
      'minItems': -1,
      'minLength': '5',
      'maxLength': null,
      'minimum': '0',
      'maximum': <Object?>[],
      'multipleOf': 0,
      'uniqueItems': 'true',
      'pattern': '(',
      'required': 'soru',
      'enum': 'a',
      'properties': <Object?>[],
      r'$defs': 'x',
      'allOf': <String, Object?>{},
      'type': <Object?>[],
    };

    expect(
      JsonSchema(rules).unsupported,
      unorderedEquals([for (final key in rules.keys) '#: $key değeri']),
    );
    expect(
      JsonSchema({
        'required': ['a', 1],
      }).unsupported,
      ['#: required değeri'],
    );
  });

  test('type', () {
    expect(_keywords({'type': 'string'}, 'x'), isEmpty);
    expect(_keywords({'type': 'string'}, 1), ['type']);
    expect(_keywords({'type': 'integer'}, 2.0), isEmpty);
    expect(_keywords({'type': 'integer'}, 2.5), ['type']);
    expect(_keywords({'type': 'number'}, 2.5), isEmpty);
    expect(_keywords({'type': 'boolean'}, 'evet'), ['type']);
    expect(_keywords({'type': 'array'}, const <String, Object?>{}), ['type']);
    expect(_keywords({'type': 'object'}, <Object?>[]), ['type']);
    expect(
      _keywords({
        'type': ['string', 'null'],
      }, null),
      isEmpty,
    );
  });

  test('enum ve const', () {
    const choices = {
      'enum': ['a', null],
    };
    expect(_keywords(choices, null), isEmpty);
    expect(_keywords(choices, 'b'), ['enum']);
    expect(_keywords({'const': null}, null), isEmpty);
    expect(_keywords({'const': null}, 'x'), ['const']);
    expect(_keywords({'const': 'a'}, 'b'), ['const']);
  });

  test('nesne: required, properties, additionalProperties', () {
    const rules = {
      'required': ['a'],
      'properties': <String, Object?>{
        'a': <String, Object?>{'type': 'integer'},
      },
      'additionalProperties': false,
    };
    expect(_keywords(rules, {'a': 1}), isEmpty);
    expect(_keywords(rules, <String, Object?>{}), ['required']);
    expect(_keywords(rules, {'a': 'x'}), ['type']);
    expect(_keywords(rules, {'a': 1, 'b': 2}), ['additionalProperties']);
    expect(
      _keywords(
        {
          'additionalProperties': <String, Object?>{'type': 'string'},
        },
        {'b': 2},
      ),
      ['type'],
    );
    final error = JsonSchema(rules).validate(<String, Object?>{}).single;
    expect(error.path, ['a']);
    expect(error.toString(), "'a': zorunlu alan eksik");
  });

  test('dizi: items, minItems, maxItems, uniqueItems, contains', () {
    expect(_keywords({'minItems': 1}, <Object?>[]), ['minItems']);
    expect(_keywords({'maxItems': 1}, [1, 2]), ['maxItems']);
    expect(
      _keywords(
        {'uniqueItems': true},
        [
          {'a': 1},
          {'a': 1},
        ],
      ),
      ['uniqueItems'],
    );
    expect(
      _keywords(
        {
          'items': <String, Object?>{'type': 'integer'},
        },
        [1, 'x'],
      ),
      ['type'],
    );
    expect(_keywords({'items': false}, [1]), ['false']);
    const contains = {
      'contains': <String, Object?>{'const': 'x'},
    };
    expect(_keywords(contains, ['x', 'y']), isEmpty);
    expect(_keywords(contains, ['y']), ['contains']);
  });

  test('uzunluk kod noktasıyla ölçülür', () {
    // Her biri iki UTF-16 birimi olan üç kod noktası.
    const three = '\u{1D400}\u{1D401}\u{1D402}';
    expect(three.length, 6);
    expect(_keywords({'maxLength': 3}, three), isEmpty);
    expect(_keywords({'maxLength': 2}, three), ['maxLength']);
    expect(_keywords({'minLength': 3}, three), isEmpty);
    expect(_keywords({'minLength': 4}, three), ['minLength']);
  });

  test('pattern ve format', () {
    expect(_keywords({'pattern': '^a+'}, 'aab'), isEmpty);
    expect(_keywords({'pattern': '^a+\$'}, 'aab'), ['pattern']);
    const date = {'format': 'date'};
    expect(_keywords(date, '2028-02-29'), isEmpty);
    expect(_keywords(date, '2026-02-29'), ['format']);
    expect(_keywords(date, '2026-13-01'), ['format']);
    expect(_keywords(date, '13.12.2026'), ['format']);
    const uri = {'format': 'uri'};
    expect(_keywords(uri, 'https://example.org/a'), isEmpty);
    expect(_keywords(uri, 'kukla adres'), ['format']);
    // Biçim yalnızca metne uygulanır.
    expect(_keywords(date, null), isEmpty);
  });

  test('sayı: minimum, maximum, multipleOf', () {
    const rules = {'minimum': 10, 'maximum': 50, 'multipleOf': 5};
    expect(_keywords(rules, 25), isEmpty);
    expect(_keywords(rules, 12), ['multipleOf']);
    expect(_keywords(rules, 5), ['minimum']);
    expect(_keywords(rules, 55), ['maximum']);
  });

  test(r'allOf, if/then/else, not ve $ref', () {
    const rules = {
      r'$defs': <String, Object?>{
        'sayi': <String, Object?>{'type': 'integer'},
      },
      'allOf': <Object?>[
        <String, Object?>{r'$ref': r'#/$defs/sayi'},
      ],
      'if': <String, Object?>{'const': 1},
      'then': <String, Object?>{'minimum': 2},
      'else': <String, Object?>{'maximum': 0},
      'not': <String, Object?>{'const': -1},
    };
    expect(_keywords(rules, 0), isEmpty);
    expect(_keywords(rules, 1), ['minimum']);
    expect(_keywords(rules, 5), ['maximum']);
    expect(_keywords(rules, -1), ['not']);
    expect(_keywords(rules, 'x'), ['type']);
    expect(JsonSchema(rules).unsupported, isEmpty);
  });

  test('iç içe yol alan adı olarak yazılır', () {
    final error =
        JsonSchema({
          'items': <String, Object?>{
            'properties': <String, Object?>{
              'siklar': <String, Object?>{
                'items': <String, Object?>{'type': 'string'},
              },
            },
          },
        }).validate([
          {
            'siklar': ['a', 2],
          },
        ]).single;
    expect(error.path, [0, 'siklar', 1]);
    expect(error.field, '[0].siklar[1]');
  });
}
