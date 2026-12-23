// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/beard/beard.kisa.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/beard/beard.kisa.svg` çizimi (katman `facialHair`).
const PartArt beardKisaArt = PartArt(
  id: 'beard.kisa',
  layer: 'facialHair',
  zIndex: 70,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintbeardKisa,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsbeardKisa = <Path>[
  buildVectorPath('MCCCCCCCCCCZMCCCCZ', <double>[91, 104, 89.5, 128, 90, 148, 99.5, 161.5, 109, 174.5, 125, 181.5, 140, 181.5, 155, 181.5, 171, 174.5, 180.5, 161.5, 190, 148, 190.5, 128, 189, 104, 187.5, 114, 186, 124, 183.5, 134, 180, 147, 172, 154, 164, 155.5, 161, 146, 152, 138, 140, 139.5, 128, 138, 119, 146, 116, 155.5, 108, 154, 100, 147, 96.5, 134, 94, 124, 92.5, 114, 91, 104, 120.5, 146.5, 127, 141.5, 134.5, 141, 140, 143.5, 145.5, 141, 153, 141.5, 159.5, 146.5, 161.5, 157, 152, 165, 140, 165, 128, 165, 118.5, 157, 120.5, 146.5], evenOdd: true),
];

void _paintbeardKisa(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
  ];
  canvas.drawPath(_pathsbeardKisa[0], fills[0]!);
}
