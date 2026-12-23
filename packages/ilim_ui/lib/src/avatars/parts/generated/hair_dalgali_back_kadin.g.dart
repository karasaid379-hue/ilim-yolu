// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.dalgali.back.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.dalgali.back.kadin.svg` çizimi (katman `hair.back`).
const PartArt hairDalgaliBackKadinArt = PartArt(
  id: 'hair.dalgali.back.kadin',
  layer: 'hair.back',
  zIndex: 20,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairDalgaliBackKadin,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathshairDalgaliBackKadin = <Path>[
  buildVectorPath('MCCCCLCCCCZ', <double>[100, 84, 84, 86, 80, 104, 80, 120, 75, 132, 78, 144, 76, 156, 73, 170, 76, 186, 90, 191, 98, 194, 106, 192, 112, 190, 168, 190, 174, 192, 182, 194, 190, 191, 204, 186, 207, 170, 204, 156, 202, 144, 205, 132, 200, 120, 200, 104, 196, 90, 180, 84]),
];

void _painthairDalgaliBackKadin(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathshairDalgaliBackKadin[0], fills[0]!);
  canvas.drawPath(_pathshairDalgaliBackKadin[0], fills[1]!);
}
