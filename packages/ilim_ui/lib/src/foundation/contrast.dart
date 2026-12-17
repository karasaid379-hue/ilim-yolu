/// WCAG 2.x göreli parlaklık ve kontrast oranı.
library;

import 'dart:math' as math;
import 'dart:ui';

import 'css_values.dart';

/// Gövde metni için asgari kontrast oranı.
const double kBodyContrast = 4.5;

/// Büyük metin ve arayüz bileşenleri için asgari kontrast oranı.
const double kLargeContrast = 3.0;

/// Yüksek kontrastta gövde metni için asgari oran
/// (tokens.json `highContrast.targets.bodyContrast`).
const double kHighContrastBody = 7.0;

/// Yüksek kontrastta büyük metin (≥ 18 pt ya da ≥ 14 pt kalın) için asgari
/// oran (`highContrast.targets.largeTextContrast`).
const double kHighContrastLarge = 4.5;

double _linear(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

/// Göreli parlaklık (0–1). Alfa yok sayılır; önce [overlayColor] kullanın.
double relativeLuminance(Color color) =>
    0.2126 * _linear(color.r) +
    0.7152 * _linear(color.g) +
    0.0722 * _linear(color.b);

/// [foreground] ile [background] arasındaki kontrast oranı (1–21).
///
/// [foreground] yarı saydamsa önce [background] üzerine bindirilir;
/// [background] da yarı saydamsa [backdrop] (varsayılan siyah) üzerine.
double contrastRatio(
  Color foreground,
  Color background, {
  Color backdrop = const Color(0xFF000000),
}) {
  final bg = overlayColor(background, backdrop);
  final fg = overlayColor(foreground, bg);
  final l1 = relativeLuminance(fg);
  final l2 = relativeLuminance(bg);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}
