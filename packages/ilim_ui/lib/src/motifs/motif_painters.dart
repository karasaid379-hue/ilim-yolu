import 'package:flutter/widgets.dart';

import '../tokens/iy_motifs.dart';
import 'motif_geometry.dart';

Path _polygon(List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (final p in points.skip(1)) {
    path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// Faset yıldızları (Nur yıldızı, beş köşeli) merkezden `shortestSide`
/// kadar yer kaplayacak biçimde çizen ortak çizici.
abstract class _FacetStarPainter extends CustomPainter {
  const _FacetStarPainter(this.opacity);

  /// Bütün yıldızın saydamlığı (0–1).
  final double opacity;

  List<MotifFacet> get facets;
  double get viewBox;
  double get strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / (viewBox * 2);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale);
    if (opacity < 1) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    }
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;
    for (final facet in facets) {
      final path = _polygon(facet.points);
      canvas
        ..drawPath(path, fill..color = facet.color)
        ..drawPath(path, stroke..color = facet.color);
    }
    if (opacity < 1) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FacetStarPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

/// Nur yıldızı (16 köşeli), `design/assets/motifs/nur-yildizi-16.svg`.
class NurStar16Painter extends _FacetStarPainter {
  /// [opacity] ile oluşturur.
  const NurStar16Painter({double opacity = 1}) : super(opacity);

  @override
  List<MotifFacet> get facets => _nurStar16;

  @override
  double get viewBox => IyNurStar16Tokens.viewBox;

  @override
  double get strokeWidth => IyNurStar16Tokens.strokeWidth;
}

/// Faset beş köşeli yıldız, `design/assets/motifs/yildiz-5-faset.svg`.
class FacetStar5Painter extends _FacetStarPainter {
  /// [opacity] ile oluşturur.
  const FacetStar5Painter({double opacity = 1}) : super(opacity);

  @override
  List<MotifFacet> get facets => _facetStar5;

  @override
  double get viewBox => IyFacetStar5Tokens.viewBox;

  @override
  double get strokeWidth => IyFacetStar5Tokens.strokeWidth;
}

final List<MotifFacet> _nurStar16 = nurStar16Facets();
final List<MotifFacet> _facetStar5 = facetStar5Facets();

/// Hatem (8 köşeli yıldız) kontur çizicisi. Renk ve kalınlık çağırandan gelir.
class Hatem8Painter extends CustomPainter {
  /// [color] ve [strokeWidth] ile çizgi; [fill] verilirse dolgu da çizilir.
  const Hatem8Painter({required this.color, this.strokeWidth = 1, this.fill});

  /// Çizgi rengi.
  final Color color;

  /// Çizgi kalınlığı (dp).
  final double strokeWidth;

  /// İsteğe bağlı dolgu rengi.
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    // Çizgi kalınlığı sığsın diye yarıçap biraz küçültülür.
    final radius = size.shortestSide / 2 - strokeWidth / 2;
    final path = _polygon(hatem8Points(size.center(Offset.zero), radius));
    if (fill != null) {
      canvas.drawPath(path, Paint()..color = fill!);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(Hatem8Painter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.fill != fill;
}

/// Oyun teması deseni (`oyun-desen.svg`): hatem karoları, [tile] dp kenarlı
/// ve her yöne tekrarlanır. [tile] verilmezse 64 dp'dir.
class OyunDesenPainter extends CustomPainter {
  /// Desen karosu [tile] dp olacak biçimde çizer.
  const OyunDesenPainter({this.tile = IyOyunDesenTokens.tile});

  /// Ekrandaki karo kenarı (dp).
  final double tile;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = tile / IyOyunDesenTokens.tile;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = IyOyunDesenTokens.strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..color = IyOyunDesenTokens.stroke;
    final dot = Paint()..color = IyOyunDesenTokens.dot;
    final hatems = [
      for (final c in oyunDesenHatemCenters())
        _polygon(hatem8Points(c, IyOyunDesenTokens.radius)),
    ];
    final dots = oyunDesenDots();
    final cols = (size.width / tile).ceil();
    final rows = (size.height / tile).ceil();
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        canvas
          ..save()
          ..clipRect(Rect.fromLTWH(c * tile, r * tile, tile, tile))
          ..translate(c * tile, r * tile)
          ..scale(scale);
        for (final p in hatems) {
          canvas.drawPath(p, line);
        }
        for (final (center, radius) in dots) {
          canvas.drawCircle(center, radius, dot);
        }
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(OyunDesenPainter oldDelegate) => oldDelegate.tile != tile;
}

/// Modern teması filigranı (`modern-yildiz.svg`): iç içe üç hatem ve bir
/// daire. [edge] kare kenarı (dp), [origin] sol üst köşedir; tuvaldeki
/// `background-size` ve `background-position` değerlerine karşılık gelir.
class ModernFiligranPainter extends CustomPainter {
  /// Filigranı [origin] noktasından başlayarak [edge] boyutunda çizer.
  const ModernFiligranPainter({
    this.edge = IyModernFiligranTokens.tile,
    this.origin = Offset.zero,
  });

  /// Kare kenarı (dp).
  final double edge;

  /// Sol üst köşenin konumu.
  final Offset origin;

  @override
  void paint(Canvas canvas, Size size) {
    const tile = IyModernFiligranTokens.tile;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = IyModernFiligranTokens.strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..color = IyModernFiligranTokens.stroke;
    const center = Offset(tile / 2, tile / 2);
    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..scale(edge / tile);
    canvas
      ..drawPath(
        _polygon(hatem8Points(center, modernFiligranHatemRadii[0])),
        line,
      )
      ..drawPath(
        _polygon(hatem8Points(center, modernFiligranHatemRadii[1])),
        line,
      )
      ..drawCircle(center, IyModernFiligranTokens.circleRadius, line)
      ..drawPath(
        _polygon(hatem8Points(center, modernFiligranHatemRadii[2])),
        line,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(ModernFiligranPainter oldDelegate) =>
      oldDelegate.edge != edge || oldDelegate.origin != origin;
}
