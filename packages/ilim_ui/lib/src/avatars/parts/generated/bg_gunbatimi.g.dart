// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/bg/bg.gunbatimi.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/bg/bg.gunbatimi.svg` çizimi (katman `background`).
const PartArt bgGunbatimiArt = PartArt(
  id: 'bg.gunbatimi',
  layer: 'background',
  zIndex: 0,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintbgGunbatimi,
);

final List<Path> _pathsbgGunbatimi = <Path>[
  buildVectorPath('MLLLZ', <double>[0, 0, 280, 0, 280, 280, 0, 280]),
  buildVectorPath('MLLCZ', <double>[0, 0, 280, 0, 280, 70, 200, 90, 80, 90, 0, 70]),
  buildVectorPath('MCLLZ', <double>[0, 128, 80, 112, 200, 112, 280, 128, 280, 280, 0, 280]),
  buildVectorPath('MCCCCZ', <double>[140, 72, 183.049, 72, 218, 106.951, 218, 150, 218, 193.049, 183.049, 228, 140, 228, 96.951, 228, 62, 193.049, 62, 150, 62, 106.951, 96.951, 72, 140, 72]),
  buildVectorPath('MCCCCZ', <double>[140, 96, 169.803, 96, 194, 120.197, 194, 150, 194, 179.803, 169.803, 204, 140, 204, 110.197, 204, 86, 179.803, 86, 150, 86, 120.197, 110.197, 96, 140, 96]),
  buildVectorPath('MCCZMCCZMCCZMCCZ', <double>[18, 62, 40, 54, 74, 56, 92, 62, 74, 68, 40, 68, 18, 62, 194, 44, 214, 37, 246, 39, 262, 45, 246, 51, 212, 50, 194, 44, 206, 88, 222, 83, 244, 84, 256, 89, 244, 94, 222, 93, 206, 88, 24, 98, 36, 94, 52, 95, 62, 99, 52, 103, 36, 102, 24, 98]),
  buildVectorPath('MCCCLLZ', <double>[0, 188, 36, 166, 72, 172, 104, 188, 146, 168, 188, 168, 216, 184, 240, 170, 264, 172, 280, 182, 280, 280, 0, 280]),
  buildVectorPath('MCCLLZ', <double>[0, 214, 46, 192, 92, 200, 134, 214, 182, 196, 236, 194, 280, 212, 280, 280, 0, 280]),
  buildVectorPath('MCCLLZ', <double>[0, 240, 60, 224, 110, 230, 150, 240, 200, 226, 240, 226, 280, 238, 280, 280, 0, 280]),
  buildVectorPath('MCCMCC', <double>[62, 118, 65, 115, 68, 115, 70, 118, 72, 115, 75, 115, 78, 118, 210, 112, 212.5, 109.5, 215, 109.5, 217, 112, 219, 109.5, 221.5, 109.5, 224, 112]),
];

void _paintbgGunbatimi(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFF7DCC4)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xBFE9C6C4)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xBFFBE8C8)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x72FFF3D6)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xBFF6C98F)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x7FFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xBFD9A69A)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xCCB98A8E)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xCC96747F)),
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
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x998A6670)..strokeWidth = 1.7..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsbgGunbatimi[0], fills[0]!);
  canvas.drawPath(_pathsbgGunbatimi[1], fills[1]!);
  canvas.drawPath(_pathsbgGunbatimi[2], fills[2]!);
  canvas.drawPath(_pathsbgGunbatimi[3], fills[3]!);
  canvas.drawPath(_pathsbgGunbatimi[4], fills[4]!);
  canvas.drawPath(_pathsbgGunbatimi[5], fills[5]!);
  canvas.drawPath(_pathsbgGunbatimi[6], fills[6]!);
  canvas.drawPath(_pathsbgGunbatimi[7], fills[7]!);
  canvas.drawPath(_pathsbgGunbatimi[8], fills[8]!);
  canvas.drawPath(_pathsbgGunbatimi[9], strokes[9]!);
}
