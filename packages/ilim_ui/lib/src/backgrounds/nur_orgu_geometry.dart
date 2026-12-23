import 'dart:math' as math;
import 'dart:ui';

import '../motifs/motif_geometry.dart';
import '../tokens/iy_nur_orgu.dart';

/// Nur Örgüsü kafesinin bir karosu (`zl-base` deseni), karonun sol üst köşesi
/// [origin] olacak biçimde: ortada iki kareden oluşan 8 köşeli yıldız ve
/// yıldızın uçlarından karo kenarlarına ve köşelerine giden çizgiler.
/// Düğümlerdeki küçük karolar [nurOrguLatticePath] içinde bir kez eklenir.
void _addTile(Path path, Offset origin) {
  const t = IyNurOrguTokens.latticeTile;
  const r = IyNurOrguTokens.latticeStarRadius;
  final q = r / math.sqrt2;
  final c = origin + const Offset(t / 2, t / 2);
  Offset p(double x, double y) => c + Offset(x, y);
  Offset o(double x, double y) => origin + Offset(x, y);
  path
    // Eşkenar dörtgen (uçlar eksenlerde).
    ..moveTo(p(0, -r).dx, p(0, -r).dy)
    ..lineTo(p(r, 0).dx, p(r, 0).dy)
    ..lineTo(p(0, r).dx, p(0, r).dy)
    ..lineTo(p(-r, 0).dx, p(-r, 0).dy)
    ..close()
    // Kare (köşeler köşegenlerde).
    ..moveTo(p(-q, -q).dx, p(-q, -q).dy)
    ..lineTo(p(q, -q).dx, p(q, -q).dy)
    ..lineTo(p(q, q).dx, p(q, q).dy)
    ..lineTo(p(-q, q).dx, p(-q, q).dy)
    ..close();
  void line(Offset a, Offset b) => path
    ..moveTo(a.dx, a.dy)
    ..lineTo(b.dx, b.dy);
  line(p(r, 0), o(t, t / 2));
  line(p(-r, 0), o(0, t / 2));
  line(p(0, -r), o(t / 2, 0));
  line(p(0, r), o(t / 2, t));
  line(p(q, q), o(t, t));
  line(p(-q, -q), o(0, 0));
  line(p(q, -q), o(t, 0));
  line(p(-q, q), o(0, t));
}

/// [area] alanını örten Nur Örgüsü kafesi (karolar `(0,0)`'dan başlar).
/// Tek bir yol olarak çizildiğinde karo sınırlarında çift kat oluşmaz.
Path nurOrguLatticePath(Rect area) {
  const t = IyNurOrguTokens.latticeTile;
  const n = IyNurOrguTokens.latticeNodeRadius;
  final c0 = (area.left / t).floor();
  final c1 = (area.right / t).ceil();
  final r0 = (area.top / t).floor();
  final r1 = (area.bottom / t).ceil();
  final path = Path();
  for (var j = r0; j < r1; j++) {
    for (var i = c0; i < c1; i++) {
      _addTile(path, Offset(i * t, j * t));
    }
  }
  for (var j = r0; j <= r1; j++) {
    for (var i = c0; i <= c1; i++) {
      final x = i * t;
      final y = j * t;
      path
        ..moveTo(x, y - n)
        ..lineTo(x + n, y)
        ..lineTo(x, y + n)
        ..lineTo(x - n, y)
        ..close();
    }
  }
  return path;
}

/// Faset yıldızın dış çizgisi: uç, sağ iç köşe, sonraki uç, … (gündüz
/// konturu, tuvaldeki `fill="none"` çokgen).
Path facetStarOutlinePath(List<MotifFacet> facets) {
  final path = Path();
  for (var k = 0; k < facets.length ~/ 2; k++) {
    final tip = facets[2 * k + 1].points[2];
    final right = facets[2 * k + 1].points[1];
    if (k == 0) {
      path.moveTo(tip.dx, tip.dy);
    } else {
      path.lineTo(tip.dx, tip.dy);
    }
    path.lineTo(right.dx, right.dy);
  }
  return path..close();
}

/// Yüzeyleri ayrı yollar olarak hazırlar.
List<(Path, Color)> facetPaths(List<MotifFacet> facets) => [
  for (final f in facets)
    (
      Path()
        ..moveTo(f.points[0].dx, f.points[0].dy)
        ..lineTo(f.points[1].dx, f.points[1].dy)
        ..lineTo(f.points[2].dx, f.points[2].dy)
        ..close(),
      f.color,
    ),
];
