import 'package:material_ui/material_ui.dart';

import 'iy_palette.dart';

/// Yazı tipleri `ilim_ui` paketinin varlıklarıdır.
const String kIyFontPackage = 'ilim_ui';

FontWeight _weight(int w) => FontWeight.values[(w ~/ 100) - 1];

TextStyle _style(
  String family,
  double size,
  int weight, {
  double? tracking,
  double? lineHeight,
}) => TextStyle(
  fontFamily: family,
  package: kIyFontPackage,
  fontSize: size,
  fontWeight: _weight(weight),
  letterSpacing: tracking,
  height: lineHeight,
);

/// Yazı tipi ve metin stili tokenları.
@immutable
class IyType extends ThemeExtension<IyType> {
  /// Tüm stillerle oluşturur.
  const IyType({
    required this.displayFamily,
    required this.bodyFamily,
    required this.arabicFamily,
    required this.display,
    required this.title,
    required this.question,
    required this.body,
    required this.label,
    required this.caption,
    required this.arabic,
  });

  /// Palete göre yazı stilleri. Gündüz ve gece aynı yazı tiplerini kullanır.
  factory IyType.forPalette(IyPalette palette) {
    const arabic = 'Amiri';
    switch (palette) {
      case IyPalette.oyun:
        const d = 'Baloo 2';
        const b = 'Nunito';
        return IyType(
          displayFamily: d,
          bodyFamily: b,
          arabicFamily: arabic,
          display: _style(d, 56, 800, lineHeight: 0.95),
          title: _style(d, 34, 800),
          question: _style(d, 25, 800, lineHeight: 1.2),
          body: _style(b, 15, 800),
          label: _style(b, 14, 800),
          caption: _style(b, 12.5, 800),
          arabic: _style(arabic, 25, 400, lineHeight: 1.6),
        );
      case IyPalette.camNight:
      case IyPalette.camDay:
        const d = 'Sora';
        const b = 'Plus Jakarta Sans';
        return IyType(
          displayFamily: d,
          bodyFamily: b,
          arabicFamily: arabic,
          display: _style(d, 48, 600, tracking: -1, lineHeight: 1.04),
          title: _style(d, 22, 600),
          question: _style(d, 22, 600, lineHeight: 1.34),
          body: _style(b, 15, 500),
          label: _style(b, 13, 600),
          caption: _style(b, 12, 600),
          arabic: _style(arabic, 24, 400, lineHeight: 1.6),
        );
      case IyPalette.modern:
        const d = 'Instrument Serif';
        const b = 'Manrope';
        return IyType(
          displayFamily: d,
          bodyFamily: b,
          arabicFamily: arabic,
          display: _style(d, 62, 400, tracking: -1, lineHeight: 1),
          title: _style(b, 22, 800),
          question: _style(b, 26, 700, tracking: -0.4, lineHeight: 1.28),
          body: _style(b, 15, 500),
          label: _style(b, 13, 700),
          caption: _style(b, 12, 600),
          arabic: _style(arabic, 26, 400, lineHeight: 1.6),
        );
    }
  }

  /// Başlık, gövde ve Arapça yazı tipi aileleri.
  final String displayFamily, bodyFamily, arabicFamily;

  /// Ekran başlığı / büyük sayı.
  final TextStyle display;

  /// Bölüm başlığı. Oyun temasında 34 pt, diğerlerinde 22 pt.
  final TextStyle title;

  /// Soru metni.
  final TextStyle question;

  /// Gövde metni.
  final TextStyle body;

  /// Etiket (düğme, hap).
  final TextStyle label;

  /// Dipnot.
  final TextStyle caption;

  /// Arapça metin (Amiri); renk çağıran tarafından verilir.
  final TextStyle arabic;

  @override
  IyType copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? question,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? arabic,
  }) => IyType(
    displayFamily: displayFamily,
    bodyFamily: bodyFamily,
    arabicFamily: arabicFamily,
    display: display ?? this.display,
    title: title ?? this.title,
    question: question ?? this.question,
    body: body ?? this.body,
    label: label ?? this.label,
    caption: caption ?? this.caption,
    arabic: arabic ?? this.arabic,
  );

  @override
  IyType lerp(IyType? other, double t) {
    if (other == null) return this;
    final near = t < 0.5;
    TextStyle l(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return IyType(
      displayFamily: near ? displayFamily : other.displayFamily,
      bodyFamily: near ? bodyFamily : other.bodyFamily,
      arabicFamily: near ? arabicFamily : other.arabicFamily,
      display: l(display, other.display),
      title: l(title, other.title),
      question: l(question, other.question),
      body: l(body, other.body),
      label: l(label, other.label),
      caption: l(caption, other.caption),
      arabic: l(arabic, other.arabic),
    );
  }
}
