// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/motif/motif.kitap.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/motif/motif.kitap.svg` çizimi (katman `emblem.motif`).
const PartArt motifKitapArt = PartArt(
  id: 'motif.kitap',
  layer: 'emblem.motif',
  zIndex: 20,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintmotifKitap,
);

final List<Path> _pathsmotifKitap = <Path>[
  buildVectorPath('MCLCCLCZ', <double>[140, 106, 120, 90, 88, 86, 60, 92, 60, 186, 88, 180, 120, 184, 140, 200, 160, 184, 192, 180, 220, 186, 220, 92, 192, 86, 160, 90, 140, 106]),
  buildVectorPath('MCLCZ', <double>[140, 112, 122, 98, 94, 93, 68, 97, 68, 177, 94, 173, 122, 178, 140, 191]),
  buildVectorPath('MCLCZ', <double>[140, 112, 158, 98, 186, 93, 212, 97, 212, 177, 186, 173, 158, 178, 140, 191]),
  buildVectorPath('MCCLZ', <double>[140, 112, 152, 102, 166, 97, 180, 95.5, 162, 104, 150, 116, 146, 187, 140, 191]),
  buildVectorPath('MCCLZ', <double>[140, 112, 134, 107.5, 127, 104, 120, 101.5, 130, 112, 134, 130, 135, 187.5, 140, 191]),
  buildVectorPath('MCMCMCMCMCMCMCMC', <double>[80, 114, 96, 112, 112, 115, 126, 122, 80, 129, 96, 127, 112, 130, 126, 137, 80, 144, 96, 142, 112, 145, 126, 152, 80, 159, 92, 157.5, 104, 159.5, 114, 163, 200, 114, 184, 112, 168, 115, 154, 122, 200, 129, 184, 127, 168, 130, 154, 137, 200, 144, 184, 142, 168, 145, 154, 152, 200, 159, 188, 157.5, 176, 159.5, 166, 163]),
  buildVectorPath('MCCCCZ', <double>[140, 52.5, 141.9, 66.2, 145.8, 70, 159.5, 72, 145.8, 74, 141.9, 77.8, 140, 91.5, 138.1, 77.8, 134.2, 74, 120.5, 72, 134.2, 70, 138.1, 66.2, 140, 52.5]),
];

void _paintmotifKitap(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xEDFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x11000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x0C000000)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.primary).withAlpha(96)..strokeWidth = 2.6..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsmotifKitap[0], fills[0]!);
  canvas.drawPath(_pathsmotifKitap[1], fills[1]!);
  canvas.drawPath(_pathsmotifKitap[2], fills[1]!);
  canvas.drawPath(_pathsmotifKitap[3], fills[2]!);
  canvas.drawPath(_pathsmotifKitap[4], fills[3]!);
  canvas.drawPath(_pathsmotifKitap[5], strokes[4]!);
  canvas.drawPath(_pathsmotifKitap[6], fills[0]!);
}
