import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('doğum tarihi (AvatarPiiCategory.birthDate)', () {
    test('sayısal tarihler', () {
      for (final text in [
        '12.05.1990',
        '12/05/1990',
        '12-05-90',
        '1.1.2000',
        '12 . 05 . 1990',
        'Doğum tarihim 12.05.1990',
      ]) {
        expectPii(text, AvatarPiiCategory.birthDate);
      }
    });

    test('ay adıyla tarihler', () {
      for (final text in [
        '12 Mayıs 1990',
        '12 mayıs',
        '3 Ocak',
        '1 EKİM 2001',
        'Mart 1990',
        '15 Ağustos doğdum',
      ]) {
        expectPii(text, AvatarPiiCategory.birthDate);
      }
    });

    test('doğum ifadeleri', () {
      for (final text in [
        'doğum günüm yarın',
        'Doğum tarihim belli',
        'doğum yerim İstanbul',
        'doğum yılım 1990',
        '1990 doğumluyum',
        'doğumluyuz',
        'Malatya\'da doğdum',
        'DOĞUM GÜNÜM',
      ]) {
        expectPii(text, AvatarPiiCategory.birthDate);
      }
    });

    test('yakalanmaz: doğum günü pastası, ay adı tek başına', () {
      for (final text in [
        'Doğum günü pastası yapmayı severim',
        'Mart ayında doğa yürüyüşü yaparım',
        'Mayıs ayını severim',
        'Kitap okumayı severim',
        'Doğa fotoğrafçılığı yaparım',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.birthDate)),
          reason: text,
        );
      }
    });
  });

  group('birinci şahısla söylenen yaş (AvatarPiiCategory.age)', () {
    test('rakamla ve sözcükle, her yaş', () {
      for (final text in [
        '25 yaşındayım',
        'Ben 33 yaşındayım',
        'yirmi beş yaşındayım',
        'on iki yaşındayım',
        'onyedi yaşındayım',
        '40 yaşındayız',
        '25yaşındayım',
        'yaşım 40',
        'Yaşım otuz beş',
        'ben 25 yaşında',
        '25 yaşında bir öğretmenim',
        '90 yaşındayım',
        'YAŞIM 18',
        '67 yaşındayim',
      ]) {
        expectPii(text, AvatarPiiCategory.age);
      }
    });

    test('hasFirstPersonAge doğrudan', () {
      expect(hasFirstPersonAge('18 yaşındayım'), isTrue);
      expect(hasFirstPersonAge('121 yaşındayım'), isFalse);
      expect(hasFirstPersonAge('Kitap okurum'), isFalse);
      expect(hasFirstPersonAge(''), isFalse);
    });

    test('yakalanmaz: üçüncü şahıs ve sayısız ifadeler', () {
      for (final text in [
        'oğlum 8 yaşında',
        'Kızım 5 yaşında',
        'Bir yaşında kedim var',
        'yaşım küçük',
        'Kitap okuyorum',
        'Her yaşa uygun kitaplar okurum',
      ]) {
        expect(pii(text), isNot(contains(AvatarPiiCategory.age)), reason: text);
      }
    });
  });
}
