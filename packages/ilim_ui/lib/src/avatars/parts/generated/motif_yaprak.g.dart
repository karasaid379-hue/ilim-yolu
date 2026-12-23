// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/motif/motif.yaprak.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/motif/motif.yaprak.svg` çizimi (katman `emblem.motif`).
const PartArt motifYaprakArt = PartArt(
  id: 'motif.yaprak',
  layer: 'emblem.motif',
  zIndex: 20,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintmotifYaprak,
);

final List<Path> _pathsmotifYaprak = <Path>[
  buildVectorPath('MCCZ', <double>[190.484, 75.383, 202.648, 128.033, 170.437, 179.008, 105.523, 184.129, 94.788, 119.904, 136.455, 76.318, 190.484, 75.383]),
  buildVectorPath('MCZ', <double>[190.484, 75.383, 202.648, 128.033, 170.437, 179.008, 105.523, 184.129]),
  buildVectorPath('ML', <double>[176.94, 92.719, 87.053, 207.769]),
  buildVectorPath('ML', <double>[178.171, 91.143, 105.523, 184.129]),
  buildVectorPath('MCMCMCMCMCMCMCMC', <double>[122.761, 162.064, 133.104, 165.069, 144.334, 163.69, 153.199, 160.464, 122.761, 162.064, 117.344, 152.756, 115.965, 141.526, 116.95, 132.144, 137.537, 143.152, 150.072, 146.6, 162.705, 145.049, 172.802, 140.247, 137.537, 143.152, 131.16, 131.824, 129.608, 119.191, 131.825, 108.233, 152.929, 123.452, 163.887, 125.668, 173.713, 124.462, 182.406, 119.832, 152.929, 123.452, 148.127, 113.355, 146.921, 103.529, 149.31, 93.975, 166.473, 106.116, 173.664, 106.657, 177.875, 106.14, 182.529, 103.432, 166.473, 106.116, 164.208, 99.27, 163.691, 95.059, 165.193, 89.887]),
];

void _paintmotifYaprak(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x16000000)),
    null,
    null,
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.accent)..strokeWidth = 5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.primary).withAlpha(153)..strokeWidth = 2.7..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.primary).withAlpha(127)..strokeWidth = 2.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsmotifYaprak[0], fills[0]!);
  canvas.drawPath(_pathsmotifYaprak[1], fills[1]!);
  canvas.drawPath(_pathsmotifYaprak[2], strokes[2]!);
  canvas.drawPath(_pathsmotifYaprak[3], strokes[3]!);
  canvas.drawPath(_pathsmotifYaprak[4], strokes[4]!);
}
