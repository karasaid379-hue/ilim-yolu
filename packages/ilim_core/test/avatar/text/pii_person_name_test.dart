import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('ad ve soyad (AvatarPiiCategory.personName)', () {
    test('plan §4.2 tablosu: engellenenler', () {
      for (final text in [
        'Ahmet ile kitap okuyorum.',
        "Ayşe'yi çok severim.",
        'Mehmet kitap okumayı sever.',
        "Malatya'da yaşıyorum.",
      ]) {
        expect(pii(text), isNotEmpty, reason: text);
      }
    });

    test('adı tanıtan ifadeler', () {
      for (final text in [
        'Benim adım Ali',
        'adım Ayşe',
        'ismim Zeynep',
        'Soyadım Yılmaz',
        'lakabım Karaman',
        'ADIM ALİ',
      ]) {
        expectPii(text, AvatarPiiCategory.personName);
      }
      expect(
        pii('Adım ne diyorsun'),
        isNot(contains(AvatarPiiCategory.personName)),
      );
    });

    test('ad + soyad (cümle başı olmayan büyük harf kuralı)', () {
      for (final text in [
        'Ben Ali Yılmaz',
        'Kitap okurum, Zeynep Kaya',
        'Bahçeyle uğraşırım. Sevgilim Merve',
        'Benim ismim Hakan',
      ]) {
        expectPii(text, AvatarPiiCategory.personName);
      }
    });

    test('kesme işaretiyle ek almış özel ad (b kuralı)', () {
      for (final text in [
        "Ben Zeliha'yım",
        "Mehmet'in kitabını okurum",
        "Yarın Selin'le buluşacağım",
        "Kitabı Orhan'a verdim",
      ]) {
        expectPii(text, AvatarPiiCategory.personName);
      }
    });

    test('i/İ ve ı/I büyük/küçük harf varyasyonları', () {
      for (final base in [
        'Ahmet ile kitap okuyorum',
        'İbrahim ile gezerim',
        'Işıl ile oynarım',
      ]) {
        for (final text in caseVariants(base)) {
          expectPii(text, AvatarPiiCategory.personName);
        }
      }
      // Küçük harfle yazılmış yaygın ad.
      expectPii('ahmet ile kitap okuyorum', AvatarPiiCategory.personName);
      expectPii('ibrahim ile gezerim', AvatarPiiCategory.personName);
    });

    test('noktalama, boşluk ve sıfır genişlikli karakterle bölme', () {
      expectPii('Ah\u200Bmet ile kitap okuyorum', AvatarPiiCategory.personName);
      expectPii('A h m e t  ile kitap okuyorum', AvatarPiiCategory.personName);
      expectPii('A.h.m.e.t ile kitap okuyorum', AvatarPiiCategory.personName);
      expectPii('Mehmet,   kitap okumayı sever', AvatarPiiCategory.personName);
    });

    test(
      'yalnızca ad olarak bilinen yaygın adlar cümle başında engellenir',
      () {
        for (final name in [
          'Mehmet',
          'Fatma',
          'Hasan',
          'Zeynep',
          'Mustafa',
          'Elif'.toLowerCase(),
          'Burak',
          'Merve',
        ]) {
          if (kAmbiguousGivenNames.contains(trLower(name))) continue;
          expectPii('$name kitap okur', AvatarPiiCategory.personName);
        }
      },
    );

    test(
      'yanlış pozitif: belirsiz adlar (sıradan sözcük) tek başına geçer',
      () {
        for (final text in [
          'Deniz manzarasını severim',
          'Gül yetiştirmeyi severim',
          'Papatya ve lale toplarım',
          'Yaprak koleksiyonu yaparım',
          'Nur içinde okumayı severim',
          'Bahar yürüyüşlerini severim',
        ]) {
          expect(
            pii(text),
            isNot(contains(AvatarPiiCategory.personName)),
            reason: text,
          );
        }
      },
    );

    test(
      'belirsiz ad + ile / üçüncü tekil fiil / kesme işareti engellenir',
      () {
        expectPii('Deniz ile yüzmeyi severim', AvatarPiiCategory.personName);
        expectPii('Deniz kitap okumayı sever', AvatarPiiCategory.personName);
        expectPii('Gül yüzme yapıyor', AvatarPiiCategory.personName);
        expectPii("Deniz'e bakmayı severim", AvatarPiiCategory.personName);
      },
    );

    test('bilinmeyen büyük harfli cümle başı sözcük: yalnız belirtiyle', () {
      // Belirti yok: geçer.
      expect(pii('Ruveyda'), isEmpty);
      expect(pii('Bahçeyle uğraşırım'), isEmpty);
      // Belirti: ile, kesme işareti, üçüncü tekil fiil.
      expectPii('Ruveyda ile kitap okurum', AvatarPiiCategory.personName);
      expectPii("Ruveyda'yı severim", AvatarPiiCategory.personName);
      expectPii('Ruveyda kitap okumayı sever', AvatarPiiCategory.personName);
      expectPii('Ruveyda kitap okuyor', AvatarPiiCategory.personName);
    });

    test('ek almış ad (Mehmetle, Ayşeyle)', () {
      expectPii('Mehmetle kitap okuruz', AvatarPiiCategory.personName);
      expectPii('Ayşeyle gezeriz', AvatarPiiCategory.personName);
    });
  });
}
