// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/headwear/headwear.bandana.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/headwear/headwear.bandana.front.svg` çizimi (katman `headwear.front`).
const PartArt headwearBandanaFrontArt = PartArt(
  id: 'headwear.bandana.front',
  layer: 'headwear.front',
  zIndex: 90,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _paintheadwearBandanaFront,
);

final List<Path> _pathsheadwearBandanaFront = <Path>[
  buildVectorPath('MCCCCZ', <double>[187, 74, 196, 68, 206, 60, 214, 58, 214, 64, 212, 69, 208, 73, 214, 74, 219, 78, 222, 83, 212, 86, 200, 86, 189, 83]),
  buildVectorPath('MCCCCCCZ', <double>[84.5, 88, 86, 76, 104, 62, 140, 61, 176, 62, 194, 76, 195.5, 88, 195.5, 94, 193.5, 99, 191, 102, 186, 88, 168, 79, 140, 78.5, 112, 79, 94, 88, 89, 102, 86.5, 99, 84.5, 94, 84.5, 88]),
  buildVectorPath('MCCZMCCZ', <double>[87, 88, 104.4, 75.3, 120.4, 71.3, 142, 69, 119.6, 68.7, 103.6, 72.7, 87, 88, 193, 90, 180.5, 76.8, 166.5, 71.8, 150, 71, 165.5, 74.2, 179.5, 79.2, 193, 90]),
  buildVectorPath('MCCCCZMCCCCZMCCCCZMCCCCZMCCCCZ', <double>[101.4, 78, 101.4, 76.564, 102.564, 75.4, 104, 75.4, 105.436, 75.4, 106.6, 76.564, 106.6, 78, 106.6, 79.436, 105.436, 80.6, 104, 80.6, 102.564, 80.6, 101.4, 79.436, 101.4, 78, 118.4, 72.5, 118.4, 71.064, 119.564, 69.9, 121, 69.9, 122.436, 69.9, 123.6, 71.064, 123.6, 72.5, 123.6, 73.936, 122.436, 75.1, 121, 75.1, 119.564, 75.1, 118.4, 73.936, 118.4, 72.5, 137.4, 70.5, 137.4, 69.064, 138.564, 67.9, 140, 67.9, 141.436, 67.9, 142.6, 69.064, 142.6, 70.5, 142.6, 71.936, 141.436, 73.1, 140, 73.1, 138.564, 73.1, 137.4, 71.936, 137.4, 70.5, 156.4, 72.5, 156.4, 71.064, 157.564, 69.9, 159, 69.9, 160.436, 69.9, 161.6, 71.064, 161.6, 72.5, 161.6, 73.936, 160.436, 75.1, 159, 75.1, 157.564, 75.1, 156.4, 73.936, 156.4, 72.5, 173.4, 78, 173.4, 76.564, 174.564, 75.4, 176, 75.4, 177.436, 75.4, 178.6, 76.564, 178.6, 78, 178.6, 79.436, 177.436, 80.6, 176, 80.6, 174.564, 80.6, 173.4, 79.436, 173.4, 78]),
  buildVectorPath('MCCCZ', <double>[184, 72, 189, 69, 195, 71, 196, 77, 196.5, 84, 192, 89, 187, 87.5, 182.5, 85, 181, 76, 184, 72]),
  buildVectorPath('MCCZ', <double>[186, 74, 187.9, 77.3, 188.9, 81.3, 189, 85, 191.1, 80.7, 190.1, 76.7, 186, 74]),
];

void _paintheadwearBandanaFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.secondary).withAlpha(216)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x19000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x38000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathsheadwearBandanaFront[0], fills[0]!);
  canvas.drawPath(_pathsheadwearBandanaFront[0], fills[1]!);
  canvas.drawPath(_pathsheadwearBandanaFront[1], fills[0]!);
  canvas.drawPath(_pathsheadwearBandanaFront[2], fills[2]!);
  canvas.drawPath(_pathsheadwearBandanaFront[3], fills[3]!);
  canvas.drawPath(_pathsheadwearBandanaFront[4], fills[0]!);
  canvas.drawPath(_pathsheadwearBandanaFront[4], fills[4]!);
  canvas.drawPath(_pathsheadwearBandanaFront[5], fills[5]!);
}
