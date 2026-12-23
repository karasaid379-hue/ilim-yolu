// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.kume.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.kume.front.svg` çizimi (katman `hair.front`).
const PartArt hairKumeFrontArt = PartArt(
  id: 'hair.kume.front',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairKumeFront,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathshairKumeFront = <Path>[
  buildVectorPath('MCCCCLLLZ', <double>[98, 100, 102, 92, 110, 88, 117, 86, 125, 94, 136, 95, 142, 88, 152, 96, 160, 94, 165, 88, 171, 95, 178, 92, 181, 90, 184, 100, 184, 72, 98, 72]),
  buildVectorPath('MCCLCCZ', <double>[93.5, 121, 90, 113, 86.5, 101, 86.5, 88, 86.5, 70, 92, 58, 104, 52, 119, 70, 109, 79, 101.5, 88, 99.5, 99, 98.5, 108, 97, 115, 93.5, 121]),
  buildVectorPath('MCCLCCZ', <double>[186.5, 121, 190, 113, 193.5, 101, 193.5, 88, 193.5, 70, 188, 58, 176, 52, 161, 70, 171, 79, 178.5, 88, 180.5, 99, 181.5, 108, 183, 115, 186.5, 121]),
  buildVectorPath('MCCCCCCCCCCCCCCCCCCCCZ', <double>[92, 95, 84, 82, 82, 66, 88, 55, 84, 51, 82, 46, 82, 40, 88, 44, 93, 44.5, 97, 42.5, 100, 34, 107, 27, 114, 23, 115, 28.5, 117, 31.5, 120, 32.5, 128, 26, 138, 21.5, 149, 20.5, 147.5, 25.5, 148, 28.5, 150, 30.5, 160, 27, 171, 28, 180, 32, 175.5, 35, 174, 37.5, 175, 40, 185, 44, 194, 52, 199, 63, 194, 61.5, 191.5, 62, 190.5, 64, 195, 75, 194, 87, 188.5, 95, 186.5, 89, 183.5, 85, 180, 82, 178.5, 87, 175.5, 91, 171, 93.5, 170, 87.5, 167, 83, 163, 81, 158, 88, 151, 92, 142.5, 93, 144, 88, 143, 84, 140, 81, 133, 88, 124, 92, 114, 92, 117, 87, 117, 83, 116, 79, 107, 83, 99, 88, 92, 95]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZ', <double>[100, 46, 102.7, 54.8, 110.7, 58.8, 118, 74, 113.3, 57.2, 105.3, 53.2, 100, 46, 122, 35, 122.6, 46.6, 132.6, 54.6, 141, 76, 135.4, 53.4, 125.4, 45.4, 122, 35, 151, 33, 150.5, 46.4, 158.5, 54.4, 164, 77, 161.5, 53.6, 153.5, 45.6, 151, 33, 174, 42, 174.5, 52.3, 180.5, 60.3, 181, 78, 183.5, 59.7, 177.5, 51.7, 174, 42, 92, 58, 92.7, 66.8, 98.7, 72.8, 106, 80, 101.3, 71.2, 95.3, 65.2, 92, 58]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[110, 36, 110.8, 44.7, 118.8, 50.7, 125, 62, 121.2, 49.3, 113.2, 43.3, 110, 36, 138, 29, 137.8, 38.5, 145.8, 46.5, 151, 58, 148.2, 45.5, 140.2, 37.5, 138, 29, 164, 34, 164.7, 42.5, 170.7, 48.5, 173, 58, 173.3, 47.5, 167.3, 41.5, 164, 34]),
];

void _painthairKumeFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D6E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x19000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x28FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathshairKumeFront[0], fills[0]!);
  canvas.drawPath(_pathshairKumeFront[1], fills[1]!);
  canvas.drawPath(_pathshairKumeFront[1], fills[2]!);
  canvas.drawPath(_pathshairKumeFront[2], fills[1]!);
  canvas.drawPath(_pathshairKumeFront[2], fills[2]!);
  canvas.drawPath(_pathshairKumeFront[3], fills[1]!);
  canvas.drawPath(_pathshairKumeFront[4], fills[3]!);
  canvas.drawPath(_pathshairKumeFront[5], fills[4]!);
}
