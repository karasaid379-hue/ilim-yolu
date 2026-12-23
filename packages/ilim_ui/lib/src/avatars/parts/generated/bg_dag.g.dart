// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/bg/bg.dag.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/bg/bg.dag.svg` çizimi (katman `background`).
const PartArt bgDagArt = PartArt(
  id: 'bg.dag',
  layer: 'background',
  zIndex: 0,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintbgDag,
);

final List<Path> _pathsbgDag = <Path>[
  buildVectorPath('MLLLZ', <double>[0, 0, 280, 0, 280, 280, 0, 280]),
  buildVectorPath('MCCCCZ', <double>[140, 14, 197.399, 14, 244, 60.601, 244, 118, 244, 175.399, 197.399, 222, 140, 222, 82.601, 222, 36, 175.399, 36, 118, 36, 60.601, 82.601, 14, 140, 14]),
  buildVectorPath('MCCCCZ', <double>[66, 41, 75.383, 41, 83, 48.617, 83, 58, 83, 67.383, 75.383, 75, 66, 75, 56.617, 75, 49, 67.383, 49, 58, 49, 48.617, 56.617, 41, 66, 41]),
  buildVectorPath('MCCCCZ', <double>[198, 68, 191.6, 68, 190.8, 58.4, 198.8, 57.6, 198.8, 48.8, 210.8, 44.8, 216.4, 51.2, 221.2, 42.4, 235.6, 44.8, 236.4, 55.2, 245.2, 52.8, 250.8, 61.6, 245.2, 68]),
  buildVectorPath('MLCLLCLLCLLLZ', <double>[-20, 214, 36, 126, 40, 120, 46, 120, 50, 126, 78, 168, 110, 124, 115, 117, 121, 117, 126, 124, 160, 176, 204, 108, 209, 101, 216, 101, 221, 108, 300, 220, 300, 280, -20, 280]),
  buildVectorPath('MCLCCZMCLCCZ', <double>[36, 126, 40, 120, 46, 120, 50, 126, 60, 141, 54, 139, 51, 145, 45, 142, 40, 148, 34, 142, 26.5, 141.5, 204, 108, 209, 101, 216, 101, 221, 108, 233.5, 126, 227, 124, 223, 132, 216, 128, 210, 135, 202, 128, 192.5, 126]),
  buildVectorPath('MLCLLLCLLLZ', <double>[-10, 232, 52, 168, 57, 163, 62, 163, 67, 168, 96, 204, 190, 206, 232, 160, 237, 155, 243, 155, 248, 160, 300, 216, 300, 280, -10, 280]),
  buildVectorPath('MCCLLZ', <double>[0, 238, 50, 218, 90, 226, 140, 236, 190, 222, 240, 222, 280, 236, 280, 280, 0, 280]),
];

void _paintbgDag(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.backdrop)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xCCFBE3B2)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xBFFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.backdropAlt).withAlpha(153)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xD8FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.backdropAlt)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x0C000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xBF9DBC9A)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathsbgDag[0], fills[0]!);
  canvas.drawPath(_pathsbgDag[1], fills[1]!);
  canvas.drawPath(_pathsbgDag[2], fills[2]!);
  canvas.drawPath(_pathsbgDag[3], fills[3]!);
  canvas.drawPath(_pathsbgDag[4], fills[4]!);
  canvas.drawPath(_pathsbgDag[5], fills[5]!);
  canvas.drawPath(_pathsbgDag[6], fills[6]!);
  canvas.drawPath(_pathsbgDag[6], fills[7]!);
  canvas.drawPath(_pathsbgDag[7], fills[8]!);
}
