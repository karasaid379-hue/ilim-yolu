// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.yarim_topuz.back.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.yarim_topuz.back.kiz.svg` çizimi (katman `hair.back`).
const PartArt hairYarimTopuzBackKizArt = PartArt(
  id: 'hair.yarim_topuz.back.kiz',
  layer: 'hair.back',
  zIndex: 20,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairYarimTopuzBackKiz,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathshairYarimTopuzBackKiz = <Path>[
  buildVectorPath('MCCCLCCCZ', <double>[100, 96, 84, 100, 79, 110, 79, 120, 78, 148, 76.8, 168.8, 74.8, 188.9, 73.3, 209, 73, 224.1, 79.9, 235.8, 200.1, 235.8, 207, 224.1, 206.7, 209, 205.2, 188.9, 203.2, 168.8, 202, 148, 201, 120, 201, 110, 196, 100, 180, 96]),
];

void _painthairYarimTopuzBackKiz(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathshairYarimTopuzBackKiz[0], fills[0]!);
  canvas.drawPath(_pathshairYarimTopuzBackKiz[0], fills[1]!);
}
