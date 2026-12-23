// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/headwear/headwear.takke.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/headwear/headwear.takke.front.svg` çizimi (katman `headwear.front`).
const PartArt headwearTakkeFrontArt = PartArt(
  id: 'headwear.takke.front',
  layer: 'headwear.front',
  zIndex: 90,
  anchor: PartAnchor.headTop,
  covers: <String>['hair.front'],
  paint: _paintheadwearTakkeFront,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathsheadwearTakkeFront = <Path>[
  buildVectorPath('MCLLZ', <double>[95, 98, 108, 88, 172, 88, 185, 98, 185, 74, 95, 74]),
  buildVectorPath('MCCCCCZ', <double>[86.5, 84, 85, 58, 102, 36, 140, 35, 178, 36, 195, 58, 193.5, 84, 194, 89, 191, 91, 187, 90, 160, 81, 120, 81, 93, 90, 89, 91, 86, 89, 86.5, 84]),
  buildVectorPath('MCCCCCCZ', <double>[86.5, 84, 86.3, 79, 86.6, 75, 87.5, 71, 118, 60, 162, 60, 192.5, 71, 193.4, 75, 193.7, 79, 193.5, 84, 194, 89, 191, 91, 187, 90, 160, 81, 120, 81, 93, 90, 89, 91, 86, 89, 86.5, 84]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZ', <double>[140, 35, 136.8, 42, 136.8, 50, 139, 60, 139.2, 50, 139.2, 42, 140, 35, 139, 35, 121.2, 37.1, 109.2, 47.1, 106, 63, 110.8, 48.9, 122.8, 38.9, 139, 35, 141, 35, 157.2, 38.9, 169.2, 48.9, 174, 63, 170.8, 47.1, 158.8, 37.1, 141, 35, 133, 36, 105.3, 39, 93.3, 53, 91, 68, 94.7, 55, 106.7, 41, 133, 36, 147, 36, 173.3, 41, 185.3, 55, 189, 68, 186.7, 53, 174.7, 39, 147, 36]),
  buildVectorPath('MLMLMLMLMLMLMLMLML', <double>[100, 70.7, 100, 81.7, 110, 69.3, 110, 80.3, 120, 68.3, 120, 79.3, 130, 67.7, 130, 78.7, 140, 67.5, 140, 78.5, 150, 67.7, 150, 78.7, 160, 68.3, 160, 79.3, 170, 69.3, 170, 80.3, 180, 70.7, 180, 81.7]),
  buildVectorPath('MCCZ', <double>[104, 50, 114.6, 43.6, 124.6, 40.6, 134, 38, 123.4, 37.4, 113.4, 40.4, 104, 50]),
];

void _paintheadwearTakkeFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x386E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x1EFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x19000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x2B000000)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x28FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x21000000)..strokeWidth = 1.3..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsheadwearTakkeFront[0], fills[0]!);
  canvas.drawPath(_pathsheadwearTakkeFront[1], fills[1]!);
  canvas.drawPath(_pathsheadwearTakkeFront[1], fills[2]!);
  canvas.drawPath(_pathsheadwearTakkeFront[2], fills[3]!);
  canvas.drawPath(_pathsheadwearTakkeFront[3], fills[4]!);
  canvas.drawPath(_pathsheadwearTakkeFront[4], strokes[5]!);
  canvas.drawPath(_pathsheadwearTakkeFront[5], fills[6]!);
}
