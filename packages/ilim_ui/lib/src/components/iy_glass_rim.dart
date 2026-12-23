import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import '../tokens/iy_components.dart' show fadeColor;
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';

/// Cam yüzeylerin ortak kenar reçetesi: dört kenarda eşit kalınlıkta tek renk
/// çerçeve ve (varsa) üst iç ışık.
///
/// Tuvaldeki her cam yüzeyin `border: 1px solid ...` ve
/// `box-shadow: inset 0 1px 0 ...` çifti buradan çizilir: cam kart, kutu,
/// düğme, hap, segment izi, şık, geri bildirim hapı, süre çubuğu izi, geri sayım
/// diski ve seri rozeti. Işık kenar çizgisinin üstüne binmez; çizginin içinde,
/// köşe yarıçapını izleyerek çizilir ve yan kenarlara doğru incelerek söner.
@immutable
class IyGlassRim {
  /// Kenar reçetesi.
  const IyGlassRim({
    required this.border,
    this.width = IyDetail.glassRimWidth,
    this.sheen,
  });

  /// Bir cam tarifinin kenarı ve ışığı.
  factory IyGlassRim.of(GlassSpec spec) => IyGlassRim(
    border: spec.border,
    width: spec.borderWidth,
    sheen: spec.highlight,
  );

  /// Çerçeve rengi.
  final Color border;

  /// Çerçeve kalınlığı (dp); dört kenarda aynıdır.
  final double width;

  /// Üst iç ışık rengi; `null` ya da saydamsa çizilmez.
  final Color? sheen;

  /// Işık çizilecek mi.
  bool get hasSheen => sheen != null && sheen!.a > 0;

  /// Saydamlığı [opacity] ile çarpılmış kopya (okuma süresi, sönük şık).
  IyGlassRim faded(double opacity) => opacity >= 1
      ? this
      : IyGlassRim(
          border: fadeColor(border, opacity),
          width: width,
          sheen: sheen == null ? null : fadeColor(sheen!, opacity),
        );

  /// "Şeffaflığı azalt": çerçeve [background] üstüne birleştirilmiş opak renk
  /// olur; ışık opak dolgunun üstünde kalır.
  IyGlassRim opaqueOver(Color background) => IyGlassRim(
    border: overlayColor(border, background),
    width: width,
    sheen: sheen,
  );

  /// Değerler arası geçiş.
  static IyGlassRim lerp(IyGlassRim a, IyGlassRim b, double t) => IyGlassRim(
    border: Color.lerp(a.border, b.border, t)!,
    width: lerpDouble(a.width, b.width, t)!,
    sheen: Color.lerp(
      a.sheen ?? const Color(0x00FFFFFF),
      b.sheen ?? const Color(0x00FFFFFF),
      t,
    ),
  );

  @override
  bool operator ==(Object other) =>
      other is IyGlassRim &&
      other.border == border &&
      other.width == width &&
      other.sheen == sheen;

  @override
  int get hashCode => Object.hash(border, width, sheen);
}

/// [rim]i çocuğun üstüne çizer (kenar ve üst iç ışık). Çocuk genellikle cam
/// dolgusunu çizen kutudur; içerik kenara değmediği için ön planda çizmek
/// tuvaldeki sırayla aynı görünür.
///
/// Köşe [radius] ile ya da [circle] doğruysa daire olarak alınır.
class IyGlassFinish extends StatelessWidget {
  /// Kenarı kurar.
  const IyGlassFinish({
    required this.rim,
    this.radius = BorderRadius.zero,
    this.circle = false,
    this.child,
    super.key,
  });

  /// Kenar reçetesi.
  final IyGlassRim rim;

  /// Köşe yarıçapı.
  final BorderRadius radius;

  /// Şekil daire mi.
  final bool circle;

  /// Dolgu ve içerik.
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: IyGlassRimPainter(
      rim: rim,
      radius: radius,
      circle: circle,
    ),
    child: child,
  );
}

/// [IyGlassRim] çizicisi. Testler ve başka çiziciler için açıktır.
class IyGlassRimPainter extends CustomPainter {
  /// Çizici kurar.
  const IyGlassRimPainter({
    required this.rim,
    this.radius = BorderRadius.zero,
    this.circle = false,
  });

  /// Kenar reçetesi.
  final IyGlassRim rim;

  /// Köşe yarıçapı.
  final BorderRadius radius;

  /// Şekil daire mi.
  final bool circle;

  /// [size] kutusunun dış şekli.
  RRect outerShape(Size size) {
    final rect = Offset.zero & size;
    return circle
        ? RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2))
        : radius.toRRect(rect);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final outer = outerShape(size);
    final w = rim.width.clamp(0.0, size.shortestSide / 2);
    final inner = outer.deflate(w);
    if (rim.hasSheen && !inner.isEmpty) {
      // CSS `inset 0 1px 0`: iç şekil ile 1 dp aşağı kaymış kopyası arasındaki
      // hilal. Üstte tam kalınlıkta, köşelerde incelir, yanlarda sıfırlanır.
      final band = Path.combine(
        PathOperation.difference,
        Path()..addRRect(inner),
        Path()
          ..addRRect(inner.shift(const Offset(0, IyDetail.glassSheenOffset))),
      );
      canvas
        ..save()
        ..clipRRect(inner)
        ..drawPath(
          band,
          Paint()
            ..color = rim.sheen!
            ..maskFilter = const MaskFilter.blur(
              BlurStyle.normal,
              IyDetail.glassSheenSoftness,
            ),
        )
        ..restore();
    }
    if (w > 0 && rim.border.a > 0) {
      canvas.drawDRRect(outer, inner, Paint()..color = rim.border);
    }
  }

  @override
  bool shouldRepaint(IyGlassRimPainter old) =>
      old.rim != rim || old.radius != radius || old.circle != circle;
}
