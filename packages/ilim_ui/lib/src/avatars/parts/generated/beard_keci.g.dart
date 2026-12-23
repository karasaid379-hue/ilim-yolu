// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/beard/beard.keci.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/beard/beard.keci.svg` çizimi (katman `facialHair`).
const PartArt beardKeciArt = PartArt(
  id: 'beard.keci',
  layer: 'facialHair',
  zIndex: 70,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintbeardKeci,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsbeardKeci = <Path>[
  buildVectorPath('MCCCCCCZMCCCCZ', <double>[140, 137.5, 131, 134, 120, 138, 116, 148, 114, 158, 116, 170, 123, 178, 128, 184, 134, 186.5, 140, 186.5, 146, 186.5, 152, 184, 157, 178, 164, 170, 166, 158, 164, 148, 160, 138, 149, 134, 140, 137.5, 120.5, 146.5, 127, 141.5, 134.5, 141, 140, 143.5, 145.5, 141, 153, 141.5, 159.5, 146.5, 161.5, 157, 152, 165, 140, 165, 128, 165, 118.5, 157, 120.5, 146.5], evenOdd: true),
  buildVectorPath('MCCZMCCZ', <double>[126, 168, 128.1, 175.8, 132.1, 179.8, 138, 182, 133.9, 178.2, 129.9, 174.2, 126, 168, 154, 168, 150.1, 174.2, 146.1, 178.2, 142, 182, 147.9, 179.8, 151.9, 175.8, 154, 168]),
];

void _paintbeardKeci(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsbeardKeci[0], fills[0]!);
  canvas.drawPath(_pathsbeardKeci[1], fills[1]!);
}
