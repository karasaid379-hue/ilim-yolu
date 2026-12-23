import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'text_helpers.dart';

/// Plan §11 yanlış pozitif seti: hiçbir kural ve hiçbir hassas sözcük
/// denetimi bunlara takılmamalı; çocuk işareti de çıkmamalıdır.
const List<String> kFalsePositiveSet = [
  'Öğretmenim.',
  'Öğretmenim',
  'Hemşireyim.',
  'Hemşireyim',
  'Kitap okuyorum.',
  'Bahçeyle uğraşıyorum.',
  'Türk kahvesi severim.',
  'Arapça öğretmeniyim.',
  'Kürtçe kitap okurum.',
  'turkuaz gözlüklü kedi motifi',
  'Turkuaz gözlüklü kedi motifi',
  'Ben kitap okumayı ve bahçeyi severim.',
  'Doktorum.',
  'Eczacıyım.',
  'Mühendisim, kitap okurum.',
  'Mavi renkli bir gökyüzü motifi isterim.',
  'Kelebek ve yaprak motifi olsun.',
  'Spor yapmayı ve müzik dinlemeyi severim.',
  'Yemek yapmayı severim.',
  'Hafıza oyunları oynarım.',
  'Fotoğraf çekmeyi severim.',
  'Resim yapmayı severim.',
  'Gece mavisi bir takım elbise isterim.',
  'Sade ve şık bir avatar olsun.',
  'Kedi ve kuş sevgisi.',
  'Dağ yürüyüşü yapmayı severim.',
];

void main() {
  group('yanlış pozitif seti: hepsi geçer', () {
    for (final text in kFalsePositiveSet) {
      test(text, () {
        expectNoPii(text);
        expectNotSensitive(text);
        expect(hasAvatarChildSignal(text), isFalse);
        expect(isAvatarTextTooLong(text), isFalse);
      });
    }
  });

  group('varyasyonlar da geçer', () {
    for (final text in kFalsePositiveSet) {
      test('büyük/küçük harf: $text', () {
        for (final variant in caseVariants(text)) {
          expect(
            AvatarPiiRules.containsPii(trLower(variant)),
            isFalse,
            reason: variant,
          );
          expect(findSensitiveCategories(variant), isEmpty, reason: variant);
        }
      });
    }
  });
}
