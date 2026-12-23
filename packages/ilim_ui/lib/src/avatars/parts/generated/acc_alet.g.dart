// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.alet.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.alet.svg` çizimi (katman `accessory.hand`).
const PartArt accAletArt = PartArt(
  id: 'acc.alet',
  layer: 'accessory.hand',
  zIndex: 100,
  anchor: PartAnchor.handFront,
  covers: <String>[],
  paint: _paintaccAlet,
);

final List<Path> _pathsaccAlet = <Path>[
  buildVectorPath('MCCCLCCZ', <double>[171, 248, 178, 242, 192, 242, 198, 250, 202, 258, 202, 272, 198, 280, 199, 298, 202, 314, 206, 332, 174, 332, 174, 310, 174, 296, 172, 282, 167, 270, 167, 256, 171, 248]),
  buildVectorPath('MLLLZ', <double>[189.73, 212.397, 198.462, 214.574, 177.657, 298.019, 168.924, 295.842]),
  buildVectorPath('MCCLLLCCLCLLCZ', <double>[196.493, 168.736, 187.036, 171.531, 181.949, 181.599, 184.138, 191.421, 185.598, 197.968, 188.753, 201.847, 191.907, 203.664, 189.246, 214.337, 197.979, 216.514, 200.64, 205.841, 204.278, 205.718, 208.885, 203.774, 213.247, 198.678, 219.791, 191.034, 220.026, 179.756, 212.988, 172.849, 209.117, 188.373, 208.634, 190.314, 207.3, 191.527, 205.603, 192.135, 198.935, 194.079, 193.959, 189.232, 192.746, 187.899, 192.139, 186.201, 192.622, 184.261]),
  buildVectorPath('MCCLLLCCZ', <double>[196.493, 168.736, 187.036, 171.531, 181.949, 181.599, 184.138, 191.421, 185.598, 197.968, 188.753, 201.847, 191.907, 203.664, 168.924, 295.842, 171.835, 296.568, 195.544, 201.479, 188.264, 195.541, 186.803, 186.932, 190.679, 179.654, 192.084, 176.912, 193.538, 175.213, 195.284, 173.587]),
  buildVectorPath('MLLLZ', <double>[195.553, 215.91, 197.979, 216.514, 177.657, 298.019, 175.231, 297.414]),
  buildVectorPath('MCMCMCMC', <double>[193, 251, 186, 249.5, 179, 250, 173, 251.6, 193, 258.5, 186, 257, 179, 257.5, 171, 259.1, 193, 266, 186, 264.5, 179, 265, 171.5, 266.6, 193, 273.3, 186, 271.8, 179, 272.3, 174, 273.9]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[191, 254.7, 185, 252.5, 177, 252.7, 170, 255.5, 177, 254.7, 185, 254.5, 191, 254.7, 191, 262.2, 185, 260, 177, 260.2, 170, 263, 177, 262.2, 185, 262, 191, 262.2, 191, 269.6, 185, 267.4, 177, 267.6, 170, 270.4, 177, 269.6, 185, 269.4, 191, 269.6]),
  buildVectorPath('MC', <double>[195, 249, 189, 245, 182, 244.5, 177, 247.5]),
  buildVectorPath('MCCZ', <double>[193, 253.5, 187.1, 248.5, 180.1, 248.5, 174, 251.8, 179.9, 250.5, 186.9, 250.5, 193, 253.5]),
];

void _paintaccAlet(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFA9B1B9)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x51FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x23000000)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x6B6E2612)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.skin)..strokeWidth = 8..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsaccAlet[0], fills[0]!);
  canvas.drawPath(_pathsaccAlet[1], fills[1]!);
  canvas.drawPath(_pathsaccAlet[2], fills[1]!);
  canvas.drawPath(_pathsaccAlet[3], fills[2]!);
  canvas.drawPath(_pathsaccAlet[4], fills[3]!);
  canvas.drawPath(_pathsaccAlet[5], strokes[4]!);
  canvas.drawPath(_pathsaccAlet[6], fills[5]!);
  canvas.drawPath(_pathsaccAlet[7], strokes[4]!);
  canvas.drawPath(_pathsaccAlet[8], fills[5]!);
}
