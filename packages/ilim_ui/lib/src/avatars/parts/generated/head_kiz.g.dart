// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/base/head.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/base/head.kiz.svg` çizimi (katman `head`).
const PartArt headKizArt = PartArt(
  id: 'head.kiz',
  layer: 'head',
  zIndex: 50,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintheadKiz,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathsheadKiz = <Path>[
  buildVectorPath('MCCZ', <double>[97, 120, 89, 114.5, 81.5, 119.5, 82, 129.5, 82.5, 139.5, 88.5, 147, 97, 145]),
  buildVectorPath('MCC', <double>[91.5, 126, 87.5, 125.5, 86, 130.5, 88.5, 134.5, 90, 137, 90, 137.5, 89.5, 139.5]),
  buildVectorPath('MCCZ', <double>[183, 120, 191, 114.5, 198.5, 119.5, 198, 129.5, 197.5, 139.5, 191.5, 147, 183, 145]),
  buildVectorPath('MCC', <double>[188.5, 126, 192.5, 125.5, 194, 130.5, 191.5, 134.5, 190, 137, 190, 137.5, 190.5, 139.5]),
  buildVectorPath('MCCCCCCCCZ', <double>[94, 112, 94, 120, 93, 127, 93, 133, 93, 149, 102, 160, 114, 167.5, 123, 173, 132, 175, 140, 175, 148, 175, 157, 173, 166, 167.5, 178, 160, 187, 149, 187, 133, 187, 127, 186, 120, 186, 112, 186, 78, 168, 58, 140, 58, 112, 58, 94, 78, 94, 112]),
];

void _paintheadKiz(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.skin)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x726E2612)..strokeWidth = 1.6..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsheadKiz[0], fills[0]!);
  canvas.drawPath(_pathsheadKiz[1], strokes[1]!);
  canvas.drawPath(_pathsheadKiz[2], fills[0]!);
  canvas.drawPath(_pathsheadKiz[3], strokes[1]!);
  canvas.drawPath(_pathsheadKiz[4], fills[0]!);
}
