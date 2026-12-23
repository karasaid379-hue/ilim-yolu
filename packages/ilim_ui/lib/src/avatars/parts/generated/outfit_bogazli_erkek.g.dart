// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.bogazli.erkek.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.bogazli.erkek.svg` çizimi (katman `outfit`).
const PartArt outfitBogazliErkekArt = PartArt(
  id: 'outfit.bogazli.erkek',
  layer: 'outfit',
  zIndex: 40,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitBogazliErkek,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsoutfitBogazliErkek = <Path>[
  buildVectorPath('MCCLCCZ', <double>[105, 200, 88, 207, 66, 210, 51, 222, 37, 235, 32, 262, 29, 312, 251, 312, 248, 262, 243, 235, 229, 222, 214, 210, 192, 207, 175, 200]),
  buildVectorPath('MCLCZ', <double>[110.5, 181, 119, 188, 161, 188, 169.5, 181, 173, 204, 166, 217, 114, 217, 107, 204]),
  buildVectorPath('MCLCZ', <double>[110, 185, 119, 193, 161, 193, 170, 185, 171.5, 194, 161, 203, 119, 203, 108.5, 194]),
  buildVectorPath('MCCZ', <double>[107, 204, 114, 217.5, 166, 217.5, 173, 204, 166, 214.5, 114, 214.5, 107, 204]),
  buildVectorPath('MLMLMLMLML', <double>[121, 192, 121, 199, 131, 194, 131, 201, 140, 194.5, 140, 201.5, 149, 194, 149, 201, 159, 192, 159, 199]),
  buildVectorPath('MLMLMLMLML', <double>[100, 236, 100, 312, 120, 240, 120, 312, 140, 242, 140, 312, 160, 240, 160, 312, 180, 236, 180, 312]),
  buildVectorPath('MCLCCZ', <double>[71, 246, 68, 258, 67, 282, 67, 312, 29, 312, 32, 262, 37, 235, 51, 222, 58, 226, 68, 234, 71, 246]),
  buildVectorPath('MC', <double>[71, 247, 68.5, 258, 67, 274, 66.5, 300]),
  buildVectorPath('MCLCCZ', <double>[209, 246, 212, 258, 213, 282, 213, 312, 251, 312, 248, 262, 243, 235, 229, 222, 222, 226, 212, 234, 209, 246]),
  buildVectorPath('MC', <double>[209, 247, 211.5, 258, 213, 274, 213.5, 300]),
];

void _paintoutfitBogazliErkek(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x1EFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x19000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x42000000)),
    null,
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x11000000)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x26000000)..strokeWidth = 1.3..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    (Paint()..style = PaintingStyle.stroke..color = Color(0x16000000)..strokeWidth = 1.5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x38000000)..strokeWidth = 2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsoutfitBogazliErkek[0], fills[0]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[1], fills[0]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[1], fills[1]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[2], fills[2]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[3], fills[3]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[4], strokes[4]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[5], strokes[5]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[6], fills[6]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[7], strokes[7]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[8], fills[6]!);
  canvas.drawPath(_pathsoutfitBogazliErkek[9], strokes[7]!);
}
