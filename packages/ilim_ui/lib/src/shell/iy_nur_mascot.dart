import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../foundation/iy_visual_settings.dart';
import '../foundation/svg_path.dart';
import '../theme/iy_theme.dart';
import 'iy_box.dart';

/// Maskot Nur'un yüzü: sarı yuvarlak içinde alevli kandil
/// (`Oyun-Hazir.dc.html` satır içi SVG). Yalnızca Oyun temasında çizilir.
///
/// Nur hafifçe sallanır ve alevi titrer; "hareketi azalt" ve pil dostu
/// kipte durağandır (döngü yok). Süs olduğundan ekran okuyucudan gizlidir.
class IyNurMascot extends StatefulWidget {
  /// Maskot kurar.
  const IyNurMascot({super.key});

  @override
  State<IyNurMascot> createState() => _IyNurMascotState();
}

class _IyNurMascotState extends State<IyNurMascot>
    with SingleTickerProviderStateMixin {
  // Devir süresi `motion.mascotCycle` (sallanma 2,6 sn ve alev 1,2 sn'nin ortak
  // katı); tema bağımlılığı olduğundan didChangeDependencies'te atanır.
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = IyTheme.of(context).motion.mascotCycle;
    final animate = IyVisualSettings.of(context).animateBackground;
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final s = iy.shell;
    // Durağan yüz (kutu) bir kez kurulur; alev, çizicinin kendisi denetleyiciyi
    // dinleyerek yeniden boyanır (yeniden kurulum yok). Her karede yalnızca
    // sallanma dönüşümü kurulur.
    final face = RepaintBoundary(
      child: IyBox(
        look: s.nurBox,
        minWidth: s.nurSize,
        minHeight: s.nurSize,
        alignment: Alignment.center,
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(s.nurGlyph),
            painter: _NurPainter(
              stroke: iy.colors.text,
              flameColor: s.nurFlame,
              strokeWidth: s.nurStroke,
              cycle: _controller,
            ),
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          child: face,
          builder: (context, child) {
            final t = _controller.value;
            // Sallanma: 6 devir, 0 → −4 dp → 0.
            final bob = -4 * (1 - math.cos(2 * math.pi * 6 * t)) / 2;
            return Transform.translate(offset: Offset(0, bob), child: child);
          },
        ),
      ),
    );
  }
}

const List<String> _lampPaths = [
  'M4 19c0-3 4.5-5 11-5s11 2 11 5-4.5 4-11 4-11-1-11-4z',
  'M26 18l3-2',
  'M12 14c0-2 1.3-3.5 3-3.5s3 1.5 3 3.5',
  'M11 23l-1 4h10l-1-4',
];
const String _flamePath = 'M29 9.5c1.3 1.3 1.3 3.2 0 4.3-1.3-1.1-1.3-3 0-4.3z';

/// Yollar bir kez ayrıştırılır (her karede değil).
final List<Path> _lamp = [for (final d in _lampPaths) parseSvgPath(d)];
final Path _flame = parseSvgPath(_flamePath);

class _NurPainter extends CustomPainter {
  _NurPainter({
    required this.stroke,
    required this.flameColor,
    required this.strokeWidth,
    required this.cycle,
  }) : super(repaint: cycle);

  final Color stroke;
  final Color flameColor;
  final double strokeWidth;

  /// Maskot devri (0–1); alev 13 devirde titrer.
  final Animation<double> cycle;

  @override
  void paint(Canvas canvas, Size size) {
    final flame = (1 - math.cos(2 * math.pi * 13 * cycle.value)) / 2;
    canvas
      ..save()
      ..scale(size.width / 32);
    final line = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final path in _lamp) {
      canvas.drawPath(path, line);
    }
    canvas
      ..save()
      ..translate(29, 13)
      ..scale(1 + 0.15 * flame, 1 - 0.10 * flame)
      ..translate(-29, -13)
      ..drawPath(_flame, Paint()..color = flameColor)
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_NurPainter old) =>
      old.stroke != stroke ||
      old.flameColor != flameColor ||
      old.strokeWidth != strokeWidth ||
      old.cycle != cycle;
}
