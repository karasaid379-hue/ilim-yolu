import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';

/// [IyResultDots] satırındaki bir sorunun durumu.
enum IyResultDot {
  /// Doğru cevap: dolu şerit (başarı rengi).
  correct,

  /// Yanlış cevap: ortasından kırık şerit (hata rengi).
  wrong,

  /// Boş (süre doldu): içi boş, çerçeveli şerit (koyu altın).
  empty,

  /// Şu anki soru: dolu şerit (vurgu rengi).
  current,

  /// Henüz sorulmamış soru: soluk şerit.
  upcoming,
}

/// Modern yarışma ekranında puan barının altındaki "Soru sonuçları" satırı
/// (tuval Modern-Soru: soru başına bir şerit, 6 dp yükseklik, 6 dp ara).
///
/// Renk tek başına bilgi taşımaz: doğru dolu, yanlış ortasından kırık, boş
/// içi boş çerçeveli şerittir; şu anki soru vurgu rengindedir. Ekran okuyucu
/// satırı tek bir görsel olarak [semanticLabel] ile okur (ör. "Soru
/// sonuçları: 3 doğru, 1 yanlış, 1 boş"). Çok soruda şeritler arası boşluk
/// daralır, satır taşmaz. Animasyon yoktur.
class IyResultDots extends StatelessWidget {
  /// Satır kurar.
  const IyResultDots({
    required this.dots,
    required this.semanticLabel,
    super.key,
  });

  /// Soruların durumu (soru sırasıyla).
  final List<IyResultDot> dots;

  /// Ekran okuyucu etiketi (ARB'den).
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: IyDetail.resultDotHeight,
          width: double.infinity,
          child: CustomPaint(
            painter: _DotsPainter(
              dots: dots,
              gap: iy.spacing.xs,
              correct: c.success,
              wrong: c.error,
              empty: c.gold,
              current: c.accent,
              upcoming: iy.score.badge.dotOff,
            ),
          ),
        ),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter({
    required this.dots,
    required this.gap,
    required this.correct,
    required this.wrong,
    required this.empty,
    required this.current,
    required this.upcoming,
  });

  final List<IyResultDot> dots;
  final double gap;
  final Color correct, wrong, empty, current, upcoming;

  @override
  void paint(Canvas canvas, Size size) {
    final n = dots.length;
    if (n == 0 || size.width <= 0) return;
    // Şeritler arası boşluk, şerit genişliğinin yarısını geçmez.
    final space = math.min(gap, size.width / n / 3);
    final width = (size.width - space * (n - 1)) / n;
    final h = size.height;
    final radius = Radius.circular(h / 2);
    for (var i = 0; i < n; i++) {
      final rect = Rect.fromLTWH(i * (width + space), 0, width, h);
      switch (dots[i]) {
        case IyResultDot.correct:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, radius),
            Paint()..color = correct,
          );
        case IyResultDot.wrong:
          // Ortasından kırık: iki yarım şerit.
          final cut = math.min(IyDetail.resultDotBreak, width / 3);
          final half = (width - cut) / 2;
          final paint = Paint()..color = wrong;
          canvas
            ..drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(rect.left, 0, half, h),
                radius,
              ),
              paint,
            )
            ..drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(rect.right - half, 0, half, h),
                radius,
              ),
              paint,
            );
        case IyResultDot.empty:
          const stroke = IyDetail.resultDotStroke;
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect.deflate(stroke / 2), radius),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = stroke
              ..color = empty,
          );
        case IyResultDot.current:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, radius),
            Paint()..color = current,
          );
        case IyResultDot.upcoming:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, radius),
            Paint()..color = upcoming,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      !_sameDots(old.dots, dots) ||
      old.gap != gap ||
      old.correct != correct ||
      old.wrong != wrong ||
      old.empty != empty ||
      old.current != current ||
      old.upcoming != upcoming;

  static bool _sameDots(List<IyResultDot> a, List<IyResultDot> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
