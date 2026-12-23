// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.kalem.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.kalem.svg` çizimi (katman `accessory.hand`).
const PartArt accKalemArt = PartArt(
  id: 'acc.kalem',
  layer: 'accessory.hand',
  zIndex: 100,
  anchor: PartAnchor.handFront,
  covers: <String>[],
  paint: _paintaccKalem,
);

final List<Path> _pathsaccKalem = <Path>[
  buildVectorPath('MCCCLCCZ', <double>[171, 248, 178, 242, 192, 242, 198, 250, 202, 258, 202, 272, 198, 280, 199, 298, 202, 314, 206, 332, 174, 332, 174, 310, 174, 296, 172, 282, 167, 270, 167, 256, 171, 248]),
  buildVectorPath('MLLLZ', <double>[191.101, 190.326, 202.839, 192.821, 180.384, 298.461, 168.646, 295.966]),
  buildVectorPath('MLLLZ', <double>[191.101, 190.326, 195.013, 191.158, 172.559, 296.797, 168.646, 295.966]),
  buildVectorPath('MLLLZ', <double>[198.926, 191.989, 202.839, 192.821, 180.384, 298.461, 176.471, 297.629]),
  buildVectorPath('MLLCCZ', <double>[191.101, 190.326, 201.128, 172.01, 202.839, 192.821, 200.913, 189.856, 199.311, 192.582, 197.178, 190.595, 194.42, 191.543, 194.066, 188.4, 191.101, 190.326]),
  buildVectorPath('MLLCZ', <double>[197.618, 178.421, 201.128, 172.01, 201.727, 179.294, 200.443, 180.044, 198.486, 179.628, 197.618, 178.421]),
  buildVectorPath('MCMCMCMC', <double>[193, 251, 186, 249.5, 179, 250, 173, 251.6, 193, 258.5, 186, 257, 179, 257.5, 171, 259.1, 193, 266, 186, 264.5, 179, 265, 171.5, 266.6, 193, 273.3, 186, 271.8, 179, 272.3, 174, 273.9]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[191, 254.7, 185, 252.5, 177, 252.7, 170, 255.5, 177, 254.7, 185, 254.5, 191, 254.7, 191, 262.2, 185, 260, 177, 260.2, 170, 263, 177, 262.2, 185, 262, 191, 262.2, 191, 269.6, 185, 267.4, 177, 267.6, 170, 270.4, 177, 269.6, 185, 269.4, 191, 269.6]),
  buildVectorPath('MC', <double>[195, 249, 189, 245, 182, 244.5, 177, 247.5]),
  buildVectorPath('MCCZ', <double>[193, 253.5, 187.1, 248.5, 180.1, 248.5, 174, 251.8, 179.9, 250.5, 186.9, 250.5, 193, 253.5]),
];

void _paintaccKalem(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x47FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x23000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFEED2AC)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFF3A3230)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x6B6E2612)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.skin)..strokeWidth = 8..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsaccKalem[0], fills[0]!);
  canvas.drawPath(_pathsaccKalem[1], fills[1]!);
  canvas.drawPath(_pathsaccKalem[2], fills[2]!);
  canvas.drawPath(_pathsaccKalem[3], fills[3]!);
  canvas.drawPath(_pathsaccKalem[4], fills[4]!);
  canvas.drawPath(_pathsaccKalem[5], fills[5]!);
  canvas.drawPath(_pathsaccKalem[6], strokes[6]!);
  canvas.drawPath(_pathsaccKalem[7], fills[7]!);
  canvas.drawPath(_pathsaccKalem[8], strokes[6]!);
  canvas.drawPath(_pathsaccKalem[9], fills[7]!);
}
