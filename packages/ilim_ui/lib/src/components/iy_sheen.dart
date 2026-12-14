import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../foundation/iy_keyframes.dart';
import '../foundation/iy_visual_settings.dart';
import '../tokens/iy_detail.dart';

/// Cam birincil düğmelerin üstünde 5,5 sn'lik döngüde soldan sağa kayan beyaz
/// parıltı bandı (tuval `.sheen::after`). "Hareketi azalt" açıkken çizilmez.
///
/// Kutuyu [radius] ile kırpar; dokunmayı engellemez.
class IySheen extends StatefulWidget {
  /// Parıltı kurar.
  const IySheen({required this.radius, this.child, super.key});

  /// Parıltının kırpıldığı köşe.
  final BorderRadius radius;

  /// Parıltının altındaki içerik.
  final Widget? child;

  @override
  State<IySheen> createState() => _IySheenState();
}

class _IySheenState extends State<IySheen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: IyDetail.sheenPeriodMs ~/ 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (IyVisualSettings.of(context).reduceMotion) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = IyVisualSettings.of(context).reduceMotion;
    if (reduce) return widget.child ?? const SizedBox.shrink();
    return Stack(
      fit: StackFit.passthrough,
      children: [
        ?widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: widget.radius,
                child: CustomPaint(painter: _SheenPainter(_controller)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SheenPainter extends CustomPainter {
  _SheenPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    // `0%, 62% { left: -60% } 100% { left: 130% }`, ikinci bölüm ease-in-out.
    final v = animation.value;
    final span = 1 - IyDetail.sheenHold;
    final f = v <= IyDetail.sheenHold
        ? 0.0
        : Curves.easeInOut.transform((v - IyDetail.sheenHold) / span);
    final left =
        size.width *
        (IyDetail.sheenFrom + (IyDetail.sheenTo - IyDetail.sheenFrom) * f);
    final width = size.width * IyDetail.sheenWidth;
    final band = Rect.fromLTWH(0, 0, width, size.height);
    final skew = math.tan(IyDetail.sheenSkewDeg * math.pi / 180);
    canvas
      ..save()
      ..translate(left + width / 2, size.height / 2)
      ..transform(Matrix4.identity().storage..[4] = skew)
      ..translate(-width / 2, -size.height / 2);
    final clear = IyDetail.sheenColor.withValues(alpha: 0);
    canvas
      ..drawRect(
        band,
        Paint()
          ..shader = cssAngleGradient([
            clear,
            IyDetail.sheenColor,
            clear,
          ], degrees: IyDetail.sheenAngleDeg).createShader(band),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SheenPainter old) => old.animation != animation;
}
