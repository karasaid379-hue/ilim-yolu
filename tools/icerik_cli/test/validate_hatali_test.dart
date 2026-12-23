import 'package:icerik_cli/icerik_cli.dart';
import 'package:test/test.dart';

import 'support.dart';

/// (örnek dosyalar, beklenen kod, satır, mesajda geçmesi gereken Türkçe parça)
const _cases = <(List<String>, String, int, String)>[
  (['01_yaml_girinti'], 'yaml-sozdizimi', 5, 'girinti'),
  (['02_yinelenen_anahtar'], 'yinelenen-anahtar', 9, 'iki kez'),
  (['03_zorunlu_alan'], 'zorunlu-alan', 2, "'aciklama': zorunlu alan eksik"),
  (['04_fazla_alan'], 'fazla-alan', 14, "'fazladan': tanımlanmayan alan"),
  (['05_ayni_id_a', '05_ayni_id_b'], 'ayni-id', 2, '05_ayni_id_a.yaml:2'),
  (['06_bilinmeyen_konu'], 'bilinmeyen-konu', 3, 'konu ağacında'),
  (['07_id_onek'], 'id-onek', 2, "'namaz-0001' biçiminde"),
  (['08_dogru_aralik'], 'dogru-aralik', 8, '2 şık var'),
  (['09_bes_sik'], 'oge-sayisi', 7, 'en fazla 4 öğe'),
  (['10_ayni_sik'], 'yinelenen-oge', 7, "yinelenen öğe 'Kukla A'"),
  (['11_gecersiz_seviye'], 'gecersiz-deger', 4, "geçersiz değer 'bebek'"),
  (['12_hadis_alani_yok'], 'hadis-alani', 2, "'hadis' alanı zorunlu"),
  (['13_derece_eksik'], 'zorunlu-alan', 12, "'hadis.derece'"),
  (['14_onay_eksik'], 'onay-eksik', 2, "'onaylayan' dolu olmalı"),
  (['15_onayli_zayif'], 'onayli-hadis-derecesi', 15, 'sahih veya hasen'),
  (['16_bozuk_tarih'], 'tarih', 21, 'geçerli bir tarih değil'),
  (['17_min_seviye'], 'min-seviye', 4, "'fidan' seviyesi"),
  (['18_dogrulanacak'], 'dogrulanacak-notu', 17, "'hadis.tercume_kaynagi'"),
];

void main() {
  test('en az on hatalı örnek var', () {
    expect(_cases.length, 18);
  });

  for (final (files, code, line, text) in _cases) {
    test('${files.first}: $code, satır $line', () {
      final validator = validateFixtures([
        for (final file in files) 'hatali/$file.yaml',
      ]);
      final errors = validator.diagnostics.where((d) => d.isError).toList();
      final matching = errors.where((d) => d.code == code).toList();

      expect(matching, isNotEmpty, reason: '$errors');
      final first = matching.first;
      expect(first.line, line, reason: '$first');
      expect(first.message, contains(text));
      expect(
        first.toString(),
        matches(RegExp('^${files.last}\\.yaml:$line:\\d+: HATA \\[$code\\] ')),
      );
      // Her örnek tek bir şeyi bozar; başka türde hata üretmemeli.
      expect(errors.map((d) => d.code).toSet(), {code}, reason: '$errors');
    });
  }

  test('hatalı kayıt geçerli sorular arasına girmez', () {
    for (final (files, _, _, _) in _cases) {
      final validator = validateFixtures([
        for (final file in files) 'hatali/$file.yaml',
      ]);
      // Yinelenen kimlikte ilk kayıt geçerlidir, ikincisi değil.
      expect(
        validator.questions,
        hasLength(files.length - 1),
        reason: files.first,
      );
    }
  });

  test('onaylı soruda onay tarihi de istenir', () {
    final validator = validateFixtures(['hatali/14_onay_eksik.yaml']);
    expect(
      validator.diagnostics.map((d) => d.message),
      contains("onaylı soruda 'onay_tarihi' dolu olmalı"),
    );
  });

  group('DOĞRULANACAK notu', () {
    // Not; kaynak, açıklama, şık ve editör notunda, değişik yazımlarla.
    String source(String status) =>
        '''
- id: namaz-9001
  konu: ilmihal.namaz
  seviye: [filiz]
  zorluk: kolay
  soru: "Kukla soru metni hangisi?"
  siklar: ["Kukla A", "Doğrulanacak şık"]
  dogru: 0
  aciklama: "Kukla metin, doğrulanacak."
  kaynak: [{ eser: "Kukla Eser", bolum: "Kukla", not: "DOĞRULANACAK" }]
  inceleme_notu: "dogrulanacak"
  durum: $status
  yazar: kukla-yazar
  onaylayan: kukla-onay
  onay_tarihi: "2026-01-15"
  surum: 1
''';

    QuestionValidator validate(String status) =>
        QuestionValidator(schema: schema('soru.schema.json'), tree: realTree())
          ..addFile(source(status), 'x.yaml');

    test('onaylı soruda her alanda ve her yazımda hatadır', () {
      final validator = validate('onayli');
      expect(validator.questions, isEmpty);
      expect(
        validator.diagnostics.map(
          (d) => (d.code, d.line, d.message.split(':').first),
        ),
        unorderedEquals([
          ('dogrulanacak-notu', 6, "'siklar[1]'"),
          ('dogrulanacak-notu', 8, "'aciklama'"),
          ('dogrulanacak-notu', 9, "'kaynak[0].not'"),
          ('dogrulanacak-notu', 10, "'inceleme_notu'"),
        ]),
      );
    });

    test('taslak ve inceleme etkilenmez', () {
      for (final status in ['taslak', 'inceleme']) {
        final validator = validate(status);
        expect(validator.diagnostics, isEmpty, reason: status);
        expect(validator.questions, hasLength(1), reason: status);
      }
    });
  });

  group('geçerli örnekler', () {
    test('onaylı sahih ve uydurma eğitimi sorusu hatasız', () {
      final validator = validateFixtures(['gecerli/sorular.yaml']);
      expect(validator.diagnostics, isEmpty);
      expect(validator.questions.map((q) => q.id), [
        'hadis-9001',
        'namaz-9001',
        'hadis-9002',
      ]);
      expect(validator.questions.first.line, 2);
    });

    test('yalnızca uyarı üreten kayıtlar geçerli sayılır', () {
      final validator = validateFixtures(['gecerli/uyarilar.yaml']);
      expect(validator.diagnostics.where((d) => d.isError), isEmpty);
      expect(validator.diagnostics.map((d) => (d.code, d.line)), [
        ('fidan-uzun-soru', 6),
        ('fidan-sik-sayisi', 7),
        ('hepsi-hicbiri', 7),
        // "Hiçbir zaman" uyarı üretmez, "HEPSİ" üretir.
        ('hepsi-hicbiri', 19),
      ]);
      expect(
        validator.diagnostics.every((d) => d.severity == Severity.warning),
        isTrue,
      );
      expect(validator.diagnostics.first.message, contains('şu an 13'));
      expect(validator.questions, hasLength(2));
    });
  });

  group('dosya düzeyi', () {
    QuestionValidator validate(String source) =>
        QuestionValidator(schema: schema('soru.schema.json'), tree: realTree())
          ..addFile(source, 'x.yaml');

    test('yalnızca yorum içeren dosya uyarıdır', () {
      final validator = validate('# boş\n');
      expect(validator.diagnostics.single.code, 'bos-dosya');
      expect(validator.diagnostics.single.isError, isFalse);
    });

    test('kök liste değilse tür hatası', () {
      final validator = validate('id: namaz-9001\n');
      expect(validator.diagnostics.single.code, 'tur');
      expect(validator.diagnostics.single.message, contains('beklenen liste'));
    });

    test('kayıt eşleme değilse tür hatası', () {
      final validator = validate('- kukla\n');
      expect(validator.diagnostics.single.code, 'tur');
      expect(validator.questions, isEmpty);
    });

    test('yanlış türde alanlar çökme yerine hata verir', () {
      final validator = validate(
        '- {id: 5, konu: 6, seviye: fidan, zorluk: [], soru: 7, '
        'siklar: x, dogru: a, aciklama: 1, kaynak: x, durum: 2, '
        'yazar: 3, surum: a}\n',
      );
      expect(validator.diagnostics, isNotEmpty);
      expect(validator.diagnostics.every((d) => d.isError), isTrue);
      expect(validator.questions, isEmpty);
    });
  });
}
