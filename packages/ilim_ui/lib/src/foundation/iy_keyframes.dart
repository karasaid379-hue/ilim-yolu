import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/iy_detail.dart';

/// CSS `linear-gradient(<açı>deg, ...)` davranışıyla degrade: eksen kutunun
/// oranına göre kayıp yönünü değiştirmez, açıyı korur (160° geniş ve kısa
/// kutuda da yukarıdan aşağıya doğru akar). Alignment ile verilen uçlar kutu
/// oranıyla ölçeklenir; bu dönüşüm onu CSS'in kurallarına çevirir.
class CssAngleGradientTransform extends GradientTransform {
  /// [degrees] derece cinsinden CSS açısıdır (0 = yukarı, saat yönünde).
  const CssAngleGradientTransform(this.degrees);

  /// CSS açısı (derece).
  final double degrees;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    if (bounds.height <= 0 || bounds.width <= 0) return null;
    final theta = degrees * math.pi / 180;
    final dx = math.sin(theta);
    final dy = -math.cos(theta);
    final length =
        (bounds.width * math.sin(theta)).abs() +
        (bounds.height * math.cos(theta)).abs();
    final cx = bounds.center.dx;
    final cy = bounds.center.dy;
    final beginX = cx - dx * length / 2;
    final beginY = cy - dy * length / 2;
    final a = dx * length / bounds.height;
    final b = dy * length / bounds.height;
    return Matrix4.identity()
      ..setEntry(0, 1, a)
      ..setEntry(1, 1, b)
      ..setEntry(0, 3, beginX - cx - a * bounds.top)
      ..setEntry(1, 3, beginY - b * bounds.top);
  }
}

/// CSS açılı degrade ([IyDetail.glassGradientAngle] varsayılan).
LinearGradient cssAngleGradient(
  List<Color> colors, {
  double degrees = IyDetail.glassGradientAngle,
  List<double>? stops,
}) => LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: colors,
  stops: stops,
  transform: CssAngleGradientTransform(degrees),
);

/// CSS anahtar karelerinin (`@keyframes`) bölüm başına zamanlama eğrisiyle
/// değerlendirilmesi. [stops] `(zaman 0–1, değer)` çiftleridir ve zamana göre
/// artan sıradadır.
double iyKeyframes(
  double t,
  List<(double, double)> stops, {
  Curve curve = Curves.linear,
}) {
  if (t <= stops.first.$1) return stops.first.$2;
  for (var i = 1; i < stops.length; i++) {
    final (t1, v1) = stops[i];
    if (t <= t1) {
      final (t0, v0) = stops[i - 1];
      final f = (t - t0) / (t1 - t0);
      return v0 + (v1 - v0) * curve.transform(f.clamp(0.0, 1.0));
    }
  }
  return stops.last.$2;
}

/// Oyun `.pop` anahtar kareleri: ölçek .3 → 1.2 (%50) → .95 (%75) → 1,
/// saydamlık 0 → 1 (%50'de tamam); her bölümde `cubic-bezier(.2,.9,.3,1.3)`.
({double scale, double opacity}) iyPopOyun(double t) {
  const curve = Cubic(
    IyDetail.popCurveOyun0,
    IyDetail.popCurveOyun1,
    IyDetail.popCurveOyun2,
    IyDetail.popCurveOyun3,
  );
  return (
    scale: iyKeyframes(t, const [
      (0, IyDetail.answerPopFromOyun),
      (0.5, IyDetail.popPeakOyun),
      (0.75, IyDetail.popSettleOyun),
      (1, 1),
    ], curve: curve),
    opacity: iyKeyframes(t, const [
      (0, 0),
      (0.5, 1),
      (1, 1),
    ], curve: curve).clamp(0.0, 1.0),
  );
}

/// Cam `.pop` anahtar kareleri: ölçek .5 → 1.12 (%45) → 1, saydamlık 0 → 1;
/// her bölümde `cubic-bezier(.2,.9,.3,1.2)`.
({double scale, double opacity}) iyPopCam(double t) {
  const curve = Cubic(
    IyDetail.popCurveCam0,
    IyDetail.popCurveCam1,
    IyDetail.popCurveCam2,
    IyDetail.popCurveCam3,
  );
  return (
    scale: iyKeyframes(t, const [
      (0, IyDetail.answerPopFromCam),
      (0.45, IyDetail.popPeakCam),
      (1, 1),
    ], curve: curve),
    opacity: iyKeyframes(t, const [
      (0, 0),
      (0.45, 1),
      (1, 1),
    ], curve: curve).clamp(0.0, 1.0),
  );
}

/// Yanlış şıkkın yatay sallanması: anahtar kareler eşit aralıklıdır
/// (0, a0, a1, ..., 0) ve her aralık `ease-in-out` ile ilerler.
double iyShake(double t, List<double> amplitudes) {
  final points = [0.0, ...amplitudes, 0.0];
  final x = (t * (points.length - 1)).clamp(0.0, points.length - 1.0);
  final i = x.floor().clamp(0, points.length - 2);
  final f = x - i;
  return points[i] +
      (points[i + 1] - points[i]) * Curves.easeInOut.transform(f);
}
