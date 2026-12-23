// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.kare.underhat.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.kare.underhat.kiz.svg` çizimi (katman `hair.front`).
const PartArt hairKareUnderhatKizArt = PartArt(
  id: 'hair.kare.underhat.kiz',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairKareUnderhatKiz,
  onlyWhenCovered: true,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathshairKareUnderhatKiz = <Path>[
  buildVectorPath('MLLCCLLLCCZ', <double>[96, 86, 184, 86, 184, 96, 194, 96, 203, 104, 209, 120, 215, 134, 250, 142, 247.7, 160.4, 230.4, 293.2, 49.6, 293.2, 32.3, 160.4, 30, 142, 65, 134, 71, 120, 77, 104, 86, 96, 96, 96]),
  buildVectorPath('MLLLCZ', <double>[97, 108, 81, 108, 81.5, 155.4, 99.3, 155.4, 95, 146, 94, 137, 94, 128]),
  buildVectorPath('MLLLCZ', <double>[183, 108, 199, 108, 198.5, 155.4, 180.7, 155.4, 185, 146, 186, 137, 186, 128]),
  buildVectorPath('MCCLLLZ', <double>[103, 116, 112, 102, 146, 96, 160, 72, 166, 86, 177, 96, 182, 112, 182, 90, 160, 56, 102, 94]),
  buildVectorPath('MCCCCCCZ', <double>[160, 59, 166, 80, 178, 92, 183, 109, 187, 124, 186, 140, 185, 152, 182.7, 163.7, 177, 172.1, 169.7, 179.7, 180.3, 184.7, 195.1, 183.8, 204.6, 177.1, 209.1, 157, 207, 132, 205, 106, 202, 66, 180, 39.5, 140, 39.5]),
  buildVectorPath('MCCCCCCCZ', <double>[161, 59, 150, 86, 124, 94, 107, 106, 98, 116, 94, 130, 95, 146, 96.9, 160.4, 102.9, 171.3, 110.3, 179.7, 99.7, 184.7, 84.9, 183.8, 75.4, 177.1, 70.9, 157, 73, 132, 75, 106, 78, 66, 100, 39.5, 140, 39.5, 152, 41, 160, 49, 161, 59]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZMCCZ', <double>[158, 56, 122.9, 67, 92.9, 91, 88, 136, 95.1, 93, 125.1, 69, 158, 56, 152, 48, 110.9, 55.1, 84.9, 85.1, 81, 136, 87.1, 86.9, 113.1, 56.9, 152, 48, 88, 136, 83.8, 153.8, 87.6, 167.2, 96.4, 180.5, 90.5, 167, 86.7, 153.6, 88, 136, 80, 142, 76.3, 157.1, 79.2, 168.8, 86.3, 181.3, 82.1, 168.7, 79.3, 156.9, 80, 142, 163, 58, 184.6, 74.6, 196.6, 100.6, 198, 138, 199.4, 99.4, 187.4, 73.4, 163, 58, 196, 142, 196.8, 156.9, 193.2, 168.6, 186.3, 181.3, 196, 168.9, 199.7, 157.2, 196, 142]),
  buildVectorPath('MCCCZ', <double>[80, 96, 92, 72, 112, 60, 138, 56, 116, 68, 98, 84, 90, 106, 86, 104, 82, 101, 80, 96]),
];

void _painthairKareUnderhatKiz(Canvas canvas, AvatarColors colors) {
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
  canvas.clipPath(_pathshairKareUnderhatKiz[0]);
  canvas.drawPath(_pathshairKareUnderhatKiz[1], fills[0]!);
  canvas.drawPath(_pathshairKareUnderhatKiz[1], fills[1]!);
  canvas.drawPath(_pathshairKareUnderhatKiz[2], fills[0]!);
  canvas.drawPath(_pathshairKareUnderhatKiz[2], fills[1]!);
  canvas.drawPath(_pathshairKareUnderhatKiz[3], fills[2]!);
  canvas.drawPath(_pathshairKareUnderhatKiz[4], fills[0]!);
  canvas.drawPath(_pathshairKareUnderhatKiz[5], fills[0]!);
  canvas.drawPath(_pathshairKareUnderhatKiz[6], fills[3]!);
  canvas.drawPath(_pathshairKareUnderhatKiz[7], fills[4]!);
  canvas.restore();
}
