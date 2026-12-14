import 'package:material_ui/material_ui.dart';

/// CSS `box-shadow: inset ...` karşılığı: gölgeler şeklin içinde, arka planın
/// üstünde ve içeriğin altında çizilir. Yayılma ([BoxShadow.spreadRadius])
/// desteklenmez; ofset ve bulanıklık desteklenir.
class IyInsetShadow extends StatelessWidget {
  /// İç gölge kurar. [circle] doğruysa şekil dairedir, yoksa [radius] ile
  /// yuvarlatılmış dikdörtgendir.
  const IyInsetShadow({
    required this.shadows,
    this.radius = BorderRadius.zero,
    this.circle = false,
    this.child,
    super.key,
  });

  /// İç gölgeler (sırayla çizilir).
  final List<BoxShadow> shadows;

  /// Köşe yarıçapı.
  final BorderRadius radius;

  /// Şekil daire mi.
  final bool circle;

  /// İçerik.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (shadows.isEmpty) return child ?? const SizedBox.shrink();
    return CustomPaint(
      painter: _InsetShadowPainter(shadows, radius, circle),
      child: child,
    );
  }
}

class _InsetShadowPainter extends CustomPainter {
  const _InsetShadowPainter(this.shadows, this.radius, this.circle);

  final List<BoxShadow> shadows;
  final BorderRadius radius;
  final bool circle;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = circle
        ? (Path()..addOval(rect))
        : (Path()..addRRect(radius.toRRect(rect)));
    canvas
      ..save()
      ..clipPath(shape);
    for (final s in shadows) {
      final hole = shape.shift(s.offset);
      final outside = Path.combine(
        PathOperation.difference,
        Path()..addRect(rect.inflate(s.blurRadius * 2 + 200)),
        hole,
      );
      canvas.drawPath(
        outside,
        Paint()
          ..color = s.color
          ..maskFilter = s.blurRadius > 0
              ? MaskFilter.blur(BlurStyle.normal, s.blurSigma)
              : null,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InsetShadowPainter old) =>
      old.shadows != shadows || old.radius != radius || old.circle != circle;
}

/// CSS `box-shadow` gibi yalnızca kenarın dışına düşen gölge (kutunun içine
/// girmez; yarı saydam dolgunun altı kararmaz). Yarı saydam cam yüzeylerin
/// ışıma ve düşen gölgeleri için kullanılır.
class IyOuterShadow extends StatelessWidget {
  /// Dış gölge kurar.
  const IyOuterShadow({
    required this.shadows,
    required this.radius,
    this.child,
    super.key,
  });

  /// Gölgeler.
  final List<BoxShadow> shadows;

  /// Köşe yarıçapı.
  final BorderRadius radius;

  /// İçerik.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (shadows.isEmpty) return child ?? const SizedBox.shrink();
    return CustomPaint(
      painter: _OuterShadowPainter(shadows, radius),
      child: child,
    );
  }
}

class _OuterShadowPainter extends CustomPainter {
  const _OuterShadowPainter(this.shadows, this.radius);

  final List<BoxShadow> shadows;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = radius.toRRect(Offset.zero & size);
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(
        Rect.fromLTWH(-400, -400, size.width + 800, size.height + 800),
      ),
      Path()..addRRect(rrect),
    );
    canvas
      ..save()
      ..clipPath(outside);
    for (final s in shadows) {
      canvas.drawRRect(
        rrect.shift(s.offset).inflate(s.spreadRadius),
        s.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OuterShadowPainter old) =>
      old.shadows != shadows || old.radius != radius;
}
