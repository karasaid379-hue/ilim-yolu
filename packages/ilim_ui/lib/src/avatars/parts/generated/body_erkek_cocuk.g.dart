// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/base/body.erkek_cocuk.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/base/body.erkek_cocuk.svg` çizimi (katman `body`).
const PartArt bodyErkekCocukArt = PartArt(
  id: 'body.erkek_cocuk',
  layer: 'body',
  zIndex: 30,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintbodyErkekCocuk,
  figures: <String>['figure.erkek_cocuk'],
);

final List<Path> _pathsbodyErkekCocuk = <Path>[
  buildVectorPath('MLCLLCLZ', <double>[121, 160, 121, 192, 121, 199, 115, 202, 107, 204, 140, 236, 173, 204, 165, 202, 159, 199, 159, 192, 159, 160]),
  buildVectorPath('MLLCCZ', <double>[121, 165, 159, 165, 159, 182, 153, 187, 147, 189, 140, 189, 133, 189, 127, 187, 121, 182]),
];

void _paintbodyErkekCocuk(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D6E2612)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsbodyErkekCocuk[0], fills[0]!);
  canvas.drawPath(_pathsbodyErkekCocuk[1], fills[1]!);
}
