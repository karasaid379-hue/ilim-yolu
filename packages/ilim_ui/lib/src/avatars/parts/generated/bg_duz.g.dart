// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/bg/bg.duz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/bg/bg.duz.svg` çizimi (katman `background`).
const PartArt bgDuzArt = PartArt(
  id: 'bg.duz',
  layer: 'background',
  zIndex: 0,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintbgDuz,
);

final List<Path> _pathsbgDuz = <Path>[
  buildVectorPath('MLLLZ', <double>[0, 0, 280, 0, 280, 280, 0, 280]),
  buildVectorPath('MCCCCZ', <double>[140, 14, 197.399, 14, 244, 60.601, 244, 118, 244, 175.399, 197.399, 222, 140, 222, 82.601, 222, 36, 175.399, 36, 118, 36, 60.601, 82.601, 14, 140, 14]),
];

void _paintbgDuz(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.backdrop)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x4CFFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsbgDuz[0], fills[0]!);
  canvas.drawPath(_pathsbgDuz[1], fills[1]!);
}
