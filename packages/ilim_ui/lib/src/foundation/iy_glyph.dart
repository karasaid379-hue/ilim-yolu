import 'package:material_ui/material_ui.dart';

import 'svg_path.dart';

/// Tuvaldaki satır içi SVG'lerden alınan simgeler (24 × 24 `viewBox`).
enum IyGlyph {
  /// Yeniden (tekrar oyna).
  refresh([
    'M4 12C4 16.4 7.6 20 12 20S20 16.4 20 12S16.4 4 12 4C9.8 4 7.8 4.9 '
        '6.3 6.3',
    'M4 4v4h4',
  ]),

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

  /// Geri (sola ok ucu).
  back(['M15 6l-6 6 6 6']),

  /// Sağa ok ucu (ayrıntıya git).
  chevronRight(['M9 6l6 6-6 6']),

  /// Sağa ok (ilerle).
  arrowRight(['M5 12h14', 'M13 6l6 6-6 6']),

  // Tuvaldeki yay (`a`) komutları eşdeğer kübik eğrilerle yazıldı (çözümleyici
  // yay desteklemez).

  /// Alev (gün serisi).
  flame([
    'M12 3c1 3 4 4.5 4 8.5c0 2.21-1.79 4-4 4c-2.21 0-4-1.79-4-4'
        'c0-1.6.7-2.7 1.6-3.6.3 1.4 1 2.1 1.9 2.1 0-3 .5-5 .5-7z',
  ]),

  /// Saat (günlük hedef).
  clockSimple(['M12 8v4l3 2'], circles: [(Offset(12, 12), 8)]),

  /// Ayar sürgüleri (yarışma ayarları).
  sliders(
    ['M4 7h10', 'M18 7h2', 'M4 17h4', 'M12 17h8'],
    circles: [(Offset(16, 7), 2), (Offset(10, 17), 2)],
  ),

  /// Kupa (sıralama).
  trophy([
    'M8 21h8',
    'M12 17v4',
    'M7 4h10v5c0 2.76-2.24 5-5 5c-2.76 0-5-2.24-5-5z',
    'M17 5h3v2c0 1.66-1.34 3-3 3',
    'M7 5H4v2c0 1.66 1.34 3 3 3',
  ]),

  /// Büyüteç (arama).
  search(['M16 16l4.5 4.5'], circles: [(Offset(11, 11), 6.5)]),

  /// Karıştır (karışık konular).
  shuffle(['M16 3h5v5', 'M4 20L21 3', 'M21 16v5h-5', 'M15 15l6 6', 'M4 4l5 5']),

  /// Hoparlör ve tek ses dalgası: "Soruyu sesli oku" (Oyun-Soru). Yay
  /// komutu (`a4 4 0 0 1 0 6`) eşdeğer kübik eğriyle yazıldı.
  speaker([
    'M4 9.5h3.5L12 5.5v13l-4.5-4H4z',
    'M15.5 9C17.306 10.593 17.306 13.407 15.5 15',
  ]),

  /// Hoparlör ve iki ses dalgası: üst çubuktaki "Sesleri kapat" (Oyun-Soru
  /// üst çubuk; tek dalgalı [speaker] okuma düğmesidir, ikisi ayrışsın).
  /// Yaylar (`a4 4 0 0 1 0 6`, `a7.5 7.5 0 0 1 0 11`) eşdeğer kübik eğrilerle
  /// yazıldı.
  speakerWaves([
    'M4 9.5h3.5L12 5.5v13l-4.5-4H4z',
    'M15.5 9C17.306 10.593 17.306 13.407 15.5 15',
    'M18 6.5C21.207 9.475 21.207 14.525 18 17.5',
  ]),

  /// Durdur (dolu kare): "Okumayı durdur" (sesli okuma sürerken). 24'lük
  /// kutuda 10 birim; ince çizgi karesinden (8 birim) daha belirgindir.
  stop(['M7 7h10v10H7z'], filled: true),

  /// Açık kitap: "Önce soruyu oku" (Oyun-Soru okuma evresi).
  book([
    'M12 6.5c-2-1.3-5-1.8-8-1.3v12c3-.5 6 0 8 1.3 2-1.3 5-1.8 8-1.3v-12'
        'c-3-.5-6 0-8 1.3z',
    'M12 6.5v12',
  ]),

  /// Kilit (cihaz ayarıyla kilitlenmiş anahtar; yalnız yüksek kontrastta).
  lock([
    'M8.5 11V8.5C8.5 6.567 10.067 5 12 5S15.5 6.567 15.5 8.5V11',
    'M6.5 11h11v8.5h-11z',
  ]),

  /// Kişiyi değiştir: kişi ve iki yönlü oklar.
  personSwap(
    [
      'M2.8 20c.5-4 3-6 6.2-6 1.5 0 2.8.4 3.9 1.2',
      'M15 13.5h6l-2-2',
      'M21 18h-6l2 2',
    ],
    circles: [(Offset(9, 8), 3.6)],
  ),

  /// Rastgele: zar.
  dice([
    'M8 4h8c2.2 0 4 1.8 4 4v8c0 2.2-1.8 4-4 4H8c-2.2 0-4-1.8-4-4V8c0-2.2 '
        '1.8-4 4-4z',
    'M8.5 8.5h.01',
    'M15.5 8.5h.01',
    'M12 12h.01',
    'M8.5 15.5h.01',
    'M15.5 15.5h.01',
  ]),

  /// Geri al.
  undo([
    'M8.5 5L4 9.5 8.5 14',
    'M4.5 9.5H14c3 0 5.500 2.46 5.500 5.500S17 20.500 14 20.500h-3',
  ]),

  /// Cihazda kalır: telefon.
  device([
    'M9.5 3h5c1.4 0 2.5 1.1 2.5 2.5v13c0 1.4-1.1 2.5-2.5 2.5h-5C8.1 21 7 '
        '19.9 7 18.5v-13C7 4.1 8.1 3 9.5 3z',
    'M11 17.8h2',
  ]),

  /// Seçilemez: çizili daire.
  ban(['M6.5 6.5l11 11'], circles: [(Offset(12, 12), 8)]),

  /// Uyarı üçgeni.
  warning(['M12 4l9 15.5H3z', 'M12 10v4.5', 'M12 17h.01']),

  /// Ekle (yeni profil).
  plus(['M12 5v14', 'M5 12h14']),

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
