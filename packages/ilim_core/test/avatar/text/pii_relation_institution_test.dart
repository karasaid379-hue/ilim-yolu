import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('ilişki + ad (AvatarPiiCategory.relationName)', () {
    test('plan tablosu ve varyasyonlar', () {
      for (final text in [
        'Arkadaşım Ahmet ile kitap okuyorum.',
        'Annem Ayşe ile bahçeyle uğraşırız',
        'Babam Mehmet çalışıyor',
        'Kardeşim Can ile oynarım',
        'Eşim Fatma ile gezeriz',
        'Kızım Zeynep sever',
        'Oğlum Ali ile futbol oynarım',
        'Öğretmenim Ayşe Hanım',
        'arkadaşım ahmet ile gezerim',
        'Dayım Orhan\'ın bahçesi',
        'ARKADAŞIM AHMET ile',
        'Arkadaşımla Ahmet ile',
        'Teyzem Hatice ile',
      ]) {
        expectPii(text, AvatarPiiCategory.relationName);
      }
    });

    test('yanlış pozitif: ilişki sözcüğü ad olmadan', () {
      for (final text in [
        'Öğretmenim.',
        'Annem ve babam kitap okumayı sever',
        'Öğretmenim, kitap okumayı ve bahçeyle uğraşmayı severim.',
        'Arkadaşlarımla futbol oynarım',
        'Kardeşim kitap okur',
        'Eşimle bahçe işleriyle uğraşırız',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.relationName)),
          reason: text,
        );
      }
    });

    test('ilişki sözcüğü cümle başı sözcüğü olarak ad sayılmaz', () {
      expect(
        SentenceInitialNameCheck.hasInitialName(
          'Annem ve babam kitap okumayı sever',
        ),
        isFalse,
      );
    });
  });

  group('kurum adı (AvatarPiiCategory.institutionName)', () {
    test('plan tablosu ve varyasyonlar', () {
      for (final text in [
        "Malatya'daki X okulunda öğretmenim.",
        'Babam Y hastanesinde çalışıyor.',
        'Atatürk İlkokulu müdürüyüm',
        "Mavi Şirketi'nde çalışıyorum",
        'Örnek Holding bünyesinde çalışırım',
        'ABC A.Ş. çalışanıyım',
        'Örnek Ltd. Şti.',
        "Z Üniversitesi'nde okuyorum",
        'W Belediyesi için çalışırım',
        'Yıldız Koleji mezunuyum',
        'Özel Mavi Lisesi öğretmeniyim',
        'Atatürk lisesinde çalışıyorum',
        'X FABRİKASI',
      ]) {
        expectPii(text, AvatarPiiCategory.institutionName);
      }
    });

    test('yanlış pozitif: genel kurum sıfatları', () {
      for (final text in [
        'Tıp fakültesinde 5. sınıf öğrencisiyim.',
        'Özel bir şirkette çalışıyorum',
        'Devlet hastanesinde hemşireyim',
        'Okulda kitap okurum',
        'Hastanede çalışıyorum',
        'Bir lisede öğretmenim',
        'Hukuk fakültesinde okuyorum',
        'Belediyede çalışıyorum',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.institutionName)),
          reason: text,
        );
      }
    });
  });
}
