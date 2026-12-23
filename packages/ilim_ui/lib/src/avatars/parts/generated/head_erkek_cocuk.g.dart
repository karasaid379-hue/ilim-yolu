// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/base/head.erkek_cocuk.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/base/head.erkek_cocuk.svg` çizimi (katman `head`).
const PartArt headErkekCocukArt = PartArt(
  id: 'head.erkek_cocuk',
  layer: 'head',
  zIndex: 50,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintheadErkekCocuk,
  figures: <String>['figure.erkek_cocuk'],
);

final List<Path> _pathsheadErkekCocuk = <Path>[
  buildVectorPath('MCCZ', <double>[94, 119, 85, 113, 76.5, 119, 77, 130, 77.5, 141, 85, 149, 94, 147]),
  buildVectorPath('MCC', <double>[88.5, 126, 84, 125, 82.5, 131, 85, 135, 86.5, 137.5, 87, 138.5, 86.5, 140.5]),
  buildVectorPath('MCCZ', <double>[186, 119, 195, 113, 203.5, 119, 203, 130, 202.5, 141, 195, 149, 186, 147]),
  buildVectorPath('MCC', <double>[191.5, 126, 196, 125, 197.5, 131, 195, 135, 193.5, 137.5, 193, 138.5, 193.5, 140.5]),
  buildVectorPath('MCCCCCCCCZ', <double>[90, 112, 90, 122, 89.5, 128, 89.5, 134, 89.5, 151, 99, 163, 112, 170.5, 121, 175.5, 131, 177, 140, 177, 149, 177, 159, 175.5, 168, 170.5, 181, 163, 190.5, 151, 190.5, 134, 190.5, 128, 190, 122, 190, 112, 190, 78, 170, 58, 140, 58, 110, 58, 90, 78, 90, 112]),
];

void _paintheadErkekCocuk(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x726E2612)..strokeWidth = 1.7..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsheadErkekCocuk[0], fills[0]!);
  canvas.drawPath(_pathsheadErkekCocuk[1], strokes[1]!);
  canvas.drawPath(_pathsheadErkekCocuk[2], fills[0]!);
  canvas.drawPath(_pathsheadErkekCocuk[3], strokes[1]!);
  canvas.drawPath(_pathsheadErkekCocuk[4], fills[0]!);
}
