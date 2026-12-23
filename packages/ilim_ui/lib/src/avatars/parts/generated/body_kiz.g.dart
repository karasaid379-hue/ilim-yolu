// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/base/body.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/base/body.kiz.svg` çizimi (katman `body`).
const PartArt bodyKizArt = PartArt(
  id: 'body.kiz',
  layer: 'body',
  zIndex: 30,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintbodyKiz,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathsbodyKiz = <Path>[
  buildVectorPath('MLCLLCLZ', <double>[123, 160, 123, 193, 123, 200, 118, 203, 110, 205, 140, 236, 170, 205, 162, 203, 157, 200, 157, 193, 157, 160]),
  buildVectorPath('MLLCCZ', <double>[123, 165, 157, 165, 157, 181, 152, 186, 146, 188, 140, 188, 134, 188, 128, 186, 123, 181]),
];

void _paintbodyKiz(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D6E2612)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsbodyKiz[0], fills[0]!);
  canvas.drawPath(_pathsbodyKiz[1], fills[1]!);
}
