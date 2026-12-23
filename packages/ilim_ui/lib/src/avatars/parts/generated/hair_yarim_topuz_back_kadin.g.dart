// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.yarim_topuz.back.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.yarim_topuz.back.kadin.svg` çizimi (katman `hair.back`).
const PartArt hairYarimTopuzBackKadinArt = PartArt(
  id: 'hair.yarim_topuz.back.kadin',
  layer: 'hair.back',
  zIndex: 20,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairYarimTopuzBackKadin,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathshairYarimTopuzBackKadin = <Path>[
  buildVectorPath('MCCCLCCCZ', <double>[100, 84, 84, 88, 79, 98, 79, 108, 78, 136, 74, 160, 68, 184, 62, 208, 60, 226, 68, 240, 212, 240, 220, 226, 218, 208, 212, 184, 206, 160, 202, 136, 201, 108, 201, 98, 196, 88, 180, 84]),
];

void _painthairYarimTopuzBackKadin(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathshairYarimTopuzBackKadin[0], fills[0]!);
  canvas.drawPath(_pathshairYarimTopuzBackKadin[0], fills[1]!);
}
