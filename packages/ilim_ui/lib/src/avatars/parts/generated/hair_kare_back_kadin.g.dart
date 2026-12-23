// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.kare.back.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.kare.back.kadin.svg` çizimi (katman `hair.back`).
const PartArt hairKareBackKadinArt = PartArt(
  id: 'hair.kare.back.kadin',
  layer: 'hair.back',
  zIndex: 20,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairKareBackKadin,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathshairKareBackKadin = <Path>[
  buildVectorPath('MCCCLCCCZ', <double>[100, 84, 84, 86, 80, 104, 80, 120, 78, 140, 80, 154, 83, 163, 84, 168, 87, 170, 92, 170, 188, 170, 193, 170, 196, 168, 197, 163, 200, 154, 202, 140, 200, 120, 200, 104, 196, 90, 180, 84]),
];

void _painthairKareBackKadin(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathshairKareBackKadin[0], fills[0]!);
  canvas.drawPath(_pathshairKareBackKadin[0], fills[1]!);
}
