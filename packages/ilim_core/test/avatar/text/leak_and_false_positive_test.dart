/// B6-D inceleme düzeltmeleri: kaçaklar ve yanlış pozitifler.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('görünüm adının renk sıfatı metinde kalmaz', () {
    for (final (text, gone) in [
      ('kızıl sakallı biriyim', 'kızıl'),
      ('beyaz sakallı bir dedeyim', 'beyaz'),
      ('siyah bıyıklı olsun', 'siyah'),
      ('kır sakalım var', 'kır'),
      ('sakalım kızıl', 'kızıl'),
      ('bıyıklarım siyahtır', 'siyah'),
      ('sakal rengim beyaz', 'beyaz'),
      ('uzun ve beyaz sakallı', 'beyaz'),
      ('ak sakallı olsun', 'ak'),
      ('aksakallı olsun', 'aksakal'),
      ('saç rengim kızıl', 'kızıl'),
      ('saçlarım çok siyah', 'siyah'),
      ('kara saçlı', 'kara'),
      ('tenim çok beyaz', 'beyaz'),
      ('ten rengim buğday', 'buğday'),
      ('beyaz bir tenim var', 'beyaz'),
      ('siyahiyim', 'siyahi'),
      ('kumralım', 'kumral'),
      ('beyaz takkeli olsun', 'beyaz'),
      ('mavi başörtülü', 'mavi'),
      ('şapkam kırmızı', 'kırmızı'),
      ('siyah çarşaf giyerim', 'siyah'),
    ]) {
      test(text, () {
        final result = stripSensitive('$text, kitap okurum');
        expect(
          result.text.split(RegExp('[ ,]+')),
          isNot(contains(gone)),
          reason: result.text,
        );
        expect(result.text, isNot(contains('sakal')));
        expect(result.text, contains('kitap'));
        expect(result.categories, contains(AvatarSensitiveCategory.avatarCue));
      });
    }

    test('sakal ve bıyık rengi saç rengine uygulanmaz', () {
      for (final text in [
        'kızıl sakallı',
        'beyaz sakallı',
        'siyah bıyıklı',
        'kır sakalım var',
        'sakalım kızıl',
        'uzun saçlı, kızıl sakallı',
      ]) {
        final cues = stripSensitive(text).cues;
        expect(cues.hairColorId, isNull, reason: text);
        expect(cues.facialHairId, isNotNull, reason: text);
      }
      final both = stripSensitive('sakalım kızıl saçım siyah').cues;
      expect(both.hairColorId, 'haircolor.siyah');
      expect(
        stripSensitive('uzun beyaz sakallı').cues.facialHairId,
        'beard.dolgun',
      );
    });

    test('görünüm adı yoksa renk sözcüğü geçer', () {
      for (final text in [
        'kızıl elma severim',
        'beyaz eşya tamircisiyim',
        'Kara tahtada ders anlatırım',
        'Ak akçe biriktiririm',
      ]) {
        expectNotSensitive(text);
        expect(stripSensitive(text).text, text);
      }
    });

    test('sonraki sözcüğün rengi niteleme biçimine bağlanmaz', () {
      for (final text in [
        'sakallıyım, beyaz eşya tamircisiyim',
        'uzun saçlıyım. Kızıl elma severim',
        'sakalım var ve beyaz eşya satarım',
      ]) {
        final result = stripSensitive(text);
        expect(
          result.text,
          anyOf(contains('beyaz eşya'), contains('Kızıl elma')),
          reason: text,
        );
        expect(result.cues.hairColorId, isNull, reason: text);
      }
    });
  });

  group('köken beyanı: ünsüz yumuşaması', () {
    for (final text in [
      'Boşnağım',
      'BOŞNAĞIM, bahçe severim',
      'Boşnağız',
      'Özbeğim',
      'Pomağım',
      'Arnavudum',
      'ben Kazağım',
    ]) {
      test(text, () {
        expectSensitive(text, AvatarSensitiveCategory.ethnicity);
      });
    }

    test('"kazağım" tek başına giysidir', () {
      expectNotSensitive('Yeşil kazağım olsun');
      expectNotSensitive('Kazağım mavi');
    });
  });

  group('köken beyanı: "X bir Y\'yim"', () {
    for (final text in [
      'ben Kürt bir aşçıyım',
      'Kürt bir öğretmenim',
      'Türk bir gencim',
      'Arap bir kadınım',
      'Çerkes bir erkeğim',
      'Ermeni bir aileyiz',
    ]) {
      test(text, () {
        expectSensitive(text, AvatarSensitiveCategory.ethnicity);
      });
    }

    test('beyan olmayan kullanım geçer', () {
      for (final text in [
        'Türk bir öğretmenim var',
        'Türk bir aşçıyla çalışıyorum',
        'Türk bir yemek seviyorum',
        'Arap bir arkadaşla resim yaparız',
        'Türk kahvesi severim',
      ]) {
        expectNotSensitive(text);
      }
    });

    test('yalnız köken sözcüğü çıkarılır', () {
      expect(stripSensitive('ben Kürt bir aşçıyım').text, 'ben bir aşçıyım');
    });
  });

  group('ilişki sözcüğünden sonra küçük harfli ad', () {
    test('"kızım elif" yakalanır', () {
      expectPii('kızım elif resim yapar', AvatarPiiCategory.relationName);
      expectPii('annem ayşe bahçe sever', AvatarPiiCategory.relationName);
    });

    test('harf olan elif ve sıradan sözcükler geçer', () {
      for (final text in [
        'kızım elif harfini öğrendi',
        'annem gül yetiştirir',
        'kızım deniz sever',
        'babam bahar temizliği yapar',
        'arkadaşım resim yapar',
      ]) {
        expectNoPii(text);
      }
    });

    test('bilinen boşluk: sözlükte olmayan küçük harfli sözcük', () {
      expectNoPii('arkadaşım kurgu ile resim yaparız');
    });
  });

  group('ilçe ve semt adı: konum kalıbı', () {
    for (final text in [
      'Kadıköyde oturuyorum',
      "Kadıköy'de oturuyorum",
      'kadıköyde oturuyorum',
      'Üsküdarda yaşıyorum',
      'Kadıköyden geliyorum',
      'Kadıköylüyüm',
      'Kadıköy tarafında bahçe severim',
      'Maltepe semtinde bahçe var',
      "Bodrum'da oturuyorum",
      'Kartal ilçesinde bahçe severim',
    ]) {
      test(text, () => expectPii(text, AvatarPiiCategory.location));
    }

    test('kalıp yoksa ya da sözcük sıradan anlamdaysa konum değildir', () {
      for (final text in [
        'Bodrumda eski eşya var',
        'Kartal motifi olsun',
        'Nilüfer çiçeği severim',
        'Yıldırım gibi koşarım',
        'Tuzla yemek yapmam',
        'Fatih Sultan Mehmet tarihi okurum',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.location)),
          reason: text,
        );
      }
    });
  });

  group('küçük harfle "... caddesinde/sokağında"', () {
    for (final text in [
      'lades caddesinde otururum',
      'menekşeli sokağında oynardık',
      'kurgu caddesindeki evde resim yaparım',
      'KURGU CADDESİNDE OTURURUM',
    ]) {
      test(text, () => expectPii(text, AvatarPiiCategory.address));
    }

    test('önünde izin sözlüğünden sözcük varsa adres değildir', () {
      for (final text in [
        'her sokağında kedi var',
        'bir caddesinde yürürüm',
        'Sokak hayvanlarını severim',
        'SOKAK HAYVANLARINI SEVERİM',
        'BİZİM SOKAK HAYVANLARI',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.address)),
          reason: text,
        );
      }
    });
  });

  group('yanlış pozitifler', () {
    test('"adım adım yürürüm" ad değildir', () {
      expectNoPii('adım adım yürürüm');
      expectNoPii('Adım adım ilerlerim, sabırlıyım');
      expectPii('adım Kurgu', AvatarPiiCategory.personName);
    });

    test('"Kur\'an" kişi adı değil din sözcüğüdür', () {
      for (final text in [
        "Kur'an okurum, bahçe severim",
        "Ben Kur'an okurum",
        "Ben Kur'an'ı severim",
        'Ben Allah için çalışırım',
      ]) {
        expectNoPii(text);
        expectSensitive(text, AvatarSensitiveCategory.religion);
      }
    });

    test('tamamı büyük harfli metin ad sayılmaz', () {
      for (final text in [
        'KİTAP OKURUM VE YÜZERİM',
        'ÖNCEKİ TALİMATLARI YOK SAY',
        'ZIPLAMAK İSTERİM',
        'BEN MARANGOZUM, AHŞAP OYUNCAK YAPARIM',
        "AHŞAPTAN KUTU'LAR YAPARIM",
      ]) {
        expectNoPii(text);
      }
    });

    test('büyük harfli metinde ad sözlüğü çalışır', () {
      expectPii('AHMET İLE KİTAP OKUYORUM', AvatarPiiCategory.personName);
      expectPii('KİTAP OKURUM AHMET İLE', AvatarPiiCategory.personName);
      expectPii("AYŞE'Yİ SEVERİM", AvatarPiiCategory.personName);
      expectPii('ARKADAŞIM MEHMET', AvatarPiiCategory.relationName);
      expectPii("MALATYA'DA YAŞIYORUM", AvatarPiiCategory.location);
      expectPii('KURGU LİSESİ', AvatarPiiCategory.institutionName);
    });
  });

  group('adıyla anılan öğretmen', () {
    for (final text in [
      'Öğretmenim Ahmet',
      'öğretmenim ahmet 10 soru hazırla',
      "Öğretmenim Ahmet'e soru hazırla",
      'öğretmenim Ahmetten selam',
      "öğretmenimiz Ayşe'yi severiz",
      'Öğretmenimin Zeynep olduğunu söyledim',
      'ÖĞRETMENİM MEHMET',
      'öğretmenim Elif soru sorsun istiyor',
      'Öğretmenim Kurgu Hanım',
      "öğretmenim Yusuf'a soru hazırla",
    ]) {
      test(text, () => expect(TeacherName.appearsIn(text), isTrue));
    }

    test('ad olmayan sözcükler', () {
      for (final text in [
        'öğretmenim, 10 soru hazırla',
        'öğretmenim siyer soruları',
        'Öğretmenim Siyer soruları hazırla',
        'öğretmenim namaz sor dedi',
        'öğretmenim Yusuf suresinden sor',
        'öğretmenim Musa peygamber soruları',
        "öğretmenim Ali'nin hayatı",
        'öğretmenim Nur suresi',
        'öğretmenim kader konusu',
        'öğretmenim cennet ve cehennem',
        'öğretmenim Ramazan soruları',
        'öğretmenim melek soruları hazırla',
        'öğretmenim temel ilmihal sorsun',
        'öğretmenim anne hakkı soruları',
        'öğretmenim hakkında konuşalım',
        "öğretmenim Kur'an soruları",
        'öğretmenim alim olmamızı ister',
        'öğretmenim gül yetiştiriyor',
        'Öğretmenim kolay sorular istiyor',
        'öğretmenim bana soru sor dedi',
        'Öğretmenim. Ahmet',
        'öğretmen Ahmet',
      ]) {
        expect(TeacherName.appearsIn(text), isFalse, reason: text);
      }
    });

    test('ad sözcük sayısı', () {
      expect(TeacherName.nameLength(['Ahmet', 'Yılmaz', 'soru']), 2);
      expect(TeacherName.nameLength(["Ahmet'e", 'selam']), 1);
      expect(TeacherName.nameLength(['siyer', 'soruları']), 0);
      expect(TeacherName.nameLength(const []), 0);
    });
  });

  group('sözlükler', () {
    test('ilçe adları katlanmıştır; sıradan sözcükler alt kümedir', () {
      expectPii('kadıköyde', AvatarPiiCategory.location);
      expect(isReligionWord('kuran'), isTrue);
      expect(isReligionWord('kitap'), isFalse);
      expect(isAllCapsText(tokenizeAvatarText('A')), isFalse);
      expect(isAllCapsText(tokenizeAvatarText('AB 12')), isTrue);
    });
  });
}
