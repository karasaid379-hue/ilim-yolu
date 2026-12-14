import 'package:material_ui/material_ui.dart';

import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';

/// Oyun temasının 3B yüzü: düz renkli alt kenar [depth] kalınlığındadır ve
/// basılınca yüz aşağı kayar (alt kenar o kadar kısalır). Alt kenar için yer
/// ayrılır, böylece basınca yerleşim kımıldamaz.
///
/// "Hareketi azalt" açıkken kayma anlıktır.
class IyDepth extends StatelessWidget {
  /// 3B yüz kurar.
  const IyDepth({
    required this.decoration,
    required this.edge,
    required this.depth,
    required this.pressed,
    required this.child,
    this.pressFraction = IyDetail.pressDepthFraction,
    this.translucentFace = false,
    super.key,
  });

  /// Yüzün süslemesi (alt kenar gölgesi eklenir).
  final BoxDecoration decoration;

  /// Alt kenar rengi.
  final Color edge;

  /// Alt kenar kalınlığı (dp).
  final double depth;

  /// Basılı mı.
  final bool pressed;

  /// Basınca kaydığı kalınlık oranı (`.go:active` 10 → 6 = 0.6).
  final double pressFraction;

  /// Yüz dolgusu yarı saydamsa (sönük şık): alt kenar yüzün altına değil yalnızca
  /// dışına çizilir; yoksa kenar rengi saydam dolgudan görünür.
  final bool translucentFace;

  /// Yüzün içeriği.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = IyVisualSettings.of(context).reduceMotion;
    final shift = pressed ? depth * pressFraction : 0.0;
    return Padding(
      padding: EdgeInsets.only(bottom: depth),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: shift),
        duration: reduce
            ? Duration.zero
            : IyTheme.of(context).motion.pressSlide,
        builder: (context, s, child) => Transform.translate(
          offset: Offset(0, s),
          child: translucentFace
              ? CustomPaint(
                  painter: _OutsideEdgePainter(
                    edge: edge,
                    offset: depth - s,
                    radius: (decoration.borderRadius ?? BorderRadius.zero)
                        .resolve(Directionality.of(context)),
                  ),
                  child: DecoratedBox(decoration: decoration, child: child),
                )
              : DecoratedBox(
                  decoration: decoration.copyWith(
                    boxShadow: [
                      BoxShadow(color: edge, offset: Offset(0, depth - s)),
                      ...?decoration.boxShadow,
                    ],
                  ),
                  child: child,
                ),
        ),
        child: child,
      ),
    );
  }
}

/// Yüzün altına kayan kenar şeklini, yüzün kendisini çıkararak çizer.
class _OutsideEdgePainter extends CustomPainter {
  const _OutsideEdgePainter({
    required this.edge,
    required this.offset,
    required this.radius,
  });

  final Color edge;
  final double offset;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final face = radius.toRRect(Offset.zero & size);
    final path = Path.combine(
      PathOperation.difference,
      Path()..addRRect(face.shift(Offset(0, offset))),
      Path()..addRRect(face),
    );
    canvas.drawPath(path, Paint()..color = edge);
  }

  @override
  bool shouldRepaint(_OutsideEdgePainter old) =>
      old.edge != edge || old.offset != offset || old.radius != radius;
}
