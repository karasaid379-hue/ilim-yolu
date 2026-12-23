/// Soru metninde Arapça: Amiri yedeği ve yazı yönü.
library;

import 'package:material_ui/material_ui.dart';

/// Temanın yazı tipinde olmayan Arapça harf ve işaretler Amiri ile çizilir.
///
/// Stil `package: ilim_ui` taşıdığı için aile adı öneksiz verilir; etkin ad
/// `packages/ilim_ui/Amiri` olur.
TextStyle iyWithArabic(TextStyle style) =>
    style.copyWith(fontFamilyFallback: const ['Amiri']);

/// Arap yazısı harfleri (hareke, rakam ve noktalama hariç).
final RegExp _arabicLetter = RegExp(
  '[\u0621-\u064A\u0671-\u06D3\uFB50-\uFDFF\uFE70-\uFEFC]',
);

/// Latin harfleri (Türkçe harfler dahil).
final RegExp _latinLetter = RegExp('[A-Za-z\u00C0-\u024F]');

/// Bütünüyle Arapça metin sağdan sola dizilir. İçinde Latin harfi olan
/// (Türkçe cümle içinde Arapça geçen) metin soldan sağa kalır: Arapça
/// parçaları çift yönlü dizim kendisi çevirir. Arapça harf yoksa `null`
/// (çevredeki yön).
TextDirection? iyTextDirection(String text) {
  if (!_arabicLetter.hasMatch(text)) return null;
  return _latinLetter.hasMatch(text) ? TextDirection.ltr : TextDirection.rtl;
}
