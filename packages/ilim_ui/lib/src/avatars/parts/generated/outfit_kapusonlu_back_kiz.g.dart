// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.kapusonlu.back.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.kapusonlu.back.kiz.svg` çizimi (katman `outfit.back`).
const PartArt outfitKapusonluBackKizArt = PartArt(
  id: 'outfit.kapusonlu.back.kiz',
  layer: 'outfit.back',
  zIndex: 25,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitKapusonluBackKiz,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathsoutfitKapusonluBackKiz = <Path>[
  buildVectorPath('MCLCZ', <double>[98, 209.8, 95.2, 190.6, 106.4, 177.8, 121.8, 176.2, 158.2, 176.2, 173.6, 177.8, 184.8, 190.6, 182, 209.8]),
];

void _paintoutfitKapusonluBackKiz(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsoutfitKapusonluBackKiz[0], fills[0]!);
  canvas.drawPath(_pathsoutfitKapusonluBackKiz[0], fills[1]!);
}
