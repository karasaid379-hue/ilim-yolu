// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.dazlak.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.dazlak.front.svg` çizimi (katman `hair.front`).
const PartArt hairDazlakFrontArt = PartArt(
  id: 'hair.dazlak.front',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairDazlakFront,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathshairDazlakFront = <Path>[
  buildVectorPath('MCCCCZ', <double>[91, 96, 90, 66, 110, 47, 140, 47, 170, 47, 190, 66, 189, 96, 184, 78, 168, 66, 140, 66, 112, 66, 96, 78, 91, 96]),
  buildVectorPath('MCCCZ', <double>[91, 88, 90, 100, 91, 108, 93.5, 114, 95.5, 106, 97, 96, 100, 88, 97, 84, 94, 84, 91, 88]),
  buildVectorPath('MCCCZ', <double>[189, 88, 190, 100, 189, 108, 186.5, 114, 184.5, 106, 183, 96, 180, 88, 183, 84, 186, 84, 189, 88]),
  buildVectorPath('MCCZ', <double>[108, 66, 117.2, 59.1, 131.2, 55.1, 142, 53, 128.8, 48.9, 114.8, 52.9, 108, 66]),
];

void _painthairDazlakFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair).withAlpha(33)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x51FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathshairDazlakFront[0], fills[0]!);
  canvas.drawPath(_pathshairDazlakFront[1], fills[0]!);
  canvas.drawPath(_pathshairDazlakFront[2], fills[0]!);
  canvas.drawPath(_pathshairDazlakFront[3], fills[1]!);
}
