// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.firca.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.firca.svg` çizimi (katman `accessory.hand`).
const PartArt accFircaArt = PartArt(
  id: 'acc.firca',
  layer: 'accessory.hand',
  zIndex: 100,
  anchor: PartAnchor.handFront,
  covers: <String>[],
  paint: _paintaccFirca,
);

final List<Path> _pathsaccFirca = <Path>[
  buildVectorPath('MCCCLCCZ', <double>[171, 248, 178, 242, 192, 242, 198, 250, 202, 258, 202, 272, 198, 280, 199, 298, 202, 314, 206, 332, 174, 332, 174, 310, 174, 296, 172, 282, 167, 270, 167, 256, 171, 248]),
  buildVectorPath('MLLLZ', <double>[189.339, 214.488, 194.621, 215.61, 178.355, 295.985, 171.507, 294.529]),
  buildVectorPath('MLLLZ', <double>[189.339, 214.488, 191.393, 214.924, 173.757, 295.008, 171.507, 294.529]),
  buildVectorPath('MLLLZ', <double>[190.489, 200.419, 199.292, 202.29, 195.758, 218.919, 186.954, 217.048]),
  buildVectorPath('MLML', <double>[189.241, 206.288, 198.045, 208.159, 188.202, 211.179, 197.005, 213.05]),
  buildVectorPath('MCCZ', <double>[189.303, 201.189, 189.56, 187.954, 193.596, 178.588, 203.011, 170.366, 206.312, 181.291, 205.492, 192.362, 200.062, 203.477]),
  buildVectorPath('MCCCZ', <double>[190.709, 190.243, 192.483, 181.419, 196.176, 176.07, 203.011, 170.366, 205.853, 178.638, 206.055, 186.348, 203.511, 193.986, 199.446, 189.544, 194.39, 194.092, 190.709, 190.243]),
  buildVectorPath('MCMCMCMC', <double>[193, 251, 186, 249.5, 179, 250, 173, 251.6, 193, 258.5, 186, 257, 179, 257.5, 171, 259.1, 193, 266, 186, 264.5, 179, 265, 171.5, 266.6, 193, 273.3, 186, 271.8, 179, 272.3, 174, 273.9]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[191, 254.7, 185, 252.5, 177, 252.7, 170, 255.5, 177, 254.7, 185, 254.5, 191, 254.7, 191, 262.2, 185, 260, 177, 260.2, 170, 263, 177, 262.2, 185, 262, 191, 262.2, 191, 269.6, 185, 267.4, 177, 267.6, 170, 270.4, 177, 269.6, 185, 269.4, 191, 269.6]),
  buildVectorPath('MC', <double>[195, 249, 189, 245, 182, 244.5, 177, 247.5]),
  buildVectorPath('MCCZ', <double>[193, 253.5, 187.1, 248.5, 180.1, 248.5, 174, 251.8, 179.9, 250.5, 186.9, 250.5, 193, 253.5]),
];

void _paintaccFirca(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFC89A62)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3FFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFB9BEC4)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0xFF6B4A34)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x6B6E2612)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x33000000)..strokeWidth = 1.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.skin)..strokeWidth = 8..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsaccFirca[0], fills[0]!);
  canvas.drawPath(_pathsaccFirca[1], fills[1]!);
  canvas.drawPath(_pathsaccFirca[2], fills[2]!);
  canvas.drawPath(_pathsaccFirca[3], fills[3]!);
  canvas.drawPath(_pathsaccFirca[4], strokes[4]!);
  canvas.drawPath(_pathsaccFirca[5], fills[5]!);
  canvas.drawPath(_pathsaccFirca[6], fills[6]!);
  canvas.drawPath(_pathsaccFirca[7], strokes[7]!);
  canvas.drawPath(_pathsaccFirca[8], fills[8]!);
  canvas.drawPath(_pathsaccFirca[9], strokes[7]!);
  canvas.drawPath(_pathsaccFirca[10], fills[8]!);
}
