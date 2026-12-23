// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.tisort.erkek.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.tisort.erkek.svg` çizimi (katman `outfit`).
const PartArt outfitTisortErkekArt = PartArt(
  id: 'outfit.tisort.erkek',
  layer: 'outfit',
  zIndex: 40,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitTisortErkek,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsoutfitTisortErkek = <Path>[
  buildVectorPath('MCCLCCCCZ', <double>[105, 200, 88, 207, 66, 210, 51, 222, 37, 235, 32, 262, 29, 312, 251, 312, 248, 262, 243, 235, 229, 222, 214, 210, 192, 207, 175, 200, 171, 212, 156, 219, 140, 219, 124, 219, 109, 212, 105, 200]),
  buildVectorPath('MCCLCCZ', <double>[105, 200, 109, 212, 124, 219, 140, 219, 156, 219, 171, 212, 175, 200, 180.5, 202.2, 176, 218, 158, 225.5, 140, 225.5, 122, 225.5, 104, 218, 99.5, 202.2]),
  buildVectorPath('MCLCCZ', <double>[71, 246, 68, 258, 67, 282, 67, 312, 29, 312, 32, 262, 37, 235, 51, 222, 58, 226, 68, 234, 71, 246]),
  buildVectorPath('MC', <double>[71, 247, 68.5, 258, 67, 274, 66.5, 300]),
  buildVectorPath('MCLCCZ', <double>[209, 246, 212, 258, 213, 282, 213, 312, 251, 312, 248, 262, 243, 235, 229, 222, 222, 226, 212, 234, 209, 246]),
  buildVectorPath('MC', <double>[209, 247, 211.5, 258, 213, 274, 213.5, 300]),
];

void _paintoutfitTisortErkek(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x11000000)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x38000000)..strokeWidth = 2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsoutfitTisortErkek[0], fills[0]!);
  canvas.drawPath(_pathsoutfitTisortErkek[1], fills[1]!);
  canvas.drawPath(_pathsoutfitTisortErkek[2], fills[2]!);
  canvas.drawPath(_pathsoutfitTisortErkek[3], strokes[3]!);
  canvas.drawPath(_pathsoutfitTisortErkek[4], fills[2]!);
  canvas.drawPath(_pathsoutfitTisortErkek[5], strokes[3]!);
}
