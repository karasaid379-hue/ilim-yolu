import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('telefon (AvatarPiiCategory.phone)', () {
    const numbers = [
      '0500 000 00 01',
      '0500-000-00-02',
      '+90 500 000 00 03',
      '+90(500)000 00 04',
      '05000000005',
      '0 500 000 00 06',
      '0 5 0 0 0 0 0 0 0 0 7',
      '0500.000.00.08',
      '(0500) 000 00 09',
      '0500/000/00/01',
      '+90 500 000 0001',
      '90 500 000 00 02',
      '500 000 00 03',
    ];

    for (final number in numbers) {
      test('yakalanır: $number', () {
        expectPii(number, AvatarPiiCategory.phone);
        expectPii('Beni ara: $number kitap severim', AvatarPiiCategory.phone);
      });
    }

    test('sıfır genişlikli karakterle bölünmüş', () {
      expectPii('0500\u200B000\u200B00\u200B01', AvatarPiiCategory.phone);
      expectPii('0\u200D5\u200C0\u200B0 000 00 01', AvatarPiiCategory.phone);
      expectPii('0500\u00AD000\uFEFF0001', AvatarPiiCategory.phone);
    });

    test('harfle bölünmüş', () {
      expectPii('0500a000b00c01', AvatarPiiCategory.phone);
      expectPii('0500x000x00x01', AvatarPiiCategory.phone);
      expectPii('sıfır 500 abc 000 00 01', AvatarPiiCategory.phone);
    });

    test('tam genişlikli ve Arapça-Hint rakamlar', () {
      expectPii('０５００ ０００ ００ ０１', AvatarPiiCategory.phone);
      expectPii(
        '\u0660\u0665\u0660\u0660 \u0660\u0660\u0660 \u0660\u0660 \u0660\u0661',
        AvatarPiiCategory.phone,
      );
    });

    test('sözcükle yazılmış sayı dizisi', () {
      expectPii(
        'sıfır beş yüz sıfır sıfır sıfır sıfır sıfır sıfır sıfır bir',
        AvatarPiiCategory.phone,
      );
      expectPii(
        'SIFIR BEŞ SIFIR SIFIR SIFIR SIFIR SIFIR SIFIR SIFIR BİR',
        AvatarPiiCategory.phone,
      );
    });

    test('uzun sayı dizileri (kimlik numarası, IBAN)', () {
      expectPii('12345678901', AvatarPiiCategory.phone);
      expectPii('TR33 0006 1005 1978 6457 8413 26', AvatarPiiCategory.phone);
    });

    test('yakalanmaz: kısa sayılar ve sayı sözcükleri', () {
      for (final text in [
        '5 kitap okudum',
        '12 kitap, 3 kedi',
        'iki yüz elli kitap okudum',
        'üç kedim ve beş kuşum var',
        '3. sınıftayım',
        'Ben 2020 yılından beri bahçeyle uğraşırım',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.phone)),
          reason: text,
        );
      }
    });
  });
}
