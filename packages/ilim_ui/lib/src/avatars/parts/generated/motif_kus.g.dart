// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/motif/motif.kus.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/motif/motif.kus.svg` çizimi (katman `emblem.motif`).
const PartArt motifKusArt = PartArt(
  id: 'motif.kus',
  layer: 'emblem.motif',
  zIndex: 20,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintmotifKus,
);

final List<Path> _pathsmotifKus = <Path>[
  buildVectorPath('MCCCCCLLCCCCZ', <double>[66, 148, 58, 142, 54, 134, 54, 126, 70, 128, 84, 134, 92, 142, 98, 112, 124, 92, 152, 94, 156, 78, 172, 70, 188, 76, 200, 81, 206, 92, 205, 103, 222, 110, 204, 117, 202, 158, 174, 190, 134, 190, 104, 190, 80, 174, 74, 158, 64, 160, 56, 158, 50, 154, 56, 152, 62, 150, 66, 148]),
  buildVectorPath('MLLCZ', <double>[205, 103, 222, 110, 204, 117, 200, 114, 200, 107, 205, 103]),
  buildVectorPath('MCCCZ', <double>[134, 190, 174, 190, 202, 158, 204, 117, 190, 150, 160, 174, 100, 178, 110, 186, 122, 190, 134, 190]),
  buildVectorPath('MCCCCZ', <double>[102, 134, 120, 122, 146, 122, 164, 132, 160, 158, 134, 172, 106, 162, 116, 158, 122, 154, 126, 148, 116, 148, 108, 142, 102, 134]),
  buildVectorPath('MCMC', <double>[124, 142, 134, 142, 144, 140, 152, 136, 130, 152, 138, 151, 146, 148, 152, 143]),
  buildVectorPath('MCCCCZ', <double>[183, 93, 185.76, 93, 188, 95.24, 188, 98, 188, 100.76, 185.76, 103, 183, 103, 180.24, 103, 178, 100.76, 178, 98, 178, 95.24, 180.24, 93, 183, 93]),
  buildVectorPath('MCCCCZ', <double>[184.8, 94.5, 185.738, 94.5, 186.5, 95.262, 186.5, 96.2, 186.5, 97.138, 185.738, 97.9, 184.8, 97.9, 183.862, 97.9, 183.1, 97.138, 183.1, 96.2, 183.1, 95.262, 183.862, 94.5, 184.8, 94.5]),
  buildVectorPath('MLMLMLMLMLML', <double>[130, 190, 130, 206, 150, 187, 150, 204, 130, 206, 122, 206, 130, 206, 137, 206, 150, 204, 142, 204, 150, 204, 157, 204]),
];

void _paintmotifKus(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFD9985A)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x16000000)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary).withAlpha(216)),
    null,
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFFFFFFF)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.secondary).withAlpha(153)..strokeWidth = 2.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0xFFD9985A)..strokeWidth = 3..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsmotifKus[0], fills[0]!);
  canvas.drawPath(_pathsmotifKus[1], fills[1]!);
  canvas.drawPath(_pathsmotifKus[2], fills[2]!);
  canvas.drawPath(_pathsmotifKus[3], fills[3]!);
  canvas.drawPath(_pathsmotifKus[4], strokes[4]!);
  canvas.drawPath(_pathsmotifKus[5], fills[5]!);
  canvas.drawPath(_pathsmotifKus[6], fills[6]!);
  canvas.drawPath(_pathsmotifKus[7], strokes[7]!);
}
