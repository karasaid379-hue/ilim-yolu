// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/bg/bg.pastel.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/bg/bg.pastel.svg` çizimi (katman `background`).
const PartArt bgPastelArt = PartArt(
  id: 'bg.pastel',
  layer: 'background',
  zIndex: 0,
  anchor: PartAnchor.canvas,
  covers: <String>[],
  paint: _paintbgPastel,
);

final List<Path> _pathsbgPastel = <Path>[
  buildVectorPath('MLLLZ', <double>[0, 0, 280, 0, 280, 280, 0, 280]),
  buildVectorPath('MCCCCZ', <double>[140, 14, 197.399, 14, 244, 60.601, 244, 118, 244, 175.399, 197.399, 222, 140, 222, 82.601, 222, 36, 175.399, 36, 118, 36, 60.601, 82.601, 14, 140, 14]),
  buildVectorPath('MCCCLLZ', <double>[0, 206, 30, 190, 62, 190, 92, 204, 130, 186, 170, 186, 200, 202, 228, 188, 256, 190, 280, 202, 280, 280, 0, 280]),
  buildVectorPath('MCCLLZ', <double>[0, 232, 40, 214, 80, 216, 120, 230, 170, 214, 230, 212, 280, 230, 280, 280, 0, 280]),
];

void _paintbgPastel(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.backdrop)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x42FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.backdropAlt).withAlpha(140)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.backdropAlt)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathsbgPastel[0], fills[0]!);
  canvas.drawPath(_pathsbgPastel[1], fills[1]!);
  canvas.drawPath(_pathsbgPastel[2], fills[2]!);
  canvas.drawPath(_pathsbgPastel[3], fills[3]!);
}
