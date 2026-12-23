// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/base/body.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/base/body.kadin.svg` çizimi (katman `body`).
const PartArt bodyKadinArt = PartArt(
  id: 'body.kadin',
  layer: 'body',
  zIndex: 30,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintbodyKadin,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathsbodyKadin = <Path>[
  buildVectorPath('MLCLLCLZ', <double>[119, 150, 119, 189, 119, 199, 111, 203, 101, 207, 140, 246, 179, 207, 169, 203, 161, 199, 161, 189, 161, 150]),
  buildVectorPath('MLLCCZ', <double>[119, 156, 161, 156, 161, 180, 155, 186, 148, 189, 140, 189, 132, 189, 125, 186, 119, 180]),
];

void _paintbodyKadin(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D6E2612)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
  ];
  canvas.drawPath(_pathsbodyKadin[0], fills[0]!);
  canvas.drawPath(_pathsbodyKadin[1], fills[1]!);
}
