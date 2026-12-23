import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  test('asgari anlamlı sözcük sayısı 2', () {
    expect(kAvatarMinMeaningfulWords, 2);
  });

  group('hassas sözcükler çıkarılınca anlamsız kalan metin', () {
    test('"İmamım, hafızım." anlamlı değildir', () {
      final stripped = stripSensitive('İmamım, hafızım.');
      expect(stripped.categories, contains(AvatarSensitiveCategory.religion));
      expect(isMeaningful(stripped.text), isFalse);
    });

    test('yalnız hassas sözcük: temizlenmiş metin boş', () {
      final stripped = stripSensitive('Namaz');
      expect(stripped.text, isEmpty);
      expect(isMeaningful(stripped.text), isFalse);
    });

    test('yalnız başlık tercihi: boş', () {
      final stripped = stripSensitive('Başörtülü olsun');
      expect(isMeaningful(stripped.text), isFalse);
    });

    test('hassas sözcüğün yanında iki anlamlı sözcük varsa anlamlıdır', () {
      final stripped = stripSensitive('İmamım, kitap okumayı severim.');
      expect(isMeaningful(stripped.text), isTrue);
    });
  });

  group('sözcük sayımı', () {
    test('durak sözcükler, rakamlar ve tek harfler sayılmaz', () {
      expect(meaningfulWordCount('ve bir ben'), 0);
      expect(meaningfulWordCount('12 34'), 0);
      expect(meaningfulWordCount('a b c'), 0);
    });

    test('anlamlı sözcükler sayılır', () {
      expect(meaningfulWordCount('kitap okumayı severim'), greaterThan(1));
      expect(meaningfulWordCount('kitap'), 1);
    });

    test('tek meslek ya da uğraş sözcüğü anlamlıdır (plan §2.2)', () {
      for (final text in [
        'Öğretmenim.',
        'Hemşireyim.',
        'Aşçıyım.',
        'Doktorum',
        'Marangozum.',
        'ÖĞRETMENİM',
        'kitap',
        'Bahçe.',
        'Bahçeyle',
        'Ben ressamım.',
        'Merhaba, hemşireyim.',
      ]) {
        expect(isMeaningful(text), isTrue, reason: text);
      }
    });

    test('tek başına başka sözcükler anlamlı değildir', () {
      for (final text in [
        'Merhaba',
        'Kırmızı',
        'Zıplamak',
        'Kedi',
        'Lisedeyim.',
        '3. sınıftayım.',
        'bir ben',
        '',
      ]) {
        expect(isMeaningful(text), isFalse, reason: text);
      }
    });

    test('meslek ve uğraş listeleri izin sözlüğünün alt kümesidir', () {
      for (final word in ['ogretmen', 'hemsire', 'asci', 'kitap', 'bahce']) {
        expect(kAvatarAllowWords, contains(word));
      }
    });
  });
}
