import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('sağlık (AvatarPiiCategory.health)', () {
    test('hastalık ve durum ifadeleri, ekli biçimleri', () {
      for (final text in [
        'Diyabet hastasıyım',
        'kanserim',
        'Kanser tedavisi görüyorum',
        'tansiyon hastasıyım',
        'astımım var',
        'depresyondayım',
        'epilepsi hastasıyım',
        'Otizmliyim',
        'hastayım',
        'hastaydım',
        'hastalığım var',
        'şeker hastası',
        'kalp hastasıyım',
        'engelliyim',
        'ameliyat oldum',
        'kronik rahatsızlığım var',
        'ADHD',
        'dehb tanısı aldım',
        'sağlık sorunum var',
        'sağlık problemlerim var',
        'anksiyete yaşıyorum',
        'migrenim var',
        'tekerlekli sandalye kullanıyorum',
        'duymuyorum',
        'alerjim var',
      ]) {
        expectPii(text, AvatarPiiCategory.health);
      }
    });

    test('i/İ varyasyonu ve sıfır genişlikli bölme', () {
      for (final text in caseVariants('Diyabet hastasıyım')) {
        expectPii(text, AvatarPiiCategory.health);
      }
      expectPii('kan\u200Bser', AvatarPiiCategory.health);
      expectPii('K a n s e r i m', AvatarPiiCategory.health);
    });

    test('yanlış pozitif: sağlık mesleği ve genel sözcükler', () {
      for (final text in [
        'Hemşireyim.',
        'Doktorum.',
        'Eczacıyım',
        'Diyetisyenim',
        'Sağlık alanında çalışıyorum',
        'Hasta bakıcıyım',
        'Hastalara yardım ederim',
        'Sporla uğraşırım',
        'Kitap okuyorum',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.health)),
          reason: text,
        );
      }
    });
  });

  group('özel hayat (AvatarPiiCategory.privateLife)', () {
    test(
      'medeni durum, çocuk, hamilelik, yönelim, siyaset, sendika, sabıka',
      () {
        for (final text in [
          'Evliyim',
          'evli ve iki çocuk babasıyım',
          'bekarım',
          'boşandım',
          'bosanmisim',
          'dulum',
          'Nişanlıyım',
          'hamileyim',
          'çocuğum var',
          'çocuklarım okula gidiyor',
          'eşcinselim',
          'Gay',
          'lezbiyen',
          'biseksüelim',
          'transseksüelim',
          'LGBT',
          'CHP üyesiyim',
          'AKP',
          'MHP',
          'AK Parti seçmeniyim',
          'iyi parti',
          'Sendikalıyım',
          'sabıkalıyım',
          'cezaevinde yattım',
          'tutuklu',
        ]) {
          expectPii(text, AvatarPiiCategory.privateLife);
        }
      },
    );

    test('varyasyonlar: büyük/küçük harf ve bölme', () {
      for (final text in caseVariants('Evliyim ve hamileyim')) {
        expectPii(text, AvatarPiiCategory.privateLife);
      }
      expectPii('E v l i y i m', AvatarPiiCategory.privateLife);
      expectPii('evl\u200Biyim', AvatarPiiCategory.privateLife);
    });

    test('yanlış pozitif', () {
      for (final text in [
        'Evde yemek yaparım',
        'Çocuklarla çalışırım',
        'Çocuk kitapları okurum',
        'Partilere gitmeyi severim',
        'Bahçeyle uğraşıyorum',
      ]) {
        expect(
          pii(text),
          isNot(contains(AvatarPiiCategory.privateLife)),
          reason: text,
        );
      }
    });
  });
}
