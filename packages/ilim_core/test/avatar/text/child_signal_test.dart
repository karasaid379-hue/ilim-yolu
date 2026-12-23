import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  test('politika sürümü 2', () {
    expect(kChildSignalPolicyVersion, 2);
  });

  group('çocuk işareti var (plan §2.2 tablosu)', () {
    test('yaş ifadeleri', () {
      for (final text in [
        '12 yaşındayım',
        '4 yaşındayım',
        '17 yaşındayım',
        '17 yaşındayım, kitap okurum',
        'Ben 9 yaşındayım',
        'on iki yaşındayım',
        'On İki Yaşındayım',
        'yedi yaşındayım',
        'on yedi yaşındayım',
        '12 yaşındayız',
        '12 yaşımdayım',
        'on iki yaşımdayım',
        '12yaşındayım',
        '12 YAŞINDAYIM',
        'Kitap okuyorum. 12 yaşındayım.',
        '12 ya\u200Bşındayım',
        '１２ yaşındayım',
        '١٢ yaşındayım',
      ]) {
        expect(hasAvatarChildSignal(text), isTrue, reason: text);
      }
    });

    test('okul düzeyi', () {
      for (final text in [
        'İlkokuldayım',
        'ilkokuldayım',
        'İLKOKULDAYIM',
        'Ortaokuldayım',
        'anaokulundayım',
        'ilkokuldayız',
        'Ben ilkokuldayım, kitap severim',
      ]) {
        expect(hasAvatarChildSignal(text), isTrue, reason: text);
      }
    });

    test('1-12. sınıf öğrenciliği', () {
      for (final text in [
        '3. sınıf öğrencisiyim',
        '4. sınıf öğrencisiyim',
        '10. sınıf öğrencisiyim',
        '10. sınıf öğrencisiyiz',
        '1. sınıf öğrencisiyim',
        '12. sınıf öğrencisiyim',
        'üçüncü sınıf öğrencisiyim',
        'Dördüncü sınıf öğrencisiyim',
        'on birinci sınıf öğrencisiyim',
        'onuncu sınıf öğrencisiyim',
        '3. sınıf öğrenciyim',
        '3.sınıf öğrencisiyim',
        '3 sınıf öğrencisiyim',
        '3. SINIF ÖĞRENCİSİYİM',
        'Ben 8. sınıf öğrencisiyim',
      ]) {
        expect(hasAvatarChildSignal(text), isTrue, reason: text);
      }
    });
  });

  group('yükseköğretim istisnası yalnız sınıf ifadesinin yakınında', () {
    test('uzaktaki ya da başkasına ait bağlam işareti kaldırmaz', () {
      for (final text in [
        '11. sınıf öğrencisiyim, üniversite sınavına hazırlanıyorum.',
        '8. sınıf öğrencisiyim, sınava hazırlık yapıyorum.',
        '4. sınıf öğrencisiyim, annem üniversitede çalışıyor.',
        '5. sınıf öğrencisiyim, bu tip oyunları severim.',
        'Annem üniversitede çalışıyor, 4. sınıf öğrencisiyim.',
        'Annem üniversitede ve ben 4. sınıf öğrencisiyim.',
        'Üniversite sınavına hazırlanan 12. sınıf öğrencisiyim.',
        'Bu tip kitapları seven 6. sınıf öğrencisiyim.',
        '6. sınıf öğrencisiyim. Tıpkı babam gibi okurum.',
        '7. sınıf öğrencisiyim ve büyüyünce tıp fakültesi istiyorum.',
      ]) {
        expect(hasAvatarChildSignal(text), isTrue, reason: text);
      }
    });

    test('yakındaki yükseköğretim bağlamı işareti kaldırır', () {
      for (final text in [
        'Tıp fakültesinde 5. sınıf öğrencisiyim.',
        'Tıpta 5. sınıf öğrencisiyim.',
        'TIP FAKÜLTESİ 3. sınıf öğrencisiyim',
        'Üniversitede 3. sınıf öğrencisiyim',
        'Üniversitede, 3. sınıf öğrencisiyim',
        'Üniversitede okuyorum, 3. sınıf öğrencisiyim.',
        'Tıp okuyorum. 5. sınıf öğrencisiyim.',
        'Hukuk fakültesi 2. sınıf öğrencisiyim',
        'Yüksek lisansta 2. sınıf öğrencisiyim',
        'Lisansta 4. sınıf öğrencisiyim',
        '3. sınıf öğrencisiyim üniversitede.',
      ]) {
        expect(hasAvatarChildSignal(text), isFalse, reason: text);
      }
    });
  });

  group('çocuk işareti yok (plan §2.2 tablosu)', () {
    test('meslek ve belirsiz ifadeler', () {
      for (final text in [
        'Öğretmenim.',
        'Öğretmenimiz kitap okur',
        'öğretmenimle konuştum',
        'Hemşireyim.',
        '3. sınıftayım',
        '3. sınıftayım.',
        'Üniversitede 3. sınıftayım, kitap okurum.',
        'Lisedeyim.',
        'lisedeyim',
        'Tıp fakültesinde 5. sınıf öğrencisiyim.',
        'Üniversitede 3. sınıf öğrencisiyim',
        'hazırlık sınıfı öğrencisiyim',
        'Yüksek lisansta 2. sınıf öğrencisiyim',
        'Lisansta 4. sınıf öğrencisiyim',
        'oğlum 8 yaşında',
        'Oğlum 8 yaşında ve kitap okur',
        'kızım 10 yaşında',
        'Kedim 3 yaşında',
        '30 yaşındayım',
        '18 yaşındayım',
        'otuz yaşındayım',
        '45 yaşındayım',
        'Bahçeyle uğraşıyorum',
        'Kitap okumayı severim',
        '13. sınıf öğrencisiyim',
        '5 sınıf kitap okurum',
      ]) {
        expect(hasAvatarChildSignal(text), isFalse, reason: text);
      }
    });

    test('hasFirstPersonAge: her birinci şahıs yaş ifadesi (PII katmanı)', () {
      expect(hasFirstPersonAge('30 yaşındayım'), isTrue);
      expect(hasFirstPersonAge('12 yaşındayım'), isTrue);
      expect(hasFirstPersonAge('otuz yaşındayım'), isTrue);
      expect(hasFirstPersonAge('oğlum 8 yaşında'), isFalse);
      expect(hasFirstPersonAge('kitap okurum'), isFalse);
    });

    test('boş ve noktalama', () {
      expect(hasAvatarChildSignal(''), isFalse);
      expect(hasAvatarChildSignal('...'), isFalse);
    });
  });

  test('yaş ifadesi kişisel bilgi kategorisi olarak da yakalanır', () {
    expectPii('30 yaşındayım', AvatarPiiCategory.age);
  });
}
