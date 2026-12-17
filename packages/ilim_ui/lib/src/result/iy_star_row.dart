import 'dart:math' as math;

import 'package:ilim_core/ilim_core.dart' show scoreStarThresholds;
import 'package:material_ui/material_ui.dart';

import '../score/score_shapes.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';

/// Tur sonundaki üç yıldız; [lit] tanesi yanık (tur sonu katmanı ve sonuç
/// ekranı).
///
/// Yıldızlar grafik nesnedir: kart zemininde en az 3:1 seçilmelidir (dolu da
/// boş da). Oyun'da yıldızın lacivert dış çizgisi bunu sağlar (tuval). Cam ve
/// Modern'de yıldız, puan barının eşik yıldızının tokenlarıyla çizilir
/// (`IyScoreStarLook`): yanık yıldız `on` degradesi ve `outline` çizgisi,
/// sönük yıldız `offFill` dolgusu ve `off` çizgisi (Modern'de sönük yıldız
/// görünür kalır).
class IyStarRow extends StatelessWidget {
  /// Yıldız satırı. [label] ekran okuyucu etiketidir ("2 yıldız"). [large]
  /// sonuç ekranının büyük, ortası yüksek dizilişidir.
  const IyStarRow({
    required this.lit,
    required this.label,
    this.large = false,
    super.key,
  });

  /// Yanık yıldız sayısı (0–3).
  final int lit;

  /// Ekran okuyucu etiketi.
  final String label;

  /// Sonuç ekranının boyu.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final (double side, double middle) = switch ((palette, large)) {
      (IyPalette.oyun, true) => (
        IyDetail.resultStarSideOyun,
        IyDetail.resultStarMiddleOyun,
      ),
      (IyPalette.camNight || IyPalette.camDay, true) => (
        IyDetail.resultStarSideCam,
        IyDetail.resultStarMiddleCam,
      ),
      (IyPalette.oyun, false) => (
        IyDetail.overlayStarSizeOyun,
        IyDetail.overlayStarSizeOyun,
      ),
      (IyPalette.modern, _) => (
        IyDetail.overlayStarSizeModern,
        IyDetail.overlayStarSizeModern,
      ),
      _ => (IyDetail.overlayStarSizeCam, IyDetail.overlayStarSizeCam),
    };
    final header = iy.score.header;
    final star = iy.score.star;
    _StarPainter painterFor(bool on) {
      if (palette == IyPalette.oyun) {
        return _StarPainter(
          fill: on
              ? header.iconFill
              : [
                  IyDetail.overlayStarOffTopOyun,
                  IyDetail.overlayStarOffBottomOyun,
                ],
          stops: on ? header.iconStops : const [0, 1],
          stroke: header.iconStroke,
        );
      }
      return _StarPainter(
        fill: on ? star.on : [star.offFill, star.offFill],
        stops: on ? star.onStops : const [0, 1],
        stroke: on
            ? (star.outlineWidth > 0 && star.outline.a > 0
                  ? star.outline
                  : null)
            : star.off,
      );
    }

    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: palette == IyPalette.modern
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          // Sonuç ekranında orta yıldız yukarıda, yanlar aşağıda durur.
          crossAxisAlignment: large
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < scoreStarThresholds.length; i++) ...[
              if (i > 0) SizedBox(width: large ? iy.spacing.s : iy.spacing.xs),
              Padding(
                padding: EdgeInsets.only(
                  top: large && i != 1 ? (middle - side) : 0,
                ),
                child: Transform.rotate(
                  angle: large && palette == IyPalette.oyun
                      ? (i - 1) * math.pi / 10
                      : 0,
                  child: CustomPaint(
                    size: Size.square(i == 1 ? middle : side),
                    painter: painterFor(i < lit),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.fill, required this.stops, this.stroke});

  final List<Color> fill;
  final List<double> stops;
  final Color? stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24;
    canvas
      ..save()
      ..scale(s);
    final path = scoreStarIconPath();
    const box = Rect.fromLTWH(0, 0, 24, 24);
    canvas.drawPath(path, Paint()..shader = verticalShader(box, fill, stops));
    final line = stroke;
    if (line != null) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = IyDetail.overlayStarStroke
          ..color = line,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill || old.stops != stops || old.stroke != stroke;
}
