// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.kare.back.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.kare.back.kiz.svg` çizimi (katman `hair.back`).
const PartArt hairKareBackKizArt = PartArt(
  id: 'hair.kare.back.kiz',
  layer: 'hair.back',
  zIndex: 20,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairKareBackKiz,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathshairKareBackKiz = <Path>[
  buildVectorPath('MCCCLCCCZ', <double>[100, 96, 84, 98, 80, 116, 80, 132, 78, 152, 81.8, 163.7, 85.8, 171.3, 87.3, 175.5, 90.4, 177.1, 95.1, 177.1, 184.9, 177.1, 189.6, 177.1, 192.7, 175.5, 194.2, 171.3, 198.2, 163.7, 202, 152, 200, 132, 200, 116, 196, 102, 180, 96]),
];

void _painthairKareBackKiz(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathshairKareBackKiz[0], fills[0]!);
  canvas.drawPath(_pathshairKareBackKiz[0], fills[1]!);
}
