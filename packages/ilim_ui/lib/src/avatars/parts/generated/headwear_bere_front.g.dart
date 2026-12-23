// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/headwear/headwear.bere.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/headwear/headwear.bere.front.svg` çizimi (katman `headwear.front`).
const PartArt headwearBereFrontArt = PartArt(
  id: 'headwear.bere.front',
  layer: 'headwear.front',
  zIndex: 90,
  anchor: PartAnchor.headTop,
  covers: <String>['hair.front'],
  paint: _paintheadwearBereFront,
);

final List<Path> _pathsheadwearBereFront = <Path>[
  buildVectorPath('MCLLZ', <double>[95, 98, 108, 88, 172, 88, 185, 98, 185, 74, 95, 74]),
  buildVectorPath('MCCZ', <double>[86, 78, 82, 50, 98, 25, 136, 22, 172, 20, 199, 44, 194, 78]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZ', <double>[136, 22, 122.5, 33.4, 116.5, 47.4, 117, 66, 119.5, 48.6, 125.5, 34.6, 136, 22, 138, 22, 138.4, 36.1, 139.4, 50.1, 140, 66, 142.6, 49.9, 141.6, 35.9, 138, 22, 142, 22, 156.6, 34.7, 162.6, 48.7, 164, 66, 165.4, 47.3, 159.4, 33.3, 142, 22, 128, 23, 104.7, 33.1, 95.7, 49.1, 97, 68, 98.3, 50.9, 107.3, 34.9, 128, 23, 150, 23, 172.7, 35, 182.7, 51, 184, 68, 185.3, 49, 175.3, 33, 150, 23]),
  buildVectorPath('MCCZ', <double>[98, 48, 107.3, 37.9, 117.3, 31.9, 128, 27, 114.7, 28.1, 104.7, 34.1, 98, 48]),
  buildVectorPath('MCCCLCCCZ', <double>[84, 71, 84, 65, 87, 63, 92, 62, 122, 55, 158, 55, 188, 62, 193, 63, 196, 65, 196, 71, 197, 86, 197, 91, 194, 93, 189, 92, 160, 84, 120, 84, 91, 92, 86, 93, 83, 91, 83, 86]),
  buildVectorPath('MLMLMLMLMLMLMLMLMLMLML', <double>[95, 67, 95, 85, 104, 65.7, 104, 83.7, 113, 64.8, 113, 82.8, 122, 64.1, 122, 82.1, 131, 63.6, 131, 81.6, 140, 63.5, 140, 81.5, 149, 63.6, 149, 81.6, 158, 64.1, 158, 82.1, 167, 64.8, 167, 82.8, 176, 65.7, 176, 83.7, 185, 67, 185, 85]),
  buildVectorPath('MCCZ', <double>[86, 72, 120, 61.1, 160, 61.1, 194, 72, 160, 58.9, 120, 58.9, 86, 72]),
];

void _paintheadwearBereFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x386E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x23FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21FFFFFF)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x28000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x23000000)..strokeWidth = 2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsheadwearBereFront[0], fills[0]!);
  canvas.drawPath(_pathsheadwearBereFront[1], fills[1]!);
  canvas.drawPath(_pathsheadwearBereFront[2], fills[2]!);
  canvas.drawPath(_pathsheadwearBereFront[3], fills[3]!);
  canvas.drawPath(_pathsheadwearBereFront[4], fills[1]!);
  canvas.drawPath(_pathsheadwearBereFront[4], fills[4]!);
  canvas.drawPath(_pathsheadwearBereFront[5], strokes[5]!);
  canvas.drawPath(_pathsheadwearBereFront[6], fills[6]!);
}
