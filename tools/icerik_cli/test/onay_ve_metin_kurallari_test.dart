// A7 (ADR 0028): kaynak yeri, onay, benzerlik, Arapça/NFC ve kaynak kaydı.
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
  'soru': 'Gökyüzü açık havada hangi renk görünür?',
  'siklar': ['Mavi', 'Yeşil'],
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

QuestionValidator _validate(List<Map<String, Object?>> records) =>
    QuestionValidator(
      schema: schema('soru.schema.json'),
      tree: realTree(),
      today: DateTime(2026, 6, 10, 23, 59),
    )..addFile(jsonEncode(records), 'x.yaml');

List<String> _codes(Map<String, Object?> changes) => [
  for (final d in _validate([_record(changes)]).diagnostics) d.code,
];

void main() {
  group('kaynak yeri', () {
    test('yalnız eser ya da cilt yazılan onaylı soru reddedilir', () {
      for (final source in [
        {'eser': 'Kukla Eser'},
        {'eser': 'Kukla Eser', 'cilt': 1},
        {'eser': 'Kukla Eser', 'bolum': '-'},
      ]) {
        expect(
          _codes({
            'kaynak': [source],
          }),
          ['kaynak-yeri'],
          reason: '$source',
        );
      }
    });

    test('sayfa, bölüm, hadis ya da ayet yeri yeterli', () {
      for (final changes in <Map<String, Object?>>[
        {},
        {
          'kaynak': [
            {'eser': 'Kukla Eser', 'bolum': 'Kukla Bölüm'},
          ],
        },
        {
          'kaynak': [
            {'eser': 'Kukla Eser'},
          ],
          'ayet': {'sure': 'Kukla', 'ayet': '1', 'meal_kaynagi': 'Kukla Meal'},
        },
      ]) {
        expect(_codes(changes), isEmpty, reason: '$changes');
      }
    });

    test('taslakta istenmez', () {
      expect(
        _codes({
          'durum': 'taslak',
          'kaynak': [
            {'eser': 'Kukla Eser'},
          ],
        }),
        isEmpty,
      );
    });
  });

  group('onaylayan', () {
    test('yazarla aynı kişi olamaz (harf ve boşluk farkı sayılmaz)', () {
      for (final approver in ['Kukla Yazar', ' kukla  YAZAR ', 'Kuklayazar']) {
        expect(_codes({'onaylayan': approver}), ['onaylayan-yazar']);
      }
    });

    test('yapay zekâ olamaz', () {
      for (final name in [
        'Claude',
        'claude-taslak',
        'ChatGPT',
        'GPT-5',
        'OpenAI',
        'Gemini',
        'Yapay Zekâ',
        'yapay zeka asistanı',
        'AI denetçi',
      ]) {
        expect(_codes({'onaylayan': name}), [
          'onaylayan-yapay-zeka',
        ], reason: name);
      }
    });

    test('adında benzer harfler geçen insan reddedilmez', () {
      for (final name in ['Aişe Kaya', 'Ayla Yazıcı', 'Kayız Demir']) {
        expect(_codes({'onaylayan': name}), isEmpty, reason: name);
      }
    });

    test('gelecekteki onay tarihi reddedilir, bugün kabul edilir', () {
      expect(_codes({'onay_tarihi': '2026-06-11'}), ['onay-tarihi-gelecek']);
      expect(_codes({'onay_tarihi': '2026-06-10'}), isEmpty);
      // Okunamayan tarih şemanın işidir.
      expect(isFutureDate('dün', DateTime(2026)), isFalse);
    });
  });

  group('çok benzer soru', () {
    Map<String, Object?> second([Map<String, Object?> changes = const {}]) =>
        _record({
          'id': 'namaz-9002',
          'soru': 'Açık bir havada gökyüzü ne renk görünür?',
          'siklar': ['Sarı', 'MAVİ'],
          'dogru': 1,
          ...changes,
        });

    test('iki onaylı benzer soru yayını engeller', () {
      final validator = _validate([_record(), second()]);

      final error = validator.diagnostics.single;
      expect((error.code, error.isError), ('cok-benzer-soru', true));
      expect(error.message, contains('namaz-9001'));
      expect(validator.questions.map((q) => q.id), ['namaz-9001']);
    });

    test('biri taslaksa uyarıdır', () {
      final warning = _validate([
        _record(),
        second({'durum': 'taslak'}),
      ]).diagnostics.single;

      expect((warning.code, warning.isError), ('cok-benzer-soru', false));
    });

    test('gerekçeli istisna iki yönden de geçerlidir', () {
      List<Map<String, String>> exception(String id) => [
        {'id': id, 'gerekce': 'Kukla gerekçe: bilerek tekrar.'},
      ];
      for (final records in [
        [
          _record(),
          second({'benzerlik_istisnasi': exception('namaz-9001')}),
        ],
        [
          _record({'benzerlik_istisnasi': exception('namaz-9002')}),
          second(),
        ],
      ]) {
        expect(_validate(records).diagnostics, isEmpty);
      }
    });

    test('gerekçesiz ya da başka soruya yazılan istisna sayılmaz', () {
      expect(
        _validate([
          _record(),
          second({
            'benzerlik_istisnasi': [
              {'id': 'namaz-9001'},
            ],
          }),
        ]).diagnostics.map((d) => d.code),
        containsAll(['zorunlu-alan', 'cok-benzer-soru']),
      );
      expect(
        _validate([
          _record(),
          second({
            'benzerlik_istisnasi': [
              {'id': 'namaz-9009', 'gerekce': 'Kukla gerekçe metni.'},
            ],
          }),
        ]).diagnostics.map((d) => d.code),
        ['cok-benzer-soru'],
      );
    });

    test('cevabı, sayısı ya da konusu farklı soru benzer sayılmaz', () {
      for (final changes in <Map<String, Object?>>[
        {'soru': 'Açık bir havada gökyüzü saat 12 iken ne renk görünür?'},
        {'soru': 'Çimen ilkbaharda ne tür bir koku verir?'},
        {'durum': 'geri_cekildi'},
      ]) {
        expect(
          _validate([_record(), second(changes)]).diagnostics,
          isEmpty,
          reason: '$changes',
        );
      }
    });

    test('çok benzer metin, farklı cevap: onaylıda uyarı', () {
      final warning = _validate([
        _record(),
        second({'dogru': 0}),
      ]).diagnostics.single;

      expect(
        (warning.code, warning.isError),
        ('benzer-soru-farkli-cevap', false),
      );
    });

    test('eşiğin iki yanı', () {
      final base = QuestionSignature('Bir yılda kaç mevsim vardır?', '4');
      final near = QuestionSignature('Bir yılda kaç mevsim bulunur?', '4');
      final far = QuestionSignature(
        'Kırmızı ile sarı karışınca hangi renk olur?',
        'Turuncu',
      );
      final reordered = QuestionSignature(
        'Sarı ile kırmızı karıştırılırsa hangi renk elde edilir?',
        'Turuncu',
      );

      expect(
        base.textSimilarity(near),
        greaterThanOrEqualTo(similarityThreshold),
      );
      expect(base.isNearDuplicateOf(near), isTrue);
      expect(far.textSimilarity(reordered), lessThan(similarityThreshold));
      expect(far.isNearDuplicateOf(reordered), isFalse);
      expect(
        QuestionSignature('', 'a').textSimilarity(QuestionSignature('', 'a')),
        0,
      );
    });
  });

  group('bozuk metin', () {
    List<String> problems(String text) => [
      for (final problem in textProblems(text)) problem.code,
    ];

    test('temiz metinler', () {
      for (final text in [
        'İıĞğŞşÇçÖöÜü âîû',
        // Harekeli Arapça harfler ve tatvil.
        '\u0628\u064E\u0628\u0650\u0651',
        '\u0640\u064E',
        // Meşru bitişikler ve süslü ayraçlar.
        '\uFDF2 \uFDFA \uFDFB \uFDFD \uFD3E\uFD3F',
        // Boşluktan sonraki vakıf işareti.
        '\u0628 \u06D6 \u0628',
        // Görünmeyen birleştirici harf ile hareke arasında.
        '\u0628\u200D\u064E',
      ]) {
        expect(problems(text), isEmpty, reason: text.runes.toList().toString());
      }
    });

    for (final (name, text, code) in [
      ('U+FFFD', 'kukla \uFFFD metin', 'bozuk-karakter'),
      ('sunum biçimi B', '\uFE8F', 'arapca-sunum-bicimi'),
      ('sunum biçimi A', '\uFB50', 'arapca-sunum-bicimi'),
      ('metin içi BOM', 'a\uFEFFb', 'arapca-sunum-bicimi'),
      ('baştaki hareke', '\u064E\u0628', 'sahipsiz-hareke'),
      ('boşluktan sonra hareke', '\u0628 \u064E', 'sahipsiz-hareke'),
      ('Latin harfte hareke', 'a\u064E', 'sahipsiz-hareke'),
      ('baştaki vakıf işareti', '\u06D6', 'sahipsiz-hareke'),
      ('ayrışık İ', 'I\u0307z', 'nfc'),
      ('ayrışık ş', 's\u0327', 'nfc'),
      ('ayrışık hemzeli elif', '\u0627\u0654', 'nfc'),
    ]) {
      test(name, () => expect(problems(text), contains(code)));
    }

    test('işaret sırası: metin yanlış değil, NFC hâli verilir', () {
      // Yapay harf dizisi: be + şedde + üstün (klavye sırası).
      const typed = '\u0628\u0651\u064E';
      const composed = '\u0628\u064E\u0651';
      final validator = _validate([
        _record({
          'siklar': ['Mavi', typed],
        }),
      ]);

      final error = validator.diagnostics.single;
      expect((error.code, error.isError), ('nfc', true));
      expect(
        error.message,
        allOf(
          startsWith("'siklar[1]':"),
          contains('metin yanlış değil'),
          contains('işaretlerin sırasında'),
          contains('kanonik eşdeğer'),
          contains('«$composed»'),
        ),
      );
      expect(textProblems(composed), isEmpty);
    });

    test('ayrışık harf ayrı anlatılır; gerçek bozulma NFC demez', () {
      expect(
        textProblems('s\u0327').single.message,
        allOf(contains('ayrı yazılmasında'), contains('«\u015F»')),
      );
      for (final broken in ['\uFFFD', '\u064E\u0628', '\uFE8F']) {
        expect(
          textProblems(broken).single.message,
          isNot(contains('NFC')),
          reason: broken.runes.toList().toString(),
        );
      }
    });

    test('taslakta da hatadır ve alanı yazar', () {
      final validator = _validate([
        _record({
          'durum': 'taslak',
          'siklar': ['Mavi', 'Ye\uFFFDil'],
        }),
      ]);

      final error = validator.diagnostics.single;
      expect((error.code, error.isError), ('bozuk-karakter', true));
      expect(error.message, startsWith("'siklar[1]':"));
      expect(validator.questions, isEmpty);
    });
  });

  test('sözcük sayımı: yalnız noktalama sayılmaz', () {
    expect(wordCount('3 + 4 kaç eder ?'), 4);
    expect(wordCount("  Kur'an-ı   Kerim … "), 2);
    expect(wordCount('+ - ?'), 0);
  });

  group('kaynak kaydı', () {
    Future<({int code, String out, String err})> run(
      String? registry, {
      Map<String, Object?> changes = const {},
    }) async {
      final root = tempRoot(jsonEncode([_record(changes)]));
      final file = registryIn(root);
      if (registry == null) {
        file.deleteSync();
      } else {
        file.writeAsStringSync(registry);
      }
      return runCli(['--root', root.path, 'validate']);
    }

    String entry(String extra) =>
        'surum: 1\nkaynaklar:\n'
        '  - {eser: "Kukla Eser", yayinevi: "Y", baski_ceviri: "1", '
        'lisans: "L", atif: "A"$extra}\n';

    test('doğrulanmış eser kabul edilir (öteki adıyla da)', () async {
      expect((await run(entry(''))).code, exitOk);
      final alias = await run(
        entry(', diger_adlar: ["Kukla Kitap"]'),
        changes: {
          'kaynak': [
            {'eser': 'Kukla Kitap', 'sayfa': 1},
          ],
        },
      );
      expect(alias.code, exitOk, reason: alias.out);
    });

    test('kayıt yoksa ya da eser kayıtsızsa onaylı soru reddedilir', () async {
      for (final registry in [null, 'surum: 1\nkaynaklar: []\n']) {
        final result = await run(registry);
        expect(result.code, exitFailure);
        expect(result.out, contains('[kaynak-kayitsiz]'));
      }
    });

    test('hadis tercümesi de kayıtlı olmalı', () async {
      final result = await run(
        entry(''),
        changes: {
          'hadis': {
            'eser': 'Kukla Derleme',
            'numara': '1',
            'numaralandirma': 'kukla',
            'derece': 'sahih',
            'degerlendiren': 'Kukla Kişi',
            'tercume_kaynagi': 'Kayıtsız Tercüme',
          },
        },
      );
      expect(result.out, contains("'Kayıtsız Tercüme' kaynak kaydında"));
    });

    test('DOĞRULANACAK alanlı eser onaylıyı engeller, taslağı değil', () async {
      final pending = entry('').replaceFirst('"L"', '"DOĞRULANACAK"');
      final approved = await run(pending);
      expect(approved.code, exitFailure);
      expect(
        approved.out,
        allOf(contains('[kaynak-dogrulanmamis]'), contains('lisans')),
      );
      final draft = await run(pending, changes: {'durum': 'taslak'});
      expect(draft.code, exitOk, reason: draft.out);
    });

    test('bozuk kayıt dosyası hata verir', () async {
      for (final (registry, message) in [
        ('surum: 2\nkaynaklar: []\n', 'surum: 1'),
        ('surum: 1\nkaynaklar: [x]\n', 'nesne olmalı'),
        ('surum: 1\nkaynaklar: [{eser: "A"}]\n', 'alanlar hatalı'),
        (entry(', fazla: 1'), 'alanlar hatalı'),
        (entry(', diger_adlar: ["Kukla Eser"]'), 'iki kez kayıtlı'),
        (entry('').replaceFirst('"Kukla Eser"', '" "'), 'boş olamaz'),
        ('a: [', 'kaynaklar.yaml'),
      ]) {
        final result = await run(registry, changes: {'durum': 'taslak'});
        expect(result.code, exitFailure, reason: registry);
        expect(result.out, contains(message), reason: registry);
      }
    });

    test('gerçek kayıtta hiçbir eser henüz tam doğrulanmadı', () {
      final parsed = parseSourceRegistry(
        repoFile('content/kaynaklar.yaml'),
        'kaynaklar.yaml',
      );
      expect(parsed.diagnostics, isEmpty);
      expect(parsed.registry.entries, isNotEmpty);
      // Gerçek değerler doğrulanınca bu test güncellenir.
      expect(
        parsed.registry.entries.every((e) => e.pendingFields.isNotEmpty),
        isTrue,
      );
      // Bugünkü taslakların adını verdiği her eser kayıtta olmalı; yer tutucu
      // yazılan tercüme kaynakları hariç.
      final missing = {
        for (final question in checkContent(repoRoot).questions)
          for (final name in usedWorks(question))
            if (!name.startsWith('DOĞRULANACAK') &&
                !name.startsWith('Yok (') &&
                parsed.registry.find(name) == null)
              name,
      };
      expect(missing, isEmpty);
    });
  });
}
