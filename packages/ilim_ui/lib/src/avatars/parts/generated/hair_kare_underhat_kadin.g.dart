// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.kare.underhat.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.kare.underhat.kadin.svg` çizimi (katman `hair.front`).
const PartArt hairKareUnderhatKadinArt = PartArt(
  id: 'hair.kare.underhat.kadin',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairKareUnderhatKadin,
  onlyWhenCovered: true,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathshairKareUnderhatKadin = <Path>[
  buildVectorPath('MLLCCLLLCCZ', <double>[96, 74, 184, 74, 184, 84, 194, 84, 203, 92, 209, 108, 215, 122, 250, 130, 250, 150, 250, 300, 30, 300, 30, 150, 30, 130, 65, 122, 71, 108, 77, 92, 86, 84, 96, 84]),
  buildVectorPath('MLLLCZ', <double>[97, 96, 81, 96, 81, 144, 99, 144, 95, 134, 94, 125, 94, 116]),
  buildVectorPath('MLLLCZ', <double>[183, 96, 199, 96, 199, 144, 181, 144, 185, 134, 186, 125, 186, 116]),
  buildVectorPath('MCCLLLZ', <double>[103, 104, 112, 90, 146, 84, 160, 60, 166, 74, 177, 84, 182, 100, 182, 78, 160, 44, 102, 82]),
  buildVectorPath('MCCCCCCZ', <double>[160, 47, 166, 68, 178, 80, 183, 97, 187, 112, 186, 128, 185, 140, 184, 154, 179, 164, 172, 173, 184, 179, 200, 178, 209, 170, 210, 146, 207, 120, 205, 94, 202, 54, 180, 27.5, 140, 27.5]),
  buildVectorPath('MCCCCCCCZ', <double>[161, 47, 150, 74, 124, 82, 107, 94, 98, 104, 94, 118, 95, 134, 96, 150, 101, 163, 108, 173, 96, 179, 80, 178, 71, 170, 70, 146, 73, 120, 75, 94, 78, 54, 100, 27.5, 140, 27.5, 152, 29, 160, 37, 161, 47]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZMCCZ', <double>[158, 44, 122.9, 55, 92.9, 79, 88, 124, 95.1, 81, 125.1, 57, 158, 44, 152, 36, 110.9, 43.1, 84.9, 73.1, 81, 124, 87.1, 74.9, 113.1, 44.9, 152, 36, 88, 124, 83.5, 142.1, 85.5, 158.1, 93, 174, 88.5, 157.9, 86.5, 141.9, 88, 124, 80, 130, 75.5, 146.1, 76.5, 160.1, 82, 175, 79.5, 159.9, 78.5, 145.9, 80, 130, 163, 46, 184.6, 62.6, 196.6, 88.6, 198, 126, 199.4, 87.4, 187.4, 61.4, 163, 46, 196, 130, 197.5, 145.8, 195.5, 159.8, 190, 175, 198.5, 160.2, 200.5, 146.2, 196, 130]),
  buildVectorPath('MCCCZ', <double>[80, 84, 92, 60, 112, 48, 138, 44, 116, 56, 98, 72, 90, 94, 86, 92, 82, 89, 80, 84]),
];

void _painthairKareUnderhatKadin(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D6E2612)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x38000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x16FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
  ];
  canvas.save();
  canvas.clipPath(_pathshairKareUnderhatKadin[0]);
  canvas.drawPath(_pathshairKareUnderhatKadin[1], fills[0]!);
  canvas.drawPath(_pathshairKareUnderhatKadin[1], fills[1]!);
  canvas.drawPath(_pathshairKareUnderhatKadin[2], fills[0]!);
  canvas.drawPath(_pathshairKareUnderhatKadin[2], fills[1]!);
  canvas.drawPath(_pathshairKareUnderhatKadin[3], fills[2]!);
  canvas.drawPath(_pathshairKareUnderhatKadin[4], fills[0]!);
  canvas.drawPath(_pathshairKareUnderhatKadin[5], fills[0]!);
  canvas.drawPath(_pathshairKareUnderhatKadin[6], fills[3]!);
  canvas.drawPath(_pathshairKareUnderhatKadin[7], fills[4]!);
  canvas.restore();
}
