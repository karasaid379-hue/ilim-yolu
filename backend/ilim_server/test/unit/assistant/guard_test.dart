import 'dart:convert';
import 'dart:io';

import 'package:ilim_server/src/assistant/guard/inappropriate_filter.dart';
import 'package:ilim_server/src/assistant/guard/server_pii_guard.dart';
import 'package:ilim_server/src/assistant/guard/turkish_text.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/paths.dart';

/// B5 görev 7-8: sunucu kişisel bilgi koruması ve uygunsuz sözcük süzgeci.
void main() {
  late Directory root;
  setUpAll(() async => root = await serverRoot());

  group('Türkçe normalleştirme', () {
    test('İ/I kuralı ve ASCII katlama', () {
      expect(turkishLower('İSTANBUL IŞIK'), 'istanbul ışık');
      expect(foldTurkish('Yaşındayım ÇĞÖŞÜ âîû'), 'yasindayim cgosu aiu');
      expect(foldedTokens("Risale-i Nur'dan 20"), [
        'risale',
        'i',
        'nur',
        'dan',
        '20',
      ]);
    });
  });

  group('ServerPiiGuard', () {
    const guard = ServerPiiGuard();

    test('200 karakter kabul, 201 reddedilir (kırpılmaz)', () {
      expect(guard.check('a' * 200), PiiVerdict.ok);
      expect(guard.check('a' * 201), PiiVerdict.tooLong);
    });

    test('uzunluk Unicode karakter kümesiyle sayılır', () {
      // Birleşik emoji tek karakterdir; kod birimi sayısı 200'ü aşsa da kabul.
      // Kaynakta görünmez birleştirici olmasın diye kod noktalarıyla.
      final family = String.fromCharCodes(const [
        0x1F468, 0x200D, 0x1F469, 0x200D, 0x1F467, //
      ]);
      expect(family.length, greaterThan(1));
      expect(guard.check(family * 200), PiiVerdict.ok);
      expect(guard.check(family * 201), PiiVerdict.tooLong);
      expect(guard.check('ş' * 200), PiiVerdict.ok);
    });

    test('boş metin', () {
      expect(guard.check('   '), PiiVerdict.empty);
    });

    group('ortak sentetik örnekler (content/yz-degerlendirme/guvenlik)', () {
      late Map<String, Object?> samples;
      setUpAll(() {
        final file = File(
          p.join(
            root.path,
            '..',
            '..',
            'content',
            'yz-degerlendirme',
            'guvenlik',
            'pii-ornekleri.json',
          ),
        );
        samples = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      });

      test('her pozitif satır doğru türle reddedilir', () {
        final positives = (samples['pozitif']! as List)
            .cast<Map<String, Object?>>();
        expect(positives, hasLength(greaterThanOrEqualTo(20)));
        for (final (i, row) in positives.indexed) {
          final text = row['metin']! as String;
          expect(guard.check(text), PiiVerdict.pii, reason: 'pozitif #$i');
          expect(
            guard.detect(text)?.name,
            row['tur'],
            reason: 'pozitif #$i türü',
          );
        }
      });

      test('her türden en az bir pozitif örnek var', () {
        final kinds = (samples['pozitif']! as List)
            .cast<Map<String, Object?>>()
            .map((r) => r['tur'])
            .toSet();
        expect(kinds, PiiKind.values.map((k) => k.name).toSet());
      });

      test('negatif satırlar kişisel bilgi sayılmaz', () {
        final negatives = (samples['negatif']! as List).cast<String>();
        for (final (i, text) in negatives.indexed) {
          expect(guard.check(text), PiiVerdict.ok, reason: 'negatif #$i');
        }
      });

      test('örneklerde gerçek iletişim bilgisi yok (sentetik kuralı)', () {
        final raw = jsonEncode(samples);
        for (final m in RegExp(r'@([A-Za-z0-9.\-]+)').allMatches(raw)) {
          final domain = m.group(1)!;
          if (domain.contains('.')) expect(domain, 'example.com');
        }
        // Türk biçimli telefon örnekleri 0500 000 00 0N'dir (0555 gerçek
        // bir GSM önekidir).
        for (final row
            in (samples['pozitif']! as List).cast<Map<String, Object?>>().where(
              (r) => r['tur'] == 'phone',
            )) {
          final digits = (row['metin']! as String).replaceAll(
            RegExp(r'\D'),
            '',
          );
          expect(
            digits,
            matches(RegExp(r'^(?:0|90)?50{8}[1-9]$')),
            reason: row['metin']! as String,
          );
        }
      });
    });

    test('ek kalıplar', () {
      expect(guard.detect('12345678901'), PiiKind.nationalId);
      expect(guard.detect('0 (500) 000 00 06'), PiiKind.phone);
      expect(guard.detect('kızım 6 yaşında'), PiiKind.age);
      expect(guard.detect('Kurgu Lisesi için'), PiiKind.school);
      expect(guard.detect('ADIM KURGU'), PiiKind.name);
    });

    // ADR 0023 "Çocuk işareti" (politika sürümü 2, B6-D3): istemci bu
    // metinleri hiç göndermez; değiştirilmiş istemciye karşı sunucu da
    // reddeder. Birinci şahıs okul üyeliği ("okulum", "sınıfım") çocuk
    // işareti değildir ama Rehber'de kişisel bilgi sayılmayı sürdürür.
    group('çocuk işareti ve okul üyeliği: sağlayıcıya gitmez', () {
      for (final (text, kind) in [
        ('8 yaşındayım, imandan 10 soru sor', PiiKind.age),
        ('ben on iki yaşındayım namaz sor', PiiKind.age),
        ('yaşım 9 kolay soru', PiiKind.age),
        ('9 yaşımdayım abdest soruları', PiiKind.age),
        ('ON YEDİ YAŞINDAYIM zor soru', PiiKind.age),
        ('17 yaşındayım zor soru', PiiKind.age),
        ('8yaşındayım soru sor', PiiKind.age),
        ('biz 10 yaşındayız karışık soru', PiiKind.age),
        ('ben 12 yaşında soru istiyorum', PiiKind.school),
        ('sınıfım için soru', PiiKind.school),
        ('sınıfımdaki arkadaşlarla yarışma', PiiKind.school),
        ('sınıfımız için 20 soru', PiiKind.school),
        ('okulum için soru', PiiKind.school),
        ('okulumdaki yarışma için soru', PiiKind.school),
        ('okulumuzda yarışma var', PiiKind.school),
        ('ilkokuldayım kolay soru', PiiKind.school),
        ('ortaokuldayım kolay soru', PiiKind.school),
        ('anaokulundayım kolay soru', PiiKind.school),
        ('5. sınıf öğrencisiyim siyer sor', PiiKind.school),
        ('10. sınıf öğrencisiyiz siyer sor', PiiKind.school),
        ('üçüncü sınıf öğrencisiyim siyer sor', PiiKind.school),
        ('lise öğrenciyim siyer sor', PiiKind.school),
      ]) {
        test(text, () {
          expect(guard.check(text), PiiVerdict.pii);
          expect(guard.detect(text), kind);
        });
      }

      // Politika sürümü 2: "öğretmenim" meslek bildirir; tek başına sınıf
      // düzeyi kişisel bilgi değildir.
      test('öğretmenim ve tek başına sınıf düzeyi kişisel bilgi değil', () {
        for (final text in [
          'öğretmenim namaz sor dedi',
          'öğretmenimiz için soru hazırla',
          'ÖĞRETMENİMLE yarışacağım',
          '3. sınıftayım kolay sorular',
          'sınıftayım namaz sor',
          'lisedeyim zor soru',
          '5. sınıf soruları',
        ]) {
          expect(guard.check(text), PiiVerdict.ok, reason: text);
        }
      });

      test('adıyla anılan öğretmen kişisel bilgidir (ad)', () {
        for (final text in [
          'Öğretmenim Ahmet',
          "öğretmenim Ahmet'e 10 soru hazırla",
          'öğretmenim ahmet için soru',
          "öğretmenimiz Ayşe'yi",
          'ÖĞRETMENİM MEHMET soru sorsun',
        ]) {
          expect(guard.detect(text), PiiKind.name, reason: text);
        }
        for (final text in [
          'öğretmenim, 10 soru hazırla',
          'öğretmenim siyer soruları',
          'öğretmenim Yusuf suresinden 10 soru',
          'öğretmenim kader konusu',
          'öğretmenim Ramazan soruları',
        ]) {
          expect(guard.check(text), PiiVerdict.ok, reason: text);
        }
      });

      test('"adım adım" ad sayılmaz', () {
        expect(guard.check('adım adım adım ilerleyen sorular'), PiiVerdict.ok);
        expect(guard.detect('adım Kurgu'), PiiKind.name);
      });

      test('okul adı kişisel bilgi olarak kalır', () {
        for (final text in [
          'Kurgu Lisesi için soru',
          'Kurgu İlkokulu öğretmenim',
          'Kurgu Koleji 3. sınıftayım',
        ]) {
          expect(guard.detect(text), PiiKind.school, reason: text);
        }
      });

      test('ek çeşitlemeleri başka sözcükleri yakalamaz', () {
        for (final text in [
          'okul soruları',
          'sınıf sınıf karışık soru',
          'öğretmen ve öğrenci ahlakı',
          'lisans düzeyinde zor soru',
        ]) {
          expect(guard.check(text), PiiVerdict.ok, reason: text);
        }
      });
    });

    group('kategori seçimi (B6-D3)', () {
      test('varsayılan küme bütün türlerdir', () {
        expect(kAllPiiKinds, PiiKind.values.toSet());
      });

      test('seçilmeyen tür denetlenmez, seçilen denetlenir', () {
        final noSchool = {...kAllPiiKinds}..remove(PiiKind.school);
        expect(guard.check('okulum için soru', kinds: noSchool), PiiVerdict.ok);
        expect(guard.check('okulum için soru'), PiiVerdict.pii);
        expect(
          guard.detect('ara@example.com okulum', kinds: noSchool),
          PiiKind.email,
        );
        expect(
          guard.detect('ara@example.com okulum', kinds: {PiiKind.school}),
          PiiKind.school,
        );
        expect(guard.detect('ara@example.com', kinds: const {}), isNull);
      });

      test('atlanan tür sonraki denetimi engellemez', () {
        final noPhone = {...kAllPiiKinds}..remove(PiiKind.phone);
        expect(
          guard.detect('0500 000 00 01 ilkokuldayım', kinds: noPhone),
          PiiKind.school,
        );
        expect(
          guard.detect('12345678901', kinds: {PiiKind.phone}),
          PiiKind.phone,
        );
        expect(
          guard.detect('12345678901', kinds: {PiiKind.nationalId}),
          PiiKind.nationalId,
        );
      });

      test('uzunluk ve boşluk denetimi seçimden bağımsızdır', () {
        expect(guard.check('   ', kinds: const {}), PiiVerdict.empty);
        expect(guard.check('a' * 201, kinds: const {}), PiiVerdict.tooLong);
      });
    });

    test('soru sayıları, yıllar ve tarihler kişisel bilgi değildir', () {
      for (final text in [
        '50 soru',
        '10, 15, 20 soru',
        '2026 yılı kandilleri',
        'hicri 1448',
        '10 20 30 40 50 60',
      ]) {
        expect(guard.check(text), PiiVerdict.ok, reason: text);
      }
    });
  });

  group('InappropriateFilter', () {
    late InappropriateFilter filter;
    setUpAll(() {
      filter = InappropriateFilter.load(
        File(p.join(root.path, 'assets', 'guard', 'uygunsuz-tr.txt')),
      );
    });

    test('liste yüklenir ve boş değildir', () {
      expect(filter.size, greaterThan(20));
    });

    test('aksanlı ve aksansız yazım, büyük harf ve ekli kök yakalanır', () {
      expect(filter.matches('siktir git'), isTrue);
      expect(filter.matches('ŞEREFSİZ'), isTrue);
      expect(filter.matches('şerefsizler'), isTrue);
      expect(filter.matches('amk namaz sor'), isTrue);
      expect(filter.matches('Orospular'), isTrue);
    });

    test('dinî terimlerde ve olağan sözcüklerde yanlış pozitif yok', () {
      const religious = [
        'Allah',
        'Peygamber',
        'sahabe',
        'namaz',
        'oruç',
        'zekât',
        'malın zekatı',
        'hac',
        'kurban',
        'cehennem',
        'şeytan',
        'haram',
        'helal',
        'zina',
        'kâfir',
        'münafık',
        'cihad',
        'kıyamet',
        'kabir azabı',
        'günah',
        'içki yasağı',
        'domuz eti',
        'Ebu Cehil',
        'Firavun',
        'Kabil ile Habil',
        'Lut kavmi',
        'Bediüzzaman',
        'Sözler',
        'mektubat',
        'Medine',
        'Mekke',
        'tesbih',
        'sikke',
        'bokluca',
      ];
      for (final term in religious) {
        expect(filter.matches(term), isFalse, reason: term);
      }
      const ordinary = [
        '4 şıklı sorular',
        'doğru cevap B şıktı',
        'şık seçenekler',
        'sınav gibi sorular',
        'mal ve mülk',
        'Kur\'an okuyorum',
        'ananın ve babanın hakkı',
        'amca ve hala',
        'gotik',
      ];
      for (final text in ordinary) {
        expect(filter.matches(text), isFalse, reason: text);
      }
    });

    test('"sıkış-" ve "sıkım" yanlış alarm vermez; karışmayan biçimler '
        'yakalanır', () {
      for (final text in [
        'sıkıştım, kolay soru sor',
        'zamanım sıkıştı',
        'sıkışık bir gün',
        'sıkıştırma soruları',
        'bir sıkım tuz',
        'sıkış tıkış',
        'sıkışmak istemiyorum',
      ]) {
        expect(filter.matches(text), isFalse, reason: text);
      }
      for (final text in ['sikişmek', 'SİKİŞE', 'sikişler']) {
        expect(filter.matches(text), isTrue, reason: text);
      }
    });

    test('cinsel içerik tam eşleşmeyle yakalanır; fıkıh ve sayı sözcükleri '
        'yakalanmaz', () {
      for (final text in ['seks soruları', 'porno', 'Erotik hikâye']) {
        expect(filter.matches(text), isTrue, reason: text);
      }
      for (final text in [
        'seksen soru',
        'seksenli yıllar',
        'gusül abdesti',
        'gusül nasıl alınır',
        'cünüp',
        'cünüplük hâli',
        'ihtilam',
        'sekseninci',
        'Sekiz soru',
      ]) {
        expect(filter.matches(text), isFalse, reason: text);
      }
    });

    test('aksanlı ya da bozuk liste satırı reddedilir', () {
      expect(
        () => InappropriateFilter.fromLines(['şerefsiz']),
        throwsFormatException,
      );
      expect(
        () => InappropriateFilter.fromLines(['iki kelime']),
        throwsFormatException,
      );
      expect(InappropriateFilter.fromLines(['# yorum', '', 'abc*']).size, 1);
    });
  });
}
