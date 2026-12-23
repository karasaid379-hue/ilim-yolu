// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/base/head.erkek.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/base/head.erkek.svg` çizimi (katman `head`).
const PartArt headErkekArt = PartArt(
  id: 'head.erkek',
  layer: 'head',
  zIndex: 50,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintheadErkek,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsheadErkek = <Path>[
  buildVectorPath('MCCZ', <double>[94, 106, 85, 100, 77, 106, 77.5, 117.5, 78, 129, 85, 137.5, 94, 135]),
  buildVectorPath('MCC', <double>[89, 113.5, 84.5, 112.5, 83, 118.5, 85.5, 122.5, 87, 125, 87.5, 126, 87, 128]),
  buildVectorPath('MCCZ', <double>[186, 106, 195, 100, 203, 106, 202.5, 117.5, 202, 129, 195, 137.5, 186, 135]),
  buildVectorPath('MCC', <double>[191, 113.5, 195.5, 112.5, 197, 118.5, 194.5, 122.5, 193, 125, 192.5, 126, 193, 128]),
  buildVectorPath('MLCCCCLCCZ', <double>[90, 100, 90, 122, 90, 143, 96, 156, 107, 165.5, 117, 174, 129, 177.5, 140, 177.5, 151, 177.5, 163, 174, 173, 165.5, 184, 156, 190, 143, 190, 122, 190, 100, 190, 66, 170, 46, 140, 46, 110, 46, 90, 66, 90, 100]),
];

void _paintheadErkek(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x726E2612)..strokeWidth = 1.7..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsheadErkek[0], fills[0]!);
  canvas.drawPath(_pathsheadErkek[1], strokes[1]!);
  canvas.drawPath(_pathsheadErkek[2], fills[0]!);
  canvas.drawPath(_pathsheadErkek[3], strokes[1]!);
  canvas.drawPath(_pathsheadErkek[4], fills[0]!);
}
