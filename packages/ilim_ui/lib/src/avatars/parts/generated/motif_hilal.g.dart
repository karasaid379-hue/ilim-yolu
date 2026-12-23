// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/motif/motif.hilal.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/motif/motif.hilal.svg` çizimi (katman `emblem.motif`).
const PartArt motifHilalArt = PartArt(
  id: 'motif.hilal',
  layer: 'emblem.motif',
  zIndex: 20,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintmotifHilal,
);

final List<Path> _pathsmotifHilal = <Path>[
  buildVectorPath('MCCCCCCZ', <double>[158, 66, 117.703, 56.21, 76.79, 79.663, 64.875, 119.384, 52.959, 159.105, 74.208, 201.205, 113.24, 215.211, 152.273, 229.218, 195.441, 210.234, 211.5, 172, 192.365, 192.046, 162.377, 197.233, 137.62, 184.78, 112.863, 172.327, 99.151, 145.159, 103.837, 117.845, 108.523, 90.532, 130.508, 69.488, 158, 66]),
  buildVectorPath('MCCCCCCZ', <double>[158, 66, 117.703, 56.21, 76.79, 79.663, 64.875, 119.384, 52.959, 159.105, 74.208, 201.205, 113.24, 215.211, 152.273, 229.218, 195.441, 210.234, 211.5, 172, 189.714, 200.019, 151.102, 208.624, 119.48, 192.507, 87.858, 176.391, 72.131, 140.093, 82, 106, 97.051, 78.665, 126.946, 62.93, 158, 66]),
  buildVectorPath('MCCCCZ', <double>[174, 99, 176.5, 116.5, 181.5, 121.5, 199, 124, 181.5, 126.5, 176.5, 131.5, 174, 149, 171.5, 131.5, 166.5, 126.5, 149, 124, 166.5, 121.5, 171.5, 116.5, 174, 99]),
  buildVectorPath('MCCCCZ', <double>[204, 81.5, 205.1, 88.8, 207.2, 91, 214.5, 92, 207.2, 93, 205.1, 95.2, 204, 102.5, 202.9, 95.2, 200.8, 93, 193.5, 92, 200.8, 91, 202.9, 88.8, 204, 81.5]),
  buildVectorPath('MCCCCZ', <double>[192, 147.4, 193.435, 147.4, 194.6, 148.565, 194.6, 150, 194.6, 151.435, 193.435, 152.6, 192, 152.6, 190.565, 152.6, 189.4, 151.435, 189.4, 150, 189.4, 148.565, 190.565, 147.4, 192, 147.4]),
];

void _paintmotifHilal(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x14000000)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.secondary)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.secondary).withAlpha(229)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathsmotifHilal[0], fills[0]!);
  canvas.drawPath(_pathsmotifHilal[1], fills[1]!);
  canvas.drawPath(_pathsmotifHilal[2], fills[2]!);
  canvas.drawPath(_pathsmotifHilal[3], fills[3]!);
  canvas.drawPath(_pathsmotifHilal[4], fills[3]!);
}
