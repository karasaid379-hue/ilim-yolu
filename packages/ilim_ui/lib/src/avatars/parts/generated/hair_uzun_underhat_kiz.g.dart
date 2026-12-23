// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.uzun.underhat.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.uzun.underhat.kiz.svg` çizimi (katman `hair.front`).
const PartArt hairUzunUnderhatKizArt = PartArt(
  id: 'hair.uzun.underhat.kiz',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairUzunUnderhatKiz,
  onlyWhenCovered: true,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathshairUzunUnderhatKiz = <Path>[
  buildVectorPath('MLLCCLLLCCZ', <double>[96, 86, 184, 86, 184, 96, 194, 96, 203, 104, 209, 120, 215, 134, 250, 142, 247.7, 160.4, 230.4, 293.2, 49.6, 293.2, 32.3, 160.4, 30, 142, 65, 134, 71, 120, 77, 104, 86, 96, 96, 96]),
  buildVectorPath('MLLLCZ', <double>[97, 108, 81, 108, 81.5, 155.4, 99.3, 155.4, 95, 146, 94, 137, 94, 128]),
  buildVectorPath('MLLLCZ', <double>[183, 108, 199, 108, 198.5, 155.4, 180.7, 155.4, 185, 146, 186, 137, 186, 128]),
  buildVectorPath('MCCLLLZ', <double>[100, 114, 108, 102, 134, 90, 152, 68, 160, 84, 176, 96, 181, 114, 181, 92, 150, 56, 100, 92]),
  buildVectorPath('MCCCCCCCCCCZ', <double>[140, 39.5, 180, 40, 201, 68, 202, 104, 203, 132, 201.9, 158.7, 203.6, 177.1, 204.6, 192.2, 210.8, 205.6, 207.1, 220.7, 206.1, 229.9, 200.9, 236.6, 193.3, 240, 187.5, 238.3, 183.4, 234.1, 181, 228.3, 180.9, 231.6, 181.3, 235, 182.5, 238.3, 172.6, 230.8, 169.5, 214, 174.5, 197.3, 178.8, 182.2, 186.9, 168.8, 186.8, 153.7, 185, 138, 186, 122, 182, 108, 176, 86, 158, 74, 152, 57]),
  buildVectorPath('MCCCCCCCCCCCZ', <double>[153, 57, 144, 76, 114, 86, 103, 106, 96, 119, 97, 136, 95, 152, 94.8, 167.1, 103.8, 180.5, 108.8, 194.7, 113.6, 210.7, 109.9, 227.4, 98.3, 240, 99.1, 235.8, 99.1, 232.5, 98.2, 228.3, 94.9, 235.8, 89.2, 241, 80.9, 242.9, 73.3, 237.5, 70.5, 227.4, 72.6, 214, 71.7, 200.6, 76.3, 192.2, 76.6, 178.8, 78.3, 160.4, 77, 132, 78, 104, 80, 64, 104, 39.5, 140, 39.5, 147, 43, 152, 49, 153, 57]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZMCCZMCCZ', <double>[151, 54, 118.8, 63.1, 92.8, 87.1, 90, 132, 95.2, 88.9, 121.2, 64.9, 151, 54, 147, 48, 108.8, 53.1, 84.8, 83.1, 84, 128, 87.2, 84.9, 111.2, 54.9, 147, 48, 90.1, 160.4, 88.8, 182.2, 105.6, 202.3, 98.2, 228.3, 108.2, 202.3, 91.5, 182.2, 90.1, 160.4, 83.1, 172.1, 83, 192.1, 76.5, 205.5, 81.5, 234.1, 79.2, 205.8, 85.7, 192.4, 83.1, 172.1, 155, 56, 178.7, 72.6, 192.7, 98.6, 194, 136, 195.3, 97.4, 181.3, 71.4, 155, 56, 194.8, 160.4, 184.8, 182.1, 186.8, 207.2, 181, 228.3, 189.4, 207.4, 187.5, 182.3, 194.8, 160.4, 196.9, 172.1, 194.6, 190.6, 202.6, 205.7, 195.1, 232.5, 205.2, 205.6, 197.3, 190.5, 196.9, 172.1]),
  buildVectorPath('MCCZ', <double>[138, 47, 110.4, 50.4, 90.4, 70.4, 87, 98, 93.6, 73.6, 113.6, 53.6, 138, 47]),
];

void _painthairUzunUnderhatKiz(Canvas canvas, AvatarColors colors) {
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
  canvas.clipPath(_pathshairUzunUnderhatKiz[0]);
  canvas.drawPath(_pathshairUzunUnderhatKiz[1], fills[0]!);
  canvas.drawPath(_pathshairUzunUnderhatKiz[1], fills[1]!);
  canvas.drawPath(_pathshairUzunUnderhatKiz[2], fills[0]!);
  canvas.drawPath(_pathshairUzunUnderhatKiz[2], fills[1]!);
  canvas.drawPath(_pathshairUzunUnderhatKiz[3], fills[2]!);
  canvas.drawPath(_pathshairUzunUnderhatKiz[4], fills[0]!);
  canvas.drawPath(_pathshairUzunUnderhatKiz[5], fills[0]!);
  canvas.drawPath(_pathshairUzunUnderhatKiz[6], fills[3]!);
  canvas.drawPath(_pathshairUzunUnderhatKiz[7], fills[4]!);
  canvas.restore();
}
