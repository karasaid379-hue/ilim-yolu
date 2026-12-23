import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:test/test.dart';

/// İstemci temizleyicisi (ADR 0023 §3). Bütün veriler sentetiktir.
void main() {
  final scrubber = PiiScrubber(
    profileNames: ['Ali', 'Ayşe Nur', 'İrem'],
    catalogTerms: ['Namaz', 'Oruç', 'Risale-i Nur', 'İman', 'kıble'],
  );

  String clean(String text) {
    final outcome = scrubber.scrub(text);
    expect(outcome, isA<ScrubClean>(), reason: text);
    return (outcome as ScrubClean).text;
  }

  ScrubBlockReason blocked(String text) {
    final outcome = scrubber.scrub(text);
    expect(outcome, isA<ScrubBlocked>(), reason: text);
    return (outcome as ScrubBlocked).reason;
  }

  group('dokunulmayan komutlar', () {
    for (final text in [
      'ilmihalden 20 kolay soru',
      'namazdan 20 soru',
      'Bana namazdan 20 soru sor',
      'oruç hakkında 10 30 50 soru',
      'karışık zor sınav, süresiz',
    ]) {
      test(text, () => expect(clean(text), text));
    }
  });

  group('profil adları ekleriyle ve büyük/küçük harfle silinir', () {
    test('ek ve kesme işareti', () {
      expect(clean("Ali'nin için namazdan 20 soru"), 'için namazdan 20 soru');
      expect(clean('ALİ için oruçtan soru'), 'için oruçtan soru');
      expect(clean('ali ile ireme 10 soru hazırla'), 'ile 10 soru hazırla');
      expect(clean("İrem'e oruç sor"), 'oruç sor');
      expect(clean('ayşeye 10 soru'), '10 soru');
    });

    test('silinen sözcük sayısı', () {
      final outcome = scrubber.scrub('Ali ve Ayşe için soru') as ScrubClean;
      expect(outcome.text, 've için soru');
      expect(outcome.removedWords, 2);
    });

    test('adın başka sözcüğün parçası olduğu durum silinmez', () {
      expect(clean('alimler hakkında soru'), 'alimler hakkında soru');
      expect(clean('alim kimdir soru'), 'alim kimdir soru');
      expect(clean('iremit soru'), 'iremit soru');
    });
  });

  group('adım, yaş ve sınıf ifadeleri silinir', () {
    test('adım …', () {
      expect(clean('Benim adım Mehmet, namazdan soru'), 'namazdan soru');
      expect(clean('ismim Zeynep oruç sor'), 'oruç sor');
    });

    // 18 altı birinci şahıs yaş çocuk işaretidir (aşağıda); 18 ve üstü ile
    // üçüncü şahıs yaş silinir, kalan metin gider.
    test('yaş', () {
      expect(clean('25 yaşındayım, kolay soru'), 'kolay soru');
      expect(clean('otuz iki yaşındayım namaz sor'), 'namaz sor');
      expect(clean('yaşım 40 kolay soru'), 'kolay soru');
      expect(clean('oğlum 8 yaşında, kolay soru'), 'oğlum, kolay soru');
    });

    // Birinci şahıs okul/sınıf ifadesi üniversite bağlamında çocuk işareti
    // değildir; yine silinir.
    test('sınıf ve okul', () {
      expect(
        clean('fakültede 3. sınıfım, abdest sor'),
        'fakültede. abdest sor',
      );
      expect(clean('üçüncü sınıfta zor soru'), 'zor soru');
      expect(clean('Kurgu İlkokulu için soru'), 'için soru');
      expect(
        clean('üniversitedeki okulumda yarışma var'),
        'üniversitedeki yarışma var',
      );
      expect(
        clean('yüksek lisans öğrencisiyim, sınıfımdaki arkadaşlarla yarışma'),
        'yüksek lisans, arkadaşlarla yarışma',
      );
    });
  });

  group('sıradan sözcük kişisel bilgi sanılmaz (2026-12-22)', () {
    test('"adım adım" ad tanıtımı değildir: konu silinmez', () {
      for (final text in [
        'adım adım namaz sorularıyla başla',
        'Adım adım oruç, 10 soru',
        'adım adım ilerleyelim, 20 soru',
      ]) {
        expect(clean(text), text);
      }
      // Ad tanıtımı yine silinir.
      expect(clean('benim adım adım Mehmet, 10 soru'), '10 soru');
      expect(clean('adım adım Mehmet, 10 soru'), '10 soru');
      expect(clean('adım Mehmet, adım adım namaz'), 'adım adım namaz');
      expect(clean('ilk adım Mehmet, 10 soru'), 'ilk, 10 soru');
    });

    test('yaştan sonraki soru sayısı silinmez', () {
      expect(clean('25 yaşındayım 20 soru sor'), '20 soru sor');
      expect(clean('kızım 8 yaşında 10 soru sor'), 'kızım 10 soru sor');
      expect(clean('otuz iki yaşındayım on beş soru'), 'on beş soru');
      // Yaş sonra söylendiyse yine silinir.
      expect(clean('yaşım 40 kolay soru'), 'kolay soru');
      expect(clean('yaşım kırk iki kolay soru'), 'kolay soru');
    });

    test('yıl aralığı telefon değildir', () {
      for (final text in [
        '1877-1960 arası risale soruları',
        '2025/2026 için 20 soru',
        'hicri 1446 - 1447 soruları',
      ]) {
        expect(clean(text), text);
      }
      for (final text in [
        '0212 1990-1995 soru', // ek rakam grubu
        '1234-5678 soru', // yıl değil
        '1995-1990 soru', // azalan
        '1990 1995 soru', // boşlukla ayrılmış
        '12.05.1990 soru', // tam tarih doğum tarihi olabilir
        '1990-1995-2000 soru',
      ]) {
        expect(blocked(text), ScrubBlockReason.personalData, reason: text);
      }
    });
  });

  group('çocuk işareti: çağrı yapılmaz (ADR 0023, 2026-12-20)', () {
    for (final text in [
      // Birinci şahıs yaş, 1–17.
      '8 yaşındayım, imandan 10 soru sor',
      'ben on iki yaşındayım namaz sor',
      'yaşım 9 kolay soru',
      'benim yaşım dokuz, oruç sor',
      '9 yaşımdayım, abdest soruları',
      'on yedi yaşındayım zor soru',
      '17 yaşındayım zor soru',
      'onyedi yaşındayım zor soru',
      '1 yaşındayım',
      'biz 10 yaşındayız, karışık soru',
      '8yaşındayım soru sor',
      // Büyük harf, şapkalı ve Türkçe harf katlama.
      '8 YAŞINDAYIM, imandan soru',
      'ON İKİ YAŞINDAYIM',
      'YAŞIM 9',
      'yaşim 7 kolay soru',
      // Okul düzeyi ve sınıf öğrenciliği (politika sürümü 2).
      'ilkokuldayım, kolay soru',
      'ortaokuldayım, kolay soru',
      'anaokulundayım, kolay soru',
      '3. sınıf öğrencisiyim kolay sorular',
      '5. sınıf öğrencisiyim, siyer sor',
      '10. sınıf öğrencisiyiz, siyer sor',
      'üçüncü sınıf öğrencisiyim, siyer sor',
      'İLKOKULDAYIM, namaz sor',
    ]) {
      test(text, () => expect(blocked(text), ScrubBlockReason.childSignal));
    }

    test('çocuk işareti öteki engellerden önce gelir (not her istekte)', () {
      expect(
        blocked('8 yaşındayım, ali@example.com namaz sor'),
        ScrubBlockReason.childSignal,
      );
      expect(
        blocked('8 yaşındayım ${'a' * 200}'),
        ScrubBlockReason.childSignal,
      );
      // Profil adıyla da (ad katalogla çakışsa bile) işaret önce gelir.
      final s = PiiScrubber(profileNames: ['Nur'], catalogTerms: ['Nur']);
      expect(
        (s.scrub('Nur ile ilkokuldayım') as ScrubBlocked).reason,
        ScrubBlockReason.childSignal,
      );
    });

    test('hasChildSignal ile aynı karar', () {
      expect(hasChildSignal('8 yaşındayım'), isTrue);
      expect(hasChildSignal('18 yaşındayım'), isFalse);
      expect(hasChildSignal(''), isFalse);
      // Biçim karakteriyle bölünmüş yazım da normalleştirilip yakalanır.
      expect(hasChildSignal('8 yaşın\u200Ddayım'), isTrue);
    });
  });

  group('çocuk işareti sayılmaz: bugünkü davranış', () {
    for (final (text, expected) in [
      // 18 ve üstü: yaş silinir, metin gider.
      ('18 yaşındayım, imandan 10 soru sor', 'imandan 10 soru sor'),
      ('on sekiz yaşındayım namaz sor', 'namaz sor'),
      ('25 yaşındayım kolay soru', 'kolay soru'),
      ('yirmi bir yaşındayım kolay soru', 'kolay soru'),
      ('yaşım 30 kolay soru', 'kolay soru'),
      ('25yaşındayım kolay soru', 'kolay soru'),
      // Üçüncü şahıs.
      ('oğlum 8 yaşında, kolay soru', 'oğlum, kolay soru'),
      ('8 yaşındaki çocuk için soru', 'çocuk için soru'),
      ('kızım 3. sınıfta, kolay soru', 'kızım. kolay soru'),
      // Birinci şahıs olmayan seviye istekleri.
      ('3. sınıf için 10 soru', 'için 10 soru'),
      ('ilkokul seviyesinde sorular', 'ilkokul seviyesinde sorular'),
      // Sayısız ifadeler.
      ('yaşım küçük, kolay soru', 'küçük, kolay soru'),
      // Üniversite bağlamında okul/sınıf.
      ('ÜNİVERSİTE 2. sınıftayım, zor soru', 'ÜNİVERSİTE. zor soru'),
      // "öğretmenim" meslek bildirir: işaret değil, silinmez (sürüm 2).
      (
        'fakültede öğretmenimle yarışacağım',
        'fakültede öğretmenimle yarışacağım',
      ),
      ('öğretmenim namaz sor dedi', 'öğretmenim namaz sor dedi'),
      // Adıyla anılan öğretmen: ad silinir, sağlayıcıya gitmez.
      ('öğretmenim Ahmet 10 soru hazırla', 'öğretmenim 10 soru hazırla'),
      ("Öğretmenim Ayşe'ye siyer sor", 'Öğretmenim siyer sor'),
      ('öğretmenimiz mehmet yılmaz namaz sor', 'öğretmenimiz namaz sor'),
      ('öğretmenim, 10 soru hazırla', 'öğretmenim, 10 soru hazırla'),
      ('öğretmenim siyer soruları', 'öğretmenim siyer soruları'),
      ('öğretmenimiz için soru hazırla', 'öğretmenimiz için soru hazırla'),
      ('ÖĞRETMENİMLE yarışacağım', 'ÖĞRETMENİMLE yarışacağım'),
      // Tek başına sınıf düzeyi ve okul üyeliği işaret değil; yine silinir.
      ('3. sınıftayım kolay sorular', 'kolay sorular'),
      ('sınıftayım, namaz sor', 'namaz sor'),
      ('4. sınıfım, abdest sor', 'abdest sor'),
      ('sınıfımda yarışma var', 'yarışma var'),
      ('SINIFIMDA yarışma', 'yarışma'),
      ('sınıfımız için 20 soru', 'için 20 soru'),
      ('sınıfımdaki arkadaşlarla yarışma', 'arkadaşlarla yarışma'),
      ('okulum için soru', 'için soru'),
      ('okulumda yarışma var', 'yarışma var'),
      ('okulumdaki yarışma için soru', 'yarışma için soru'),
      ('okulumuz için 30 soru', 'için 30 soru'),
      ('lisedeyim zor soru', 'zor soru'),
      ('lise öğrencisiyim, siyer sor', 'lise, siyer sor'),
      // Okul seviyesi olmadan öğrenci sözcüğü.
      ('ilahiyat öğrencisiyim, zor soru', 'ilahiyat, zor soru'),
    ]) {
      test(text, () {
        expect(hasChildSignal(text), isFalse, reason: text);
        expect(clean(text), expected);
      });
    }
  });

  group('kişisel bilgi varsa çağrı yapılmaz', () {
    for (final text in [
      'ali@example.com namaz sor',
      'beni 0500 000 00 01 ara',
      '+90 (500) 000-0002 soru',
      'TC 12345678901 sor',
      'TR12 0006 4000 0011 2345 6789 01',
      '@kullanici_adi soru',
      'www.example.com sor',
      'Kurgu Mahallesi 5. sokak soru',
      'daire: 4 için soru',
      '1234567 sor',
    ]) {
      test(text, () => expect(blocked(text), ScrubBlockReason.personalData));
    }
  });

  group('denetimden önce normalleştirme', () {
    test('sıfır genişlikli boşlukla bölünmüş telefon engellenir', () {
      expect(blocked('beni 0500​000 00 01 ara'), ScrubBlockReason.personalData);
    });

    test('tam genişlikli rakamlı telefon engellenir', () {
      expect(
        blocked(
          '０５００ ０００ ００ '
          '０１ sor',
        ),
        ScrubBlockReason.personalData,
      );
    });

    test('biçim karakteriyle gizlenmiş profil adı da silinir', () {
      final text = clean('A\u200Dli için namazdan 20 soru');
      expect(text, isNot(contains('li ')));
      expect(text, contains('namazdan 20 soru'));
    });

    test('gönderilecek metin normalleştirilmiş metindir', () {
      // "ç" ayrık yazılmış (c + U+0327), sayı tam genişlikli.
      expect(
        clean('oruc\u0327 hakkında \uFF12\uFF10\u200B soru'),
        'oruç hakkında 20 soru',
      );
    });
  });

  group('katalog terimiyle çakışan ad: çağrı yapılmaz', () {
    test('Nur adı ve Risale-i Nur', () {
      expect(blocked("Risale-i Nur'dan soru"), ScrubBlockReason.nameConflict);
    });

    test('çakışan ad metinde yoksa engel yok', () {
      expect(clean('namazdan soru'), 'namazdan soru');
    });
  });

  group('sınırlar', () {
    test('boş ya da yalnız ad', () {
      expect(blocked(''), ScrubBlockReason.empty);
      expect(blocked('   '), ScrubBlockReason.empty);
      expect(blocked('Ali'), ScrubBlockReason.empty);
      expect(blocked('benim adım Mehmet'), ScrubBlockReason.empty);
    });

    test('200 karakter: kırpılmaz, gönderilmez', () {
      expect(clean('a' * 200), 'a' * 200);
      expect(blocked('a' * 201), ScrubBlockReason.tooLong);
      // Birleşik karakterler (harf + birleştirici işaret) tek sayılır.
      final accented = String.fromCharCodes([0x65, 0x0301]);
      expect(scrubber.scrub(accented * 200), isA<ScrubClean>());
      expect(blocked(accented * 201), ScrubBlockReason.tooLong);
      // Harf ya da rakam yoksa gönderilecek bir şey yok.
      final flag = String.fromCharCodes([0x1F1F9, 0x1F1F7]);
      expect(blocked(flag * 3), ScrubBlockReason.empty);
    });

    test('adsız temizleyici', () {
      expect(
        (PiiScrubber().scrub('Ali için soru') as ScrubClean).text,
        'Ali için soru',
      );
    });
  });

  test('forCatalog: katalog adları ve takma adları terimdir', () {
    final catalog = TopicCatalog(
      groups: const [TopicGroup(id: 'risale', name: 'Risale-i Nur', order: 1)],
      topics: const [
        Topic(
          id: 'risale.sozler',
          groupId: 'risale',
          name: 'Sözler',
          order: 1,
          minLevel: AgeLevel.genc,
        ),
      ],
      aliases: const {
        'risale.sozler': ['söz'],
      },
    );
    final s = PiiScrubber.forCatalog(catalog, profileNames: ['Nur', 'Söz']);
    expect(
      (s.scrub('Nur için soru') as ScrubBlocked).reason,
      ScrubBlockReason.nameConflict,
    );
    expect(
      (s.scrub('sözden soru') as ScrubBlocked).reason,
      ScrubBlockReason.nameConflict,
    );
    expect((s.scrub('namazdan soru') as ScrubClean).text, 'namazdan soru');
  });
}
