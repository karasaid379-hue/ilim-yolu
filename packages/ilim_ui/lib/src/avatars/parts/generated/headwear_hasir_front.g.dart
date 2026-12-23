// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/headwear/headwear.hasir.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/headwear/headwear.hasir.front.svg` çizimi (katman `headwear.front`).
const PartArt headwearHasirFrontArt = PartArt(
  id: 'headwear.hasir.front',
  layer: 'headwear.front',
  zIndex: 90,
  anchor: PartAnchor.headTop,
  covers: <String>['hair.front'],
  paint: _paintheadwearHasirFront,
);

final List<Path> _pathsheadwearHasirFront = <Path>[
  buildVectorPath('MCLLZ', <double>[95, 102, 108, 92, 172, 92, 185, 102, 185, 74, 95, 74]),
  buildVectorPath('MCCZ', <double>[96, 82, 92, 50, 104, 30, 140, 29, 176, 30, 188, 50, 184, 82]),
  buildVectorPath('MCMCMC', <double>[101, 48, 120, 43, 160, 43, 179, 48, 98, 56, 118, 50.5, 162, 50.5, 182, 56, 105, 41, 122, 37, 158, 37, 175, 41]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[140, 30, 135, 39.9, 135, 49.9, 137, 60, 137, 50.1, 137, 40.1, 140, 30, 120, 33, 112, 41.7, 109, 51.7, 110, 62, 111, 52.3, 114, 42.3, 120, 33, 160, 33, 166, 42.3, 169, 52.3, 170, 62, 171, 51.7, 168, 41.7, 160, 33]),
  buildVectorPath('MCLLZ', <double>[96.5, 64, 120, 57, 160, 57, 183.5, 64, 184.5, 80, 95.5, 80]),
  buildVectorPath('MCCZ', <double>[96.5, 64, 120, 58, 160, 58, 183.5, 64, 160, 56, 120, 56, 96.5, 64]),
  buildVectorPath('MCCCCCCZ', <double>[48, 92, 44, 84, 60, 78, 94, 76, 120, 72, 160, 72, 186, 76, 220, 78, 236, 84, 232, 92, 228, 99, 210, 101, 190, 98, 160, 90, 120, 90, 90, 98, 70, 101, 52, 99, 48, 92]),
  buildVectorPath('MCCCCCCCCZ', <double>[48, 92, 52, 99, 70, 101, 90, 98, 120, 90, 160, 90, 190, 98, 210, 101, 228, 99, 232, 92, 232, 90, 231.5, 88.5, 230, 87, 224, 94, 206, 95, 188, 92, 158, 85, 122, 85, 92, 92, 74, 95, 56, 94, 50, 87, 48.5, 88.5, 48, 90, 48, 92]),
  buildVectorPath('MCMCMCMC', <double>[58, 86, 80, 81, 104, 80, 118, 78.5, 222, 86, 200, 81, 176, 80, 162, 78.5, 66, 90.5, 84, 88, 100, 84, 122, 82.5, 214, 90.5, 196, 88, 180, 84, 158, 82.5]),
];

void _paintheadwearHasirFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x386E2612)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFE0C08A)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x387A4E22)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x337A4E22)..strokeWidth = 1.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x387A4E22)..strokeWidth = 1.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsheadwearHasirFront[0], fills[0]!);
  canvas.drawPath(_pathsheadwearHasirFront[1], fills[1]!);
  canvas.drawPath(_pathsheadwearHasirFront[2], strokes[2]!);
  canvas.drawPath(_pathsheadwearHasirFront[3], fills[3]!);
  canvas.drawPath(_pathsheadwearHasirFront[4], fills[4]!);
  canvas.drawPath(_pathsheadwearHasirFront[5], fills[5]!);
  canvas.drawPath(_pathsheadwearHasirFront[6], fills[1]!);
  canvas.drawPath(_pathsheadwearHasirFront[7], fills[3]!);
  canvas.drawPath(_pathsheadwearHasirFront[8], strokes[6]!);
}
