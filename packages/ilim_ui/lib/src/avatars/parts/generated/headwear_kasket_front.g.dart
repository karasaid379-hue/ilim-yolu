// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/headwear/headwear.kasket.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/headwear/headwear.kasket.front.svg` çizimi (katman `headwear.front`).
const PartArt headwearKasketFrontArt = PartArt(
  id: 'headwear.kasket.front',
  layer: 'headwear.front',
  zIndex: 90,
  anchor: PartAnchor.headTop,
  covers: <String>['hair.front'],
  paint: _paintheadwearKasketFront,
);

final List<Path> _pathsheadwearKasketFront = <Path>[
  buildVectorPath('MCLLZ', <double>[95, 102, 108, 92, 172, 92, 185, 102, 185, 74, 95, 74]),
  buildVectorPath('MCCZ', <double>[87, 82, 83, 52, 102, 29, 140, 29, 178, 29, 197, 52, 193, 82]),
  buildVectorPath('MCCZ', <double>[110, 80, 108, 58, 118, 34, 140, 29, 162, 34, 172, 58, 170, 80]),
  buildVectorPath('MCCZMCCZ', <double>[139, 29, 116.9, 35.4, 107.9, 55.4, 110, 80, 110.1, 56.6, 119.1, 36.6, 139, 29, 141, 29, 160.9, 36.6, 169.9, 56.6, 170, 80, 172.1, 55.4, 163.1, 35.4, 141, 29]),
  buildVectorPath('MCCCCZ', <double>[140, 26.3, 141.766, 26.3, 143.2, 27.734, 143.2, 29.5, 143.2, 31.266, 141.766, 32.7, 140, 32.7, 138.234, 32.7, 136.8, 31.266, 136.8, 29.5, 136.8, 27.734, 138.234, 26.3, 140, 26.3]),
  buildVectorPath('MLLLLLLLLLZ', <double>[140, 50, 142.6, 56.4, 149.5, 56.9, 144.2, 61.4, 145.9, 68.1, 140, 64.4, 134.1, 68.1, 135.8, 61.4, 130.5, 56.9, 137.4, 56.4]),
  buildVectorPath('MCCCCCCZ', <double>[84, 80, 104, 69, 176, 69, 196, 80, 203, 85, 206, 92, 204, 98, 201, 101, 196, 100, 191, 97, 162, 85, 118, 85, 89, 97, 84, 100, 79, 101, 76, 98, 74, 92, 77, 85, 84, 80]),
  buildVectorPath('MC', <double>[81, 91, 100, 79, 180, 79, 199, 91]),
  buildVectorPath('MCCZ', <double>[86, 80, 110, 73.6, 170, 73.6, 194, 80, 170, 70.4, 110, 70.4, 86, 80]),
  buildVectorPath('MCCZ', <double>[98, 54, 104.4, 45.5, 112.4, 39.5, 120, 34, 109.6, 36.5, 101.6, 42.5, 98, 54]),
];

void _paintheadwearKasketFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x386E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x19FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.secondary)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x23FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.secondary).withAlpha(114)..strokeWidth = 1.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsheadwearKasketFront[0], fills[0]!);
  canvas.drawPath(_pathsheadwearKasketFront[1], fills[1]!);
  canvas.drawPath(_pathsheadwearKasketFront[2], fills[2]!);
  canvas.drawPath(_pathsheadwearKasketFront[3], fills[3]!);
  canvas.drawPath(_pathsheadwearKasketFront[4], fills[1]!);
  canvas.drawPath(_pathsheadwearKasketFront[4], fills[4]!);
  canvas.drawPath(_pathsheadwearKasketFront[5], fills[5]!);
  canvas.drawPath(_pathsheadwearKasketFront[6], fills[1]!);
  canvas.drawPath(_pathsheadwearKasketFront[6], fills[4]!);
  canvas.drawPath(_pathsheadwearKasketFront[7], strokes[6]!);
  canvas.drawPath(_pathsheadwearKasketFront[8], fills[4]!);
  canvas.drawPath(_pathsheadwearKasketFront[9], fills[7]!);
}
