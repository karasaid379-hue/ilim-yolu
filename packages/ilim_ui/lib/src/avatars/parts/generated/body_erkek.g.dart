// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/base/body.erkek.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/base/body.erkek.svg` çizimi (katman `body`).
const PartArt bodyErkekArt = PartArt(
  id: 'body.erkek',
  layer: 'body',
  zIndex: 30,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintbodyErkek,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsbodyErkek = <Path>[
  buildVectorPath('MLCLLCLZ', <double>[114, 150, 114, 187, 114, 197, 106, 201, 96, 205, 140, 246, 184, 205, 174, 201, 166, 197, 166, 187, 166, 150]),
  buildVectorPath('MLLCCZ', <double>[114, 158, 166, 158, 166, 181, 158, 188, 149, 191, 140, 191, 131, 191, 122, 188, 114, 181]),
];

void _paintbodyErkek(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D6E2612)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsbodyErkek[0], fills[0]!);
  canvas.drawPath(_pathsbodyErkek[1], fills[1]!);
}
