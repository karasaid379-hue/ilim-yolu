// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.top.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.top.svg` çizimi (katman `accessory.hand`).
const PartArt accTopArt = PartArt(
  id: 'acc.top',
  layer: 'accessory.hand',
  zIndex: 100,
  anchor: PartAnchor.handFront,
  covers: <String>[],
  paint: _paintaccTop,
);

final List<Path> _pathsaccTop = <Path>[
  buildVectorPath('MCCLCZ', <double>[107, 254, 96, 249, 85, 254, 82, 265, 79, 276, 76, 291, 68, 347, 98, 347, 100, 315, 104, 297, 109, 285]),
  buildVectorPath('MCLLCZ', <double>[98, 291, 90, 295, 82, 294, 77, 289, 68, 347, 98, 347, 100, 327, 99, 307, 98, 291]),
  buildVectorPath('MCCLCZ', <double>[173, 254, 184, 249, 195, 254, 198, 265, 201, 276, 204, 291, 212, 347, 182, 347, 180, 315, 176, 297, 171, 285]),
  buildVectorPath('MCLLCZ', <double>[182, 291, 190, 295, 198, 294, 203, 289, 212, 347, 182, 347, 180, 327, 181, 307, 182, 291]),
  buildVectorPath('MCCCCZ', <double>[140, 210, 162.629, 210, 181, 228.371, 181, 251, 181, 273.629, 162.629, 292, 140, 292, 117.371, 292, 99, 273.629, 99, 251, 99, 228.371, 117.371, 210, 140, 210]),
  buildVectorPath('MLLLLZMLLLLZMLLLLZMLLLLZMLLLLZMLLLLZ', <double>[140, 237, 153.3, 246.7, 148.2, 262.3, 131.8, 262.3, 126.7, 246.7, 140, 225, 127.6, 216, 132.4, 201.5, 147.6, 201.5, 152.4, 216, 111.4, 229, 115.1, 243.9, 102.1, 252, 90.4, 242.1, 96.1, 228, 168.6, 229, 183.9, 228, 189.6, 242.1, 177.9, 252, 164.9, 243.9, 129.6, 281.9, 123.9, 296, 108.6, 295, 104.9, 280.1, 117.9, 272, 150.4, 281.9, 162.1, 272, 175.1, 280.1, 171.4, 295, 156.1, 296]),
  buildVectorPath('MLMLMLMLMLMLMLMLMLML', <double>[140, 237, 140, 221, 126.7, 246.7, 114, 242, 153.3, 246.7, 166, 242, 131.8, 262.3, 123, 275, 148.2, 262.3, 157, 275, 128, 219, 112, 228, 152, 219, 168, 228, 99, 252, 106, 273, 181, 252, 174, 273, 130, 290, 150, 290]),
  buildVectorPath('MCCCCZ', <double>[181, 251, 181.175, 269.815, 168.521, 286.335, 150.309, 291.065, 132.097, 295.795, 113.003, 287.522, 104, 271, 130, 285, 164, 277, 172, 225, 178, 233, 181, 241, 181, 251]),
  buildVectorPath('MCMCMCMC', <double>[97, 258.5, 106, 257, 113, 257.5, 119, 259, 97, 266, 106, 264.5, 116.5, 265, 122.5, 266.5, 97, 273.5, 106, 272, 116, 272.5, 122, 274, 97, 280.7, 106, 279.2, 111.5, 279.7, 117.5, 281.2]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[99, 262.3, 106, 262.3, 113, 262.3, 119, 262.9, 113, 260.3, 106, 260.3, 99, 262.3, 99, 269.8, 106, 269.8, 113, 269.8, 118, 270.4, 113, 267.8, 106, 267.8, 99, 269.8, 99, 277.2, 106, 277.2, 113, 277.2, 119, 277.8, 113, 275.2, 106, 275.2, 99, 277.2]),
  buildVectorPath('MCMCMCMC', <double>[183, 258.5, 174, 257, 167, 257.5, 161, 259, 183, 266, 174, 264.5, 163.5, 265, 157.5, 266.5, 183, 273.5, 174, 272, 164, 272.5, 158, 274, 183, 280.7, 174, 279.2, 168.5, 279.7, 162.5, 281.2]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[181, 262.3, 174, 260.3, 167, 260.3, 161, 262.9, 167, 262.3, 174, 262.3, 181, 262.3, 181, 269.8, 174, 267.8, 167, 267.8, 162, 270.4, 167, 269.8, 174, 269.8, 181, 269.8, 181, 277.2, 174, 275.2, 167, 275.2, 161, 277.8, 167, 277.2, 174, 277.2, 181, 277.2]),
];

void _paintaccTop(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x196E2612)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFF7F4EE)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x14000000)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x6B6E2612)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.primary).withAlpha(191)..strokeWidth = 1.9..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.skin)..strokeWidth = 8..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsaccTop[0], fills[0]!);
  canvas.drawPath(_pathsaccTop[1], fills[1]!);
  canvas.drawPath(_pathsaccTop[2], fills[0]!);
  canvas.drawPath(_pathsaccTop[3], fills[1]!);
  canvas.drawPath(_pathsaccTop[4], fills[2]!);
  canvas.save();
  canvas.clipPath(_pathsaccTop[4]);
  canvas.drawPath(_pathsaccTop[5], fills[3]!);
  canvas.drawPath(_pathsaccTop[6], strokes[4]!);
  canvas.drawPath(_pathsaccTop[7], fills[5]!);
  canvas.restore();
  canvas.drawPath(_pathsaccTop[8], strokes[6]!);
  canvas.drawPath(_pathsaccTop[9], fills[7]!);
  canvas.drawPath(_pathsaccTop[10], strokes[6]!);
  canvas.drawPath(_pathsaccTop[11], fills[7]!);
}
