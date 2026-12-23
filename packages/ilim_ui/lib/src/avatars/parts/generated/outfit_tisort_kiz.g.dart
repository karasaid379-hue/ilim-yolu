// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.tisort.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.tisort.kiz.svg` çizimi (katman `outfit`).
const PartArt outfitTisortKizArt = PartArt(
  id: 'outfit.tisort.kiz',
  layer: 'outfit',
  zIndex: 40,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitTisortKiz,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathsoutfitTisortKiz = <Path>[
  buildVectorPath('MCCLCCCCZ', <double>[115.5, 198.6, 103.6, 204.2, 88.2, 206.6, 77.7, 216.2, 67.9, 226.6, 64.4, 248.2, 62.3, 288.2, 217.7, 288.2, 215.6, 248.2, 212.1, 226.6, 202.3, 216.2, 191.8, 206.6, 176.4, 204.2, 164.5, 198.6, 161.7, 208.2, 151.2, 213.8, 140, 213.8, 128.8, 213.8, 118.3, 208.2, 115.5, 198.6]),
  buildVectorPath('MCCLCCZ', <double>[115.5, 198.6, 118.3, 208.2, 128.8, 213.8, 140, 213.8, 151.2, 213.8, 161.7, 208.2, 164.5, 198.6, 168.3, 200.4, 165.2, 213, 152.6, 219, 140, 219, 127.4, 219, 114.8, 213, 111.7, 200.4]),
  buildVectorPath('MCLCCZ', <double>[91.7, 235.4, 89.6, 245, 88.9, 264.2, 88.9, 288.2, 62.3, 288.2, 64.4, 248.2, 67.9, 226.6, 77.7, 216.2, 82.6, 219.4, 89.6, 225.8, 91.7, 235.4]),
  buildVectorPath('MC', <double>[91.7, 236.2, 90, 245, 88.9, 257.8, 88.6, 278.6]),
  buildVectorPath('MCLCCZ', <double>[188.3, 235.4, 190.4, 245, 191.1, 264.2, 191.1, 288.2, 217.7, 288.2, 215.6, 248.2, 212.1, 226.6, 202.3, 216.2, 197.4, 219.4, 190.4, 225.8, 188.3, 235.4]),
  buildVectorPath('MC', <double>[188.3, 236.2, 190, 245, 191.1, 257.8, 191.4, 278.6]),
];

void _paintoutfitTisortKiz(Canvas canvas, AvatarColors colors) {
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
    (Paint()..style = PaintingStyle.stroke..color = Color(0x38000000)..strokeWidth = 1.7..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsoutfitTisortKiz[0], fills[0]!);
  canvas.drawPath(_pathsoutfitTisortKiz[1], fills[1]!);
  canvas.drawPath(_pathsoutfitTisortKiz[2], fills[2]!);
  canvas.drawPath(_pathsoutfitTisortKiz[3], strokes[3]!);
  canvas.drawPath(_pathsoutfitTisortKiz[4], fills[2]!);
  canvas.drawPath(_pathsoutfitTisortKiz[5], strokes[3]!);
}
