// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/motif/motif.kandil.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/motif/motif.kandil.svg` çizimi (katman `emblem.motif`).
const PartArt motifKandilArt = PartArt(
  id: 'motif.kandil',
  layer: 'emblem.motif',
  zIndex: 20,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintmotifKandil,
);

final List<Path> _pathsmotifKandil = <Path>[
  buildVectorPath('MLMLML', <double>[140, 48, 140, 70, 140, 70, 112, 104, 140, 70, 168, 104]),
  buildVectorPath('MCCCCZ', <double>[140, 42, 143.311, 42, 146, 44.689, 146, 48, 146, 51.311, 143.311, 54, 140, 54, 136.689, 54, 134, 51.311, 134, 48, 134, 44.689, 136.689, 42, 140, 42]),
  buildVectorPath('MCCCCZ', <double>[140, 65.5, 142.484, 65.5, 144.5, 67.516, 144.5, 70, 144.5, 72.484, 142.484, 74.5, 140, 74.5, 137.516, 74.5, 135.5, 72.484, 135.5, 70, 135.5, 67.516, 137.516, 65.5, 140, 65.5]),
  buildVectorPath('MLLCCLCCZ', <double>[108, 102, 172, 102, 166, 116, 190, 126, 198, 146, 190, 166, 184, 184, 164, 194, 158, 198, 122, 198, 116, 194, 96, 184, 90, 166, 82, 146, 90, 126, 114, 116]),
  buildVectorPath('MLLCCLCZ', <double>[158, 102, 172, 102, 166, 116, 190, 126, 198, 146, 190, 166, 184, 184, 164, 194, 158, 198, 142, 198, 168, 180, 176, 142, 152, 116]),
  buildVectorPath('MLLLZ', <double>[106, 100, 174, 100, 174, 107, 106, 107]),
  buildVectorPath('MLLLZ', <double>[120, 197, 160, 197, 154, 207, 126, 207]),
  buildVectorPath('MLLLLZ', <double>[140, 207, 140, 207, 146, 216, 140, 226, 134, 216]),
  buildVectorPath('MCCCZ', <double>[140, 124, 152, 138, 156, 148, 152, 160, 149, 168, 131, 168, 128, 160, 124, 148, 128, 138, 140, 124]),
  buildVectorPath('MCCCZ', <double>[140, 140, 146, 148, 147.5, 153, 146, 158, 144, 162, 136, 162, 134, 158, 132.5, 153, 134, 148, 140, 140]),
  buildVectorPath('MC', <double>[95, 172, 120, 184, 160, 184, 185, 172]),
];

void _paintmotifKandil(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    null,
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.secondary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x16000000)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary).withAlpha(216)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.accent)..strokeWidth = 3..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.primary).withAlpha(127)..strokeWidth = 2.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsmotifKandil[0], strokes[0]!);
  canvas.drawPath(_pathsmotifKandil[1], fills[1]!);
  canvas.drawPath(_pathsmotifKandil[2], fills[2]!);
  canvas.drawPath(_pathsmotifKandil[3], fills[1]!);
  canvas.drawPath(_pathsmotifKandil[4], fills[3]!);
  canvas.drawPath(_pathsmotifKandil[5], fills[2]!);
  canvas.drawPath(_pathsmotifKandil[6], fills[2]!);
  canvas.drawPath(_pathsmotifKandil[7], fills[1]!);
  canvas.drawPath(_pathsmotifKandil[8], fills[4]!);
  canvas.drawPath(_pathsmotifKandil[9], fills[2]!);
  canvas.drawPath(_pathsmotifKandil[10], strokes[5]!);
}
