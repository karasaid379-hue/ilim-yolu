// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/frame/frame.kemer.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/frame/frame.kemer.svg` çizimi (katman `emblem.frame`).
const PartArt frameKemerArt = PartArt(
  id: 'frame.kemer',
  layer: 'emblem.frame',
  zIndex: 0,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintframeKemer,
);

final List<Path> _pathsframeKemer = <Path>[
  buildVectorPath('MCCLCLCZ', <double>[12, 143, 12.002, 70.333, 67.601, 9.749, 140, 3.52, 212.399, 9.749, 267.998, 70.333, 268, 143, 268, 231, 268, 256.405, 247.405, 277, 222, 277, 58, 277, 32.595, 277, 12, 256.405, 12, 231]),
  buildVectorPath('MCCLCLCZ', <double>[21, 143, 21.025, 75.319, 72.604, 18.8, 140, 12.6, 207.396, 18.8, 258.975, 75.319, 259, 143, 259, 231, 259, 251.435, 242.435, 268, 222, 268, 58, 268, 37.565, 268, 21, 251.435, 21, 231]),
  buildVectorPath('MCCLCLCZ', <double>[30, 143, 30.056, 80.31, 77.614, 27.866, 140, 21.7, 202.386, 27.866, 249.944, 80.31, 250, 143, 250, 231, 250, 246.464, 237.464, 259, 222, 259, 58, 259, 42.536, 259, 30, 246.464, 30, 231]),
  buildVectorPath('MCCLCLCZ', <double>[42, 143, 42.073, 86.948, 84.282, 39.915, 140, 33.8, 195.718, 39.915, 237.927, 86.948, 238, 143, 238, 230, 238, 239.389, 230.389, 247, 221, 247, 59, 247, 49.611, 247, 42, 239.389, 42, 230]),
  buildVectorPath('MCCCCZ', <double>[140, 39, 142.5, 43.5, 142.5, 43.5, 147, 46, 142.5, 48.5, 142.5, 48.5, 140, 53, 137.5, 48.5, 137.5, 48.5, 133, 46, 137.5, 43.5, 137.5, 43.5, 140, 39]),
];

void _paintframeKemer(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x23000000)),
    null,
    null,
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.secondary).withAlpha(229)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.secondary).withAlpha(229)..strokeWidth = 2.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.secondary).withAlpha(153)..strokeWidth = 1.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsframeKemer[0], fills[0]!);
  canvas.drawPath(_pathsframeKemer[0], fills[1]!);
  canvas.drawPath(_pathsframeKemer[1], fills[0]!);
  canvas.drawPath(_pathsframeKemer[2], strokes[2]!);
  canvas.drawPath(_pathsframeKemer[3], strokes[3]!);
  canvas.drawPath(_pathsframeKemer[4], fills[4]!);
}
