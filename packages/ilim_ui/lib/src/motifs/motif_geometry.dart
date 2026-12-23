import 'dart:math' as math;
import 'dart:ui';

import '../tokens/iy_motifs.dart';

/// Faset yıldızın bir üçgeni ve dolgu rengi.
class MotifFacet {
  /// Köşeler (merkez, iç köşe, uç) ve renkle oluşturur.
  const MotifFacet(this.points, this.color);

  /// Üç köşe; sıra SVG `points` özniteliğiyle aynıdır.
  final List<Offset> points;

  /// Dolgu (ve dikiş çizgisi) rengi.
  final Color color;
}

Offset _polar(double radius, double degrees) {
  final a = degrees * math.pi / 180;
  return Offset(radius * math.cos(a), radius * math.sin(a));
}

List<MotifFacet> _facetStar({
  required int rays,
  required double Function(int ray) tipRadius,
  required double innerRadius,
  required List<Color> colors,
}) {
  final step = 360 / rays;
  final facets = <MotifFacet>[];
  for (var k = 0; k < rays; k++) {
    final angle = -90 + step * k;
    final tip = _polar(tipRadius(k), angle);
    final left = _polar(innerRadius, angle - step / 2);
    final right = _polar(innerRadius, angle + step / 2);
    facets
      ..add(MotifFacet([Offset.zero, left, tip], colors[2 * k]))
      ..add(MotifFacet([Offset.zero, right, tip], colors[2 * k + 1]));
  }
  return facets;
}

/// Nur yıldızı (16 köşeli): 32 yüzey, merkez `(0,0)`, en büyük yarıçap 100.
List<MotifFacet> nurStar16Facets() => _facetStar(
  rays: 16,
  tipRadius: (k) =>
      IyNurStar16Tokens.tipRadii[k % IyNurStar16Tokens.tipRadii.length],
  innerRadius: IyNurStar16Tokens.innerRadius,
  colors: IyNurStar16Tokens.facets,
);

/// Faset beş köşeli yıldız: 10 yüzey, merkez `(0,0)`, uç yarıçapı 100.
List<MotifFacet> facetStar5Facets() => _facetStar(
  rays: 5,
  tipRadius: (_) => IyFacetStar5Tokens.tipRadius,
  innerRadius: IyFacetStar5Tokens.innerRadius,
  colors: IyFacetStar5Tokens.facets,
);

/// Hatem (8 köşeli yıldız, iki karenin birleşimi): 16 köşe, üst uçtan
/// saat yönünde, uç ve iç köşe dönüşümlü.
List<Offset> hatem8Points(Offset center, double radius) {
  final inner = radius * math.cos(math.pi / 4) / math.cos(math.pi / 8);
  return [
    for (var j = 0; j < 8; j++) ...[
      center + _polar(radius, -90 + 45.0 * j),
      center + _polar(inner, -67.5 + 45.0 * j),
    ],
  ];
}

/// Oyun deseni karosundaki hatem merkezleri: ortada bir, köşelerde dört
/// (karo kenarı `tile`).
List<Offset> oyunDesenHatemCenters() {
  const t = IyOyunDesenTokens.tile;
  return const [
    Offset(t / 2, t / 2),
    Offset(0, 0),
    Offset(t, 0),
    Offset(0, t),
    Offset(t, t),
  ];
}

/// Oyun deseni karosundaki nokta merkezleri ve yarıçapları: kenar
/// ortalarında dört küçük, ortada bir büyük.
List<(Offset, double)> oyunDesenDots() {
  const t = IyOyunDesenTokens.tile;
  return const [
    (Offset(t / 2, 0), IyOyunDesenTokens.dotRadius),
    (Offset(0, t / 2), IyOyunDesenTokens.dotRadius),
    (Offset(t, t / 2), IyOyunDesenTokens.dotRadius),
    (Offset(t / 2, t), IyOyunDesenTokens.dotRadius),
    (Offset(t / 2, t / 2), IyOyunDesenTokens.centerDotRadius),
  ];
}

/// Modern filigranındaki hatem yarıçapları, dıştan içe (daire ikinci
/// sıradadır ve ayrıca çizilir).
const List<double> modernFiligranHatemRadii = [
  IyModernFiligranTokens.outerRadius,
  IyModernFiligranTokens.midRadius,
  IyModernFiligranTokens.innerRadius,
];
