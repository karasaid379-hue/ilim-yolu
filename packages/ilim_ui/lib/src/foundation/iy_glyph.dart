import 'package:material_ui/material_ui.dart';

import 'svg_path.dart';

/// Tuvaldaki satır içi SVG'lerden alınan simgeler (24 × 24 `viewBox`).
enum IyGlyph {
  /// Ana sayfa.
  home(['M4 11l8-7 8 7v9h-5v-6H9v6H4z']),

  /// Sıralama (üç çubuk).
  chart(['M5 20V10', 'M12 20V4', 'M19 20v-7']),

  /// Profil.
  profile(['M4 21c1.5-4 4.5-6 8-6s6.5 2 8 6'], circles: [(Offset(12, 8), 4)]),

  /// Tek dört uçlu ışıltı (Modern Akıllı Rehber başlığı).
  sparkleSingle(['M12 3l1.8 4.6L18 9l-4.2 1.4L12 15l-1.8-4.6L6 9l4.2-1.4z']),

  /// Akıllı Rehber ışıltısı (büyük ve küçük yıldız).
  sparkle([
    'M12 3l1.8 4.6L18 9l-4.2 1.4L12 15l-1.8-4.6L6 9l4.2-1.4z',
    'M19 15l.8 2 2 .8-2 .8-.8 2-.8-2-2-.8 2-.8z',
  ]),

  /// Onay işareti.
  check(['M5 12.5l4.5 4.5L19 7.5']),

  /// Aşağı ok (açılır filtre).
  chevronDown(['M6 9l6 6 6-6']),

  /// Saat (daire, akrep-yelkovan, üst çubuk): "Süre doldu".
  clock(['M12 9v4l2.5 2', 'M9.5 3h5'], circles: [(Offset(12, 13), 7.5)]),

  /// Kapat.
  close(['M6 6l12 12', 'M18 6L6 18']),

  /// Gönder (yukarı ok).
  send(['M12 19V5', 'M6 11l6-6 6 6']),

  /// Uyarı: daire içinde ünlem.
  alert(['M12 8v5', 'M12 16.5v.5'], circles: [(Offset(12, 12), 9)]),

  /// Bilgi işareti (dairesiz).
  infoMark(['M12 11v6', 'M12 7.5v.5']),

  /// Bilgi: daire içinde işaret.
  info(['M12 11v6', 'M12 7.5v.5'], circles: [(Offset(12, 12), 9)]),

  /// Başlat (dolu üçgen).
  play([
    'M8.5 5.6v12.8c0 .7.8 1.2 1.4.8l9.6-6.4c.5-.4.5-1.2 0-1.6L9.9 4.8c-.6-.4-1.4.1-1.4.8z',
  ], filled: true);

  const IyGlyph(this.paths, {this.circles = const [], this.filled = false});

  /// SVG yol verileri.
  final List<String> paths;

  /// Daireler (merkez, yarıçap).
  final List<(Offset, double)> circles;

  /// Doldurulur mu (çizgi yerine).
  final bool filled;
}

/// [IyGlyph] çizen simge. Ekran okuyucuya görünmez; anlam, saran bileşenin
/// etiketindedir.
class IyGlyphIcon extends StatelessWidget {
  /// Simge kurar.
  const IyGlyphIcon(
    this.glyph, {
    required this.size,
    required this.color,
    this.strokeWidth = 2,
    super.key,
  });

  /// Hangi simge.
  final IyGlyph glyph;

  /// Kenar uzunluğu (dp).
  final double size;

  /// Renk.
  final Color color;

  /// Çizgi kalınlığı (24 birimlik `viewBox` içinde).
  final double strokeWidth;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(glyph, color, strokeWidth),
    ),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color, this.strokeWidth);

  final IyGlyph glyph;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas
      ..save()
      ..scale(scale);
    final paint = Paint()
      ..color = color
      ..style = glyph.filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    for (final d in glyph.paths) {
      canvas.drawPath(parseSvgPath(d), paint);
    }
    for (final (center, radius) in glyph.circles) {
      canvas.drawCircle(center, radius, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}
