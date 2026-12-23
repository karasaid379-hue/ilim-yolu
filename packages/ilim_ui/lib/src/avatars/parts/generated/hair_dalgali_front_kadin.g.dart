// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.dalgali.front.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.dalgali.front.kadin.svg` çizimi (katman `hair.front`).
const PartArt hairDalgaliFrontKadinArt = PartArt(
  id: 'hair.dalgali.front.kadin',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairDalgaliFrontKadin,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathshairDalgaliFrontKadin = <Path>[
  buildVectorPath('MLLLCZ', <double>[97, 96, 81, 96, 81, 144, 99, 144, 95, 134, 94, 125, 94, 116]),
  buildVectorPath('MLLLCZ', <double>[183, 96, 199, 96, 199, 144, 181, 144, 185, 134, 186, 125, 186, 116]),
  buildVectorPath('MCCLLLZ', <double>[101, 104, 105, 88, 128, 76, 140, 58, 152, 76, 175, 88, 179, 104, 179, 80, 141, 44, 101, 80]),
  buildVectorPath('MCCCCCCCCCCCZ', <double>[141, 47, 150, 64, 168, 72, 175, 89, 181, 101, 180, 113, 184, 125, 189, 138, 182, 149, 185, 161, 188, 173, 178, 182, 180, 194, 188, 203, 201, 201, 209, 193, 220, 190, 224, 178, 218, 168, 226, 157, 222, 144, 214, 137, 220, 125, 215, 111, 205, 103, 209, 89, 206, 75, 199, 65, 195, 46, 175, 28, 149, 28, 143, 30, 141, 37, 141, 47]),
  buildVectorPath('MCCCCCCCCCCCZ', <double>[141, 47, 131, 63, 113, 71, 105, 88, 99, 100, 101, 112, 96, 124, 91, 137, 99, 147, 96, 160, 93, 173, 103, 181, 101, 193, 93, 202, 79, 202, 71, 194, 60, 191, 56, 179, 62, 169, 54, 159, 57, 145, 66, 138, 60, 126, 65, 112, 75, 104, 71, 90, 74, 76, 81, 66, 84, 46, 105, 28, 131, 28, 137, 30, 141, 37, 141, 47]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZ', <double>[139, 44, 110.9, 49, 90.9, 73, 84, 104, 93.1, 75, 113.1, 51, 139, 44, 84, 106, 74.5, 121.8, 84.5, 133.8, 78, 150, 87.5, 134.2, 77.5, 122.2, 84, 106, 78, 150, 68.5, 164, 80.5, 176, 78, 194, 83.5, 176, 71.5, 164, 78, 150, 95, 104, 84.5, 119.8, 94.5, 133.8, 88, 152, 97.5, 134.2, 87.5, 120.2, 95, 104, 88, 152, 80.5, 166.1, 92.5, 178.1, 90, 196, 95.5, 177.9, 83.5, 165.9, 88, 152]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZ', <double>[143, 44, 168.9, 51, 188.9, 75, 196, 104, 191.1, 73, 171.1, 49, 143, 44, 196, 106, 202.5, 122.2, 192.5, 134.2, 202, 150, 195.5, 133.8, 205.5, 121.8, 196, 106, 202, 150, 208.5, 164, 196.5, 176, 202, 194, 199.5, 176, 211.5, 164, 202, 150, 185, 104, 192.5, 120.2, 182.5, 134.2, 192, 152, 185.5, 133.8, 195.5, 119.8, 185, 104, 192, 152, 196.5, 165.9, 184.5, 177.9, 190, 196, 187.5, 178.1, 199.5, 166.1, 192, 152]),
  buildVectorPath('MCCZMCCZ', <double>[128, 35, 104.5, 38.5, 90.5, 54.5, 87, 76, 93.5, 57.5, 107.5, 41.5, 128, 35, 152, 35, 166.8, 39.8, 178.8, 47.8, 187, 58, 181.2, 44.2, 169.2, 36.2, 152, 35]),
];

void _painthairDalgaliFrontKadin(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D6E2612)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x38000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathshairDalgaliFrontKadin[0], fills[0]!);
  canvas.drawPath(_pathshairDalgaliFrontKadin[0], fills[1]!);
  canvas.drawPath(_pathshairDalgaliFrontKadin[1], fills[0]!);
  canvas.drawPath(_pathshairDalgaliFrontKadin[1], fills[1]!);
  canvas.drawPath(_pathshairDalgaliFrontKadin[2], fills[2]!);
  canvas.drawPath(_pathshairDalgaliFrontKadin[3], fills[0]!);
  canvas.drawPath(_pathshairDalgaliFrontKadin[4], fills[0]!);
  canvas.drawPath(_pathshairDalgaliFrontKadin[5], fills[3]!);
  canvas.drawPath(_pathshairDalgaliFrontKadin[6], fills[3]!);
  canvas.drawPath(_pathshairDalgaliFrontKadin[7], fills[4]!);
}
