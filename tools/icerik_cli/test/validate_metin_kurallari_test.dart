// Boş metin, aynı görünen şık, uzun soru ve yinelenen soru kuralları.
import 'dart:convert';

import 'package:icerik_cli/icerik_cli.dart';
import 'package:test/test.dart';

import 'support.dart';

/// Geçerli, onaylı bir kukla kayıt (dinî bilgi içermez).
Map<String, Object?> _record([Map<String, Object?> changes = const {}]) => {
  'id': 'namaz-9001',
  'konu': 'ilmihal.namaz',
  'seviye': ['yetiskin'],
  'zorluk': 'kolay',
  'soru': 'Kukla soru metni hangisi?',
  'siklar': ['Kukla A', 'Kukla B'],
  'dogru': 0,
  'aciklama': 'Kukla açıklama metni.',
  'kaynak': [
    {'eser': 'Kukla Eser', 'bolum': 'Kukla Bölüm'},
  ],
  'durum': 'onayli',
  'yazar': 'kukla-yazar',
  'onaylayan': 'kukla-onay',
  'onay_tarihi': '2026-01-15',
  'surum': 1,
  ...changes,
};

/// Kayıtları doğrular; JSON geçerli YAML'dır.
QuestionValidator _validate(List<Map<String, Object?>> records) =>
    QuestionValidator(schema: schema('soru.schema.json'), tree: realTree())
      ..addFile(jsonEncode(records), 'x.yaml');

/// `'alan'` kısmı ayıklanmış bulgular.
List<(String, String)> _found(QuestionValidator validator) => [
  for (final d in validator.diagnostics) (d.code, d.message.split(':').first),
];

void main() {
  test('kukla kayıt temel hâliyle hatasız', () {
    expect(_validate([_record()]).diagnostics, isEmpty);
  });

  group('boş metin', () {
    test('onaylı soruda her zorunlu alan hatadır', () {
      final validator = _validate([
        _record({
          'konu': 'kuran_hadis.hadis',
          'id': 'hadis-9001',
          'soru': '        ',
          'siklar': ['Kukla A', '   '],
          'aciklama': '            ',
          'kaynak': [
            {'eser': '   '},
          ],
          'hadis': {
            'eser': '',
            'numara': '',
            'numaralandirma': ' ',
            'derece': 'sahih',
            'degerlendiren': '',
            'tercume_kaynagi': '',
          },
          'ayet': {'sure': '', 'ayet': ' ', 'meal_kaynagi': ''},
          'yazar': '   ',
          'onaylayan': '  ',
        }),
      ]);

      expect(validator.questions, isEmpty);
      expect(
        _found(validator),
        unorderedEquals([
          for (final field in [
            'soru',
            'siklar[1]',
            'aciklama',
            'kaynak[0].eser',
            'hadis.eser',
            'hadis.numara',
            'hadis.numaralandirma',
            'hadis.degerlendiren',
            'hadis.tercume_kaynagi',
            'ayet.sure',
            'ayet.ayet',
            'ayet.meal_kaynagi',
            'yazar',
            'onaylayan',
          ])
            ('bos-alan', "'$field'"),
        ]),
      );
    });

    test('taslakta da hatadır; boş onaylayan taslakta serbest', () {
      final validator = _validate([
        _record({'durum': 'taslak', 'yazar': '   ', 'onaylayan': '  '}),
      ]);

      expect(_found(validator), [('bos-alan', "'yazar'")]);
    });

    test('şemanın zaten bildirdiği alan ikinci kez bildirilmez', () {
      final validator = _validate([
        _record({'onaylayan': ''}),
      ]);

      expect(validator.diagnostics.map((d) => d.code), ['uzunluk']);
    });
  });

  group('sade açıklama', () {
    test('boşluktan ibaretse hatadır', () {
      final validator = _validate([
        _record({'aciklama_sade': '    '}),
      ]);

      expect(_found(validator), [('bos-alan', "'aciklama_sade'")]);
      expect(validator.questions, isEmpty);
    });

    test('yazılmamışsa ya da doluysa serbest', () {
      for (final value in [null, 'Kukla sade metin.']) {
        expect(
          _validate([
            _record({'aciklama_sade': value}),
          ]).diagnostics,
          isEmpty,
          reason: '$value',
        );
      }
    });
  });

  group('künye yer tutucusu', () {
    Map<String, Object?> hadith(
      Map<String, Object?> hadis, [
      Map<String, Object?> ayet = const {},
    ]) => _record({
      'konu': 'kuran_hadis.hadis',
      'id': 'hadis-9001',
      'hadis': {
        'eser': 'Kukla Derleme',
        'numara': '1',
        'numaralandirma': 'kukla',
        'derece': 'sahih',
        'degerlendiren': 'Kukla Kişi',
        'tercume_kaynagi': 'Kukla Tercüme',
        ...hadis,
      },
      'ayet': {
        'sure': 'Kukla',
        'ayet': '1-5',
        'meal_kaynagi': 'Kukla Meal',
        ...ayet,
      },
    });

    test('dolu künye hatasız', () {
      expect(_validate([hadith({})]).diagnostics, isEmpty);
    });

    for (final placeholder in ['-', '?', '--', 'x']) {
      test("'$placeholder' her künye alanında hatadır", () {
        final validator = _validate([
          hadith(
            {
              for (final key in [
                'eser',
                'numara',
                'numaralandirma',
                'degerlendiren',
                'tercume_kaynagi',
              ])
                key: placeholder,
            },
            {
              for (final key in ['sure', 'ayet', 'meal_kaynagi'])
                key: placeholder,
            },
          ),
        ]);

        expect(validator.questions, isEmpty);
        expect(
          _found(validator),
          unorderedEquals([
            for (final field in [
              'hadis.eser',
              'hadis.numara',
              'hadis.numaralandirma',
              'hadis.degerlendiren',
              'hadis.tercume_kaynagi',
              'ayet.sure',
              'ayet.ayet',
              'ayet.meal_kaynagi',
            ])
              ('kunye-eksik', "'$field'"),
          ]),
        );
      });
    }
  });

  group('aynı görünen şık', () {
    for (final (name, choices) in [
      ('sondaki boşluk', ['Kukla A', 'Kukla A ']),
      ('iç boşluk', ['Kukla A', 'Kukla  A']),
      ('harf büyüklüğü', ['Kukla', 'kukla']),
      ('Türkçe büyük harf', ['IŞIK', 'ışık']),
    ]) {
      test('$name farkı yinelemedir', () {
        final validator = _validate([
          _record({'siklar': choices}),
        ]);

        expect(_found(validator), [('yinelenen-oge', "'siklar[1]'")]);
        expect(validator.questions, isEmpty);
      });
    }

    test('birebir aynı şık bir kez bildirilir', () {
      final validator = _validate([
        _record({
          'siklar': ['Kukla A', 'Kukla A'],
        }),
      ]);

      expect(validator.diagnostics.map((d) => d.code), ['yinelenen-oge']);
    });

    test('noktalı ve noktasız i farklı şıktır', () {
      final validator = _validate([
        _record({
          'siklar': ['ılık', 'ilik'],
        }),
      ]);

      expect(validator.diagnostics, isEmpty);
    });
  });

  group('uzun soru', () {
    String words(int count) => List.filled(count, 'kukla').join(' ');

    test('filiz sorusu 20 sözcüğü aşınca uyarılır', () {
      final validator = _validate([
        _record({
          'seviye': ['filiz'],
          'soru': words(21),
        }),
      ]);

      expect(validator.diagnostics.single.code, 'filiz-uzun-soru');
      expect(validator.diagnostics.single.severity, Severity.warning);
      expect(validator.diagnostics.single.message, contains('şu an 21'));
      expect(validator.questions, hasLength(1));
    });

    test('20 sözcük ya da filiz olmayan seviye uyarılmaz', () {
      for (final changes in [
        {
          'seviye': ['filiz'],
          'soru': words(20),
        },
        {'soru': words(25)},
      ]) {
        expect(
          _validate([_record(changes)]).diagnostics,
          isEmpty,
          reason: '$changes',
        );
      }
    });
  });

  group('yinelenen soru', () {
    Map<String, Object?> second([Map<String, Object?> changes = const {}]) =>
        _record({'id': 'namaz-9002', ...changes});

    test('iki onaylı soru aynı metin ve şıklarla olamaz', () {
      final validator = _validate([
        _record(),
        second({
          'soru': ' KUKLA soru  metni hangisi? ',
          // Sıra farklı, içerik aynı.
          'siklar': ['kukla b', 'Kukla A'],
          'dogru': 1,
        }),
      ]);

      final error = validator.diagnostics.single;
      expect((error.code, error.isError), ('ayni-soru', true));
      expect(error.message, contains('x.yaml:1'));
      expect(validator.questions.map((q) => q.id), ['namaz-9001']);
    });

    test('dosyalar arasında da yakalanır', () {
      final validator = _validate([_record()])
        ..addFile(jsonEncode([second()]), 'y.yaml');

      expect(validator.diagnostics.single.code, 'ayni-soru');
      expect(validator.diagnostics.single.file, 'y.yaml');
    });

    test('taslak kopya uyarıdır, paketlemeyi durdurmaz', () {
      final validator = _validate([
        _record(),
        second({'durum': 'taslak'}),
      ]);

      final warning = validator.diagnostics.single;
      expect((warning.code, warning.isError), ('ayni-soru', false));
      expect(validator.questions, hasLength(2));
    });

    test('biri taslaksa aynı metin farklı şıklarla uyarıdır', () {
      final validator = _validate([
        _record(),
        second({
          'siklar': ['Kukla C', 'Kukla D'],
          'durum': 'taslak',
        }),
      ]);

      final warning = validator.diagnostics.single;
      expect((warning.code, warning.isError), ('ayni-soru-metni', false));
      expect(validator.questions, hasLength(2));
    });

    test('geri çekilen soru sayılmaz', () {
      for (final records in [
        [
          _record({'durum': 'geri_cekildi'}),
          second(),
        ],
        [
          _record(),
          second({'durum': 'geri_cekildi'}),
        ],
      ]) {
        expect(_validate(records).diagnostics, isEmpty);
      }
    });
  });
}
