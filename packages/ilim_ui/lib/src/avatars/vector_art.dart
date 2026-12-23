import 'package:flutter/widgets.dart';

/// `tools/svg_kod` tarafından SVG'den üretilen bir çizimin ortak biçimi.
///
/// [paint], çizimi `(0,0)-(width,height)` kutusunda çizer; ölçekleme
/// [VectorArtPainter] ile yapılır.
@immutable
class VectorArt {
  /// Genişlik, yükseklik ve çizici işleviyle oluşturur.
  const VectorArt(this.width, this.height, this.paint);

  /// Çizim alanının genişliği (SVG `viewBox`).
  final double width;

  /// Çizim alanının yüksekliği.
  final double height;

  /// Tuvale çizer.
  final void Function(Canvas canvas) paint;

  /// Oranı koruyarak [size] içine sığdırır ve ortalar.
  void paintFitted(Canvas canvas, Size size) {
    final scale = size.width / width < size.height / height
        ? size.width / width
        : size.height / height;
    canvas
      ..save()
      ..translate(
        (size.width - width * scale) / 2,
        (size.height - height * scale) / 2,
      )
      ..scale(scale);
    paint(canvas);
    canvas.restore();
  }
}

/// [VectorArt] çizen [CustomPainter].
class VectorArtPainter extends CustomPainter {
  /// [art] çizimini boyuta sığdırarak çizer.
  const VectorArtPainter(this.art);

  /// Çizilecek sanat.
  final VectorArt art;

  @override
  void paint(Canvas canvas, Size size) => art.paintFitted(canvas, size);

  @override
  bool shouldRepaint(VectorArtPainter oldDelegate) => oldDelegate.art != art;
}

/// SVG `mask`: parlaklığı alfa olarak kullanan `dstIn` boyası
/// (vector_graphics çalışma zamanındaki davranışla aynı).
final Paint vectorMaskPaint = Paint()
  ..blendMode = BlendMode.dstIn
  ..colorFilter = const ColorFilter.matrix(<double>[
    0, 0, 0, 0, 0, //
    0, 0, 0, 0, 0, //
    0, 0, 0, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
  ]);

/// Üretilen kodun kullandığı yol kurucusu: `M` taşı, `L` çizgi, `C` kübik
/// eğri, `Z` kapat; [coords] sırayla tüketilir.
Path buildVectorPath(
  String verbs,
  List<double> coords, {
  bool evenOdd = false,
}) {
  final path = Path()
    ..fillType = evenOdd ? PathFillType.evenOdd : PathFillType.nonZero;
  var i = 0;
  for (final v in verbs.codeUnits) {
    switch (v) {
      case 0x4D: // M
        path.moveTo(coords[i], coords[i + 1]);
        i += 2;
      case 0x4C: // L
        path.lineTo(coords[i], coords[i + 1]);
        i += 2;
      case 0x43: // C
        path.cubicTo(
          coords[i],
          coords[i + 1],
          coords[i + 2],
          coords[i + 3],
          coords[i + 4],
          coords[i + 5],
        );
        i += 6;
      case 0x5A: // Z
        path.close();
    }
  }
  return path;
}
