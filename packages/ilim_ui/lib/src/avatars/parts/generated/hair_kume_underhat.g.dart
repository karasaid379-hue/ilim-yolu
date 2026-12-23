// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.kume.underhat.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.kume.underhat.svg` çizimi (katman `hair.front`).
const PartArt hairKumeUnderhatArt = PartArt(
  id: 'hair.kume.underhat',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairKumeUnderhat,
  onlyWhenCovered: true,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathshairKumeUnderhat = <Path>[
  buildVectorPath('MLLCCLLLCCZ', <double>[96, 74, 184, 74, 184, 84, 194, 84, 203, 92, 209, 108, 215, 122, 250, 130, 250, 150, 250, 300, 30, 300, 30, 150, 30, 130, 65, 122, 71, 108, 77, 92, 86, 84, 96, 84]),
  buildVectorPath('MCCCCLLLZ', <double>[98, 100, 102, 92, 110, 88, 117, 86, 125, 94, 136, 95, 142, 88, 152, 96, 160, 94, 165, 88, 171, 95, 178, 92, 181, 90, 184, 100, 184, 72, 98, 72]),
  buildVectorPath('MCCLCCZ', <double>[93.5, 121, 90, 113, 86.5, 101, 86.5, 88, 86.5, 70, 92, 58, 104, 52, 119, 70, 109, 79, 101.5, 88, 99.5, 99, 98.5, 108, 97, 115, 93.5, 121]),
  buildVectorPath('MCCLCCZ', <double>[186.5, 121, 190, 113, 193.5, 101, 193.5, 88, 193.5, 70, 188, 58, 176, 52, 161, 70, 171, 79, 178.5, 88, 180.5, 99, 181.5, 108, 183, 115, 186.5, 121]),
  buildVectorPath('MCCCCCCCCCCCCCCCCCCCCZ', <double>[92, 95, 84, 82, 82, 66, 88, 55, 84, 51, 82, 46, 82, 40, 88, 44, 93, 44.5, 97, 42.5, 100, 34, 107, 27, 114, 23, 115, 28.5, 117, 31.5, 120, 32.5, 128, 26, 138, 21.5, 149, 20.5, 147.5, 25.5, 148, 28.5, 150, 30.5, 160, 27, 171, 28, 180, 32, 175.5, 35, 174, 37.5, 175, 40, 185, 44, 194, 52, 199, 63, 194, 61.5, 191.5, 62, 190.5, 64, 195, 75, 194, 87, 188.5, 95, 186.5, 89, 183.5, 85, 180, 82, 178.5, 87, 175.5, 91, 171, 93.5, 170, 87.5, 167, 83, 163, 81, 158, 88, 151, 92, 142.5, 93, 144, 88, 143, 84, 140, 81, 133, 88, 124, 92, 114, 92, 117, 87, 117, 83, 116, 79, 107, 83, 99, 88, 92, 95]),
  buildVectorPath('MCCZ', <double>[92, 58, 92.7, 66.8, 98.7, 72.8, 106, 80, 101.3, 71.2, 95.3, 65.2, 92, 58]),
];

void _painthairKumeUnderhat(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D6E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x19000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
  ];
  canvas.save();
  canvas.clipPath(_pathshairKumeUnderhat[0]);
  canvas.drawPath(_pathshairKumeUnderhat[1], fills[0]!);
  canvas.drawPath(_pathshairKumeUnderhat[2], fills[1]!);
  canvas.drawPath(_pathshairKumeUnderhat[2], fills[2]!);
  canvas.drawPath(_pathshairKumeUnderhat[3], fills[1]!);
  canvas.drawPath(_pathshairKumeUnderhat[3], fills[2]!);
  canvas.drawPath(_pathshairKumeUnderhat[4], fills[1]!);
  canvas.drawPath(_pathshairKumeUnderhat[5], fills[3]!);
  canvas.restore();
}
