// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/beard/beard.biyik.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/beard/beard.biyik.svg` çizimi (katman `facialHair`).
const PartArt beardBiyikArt = PartArt(
  id: 'beard.biyik',
  layer: 'facialHair',
  zIndex: 70,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintbeardBiyik,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsbeardBiyik = <Path>[
  buildVectorPath('MCCCCZ', <double>[140, 136.5, 134, 132.5, 124, 135, 117.5, 142.5, 114.5, 146, 111.5, 147, 108.5, 146, 112, 151.5, 120, 151.5, 126, 147.5, 131, 144, 136, 143, 140.2, 144.5]),
  buildVectorPath('MCCCCZ', <double>[140, 136.5, 146, 132.5, 156, 135, 162.5, 142.5, 165.5, 146, 168.5, 147, 171.5, 146, 168, 151.5, 160, 151.5, 154, 147.5, 149, 144, 144, 143, 139.8, 144.5]),
  buildVectorPath('MCCZMCCZ', <double>[137, 138, 129.6, 136, 123.6, 139, 119, 144.5, 124.4, 141, 130.4, 138, 137, 138, 143, 138, 149.6, 138, 155.6, 141, 161, 144.5, 156.4, 139, 150.4, 136, 143, 138]),
];

void _paintbeardBiyik(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsbeardBiyik[0], fills[0]!);
  canvas.drawPath(_pathsbeardBiyik[1], fills[0]!);
  canvas.drawPath(_pathsbeardBiyik[2], fills[1]!);
}
