// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.kapusonlu.back.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.kapusonlu.back.kadin.svg` çizimi (katman `outfit.back`).
const PartArt outfitKapusonluBackKadinArt = PartArt(
  id: 'outfit.kapusonlu.back.kadin',
  layer: 'outfit.back',
  zIndex: 25,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitKapusonluBackKadin,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathsoutfitKapusonluBackKadin = <Path>[
  buildVectorPath('MCLCZ', <double>[89, 215, 85.6, 191, 99.2, 175, 117.9, 173, 162.1, 173, 180.8, 175, 194.4, 191, 191, 215]),
];

void _paintoutfitKapusonluBackKadin(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsoutfitKapusonluBackKadin[0], fills[0]!);
  canvas.drawPath(_pathsoutfitKapusonluBackKadin[0], fills[1]!);
}
