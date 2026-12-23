// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/motif/motif.dalga.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/motif/motif.dalga.svg` çizimi (katman `emblem.motif`).
const PartArt motifDalgaArt = PartArt(
  id: 'motif.dalga',
  layer: 'emblem.motif',
  zIndex: 20,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintmotifDalga,
);

final List<Path> _pathsmotifDalga = <Path>[
  buildVectorPath('MCCCCZ', <double>[178, 75, 189.59, 75, 199, 84.41, 199, 96, 199, 107.59, 189.59, 117, 178, 117, 166.41, 117, 157, 107.59, 157, 96, 157, 84.41, 166.41, 75, 178, 75]),
  buildVectorPath('MCCCCCCCCCZ', <double>[62, 164, 74, 120, 104, 92, 140, 92, 168, 92, 184, 110, 182, 128, 180, 142, 164, 148, 154, 140, 148, 135, 150, 126, 156, 125, 140, 118, 122, 132, 124, 152, 126, 168, 146, 176, 168, 174, 188, 172, 204, 166, 216, 158, 214, 184, 184, 206, 140, 206, 96, 206, 66, 190, 62, 164]),
  buildVectorPath('MCCCCCCZ', <double>[62, 164, 74, 120, 104, 92, 140, 92, 146, 92, 151, 93, 156, 95, 122, 98, 98, 124, 98, 156, 98, 186, 126, 202, 158, 205, 152, 205.7, 146, 206, 140, 206, 96, 206, 66, 190, 62, 164]),
  buildVectorPath('MCMC', <double>[112, 158, 116, 178, 138, 188, 166, 187, 88, 162, 92, 184, 112, 196, 134, 198]),
  buildVectorPath('MCCCCZ', <double>[192, 128, 194.208, 128, 196, 129.792, 196, 132, 196, 134.208, 194.208, 136, 192, 136, 189.792, 136, 188, 134.208, 188, 132, 188, 129.792, 189.792, 128, 192, 128]),
  buildVectorPath('MCCCCZ', <double>[202, 117.3, 203.49, 117.3, 204.7, 118.51, 204.7, 120, 204.7, 121.49, 203.49, 122.7, 202, 122.7, 200.51, 122.7, 199.3, 121.49, 199.3, 120, 199.3, 118.51, 200.51, 117.3, 202, 117.3]),
  buildVectorPath('MCCCCZ', <double>[196, 143.7, 197.269, 143.7, 198.3, 144.731, 198.3, 146, 198.3, 147.269, 197.269, 148.3, 196, 148.3, 194.731, 148.3, 193.7, 147.269, 193.7, 146, 193.7, 144.731, 194.731, 143.7, 196, 143.7]),
];

void _paintmotifDalga(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.secondary)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x16000000)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.primary).withAlpha(114)..strokeWidth = 2.6..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsmotifDalga[0], fills[0]!);
  canvas.drawPath(_pathsmotifDalga[1], fills[1]!);
  canvas.drawPath(_pathsmotifDalga[2], fills[2]!);
  canvas.drawPath(_pathsmotifDalga[3], strokes[3]!);
  canvas.drawPath(_pathsmotifDalga[4], fills[1]!);
  canvas.drawPath(_pathsmotifDalga[5], fills[1]!);
  canvas.drawPath(_pathsmotifDalga[6], fills[1]!);
}
