// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/bg/bg.deniz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/bg/bg.deniz.svg` çizimi (katman `background`).
const PartArt bgDenizArt = PartArt(
  id: 'bg.deniz',
  layer: 'background',
  zIndex: 0,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintbgDeniz,
);

final List<Path> _pathsbgDeniz = <Path>[
  buildVectorPath('MLLLZ', <double>[0, 0, 280, 0, 280, 280, 0, 280]),
  buildVectorPath('MLLLZ', <double>[0, 0, 280, 0, 280, 160, 0, 160]),
  buildVectorPath('MCCCCZ', <double>[206, 66, 220.35, 66, 232, 77.65, 232, 92, 232, 106.35, 220.35, 118, 206, 118, 191.65, 118, 180, 106.35, 180, 92, 180, 77.65, 191.65, 66, 206, 66]),
  buildVectorPath('MCCCCZ', <double>[33.5, 75.5, 25.9, 75.5, 25, 64.1, 34.5, 63.1, 34.5, 52.7, 48.7, 48, 55.4, 55.5, 61, 45.1, 78.2, 48, 79.1, 60.3, 89.5, 57.5, 96.2, 67.9, 89.5, 75.5]),
  buildVectorPath('MCCCCZ', <double>[214, 60, 209.2, 60, 208.6, 52.8, 214.6, 52.2, 214.6, 45.6, 223.6, 42.6, 227.8, 47.4, 231.4, 40.8, 242.2, 42.6, 242.8, 50.4, 249.4, 48.6, 253.6, 55.2, 249.4, 60]),
  buildVectorPath('MLLLZ', <double>[0, 160, 280, 160, 280, 280, 0, 280]),
  buildVectorPath('MLLLZ', <double>[0, 160, 280, 160, 280, 172, 0, 172]),
  buildVectorPath('MCCCCLLZ', <double>[0, 206, 24, 196, 46, 216, 70, 206, 94, 196, 116, 216, 140, 206, 164, 196, 186, 216, 210, 206, 234, 196, 256, 216, 280, 206, 280, 280, 0, 280]),
  buildVectorPath('MCCCCLLZ', <double>[0, 236, 24, 226, 46, 246, 70, 236, 94, 226, 116, 246, 140, 236, 164, 226, 186, 246, 210, 236, 234, 226, 256, 246, 280, 236, 280, 280, 0, 280]),
  buildVectorPath('MLMLMLMLMLMLMCMC', <double>[14, 180, 40, 180, 50, 180, 58, 180, 226, 176, 258, 176, 206, 176, 214, 176, 20, 194, 34, 194, 240, 190, 262, 190, 8, 222, 16, 218, 24, 226, 32, 222, 244, 224, 252, 220, 260, 228, 268, 224]),
  buildVectorPath('MLCLCZ', <double>[22, 158, 58, 158, 56, 166, 51, 170, 45, 170, 35, 170, 29, 170, 24, 166, 22, 158]),
  buildVectorPath('MLLCZ', <double>[39, 118, 39, 154, 20, 154, 28, 146, 36, 134, 39, 118]),
  buildVectorPath('MCLZ', <double>[43, 124, 46, 136, 52, 146, 60, 154, 43, 154]),
  buildVectorPath('ML', <double>[41, 114, 41, 158]),
];

void _paintbgDeniz(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFD3E5EE)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.backdrop).withAlpha(89)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xBFFBE3B2)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xCCFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x99FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFA5C8D1)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x2DFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x0C000000)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFB5775A)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xF2FFFFFF)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x99FFFFFF)..strokeWidth = 2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0xFF8C5B44)..strokeWidth = 1.8..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsbgDeniz[0], fills[0]!);
  canvas.drawPath(_pathsbgDeniz[1], fills[1]!);
  canvas.drawPath(_pathsbgDeniz[2], fills[2]!);
  canvas.drawPath(_pathsbgDeniz[3], fills[3]!);
  canvas.drawPath(_pathsbgDeniz[4], fills[4]!);
  canvas.drawPath(_pathsbgDeniz[5], fills[5]!);
  canvas.drawPath(_pathsbgDeniz[6], fills[6]!);
  canvas.drawPath(_pathsbgDeniz[7], fills[7]!);
  canvas.drawPath(_pathsbgDeniz[8], fills[7]!);
  canvas.drawPath(_pathsbgDeniz[9], strokes[8]!);
  canvas.drawPath(_pathsbgDeniz[10], fills[9]!);
  canvas.drawPath(_pathsbgDeniz[11], fills[10]!);
  canvas.drawPath(_pathsbgDeniz[12], fills[3]!);
  canvas.drawPath(_pathsbgDeniz[13], strokes[11]!);
}
