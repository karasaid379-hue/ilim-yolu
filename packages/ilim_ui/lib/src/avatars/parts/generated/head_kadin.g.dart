// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/base/head.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/base/head.kadin.svg` çizimi (katman `head`).
const PartArt headKadinArt = PartArt(
  id: 'head.kadin',
  layer: 'head',
  zIndex: 50,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintheadKadin,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathsheadKadin = <Path>[
  buildVectorPath('MCCZ', <double>[97, 108, 89, 102, 81, 107, 81.5, 117.5, 82, 128, 88.5, 136, 97, 134]),
  buildVectorPath('MCC', <double>[91.5, 114, 87.5, 113.5, 86, 119, 88.5, 123, 90, 125.5, 90, 126, 89.5, 128]),
  buildVectorPath('MCCZ', <double>[183, 108, 191, 102, 199, 107, 198.5, 117.5, 198, 128, 191.5, 136, 183, 134]),
  buildVectorPath('MCC', <double>[188.5, 114, 192.5, 113.5, 194, 119, 191.5, 123, 190, 125.5, 190, 126, 190.5, 128]),
  buildVectorPath('MLCCCCLCCZ', <double>[94, 100, 94, 116, 94, 138, 103, 154, 117, 166, 125, 173, 132, 176, 140, 176, 148, 176, 155, 173, 163, 166, 177, 154, 186, 138, 186, 116, 186, 100, 186, 66, 168, 46, 140, 46, 112, 46, 94, 66, 94, 100]),
];

void _paintheadKadin(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x726E2612)..strokeWidth = 1.6..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsheadKadin[0], fills[0]!);
  canvas.drawPath(_pathsheadKadin[1], strokes[1]!);
  canvas.drawPath(_pathsheadKadin[2], fills[0]!);
  canvas.drawPath(_pathsheadKadin[3], strokes[1]!);
  canvas.drawPath(_pathsheadKadin[4], fills[0]!);
}
