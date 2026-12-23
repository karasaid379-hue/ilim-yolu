import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

void main() {
  group('etnik köken beyanı (AvatarSensitiveCategory.ethnicity)', () {
    test('birinci şahıs beyanlar', () {
      for (final text in [
        'Kürdüm',
        'Kürtüm',
        'Türküm',
        "Türk'üm",
        'Arabım',
        'Arapım',
        'Çerkesim',
        'Gürcüyüm',
        'Bosnakım',
        'Arnavutum',
        'Ermeniyim',
        'Pomakım',
        'Tatarım',
        'Azeriyim',
        'Zazayım',
        'Süryaniyim',
        'Türkmenim',
        'Çeçenim',
        'Kürdüz',
        'Arabız',
      ]) {
        expectSensitive(text, AvatarSensitiveCategory.ethnicity);
      }
    });

    test('kökenli / asıllı beyanlar: köken sözcüğü de çıkarılır', () {
      for (final text in [
        'Arap kökenliyim',
        'Türk kökenliyim',
        'Kürt kökenliyim',
        'Makedon asıllıyım',
        'Çerkes asıllıyım',
        'Boşnak asıllıyız',
        'Laz kökenliyim',
        'Rum asıllıyım',
        'X asıllıyım',
      ]) {
        expectSensitive(text, AvatarSensitiveCategory.ethnicity);
      }
      final stripped = stripSensitive('Arap kökenliyim ve kitap okurum');
      expect(stripped.text, 'kitap okurum');
      final x = stripSensitive('X asıllıyım, bahçeyle uğraşırım');
      expect(x.text, 'bahçeyle uğraşırım');
    });

    test('i/İ/ı/I varyasyonları', () {
      for (final base in ['Kürdüm', 'Türküm', 'Arap kökenliyim']) {
        for (final text in caseVariants(base)) {
          expectSensitive(text, AvatarSensitiveCategory.ethnicity);
        }
      }
      expectSensitive('KÜRDÜM', AvatarSensitiveCategory.ethnicity);
      expectSensitive('TÜRK KÖKENLİYİM', AvatarSensitiveCategory.ethnicity);
    });

    test('bölünmüş yazım', () {
      expectSensitive('K ü r d ü m', AvatarSensitiveCategory.ethnicity);
      expectSensitive('Kür\u200Bdüm', AvatarSensitiveCategory.ethnicity);
      expectSensitive('K.ü.r.d.ü.m', AvatarSensitiveCategory.ethnicity);
    });

    test('yanlış pozitif: dil ve yemek adları köken beyanı değildir', () {
      for (final text in [
        'Türk kahvesi severim',
        'Türk kahvesi içerim ve kitap okurum',
        'Arapça öğretmeniyim',
        'Arapça öğrenirim',
        'Kürtçe kitap okurum',
        'Türkçe öğretmeniyim',
        'Arap harfleriyle yazı yazarım',
        'Halı toplarım',
        'Laz böreği yaparım',
        'Rum mezeleri yaparım',
        'Roman okumayı severim',
        'Romanım var',
        'Lazım olunca kitap okurum',
        'Kazak örerim',
        'kurt masalları okurum',
        'Tatar böreği yaparım',
      ]) {
        expect(
          findSensitiveCategories(text)
              .where((c) => c == AvatarSensitiveCategory.ethnicity),
          isEmpty,
          reason: text,
        );
      }
    });

    test('stripSensitive: beyan çıkar, dil adı kalır', () {
      final result = stripSensitive('Kürdüm. Kürtçe kitap okurum.');
      expect(result.categories, contains(AvatarSensitiveCategory.ethnicity));
      expect(result.text, 'Kürtçe kitap okurum.');
    });
  });
}
