import 'package:material_ui/material_ui.dart';

import '../foundation/svg_path.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_result.dart';

/// Madalyanın ortasındaki simge; çizimler 96 × 96 kutudadır
/// (`A5-Cam-Sonuc.dc.html`).
enum IyMedalIcon {
  /// İlk Adım (bayrak).
  firstStep('M40 63V33 M40 34h19l-5 7.5 5 7.5H40 M33 63h22'),

  /// Seri Ustası (alev, "5").
  streakMaster(
    'M48 26c.8 3.4 5 5 5 8.5c0 2.8-2.2 5-5 5s-5-2.2-5-5c0-2 1-3.4 2.2-4.2 0 1.6.8 2.3 '
        '1.6 2.3 1.2-1.8.4-4 1.2-6.6z',
    '5',
  ),

  /// Seri Şampiyonu (taç, "10").
  streakChampion('M39 40l-2-11 7 5 4-7 4 7 7-5-2 11z', '10'),

  /// 7 Gün Serisi (yedi nokta, "7").
  sevenDays(
    'M31.1 41.8h.1 M34.9 35.6h.1 M40.9 31.5h.1 M48 30h.1 M55.1 31.5h.1 '
        'M61.1 35.6h.1 M64.9 41.8h.1',
    '7',
  ),

  /// Sabırlı Okuyucu (kum saati).
  patientReader(
    'M37 32h22 M37 64h22 M40 32c0 10 8 11 8 16s-8 6-8 16 M56 32c0 10-8 11-8 '
    '16s8 6 8 16 M44 60h8',
  ),

  /// İlmihal ustalığı (açık kitap).
  ilmihal(
    'M48 39c-4-3-9-4-15-3v24c6-1 11 0 15 3 4-3 9-4 15-3V36c-6-1-11 0-15 3z '
    'M48 39v24',
  ),

  /// İman ustalığı (kandil).
  iman(
    'M48 27v7 M41 34h14 M42 34c-7 5-8 13-1 19h14c7-6 6-14-1-19 M43 53l-2 9h14'
    'l-2-9 M48 39c3 3 3.5 7 0 9-3.5-2-3-6 0-9z',
  ),

  /// Risale-i Nur ustalığı (ışık).
  risale(
    'M48 29L51.1 40.6L61.4 34.6L55.4 44.9L67 48L55.4 51.1L61.4 61.4L51.1 55.4'
    'L48 67L44.9 55.4L34.6 61.4L40.6 51.1L29 48L40.6 44.9L34.6 34.6'
    'L44.9 40.6Z',
  ),

  /// Kur'an-Hadis ustalığı (rahle).
  kuran(
    'M33 35c5-1 11 0 15 3 4-3 10-4 15-3v13c-5-1-11 0-15 3-4-3-10-4-15-3z '
    'M48 38v13 M37 55l22 11 M59 55L37 66',
  ),

  /// Siyer-Ahlak ustalığı (gül).
  siyer(
    'M48 67V50 M38 33c0 11 4 17 10 17s10-6 10-17l-5 4-5-9-5 9z M48 63c-3-6-7-9'
    '-12-8 1 6 5 9 12 8z',
  ),

  /// Onay ("yanlışın yok").
  check('M34 49l10 10 19-21');

  const IyMedalIcon(this.path, [this.number]);

  /// 96 × 96 kutuda çizgi simge.
  final String path;

  /// Simgenin altındaki sayı.
  final String? number;
}

/// Rozet madalyası: Cam'da sekiz köşeli yıldız, Oyun ve Modern'de kurdeleli
/// yuvarlak. [earned] değilse soluk ve dolgusuzdur (kilitli). Anlamını
/// yanındaki metin verir; ekran okuyucudan gizlidir.
class IyMedal extends StatelessWidget {
  /// Madalya; [size] genişliğidir.
  const IyMedal({
    required this.icon,
    required this.size,
    this.earned = true,
    super.key,
  });

  /// Simge.
  final IyMedalIcon icon;

  /// Genişlik (dp).
  final double size;

  /// Kazanıldı mı.
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final look = IyResultLook.of(iy.palette).medal;
    final ribbon = look.ribbon != null;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(size, ribbon ? size * 104 / 96 : size),
        painter: _MedalPainter(
          icon: icon,
          look: look,
          earned: earned,
          muted: iy.colors.textMuted,
          surface: iy.colors.surfaceSoft,
          outlined: iy.palette == IyPalette.oyun,
          fontFamily: iy.type.title.fontFamily,
        ),
      ),
    );
  }
}

class _MedalPainter extends CustomPainter {
  const _MedalPainter({
    required this.icon,
    required this.look,
    required this.earned,
    required this.muted,
    required this.surface,
    required this.outlined,
    required this.fontFamily,
  });

  final IyMedalIcon icon;
  final IyMedalLook look;
  final bool earned;
  final Color muted, surface;
  final bool outlined;
  final String? fontFamily;

  static const _octagram =
      'M48 2L61.5 15.5L80.5 15.5L80.5 34.5L94 48L80.5 61.5L80.5 80.5'
      'L61.5 80.5L48 94L34.5 80.5L15.5 80.5L15.5 61.5L2 48L15.5 34.5'
      'L15.5 15.5L34.5 15.5Z';
  static const _ribbon =
      'M26 52L16 100l16-8 12 10 8-44z M70 52l10 48-16-8-12 10-8-44z';

  Paint _fill(Color color) => Paint()..color = color;

  Paint _line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 96);
    final edge = earned ? look.rimEdge : muted;
    final rim = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: earned ? look.rim : [surface, surface],
      ).createShader(const Rect.fromLTWH(0, 0, 96, 96));
    final line = outlined ? 3.0 : 1.6;
    var center = const Offset(48, 48);
    var radius = 31.0;
    final ribbon = look.ribbon;
    if (ribbon != null) {
      final tails = parseSvgPath(_ribbon);
      canvas.drawPath(tails, _fill(earned ? ribbon : surface));
      if (outlined) canvas.drawPath(tails, _line(edge, line));
      center = const Offset(48, 42);
      radius = 27;
      canvas
        ..drawCircle(center, 38, rim)
        ..drawCircle(center, 38, _line(edge, line));
    } else {
      final star = parseSvgPath(_octagram);
      canvas
        ..drawPath(star, rim)
        ..drawPath(star, _line(edge, line));
    }
    canvas
      ..drawCircle(center, radius, _fill(earned ? look.disc : surface))
      ..drawCircle(center, radius, _line(earned ? look.discEdge : muted, 1.5));

    final ink = earned ? look.ink : muted;
    final scale = radius / 31;
    canvas
      ..translate(center.dx, center.dy)
      ..scale(scale)
      ..translate(-48, -48)
      ..drawPath(parseSvgPath(icon.path), _line(ink, 3));
    final number = icon.number;
    if (number != null) {
      final text = TextPainter(
        text: TextSpan(
          text: number,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text
        ..paint(canvas, Offset(48 - text.width / 2, 61 - text.height * .72))
        ..dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MedalPainter old) =>
      old.icon != icon ||
      old.look != look ||
      old.earned != earned ||
      old.muted != muted ||
      old.surface != surface;
}
