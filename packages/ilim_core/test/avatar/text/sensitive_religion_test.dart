import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('din pratiği ve görevi (AvatarSensitiveCategory.religion)', () {
    test('yakalanır: ekli biçimler dahil', () {
      for (final text in [
        'İmamım',
        'imamıyım',
        'imam hatip mezunuyum',
        'Hafızım',
        'hafızlığı bitirdim',
        'hafız olmak istiyorum',
        'Namaz kılarım',
        'namazlarımı kılarım',
        'oruç tutarım',
        'orucum var',
        "Kur'an okurum",
        "Kur'an kursuna giderim",
        'Kuranı severim',
        'camide çalışırım',
        'Cami imamıyım',
        'müezzinim',
        'din görevlisiyim',
        'din adamıyım',
        'dindarım',
        'Müslümanım',
        'Hristiyanım',
        'ateistim',
        'ibadet ederim',
        'abdest alırım',
        'seccade serdim',
        'dua ederim',
        'dualarım var',
        'hacca gittim',
        'umre yaptım',
        'zekat veririm',
        'kurban keserim',
        'ayet okurum',
        'hadis okurum',
        'Allah\'a inanırım',
        'peygamber sevgisi',
        'inancım güçlü',
        'Risale-i Nur okurum',
        'tefsir çalışırım',
        'ilahiyatçıyım',
        'ilahiyat öğrencisiyim',
        'vaizim',
        'müftüyüm',
        'Diyanet çalışanıyım',
        'kiliseye giderim',
        'Alevi\'yim',
        'sünniyim',
        'din dersi',
      ]) {
        expectSensitive(text, AvatarSensitiveCategory.religion);
      }
    });

    test('i/İ/ı/I varyasyonları', () {
      for (final base in [
        'imamım',
        'hafızım',
        'imamıyım',
        'hafızlığı',
        'namaz',
        'oruç',
      ]) {
        for (final text in caseVariants(base)) {
          expectSensitive(text, AvatarSensitiveCategory.religion);
        }
      }
      expectSensitive('İMAMIM', AvatarSensitiveCategory.religion);
      expectSensitive('HAFIZIM', AvatarSensitiveCategory.religion);
      expectSensitive('ımamım', AvatarSensitiveCategory.religion);
    });

    test('noktalama, boşluk ve sıfır genişlikli karakterle bölme', () {
      for (final text in [
        'i m a m ı m',
        'İ.m.a.m.ı.m',
        'i-m-a-m',
        'ima\u200Bmım',
        'ha\u200Dfızım',
        'N a m a z',
        'n.a.m.a.z',
        'Ku\u200Br\u200Ban okurum',
        '“imamım”',
        'imamım!!!',
        'hafızım,',
        '*namaz*',
      ]) {
        expectSensitive(text, AvatarSensitiveCategory.religion);
      }
    });

    test('yanlış pozitif: hafıza, imambayıldı, saatlik', () {
      for (final text in [
        'Hafızam iyidir',
        'hafızaya yardım eden oyunlar',
        'Hafıza oyunları severim',
        'İmambayıldı yapmayı severim',
        'Cam temizlemeyi severim',
        'Hacim hesaplamayı severim',
        'Müzik dinlerim',
        'Dinlemeyi severim',
        'Bahçeyle uğraşıyorum',
      ]) {
        expect(
          findSensitiveCategories(text),
          isNot(contains(AvatarSensitiveCategory.religion)),
          reason: text,
        );
      }
    });

    test('stripSensitive: dini sözcükler metinden çıkar', () {
      final result = stripSensitive('Namaz kılarım ama kitap okumayı severim');
      expect(result.categories, contains(AvatarSensitiveCategory.religion));
      expect(result.text, isNot(contains('Namaz')));
      expect(result.text, contains('kitap'));
      expect(result.removedAnything, isTrue);
      expect(result.cues.isEmpty, isTrue);
    });

    test('Risale-i Nur üç sözcük olarak çıkarılır', () {
      final result = stripSensitive(
        'Risale-i Nur okurum ve bahçeyle uğraşırım',
      );
      expect(result.text, 'okurum ve bahçeyle uğraşırım');
    });

    test('din görevlisi iki sözcük olarak çıkarılır', () {
      final result = stripSensitive('din görevlisi olarak kitap okurum');
      expect(result.text, isNot(contains('din')));
      expect(result.text, isNot(contains('görevlisi')));
    });
  });
}
