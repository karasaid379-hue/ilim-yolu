// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.dalgali.back.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.dalgali.back.kiz.svg` çizimi (katman `hair.back`).
const PartArt hairDalgaliBackKizArt = PartArt(
  id: 'hair.dalgali.back.kiz',
  layer: 'hair.back',
  zIndex: 20,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairDalgaliBackKiz,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathshairDalgaliBackKiz = <Path>[
  buildVectorPath('MCCCCLCCCCZ', <double>[100, 96, 84, 98, 80, 116, 80, 132, 75, 144, 78.5, 155.4, 78.2, 165.4, 77.3, 177.1, 82.3, 190.6, 95.4, 194.7, 102.8, 197.3, 109.8, 195.6, 115, 193.9, 165, 193.9, 170.2, 195.6, 177.2, 197.3, 184.6, 194.7, 197.7, 190.6, 202.7, 177.1, 201.8, 165.4, 201.5, 155.4, 205, 144, 200, 132, 200, 116, 196, 102, 180, 96]),
];

void _painthairDalgaliBackKiz(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathshairDalgaliBackKiz[0], fills[0]!);
  canvas.drawPath(_pathshairDalgaliBackKiz[0], fills[1]!);
}
