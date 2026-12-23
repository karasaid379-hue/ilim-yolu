// A7 içerik kapısı açıkları (ADR 0028). Bütün kayıtlar kukladır.
import 'dart:convert';

import 'package:icerik_cli/icerik_cli.dart';
import 'package:test/test.dart';

import 'support.dart';

Map<String, Object?> _record([Map<String, Object?> changes = const {}]) => {
  'id': 'namaz-9001',
  'konu': 'ilmihal.namaz',
  'seviye': ['yetiskin'],
  'zorluk': 'kolay',
  'soru': 'Kukla kutuda kaç top vardır?',
  'siklar': ['Bir', 'İki'],
  'dogru': 0,
  'aciklama': 'Kukla açıklama metni.',
  'kaynak': [
    {'eser': 'Kukla Eser', 'sayfa': 3},
  ],
  'durum': 'onayli',
  'yazar': 'Kukla Yazar',
  'onaylayan': 'Kukla Onaycı',
  'onay_tarihi': '2026-01-15',
  'surum': 1,
  ...changes,
};

Map<String, Object?> _second([Map<String, Object?> changes = const {}]) =>
    _record({'id': 'namaz-9002', ...changes});

QuestionValidator _validate(List<Map<String, Object?>> records) =>
    QuestionValidator(
        schema: schema('soru.schema.json'),
        tree: realTree(),
        today: DateTime(2026, 6, 10),
      )
      ..addFile(jsonEncode(records), 'x.yaml')
      ..finish();

List<String> _codes(Map<String, Object?> changes) => [
  for (final d in _validate([_record(changes)]).diagnostics) d.code,
];

List<(String, bool)> _found(List<Map<String, Object?>> records) => [
  for (final d in _validate(records).diagnostics) (d.code, d.isError),
];

Future<({int code, String out, String err})> _run(
  Map<String, Object?> changes, {
  String? registry,
}) {
  final root = tempRoot(jsonEncode([_record(changes)]));
  if (registry != null) registryIn(root).writeAsStringSync(registry);
  return runCli(['--root', root.path, 'validate']);
}

String _registry(Map<String, String> changes) {
  final entry = {
    'eser': 'Kukla Eser',
    'yayinevi': 'Kukla Yayın',
    'baski_ceviri': '2. baskı',
    'lisans': 'Kukla Lisans',
    'atif': 'Kukla Atıf',
    ...changes,
  };
  return jsonEncode({
    'surum': 1,
    'kaynaklar': [entry],
  });
}

const List<String> _placeholders = [
  '?',
  '--',
  '??',
  '…',
  'bilinmiyor',
  'BİLİNMİYOR',
  'Yok',
  'belirsiz',
  'eklenecek',
  'sonra eklenecek',
  'sonra yazılacak',
  'TODO',
  'tbd: sor',
  '<ad>',
  'henüz belli değil',
];

/// Bütün künye alanları dolu, hatasız kayıt.
Map<String, Object?> _full() => jsonDecode(
  jsonEncode(
    _record({
      'hadis': {
        'eser': 'Kukla Derleme',
        'numara': '10',
        'numaralandirma': 'kukla',
        'derece': 'sahih',
        'degerlendiren': 'Kukla Kişi',
        'tercume_kaynagi': 'Kukla Tercüme',
      },
      'ayet': {'sure': 'Kukla', 'ayet': '1-5', 'meal_kaynagi': 'Kukla Meal'},
    }),
  ),
) as Map<String, Object?>;

/// Alan listesi kuralların kendisinden gelir.
final List<List<Object>> _guardedFields = [
  ...personFields,
  ...citationNameFields,
  ...citationNumberFields,
  for (final key in sourceFields) ['kaynak', 0, key],
];

Map<String, Object?> _with(List<Object> path, Object? value) {
  final record = _full();
  Object? target = record;
  for (final part in path.take(path.length - 1)) {
    target = part is int
        ? (target! as List<Object?>)[part]
        : (target! as Map<String, Object?>)[part];
  }
  (target! as Map<String, Object?>)[path.last as String] = value;
  return record;
}

void main() {
  group('yer tutucu: onaylı kayıttaki bütün ad ve numara alanları', () {
    test('dolu kayıt hatasız', () {
      expect(_found([_full()]), isEmpty);
    });

    for (final path in _guardedFields) {
      test(path.join('.'), () {
        final values = [
          ..._placeholders,
          if (citationNumberFields.any((f) => f.join() == path.join())) ...[
            '0',
            '00',
          ],
          if (path.last == 'sayfa') ...['0', '-1', 0, -1],
        ];
        for (final value in values) {
          final validator = _validate([_with(path, value)]);
          expect(validator.questions, isEmpty, reason: '$value');
          expect(
            validator.diagnostics.any((d) => d.isError),
            isTrue,
            reason: '$value',
          );
        }
      });
    }

    test('raporlanan örnekler kendi koduyla', () {
      for (final (path, value) in <(List<Object>, String)>[
        (['onaylayan'], '--'),
        (['onaylayan'], 'X 1'),
        (['yazar'], 'yok'),
        (['hadis', 'degerlendiren'], 'bilinmiyor'),
        (['hadis', 'numara'], '0'),
        (['ayet', 'sure'], 'bilinmiyor'),
      ]) {
        expect(
          _validate([_with(path, value)]).diagnostics.map((d) => d.code),
          contains('yer-tutucu'),
          reason: '$path $value',
        );
      }
    });

    test('taslakta istenmez', () {
      expect(
        _codes({'yazar': 'yok', 'onaylayan': 'TODO', 'durum': 'taslak'}),
        isEmpty,
      );
    });

    test('şemadaki her künye alanı listelerde', () {
      final defs =
          (jsonDecode(repoFile('content/schema/soru.schema.json'))
                  as Map<String, Object?>)[r'$defs']!
              as Map<String, Object?>;
      final guarded = {
        for (final path in [...citationNameFields, ...citationNumberFields])
          path.join('.'),
      };
      for (final section in ['hadis', 'ayet']) {
        final properties =
            (defs[section]! as Map<String, Object?>)['properties']!
                as Map<String, Object?>;
        for (final key in properties.keys) {
          // Sabit değer kümesi ve serbest liste.
          if (key == 'derece' || key == 'diger_kaynaklar') continue;
          expect(guarded, contains('$section.$key'));
        }
      }
    });
  });

  group('çelişen cevap', () {
    const sameChoiceError = [('ayni-soru', true)];
    const textError = [('ayni-soru-metni', true)];

    test('aynı metin: şık ve cevap ne olursa olsun hata', () {
      for (final changes in <Map<String, Object?>>[
        {
          'siklar': ['Üç', 'Dört'],
        },
        {
          'soru': '  KUKLA kutuda kaç top vardır  ',
          'siklar': ['Bir', 'Üç'],
          'dogru': 1,
        },
        {
          'soru': 'Kukla kutuda, kaç top vardır?!\u200D',
          'siklar': ['1', '2'],
        },
      ]) {
        expect(
          _found([_record(), _second(changes)]),
          textError,
          reason: '$changes',
        );
      }
      expect(
        _found([
          _record(),
          _second({'dogru': 1}),
        ]),
        sameChoiceError,
      );
    });

    test('gerekçeli istisna kaldırır, gerekçesiz kaldırmaz', () {
      Map<String, Object?> second(String why) => _second({
        'siklar': ['Üç', 'Dört'],
        'benzerlik_istisnasi': [
          {'id': 'namaz-9001', 'gerekce': why},
        ],
      });
      expect(_found([_record(), second('Kukla gerekçe metni.')]), isEmpty);
      expect(
        _found([_record(), second('            ')]),
        contains(('ayni-soru-metni', true)),
      );
    });

    test('farklı metin ve taslak çift hata vermez', () {
      expect(
        _found([
          _record(),
          _second({'soru': 'Mor defter hangi rafta durur?'}),
        ]),
        isEmpty,
      );
      expect(
        _found([
          _record(),
          _second({
            'durum': 'taslak',
            'siklar': ['Üç', 'Dört'],
          }),
        ]),
        [('ayni-soru-metni', false)],
      );
      // Simge farkı anlamı değiştirir.
      expect(
        _found([
          _record({'soru': '3 + 4 kaç eder?'}),
          _second({
            'soru': '3 = 4 kaç eder?',
            'siklar': ['7', '8'],
          }),
        ]).map((d) => d.$1),
        isNot(contains('ayni-soru-metni')),
      );
    });
  });

  group('kaynak kaydında yer tutucu', () {
    for (final value in [..._placeholders, 'DOĞRULANACAK']) {
      test("'$value' doğrulanmamış sayılır", () async {
        final result = await _run({}, registry: _registry({'lisans': value}));
        expect(result.out, contains('[kaynak-dogrulanmamis]'));
      });
    }

    test('meşru değerler reddedilmez', () async {
      for (final value in [
        'Yokuş Yayınları',
        '1',
        'Todoroğlu Basımevi',
        'Belirsizlik Üzerine, 3. baskı',
        'Yazarı bilinmeyen derleme',
      ]) {
        final result = await _run({}, registry: _registry({'atif': value}));
        expect(result.code, exitOk, reason: '$value: ${result.out}');
      }
    });
  });

  group('künye çelişkisi', () {
    Map<String, Object?> source(Map<String, Object?> fields) => {
      'kaynak': [
        {'eser': 'Kukla Eser', 'sayfa': 3, ...fields},
      ],
    };

    test('yayınevi ya da baskı kayıtla çelişirse hata', () async {
      for (final fields in <Map<String, Object?>>[
        {'yayinevi': 'Başka Yayın'},
        {'baski': '99. baskı'},
        {'yayinevi': 'bilinmiyor'},
      ]) {
        final result = await _run(source(fields), registry: _registry({}));
        expect(result.code, exitFailure);
        expect(result.out, contains('[kunye-celiskisi]'), reason: '$fields');
      }
    });

    test('uyan künye, boş alan ve taslak kabul edilir', () async {
      for (final changes in [
        source({'yayinevi': 'KUKLA  yayın', 'baski': '2.baskı'}),
        source({'yayinevi': null}),
        {
          ...source({'baski': '99'}),
          'durum': 'taslak',
        },
      ]) {
        final result = await _run(changes, registry: _registry({}));
        expect(result.code, exitOk, reason: result.out);
      }
    });

    test('yer tutucu sayfa ya da bölüm hata', () {
      for (final fields in <Map<String, Object?>>[
        {'sayfa': 'bilinmiyor'},
        {'sayfa': '<sayfa>'},
        {'sayfa': 3, 'bolum': 'eklenecek'},
        {'sayfa': 3, 'bolum': '?'},
      ]) {
        expect(_codes(source(fields)), [
          'kaynak-yer-tutucu',
        ], reason: '$fields');
      }
    });

    test('yapılmamış iş notu hata, sıradan not değil', () {
      for (final note in [
        'Editör sayfa ekleyecek.',
        'Bölüm eklenecek',
        'Baskı editörce YAZILACAK.',
      ]) {
        expect(_codes(source({'not': note})), ['kaynak-notu'], reason: note);
      }
      expect(_codes(source({'not': 'Besmele bahsi.'})), isEmpty);
      expect(
        _codes({
          ...source({'not': 'sayfa eklenecek'}),
          'durum': 'taslak',
        }),
        isEmpty,
      );
    });

    test('adlandırılmış bölüm ve sayfa aralığı kabul edilir', () {
      expect(_codes(source({'sayfa': '12-14', 'bolum': 'Yokluk'})), isEmpty);
    });
  });

  group('bozuk metin', () {
    List<String> problems(String text) => [
      for (final problem in textProblems(text)) problem.code,
    ];

    test('yanlış kodlama', () {
      for (final text in [
        'TÃ¼rkÃ§e',
        'Ã‡ay',
        'Ã–ÄŸle',
        'ÅŸu',
        'Ø§Ù„Ø­',
        'Â°',
        'Kur’an â€™',
      ]) {
        expect(problems(text), contains('bozuk-kodlama'), reason: text);
      }
    });

    test('görünmez ve yön denetim karakterleri', () {
      for (final c in [
        0x200B,
        0x202A,
        0x202B,
        0x202C,
        0x202D,
        0x202E,
        0x2066,
        0x2067,
        0x2068,
        0x2069,
      ]) {
        expect(problems('a${String.fromCharCode(c)}b'), [
          'gorunmez-karakter',
        ], reason: c.toRadixString(16));
      }
      expect(problems('a\uFEFFb'), isNotEmpty);
    });

    test('meşru metinde yanlış alarm yok', () {
      for (final text in [
        'Âdem, Âl-i İmrân, Â’mâ, “Âmin”… «Â»',
        'ÂDEM İLE ÎSÂ; Ürün, Ölçü, Çağ, Şûrâ',
        // Arapçada bitişmeyi yöneten ZWNJ ve ZWJ, karışık metinde RLM.
        '\u0645\u06CC\u200C\u0634\u0648\u062F \u0647\u200D \u200F',
        'Ø harfi ve Ångström',
      ]) {
        expect(problems(text), isEmpty, reason: text);
      }
    });

    test('görünmez karakterle ayrışan şıklar aynıdır', () {
      for (final other in ['Masa\u200B', 'Ma\u200Csa', 'Masa\u2060']) {
        expect(
          _codes({
            'siklar': ['Masa', other],
          }),
          contains('yinelenen-oge'),
          reason: other.runes.join(' '),
        );
      }
    });

    test('kaynak kaydındaki bozuk metin de hata', () async {
      for (final (value, code) in [
        ('Yay\uFFFDn', 'bozuk-karakter'),
        ('YayÄ±n', 'bozuk-kodlama'),
        ('Ya\u200Byın', 'gorunmez-karakter'),
        ('\uFE8F', 'arapca-sunum-bicimi'),
      ]) {
        final result = await _run({
          'durum': 'taslak',
        }, registry: _registry({'yayinevi': value}));
        expect(result.code, exitFailure);
        expect(result.out, contains('[$code]'), reason: code);
      }
    });
  });

  group('yapay zekâ adı', () {
    test('önek ve sözcük olarak yakalanır', () {
      for (final name in [
        'Claude3',
        'ClaudeAI',
        "Claude'un",
        'Cla\u200Dude',
        'Geminiden',
        'Copilot+',
        'Llama3',
        'Qwen2',
        'DeepSeekV3',
        'MistralAI',
        'Opus 4',
        'Sonnet',
        'Haiku',
        'Bard',
        'bot',
        'A.I.',
        'a.i',
      ]) {
        expect(isAiName(name), isTrue, reason: name);
      }
    });

    test('gerçek adlara yanlış alarm yok', () {
      for (final name in [
        'Botan Kaya',
        'Ahmet Bardakçı',
        'Aişe Yılmaz',
        'Ali Demir',
        'İpek Ak',
        'A. İ. Yılmaz',
        'A.İ. Yılmaz',
        'A. I. Demir',
        'Opuslu Haşim',
        'Aydın İnal',
        'Gem Sonnur',
      ]) {
        expect(isAiName(name), isFalse, reason: name);
      }
    });
  });

  group('hadis', () {
    test('aktarım ifadesi var, hadis alanı yok: uyarı', () {
      for (final changes in <Map<String, Object?>>[
        {'soru': 'Kukla kişi ne buyurdu acaba?'},
        {'aciklama': 'Kukla açıklama: buyurmuştur denir.'},
        {'aciklama': 'Kukla hadîs-i şerif anılır.'},
      ]) {
        expect(_found([_record(changes)]), [
          ('hadis-ifadesi', false),
        ], reason: '$changes');
      }
    });

    test('hadis alanı varsa, taslaksa ya da "hadise" ise uyarı yok', () {
      expect(
        _codes({
          'soru': 'Kukla kişi ne buyurdu acaba?',
          'hadis': {
            'eser': 'Kukla Derleme',
            'numara': '1',
            'numaralandirma': 'kukla',
            'derece': 'sahih',
            'degerlendiren': 'Kukla Kişi',
            'tercume_kaynagi': 'Kukla Tercüme',
          },
        }),
        isEmpty,
      );
      expect(
        _codes({'soru': 'Kukla kişi ne buyurdu?', 'durum': 'taslak'}),
        isEmpty,
      );
      expect(_codes({'soru': 'Kukla hadise nerede oldu?'}), isEmpty);
    });

    test('uydurma eğitimi fidan ve filizde olamaz', () {
      for (final level in ['fidan', 'filiz']) {
        expect(
          _codes({
            'seviye': [level],
            'etiketler': ['uydurma-egitimi'],
            'durum': 'taslak',
          }),
          contains('uydurma-egitimi-seviye'),
        );
      }
      expect(
        _codes({
          'seviye': ['genc', 'yetiskin'],
          'etiketler': ['uydurma-egitimi'],
        }),
        isEmpty,
      );
    });

    test(
      'uydurma eğitiminde "Yok (…)" tercüme kaynağı kayıt istemez',
      () async {
        Map<String, Object?> changes(
          String translation, {
          String grade = 'mevzu',
          List<String> tags = const ['uydurma-egitimi'],
        }) => {
          'etiketler': tags,
          'hadis': {
            'eser': 'Kukla Derleme',
            'numara': '1',
            'numaralandirma': 'kukla',
            'derece': grade,
            'degerlendiren': 'Kukla Kişi',
            'tercume_kaynagi': translation,
          },
        };
        const none = 'Yok (söz halk biçimiyle verildi)';
        final exempt = await _run(changes(none));
        expect(exempt.code, exitOk, reason: exempt.out);

        for (final other in [
          changes('Kayıtsız Tercüme'),
          changes(none, grade: 'sahih'),
        ]) {
          expect((await _run(other)).out, contains('[kaynak-kayitsiz]'));
        }
        expect(
          (await _run(changes(none, grade: 'sahih', tags: []))).out,
          contains('[kaynak-kayitsiz]'),
        );
      },
    );
  });

  group('istisna kimliği', () {
    Map<String, Object?> exception(String id) => {
      'benzerlik_istisnasi': [
        {'id': id, 'gerekce': 'Kukla gerekçe metni.'},
      ],
    };

    test('bilinmeyen kimlik uyarı', () {
      expect(_found([_record(exception('namaz-9999'))]), [
        ('istisna-kimligi', false),
      ]);
    });

    test('sonraki kayıttaki ya da dosyadaki kimlik bilinir', () {
      final validator = _validate([])
        ..addFile(jsonEncode([_record(exception('namaz-9002'))]), 'a.yaml')
        ..addFile(
          jsonEncode([
            _second({'soru': 'Mor defter hangi rafta durur?'}),
          ]),
          'b.yaml',
        )
        ..finish();
      expect(validator.diagnostics.map((d) => d.code), ['bos-dosya'].skip(1));
    });

    test('validate komutu da bildirir', () async {
      final result = await _run(exception('namaz-9999'));
      expect(result.code, exitOk);
      expect(result.out, contains('[istisna-kimligi]'));
    });
  });
}
