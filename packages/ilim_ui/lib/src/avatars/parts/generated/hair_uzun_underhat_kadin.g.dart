// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.uzun.underhat.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.uzun.underhat.kadin.svg` çizimi (katman `hair.front`).
const PartArt hairUzunUnderhatKadinArt = PartArt(
  id: 'hair.uzun.underhat.kadin',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairUzunUnderhatKadin,
  onlyWhenCovered: true,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathshairUzunUnderhatKadin = <Path>[
  buildVectorPath('MLLCCLLLCCZ', <double>[96, 74, 184, 74, 184, 84, 194, 84, 203, 92, 209, 108, 215, 122, 250, 130, 250, 150, 250, 300, 30, 300, 30, 150, 30, 130, 65, 122, 71, 108, 77, 92, 86, 84, 96, 84]),
  buildVectorPath('MLLLCZ', <double>[97, 96, 81, 96, 81, 144, 99, 144, 95, 134, 94, 125, 94, 116]),
  buildVectorPath('MLLLCZ', <double>[183, 96, 199, 96, 199, 144, 181, 144, 185, 134, 186, 125, 186, 116]),
  buildVectorPath('MCCLLLZ', <double>[100, 102, 108, 90, 134, 78, 152, 56, 160, 72, 176, 84, 181, 102, 181, 80, 150, 44, 100, 80]),
  buildVectorPath('MCCCCCCCCCCZ', <double>[140, 27.5, 180, 28, 201, 56, 202, 92, 203, 120, 203, 148, 208, 170, 212, 188, 222, 204, 220, 222, 219, 233, 213, 241, 204, 245, 197, 243, 192, 238, 189, 231, 189, 235, 189.5, 239, 191, 243, 179, 234, 175, 214, 179, 194, 182, 176, 189, 160, 187, 142, 185, 126, 186, 110, 182, 96, 176, 74, 158, 62, 152, 45]),
  buildVectorPath('MCCCCCCCCCCCZ', <double>[153, 45, 144, 64, 114, 74, 103, 94, 96, 107, 97, 124, 95, 140, 93, 158, 101, 174, 105, 191, 109, 210, 104, 230, 90, 245, 91, 240, 91, 236, 90, 231, 86, 240, 79, 246, 69, 248, 60, 242, 57, 230, 60, 214, 62, 198, 69, 188, 72, 172, 77, 150, 77, 120, 78, 92, 80, 52, 104, 27.5, 140, 27.5, 147, 31, 152, 37, 153, 45]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZMCCZMCCZ', <double>[151, 42, 118.8, 51.1, 92.8, 75.1, 90, 120, 95.2, 76.9, 121.2, 52.9, 151, 42, 147, 36, 108.8, 41.1, 84.8, 71.1, 84, 116, 87.2, 72.9, 111.2, 42.9, 147, 36, 89, 150, 84.5, 176, 100.5, 200, 90, 231, 103.5, 200, 87.5, 176, 89, 150, 80, 164, 76.5, 187.8, 66.5, 203.8, 70, 238, 69.5, 204.2, 79.5, 188.2, 80, 164, 155, 44, 178.7, 60.6, 192.7, 86.6, 194, 124, 195.3, 85.4, 181.3, 59.4, 155, 44, 196, 150, 188.5, 175.9, 194.5, 205.9, 189, 231, 197.5, 206.1, 191.5, 176.1, 196, 150, 200, 164, 200.5, 186.1, 212.5, 204.1, 206, 236, 215.5, 203.9, 203.5, 185.9, 200, 164]),
  buildVectorPath('MCCZ', <double>[138, 35, 110.4, 38.4, 90.4, 58.4, 87, 86, 93.6, 61.6, 113.6, 41.6, 138, 35]),
];

void _painthairUzunUnderhatKadin(Canvas canvas, AvatarColors colors) {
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
  canvas.save();
  canvas.clipPath(_pathshairUzunUnderhatKadin[0]);
  canvas.drawPath(_pathshairUzunUnderhatKadin[1], fills[0]!);
  canvas.drawPath(_pathshairUzunUnderhatKadin[1], fills[1]!);
  canvas.drawPath(_pathshairUzunUnderhatKadin[2], fills[0]!);
  canvas.drawPath(_pathshairUzunUnderhatKadin[2], fills[1]!);
  canvas.drawPath(_pathshairUzunUnderhatKadin[3], fills[2]!);
  canvas.drawPath(_pathshairUzunUnderhatKadin[4], fills[0]!);
  canvas.drawPath(_pathshairUzunUnderhatKadin[5], fills[0]!);
  canvas.drawPath(_pathshairUzunUnderhatKadin[6], fills[3]!);
  canvas.drawPath(_pathshairUzunUnderhatKadin[7], fills[4]!);
  canvas.restore();
}
