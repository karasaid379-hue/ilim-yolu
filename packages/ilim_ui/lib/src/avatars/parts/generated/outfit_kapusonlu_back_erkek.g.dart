// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.kapusonlu.back.erkek.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.kapusonlu.back.erkek.svg` çizimi (katman `outfit.back`).
const PartArt outfitKapusonluBackErkekArt = PartArt(
  id: 'outfit.kapusonlu.back.erkek',
  layer: 'outfit.back',
  zIndex: 25,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitKapusonluBackErkek,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsoutfitKapusonluBackErkek = <Path>[
  buildVectorPath('MCLCZ', <double>[80, 214, 76, 190, 92, 174, 114, 172, 166, 172, 188, 174, 204, 190, 200, 214]),
];

void _paintoutfitKapusonluBackErkek(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsoutfitKapusonluBackErkek[0], fills[0]!);
  canvas.drawPath(_pathsoutfitKapusonluBackErkek[0], fills[1]!);
}
