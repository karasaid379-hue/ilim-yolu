// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/pat/pat.serit.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/pat/pat.serit.svg` çizimi (katman `emblem.pattern`).
const PartArt patSeritArt = PartArt(
  id: 'pat.serit',
  layer: 'emblem.pattern',
  zIndex: 10,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintpatSerit,
);

final List<Path> _pathspatSerit = <Path>[
  buildVectorPath('MLMLMLMLMLMLMLMLMLMLMLMLML', <double>[101.9, 50.8, 50.8, 101.9, 130.5, 43.5, 43.5, 130.5, 151.5, 43.7, 43.7, 151.5, 168.9, 47.4, 47.4, 168.9, 184, 53.6, 53.6, 184, 197.2, 61.6, 61.6, 197.2, 208.6, 71.4, 71.4, 208.6, 218.4, 82.8, 82.8, 218.4, 226.4, 96, 96, 226.4, 232.6, 111.1, 111.1, 232.6, 236.3, 128.5, 128.5, 236.3, 236.5, 149.5, 149.5, 236.5, 229.2, 178.1, 178.1, 229.2]),
];

void _paintpatSerit(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    null,
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.secondary).withAlpha(61)..strokeWidth = 5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.secondary).withAlpha(76)..strokeWidth = 1.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathspatSerit[0], strokes[0]!);
  canvas.drawPath(_pathspatSerit[0], strokes[1]!);
}
