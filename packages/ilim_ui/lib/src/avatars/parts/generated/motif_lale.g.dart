// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/motif/motif.lale.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/motif/motif.lale.svg` çizimi (katman `emblem.motif`).
const PartArt motifLaleArt = PartArt(
  id: 'motif.lale',
  layer: 'emblem.motif',
  zIndex: 20,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintmotifLale,
);

final List<Path> _pathsmotifLale = <Path>[
  buildVectorPath('MC', <double>[140, 218, 139, 190, 141, 170, 140, 146]),
  buildVectorPath('MCCZ', <double>[138, 214, 108, 206, 92, 180, 98, 146, 118, 158, 134, 184, 138, 214]),
  buildVectorPath('MCCZ', <double>[142, 206, 166, 200, 184, 180, 182, 152, 164, 160, 148, 180, 142, 206]),
  buildVectorPath('MCMC', <double>[136, 208, 130, 188, 118, 170, 105, 157, 144, 200, 150, 184, 162, 170, 175, 161]),
  buildVectorPath('MCCCCCCCCZ', <double>[140, 154, 112, 154, 98, 132, 104, 92, 105, 84, 108, 78, 112, 72, 122, 82, 128, 94, 132, 108, 136, 90, 138, 76, 140, 62, 142, 76, 144, 90, 148, 108, 152, 94, 158, 82, 168, 72, 172, 78, 175, 84, 176, 92, 182, 132, 168, 154, 140, 154]),
  buildVectorPath('MCCCZMCCCZ', <double>[140, 154, 112, 154, 98, 132, 104, 92, 105, 84, 108, 78, 112, 72, 130, 92, 140, 122, 140, 154, 140, 154, 168, 154, 182, 132, 176, 92, 175, 84, 172, 78, 168, 72, 150, 92, 140, 122, 140, 154]),
  buildVectorPath('MCCZ', <double>[140, 62, 158, 86, 160, 124, 140, 154, 120, 124, 122, 86, 140, 62]),
  buildVectorPath('MCCZ', <double>[139, 78, 128, 98, 128, 120, 138, 142, 132, 120, 132, 98, 139, 78]),
];

void _paintmotifLale(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0xFF8FB58A)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFF7DA67C)),
    null,
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x16000000)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.secondary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x8CFFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    (Paint()..style = PaintingStyle.stroke..color = Color(0xFF8FB58A)..strokeWidth = 5.5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x28000000)..strokeWidth = 1.5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathsmotifLale[0], strokes[0]!);
  canvas.drawPath(_pathsmotifLale[1], fills[1]!);
  canvas.drawPath(_pathsmotifLale[2], fills[2]!);
  canvas.drawPath(_pathsmotifLale[3], strokes[3]!);
  canvas.drawPath(_pathsmotifLale[4], fills[4]!);
  canvas.drawPath(_pathsmotifLale[5], fills[5]!);
  canvas.drawPath(_pathsmotifLale[6], fills[6]!);
  canvas.drawPath(_pathsmotifLale[7], fills[7]!);
}
