// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.tisort.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.tisort.kadin.svg` çizimi (katman `outfit`).
const PartArt outfitTisortKadinArt = PartArt(
  id: 'outfit.tisort.kadin',
  layer: 'outfit',
  zIndex: 40,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitTisortKadin,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathsoutfitTisortKadin = <Path>[
  buildVectorPath('MCCLCCCCZ', <double>[110.3, 201, 95.8, 208, 77.1, 211, 64.4, 223, 52.5, 236, 48.2, 263, 45.7, 313, 234.3, 313, 231.8, 263, 227.6, 236, 215.6, 223, 202.9, 211, 184.2, 208, 169.8, 201, 166.3, 213, 153.6, 220, 140, 220, 126.4, 220, 113.7, 213, 110.3, 201]),
  buildVectorPath('MCCLCCZ', <double>[110.3, 201, 113.7, 213, 126.4, 220, 140, 220, 153.6, 220, 166.3, 213, 169.8, 201, 174.4, 203.2, 170.6, 219, 155.3, 226.5, 140, 226.5, 124.7, 226.5, 109.4, 219, 105.6, 203.2]),
  buildVectorPath('MCLCCZ', <double>[81.3, 247, 78.8, 259, 78, 283, 78, 313, 45.7, 313, 48.2, 263, 52.5, 236, 64.4, 223, 70.3, 227, 78.8, 235, 81.3, 247]),
  buildVectorPath('MC', <double>[81.3, 248, 79.2, 259, 78, 275, 77.5, 301]),
  buildVectorPath('MCLCCZ', <double>[198.7, 247, 201.2, 259, 202, 283, 202, 313, 234.3, 313, 231.8, 263, 227.5, 236, 215.6, 223, 209.7, 227, 201.2, 235, 198.7, 247]),
  buildVectorPath('MC', <double>[198.7, 248, 200.8, 259, 202, 275, 202.5, 301]),
];

void _paintoutfitTisortKadin(Canvas canvas, AvatarColors colors) {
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
    (Paint()..style = PaintingStyle.stroke..color = Color(0x38000000)..strokeWidth = 1.9..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsoutfitTisortKadin[0], fills[0]!);
  canvas.drawPath(_pathsoutfitTisortKadin[1], fills[1]!);
  canvas.drawPath(_pathsoutfitTisortKadin[2], fills[2]!);
  canvas.drawPath(_pathsoutfitTisortKadin[3], strokes[3]!);
  canvas.drawPath(_pathsoutfitTisortKadin[4], fills[2]!);
  canvas.drawPath(_pathsoutfitTisortKadin[5], strokes[3]!);
}
