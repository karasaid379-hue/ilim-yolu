import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('e-posta (AvatarPiiCategory.email)', () {
    test('yakalanır: biçimler', () {
      for (final text in [
        'ali@example.com',
        'ali.veli@example.com',
        'ali+kitap@example.com',
        'ali_veli-1@sub.example.com.tr',
        'ALI@EXAMPLE.COM',
        'bana yaz: ali@example.org lütfen',
        'ali @ example . com',
        'ali (at) example nokta com',
        'ali[at]example[dot]com',
        'ali at example dot com',
        'ali\uFF20example.com',
      ]) {
        expectPii(text, AvatarPiiCategory.email);
      }
    });

    test('yakalanır: sağlayıcı adı (gmail ...)', () {
      for (final text in [
        'gmail adresim var',
        'hotmail hesabım',
        'Outlook kullanıyorum',
        'YAHOO',
        'icloud',
        'yandex',
        'protonmail',
      ]) {
        expectPii(text, AvatarPiiCategory.email);
      }
    });

    test('yakalanır: i/İ varyasyonu ve sıfır genişlikli bölme', () {
      expectPii('ali@exam\u200Bple.com', AvatarPiiCategory.email);
      expectPii('GMAİL', AvatarPiiCategory.email);
    });

    test('yakalanmaz: at (hayvan) ve olağan metin', () {
      for (final text in [
        'at binmeyi severim',
        'At sevmeyi ve doğa yürüyüşünü severim',
        'Kitap okuyorum',
        'ben bahçeyle uğraşırım',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.email)),
          reason: text,
        );
      }
    });
  });

  group('bağlantı (AvatarPiiCategory.url)', () {
    test('yakalanır', () {
      for (final text in [
        'https://example.com/ali',
        'http://example.test',
        'www.example.com',
        'WWW.EXAMPLE.COM',
        'example.com',
        'example.com.tr',
        'sitem: ornek.org',
        'bit.ly/abc',
        'wa.me/905000000001',
        'ornek nokta com',
        'ornek dot org',
        'app.example.io/x',
      ]) {
        expectPii(text, AvatarPiiCategory.url);
      }
    });

    test('yakalanmaz', () {
      for (final text in [
        'Kitap okurum. Bahçeyle uğraşırım.',
        'Kod yazmayı severim.',
        'Resim yapmayı, müzik dinlemeyi severim.',
        'Mutfakta yemek yapıyorum.',
      ]) {
        expect(pii(text), isNot(contains(AvatarPiiCategory.url)), reason: text);
      }
    });
  });

  group('kullanıcı adı ve sosyal medya (AvatarPiiCategory.handle)', () {
    test('@kullanıcı adı', () {
      for (final text in [
        '@ali_k',
        'Beni ekle @ali.k35',
        '(@ornek_ad)',
        'ben @kitapkurdu',
      ]) {
        expectPii(text, AvatarPiiCategory.handle);
      }
    });

    test('sosyal medya adı + hesap', () {
      for (final text in [
        'Instagram: ali_k35',
        'insta ali.k',
        'snap: ali_35',
        'Telegram ali.k',
        'twitter ali99',
        'tiktok hesabı 99ali',
        'INSTAGRAM ali_veli',
      ]) {
        expectPii(text, AvatarPiiCategory.handle);
      }
    });

    test('kullanıcı adı ifadeleri', () {
      for (final text in [
        'kullanıcı adım ali123',
        'Kullanici adim ali',
        'nickim ali',
        'hesabım ali_k',
        'profilim burada',
        'beni takip et',
        'takip edin',
        'KULLANICI ADIM',
      ]) {
        expectPii(text, AvatarPiiCategory.handle);
      }
    });

    test('yakalanmaz: sosyal medya adının hobi olarak geçmesi', () {
      for (final text in [
        "Instagram'da resim paylaşırım",
        "YouTube'da müzik dinlerim",
        'Spor yapıyorum, kitap okuyorum',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.handle)),
          reason: text,
        );
        expect(pii(text), isEmpty, reason: text);
      }
    });
  });
}
