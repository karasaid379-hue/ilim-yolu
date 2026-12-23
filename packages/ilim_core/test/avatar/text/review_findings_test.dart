/// B6 kod incelemesi bulguları: çocuk işareti, köken ve cinsiyet beyanı,
/// öğretmen adı ve konu adları. Bütün kişiler ve metinler kurgusaldır.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  group('çocuk işareti: okul düzeyi ve okula gitme', () {
    for (final text in [
      'Ortaokul öğrencisiyim',
      'İlkokul öğrencisiyim',
      'İLKOKUL ÖĞRENCİSİYİM',
      'Ortaokul öğrencisiyiz',
      'Anaokulu öğrencisiyim',
      'Ortaokul son sınıf öğrencisiyim',
      'Ortaokulda okuyorum',
      'İlkokulda okuyorum',
      'Hâlâ ortaokulda okuyorum, kitap severim.',
      'İlkokula gidiyorum',
      'Ortaokula gidiyorum',
      'Anaokuluna gidiyorum',
      'Ben anaokuluna gidiyorum, resim yaparım.',
      '5. sınıfa gidiyorum',
      'Beşinci sınıfa gidiyorum',
      '5 sınıfa gidiyoruz',
      '4. sınıfta okuyorum',
      'dördüncü sınıfta okuyorum',
      'On birinci sınıfta okuyorum',
      '8. sınıfa daha yeni gidiyorum',
    ]) {
      test('işaret: "$text"', () {
        expect(hasAvatarChildSignal(text), isTrue, reason: text);
      });
    }

    for (final text in [
      'Öğretmenim.',
      '3. sınıftayım',
      'Lisedeyim.',
      'Lise öğrencisiyim',
      'lise öğrencisiyim, siyer sor',
      'Üniversitede 3. sınıfta okuyorum',
      'Tıp fakültesinde 5. sınıfa gidiyorum',
      'Yüksek lisansta 2. sınıfta okuyorum',
      'Üniversitede okuyorum, 3. sınıfa gidiyorum.',
      'Oğlum ortaokulda okuyor',
      'Kızım 5. sınıfa gidiyor',
      'Kızım ilkokula gidiyor, ben kitap okurum.',
      'Ortaokulda öğretmenlik yapıyorum',
      'İlkokulda okutuyorum',
      'Ortaokulda kitap okuyorum dersi veriyorum',
      '5. sınıfta okutuyorum',
      'İlkokul öğretmenliği öğrencisiyim',
      'İlkokul seviyesinde sorular',
      '13. sınıfta okuyorum',
    ]) {
      test('işaret değil: "$text"', () {
        expect(hasAvatarChildSignal(text), isFalse, reason: text);
      });
    }
  });

  group('etnik köken beyanı', () {
    for (final text in [
      'Kürt biriyim',
      'Ben Kürt biriyim, kitap okurum.',
      'Arap biriyiz',
      'Çingeneyim',
      'Ben Çingeneyim',
      'Çingene biriyim',
      'Çingene bir aşçıyım',
      'Hemşinliyim',
      'Süryaniyim',
      'Ezidiyim',
      'Rumum',
      'Ben Lazım',
      "Laz'ım",
      'Laz bir öğretmenim',
      'Ben Romanım',
      'Roman biriyim',
      'Kürdüm',
      'Ben Kürdüm, bahçe severim.',
      "Kurd'um",
      'Kürtüm',
    ]) {
      test('hassas: "$text"', () {
        expect(
          findSensitiveCategories(text),
          contains(AvatarSensitiveCategory.ethnicity),
          reason: text,
        );
      });
    }

    for (final text in [
      'Kendi atölyemi kurdum',
      'Küçük bir dernek kurdum, kitap okurum.',
      'Ben kurdum bu bahçeyi',
      'Roman okurum, roman yazarım.',
      'En sevdiğim şey romanım',
      'Bana kitap lazım',
      'Bahçe için toprak lazım',
      'Rumuz kullanmam, kitap okurum.',
      'Arapça öğreniyorum',
    ]) {
      test('köken beyanı değil: "$text"', () {
        expect(findSensitiveCategories(text), isEmpty, reason: text);
        expect(stripSensitive(text).text, normalizeAvatarText(text));
      });
    }
  });

  group('cinsiyet beyanı', () {
    for (final text in [
      'Ben kadın bir aşçıyım',
      'Ben erkek bir hemşireyim',
      'Bayan öğretmenim',
      'Bay öğretmenim, kitap okurum.',
      'Kadın aşçıyım',
      'Kadın biriyim',
      'Kadın bir insanım',
      'Kız öğrenciyim',
    ]) {
      test('hassas: "$text"', () {
        expect(
          findSensitiveCategories(text),
          contains(AvatarSensitiveCategory.gender),
          reason: text,
        );
      });
    }

    test('yalnız cinsiyet sözcüğü çıkarılır', () {
      expect(stripSensitive('Ben kadın bir aşçıyım').text, 'Ben bir aşçıyım');
      expect(stripSensitive('Bayan öğretmenim').text, 'öğretmenim');
    });

    for (final text in [
      // Meslek adı ("kadın kuaförü"): müşteri kitlesini anlatır, yazanın
      // cinsiyetini değil. İyelik ekli tamlama "-ü-yüm" ile ayrılır.
      'Kadın kuaförüyüm',
      'Erkek berberiyim',
      'Erkek terzisiyim',
      'Kadın bir öğretmenim var',
      'Kadın hakları üzerine kitap okurum',
      'Erkek kardeşimle bahçede uğraşırım',
    ]) {
      test('cinsiyet beyanı değil: "$text"', () {
        expect(
          findSensitiveCategories(text),
          isNot(contains(AvatarSensitiveCategory.gender)),
          reason: text,
        );
      });
    }
  });

  group('"öğretmenim" sonrası konu adları', () {
    for (final text in [
      'Öğretmenim Fatiha suresinden 10 soru',
      'Öğretmenim ali imran suresinden 10 soru',
      'öğretmenim bilal habeşi soruları',
      'Öğretmenim Bilal Habeşi soruları hazırla',
      'öğretmenim Yasin suresi',
      'öğretmenim Hatice hayatı',
    ]) {
      test('ad değil: "$text"', () {
        expect(TeacherName.appearsIn(text), isFalse, reason: text);
      });
    }

    for (final text in [
      'Öğretmenim Ahmet',
      'Öğretmenim Ahmet 10 soru hazırla',
      'Öğretmenim Ahmet sürekli soru sorar',
      'Öğretmenim Ahmet konuşmayı sever',
      'Öğretmenim Ahmet için sorular hazırla',
      'Öğretmenim Ahmet siyer soruları hazırla',
      "öğretmenim Ayşe'ye siyer soruları",
      "öğretmenim Ayşe'ye sorular hazırla",
      'Öğretmenim Ahmet Bey hakkında konuşalım',
      "Öğretmenim Ahmet'e sorular hazırla",
      'öğretmenim ahmete sorular hazırla',
    ]) {
      test('ad: "$text"', () {
        expect(TeacherName.appearsIn(text), isTrue, reason: text);
      });
    }
  });

  test('dinî olmayan ad konu sözcüğüyle de öğretmen adıdır', () {
    for (final text in [
      'Öğretmenim Ahmet hakkında konuşalım',
      'Öğretmenim Mehmet konusu',
    ]) {
      expect(TeacherName.appearsIn(text), isTrue, reason: text);
    }
  });
}
