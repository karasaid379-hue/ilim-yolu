// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.kapusonlu.back.erkek_cocuk.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.kapusonlu.back.erkek_cocuk.svg` çizimi (katman `outfit.back`).
const PartArt outfitKapusonluBackErkekCocukArt = PartArt(
  id: 'outfit.kapusonlu.back.erkek_cocuk',
  layer: 'outfit.back',
  zIndex: 25,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitKapusonluBackErkekCocuk,
  figures: <String>['figure.erkek_cocuk'],
);

final List<Path> _pathsoutfitKapusonluBackErkekCocuk = <Path>[
  buildVectorPath('MCLCZ', <double>[92.6, 209.2, 89.4, 190, 102.1, 177.2, 119.5, 175.6, 160.5, 175.6, 177.9, 177.2, 190.6, 190, 187.4, 209.2]),
];

void _paintoutfitKapusonluBackErkekCocuk(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsoutfitKapusonluBackErkekCocuk[0], fills[0]!);
  canvas.drawPath(_pathsoutfitKapusonluBackErkekCocuk[0], fills[1]!);
}
