// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.atkuyrugu.back.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.atkuyrugu.back.svg` çizimi (katman `hair.back`).
const PartArt hairAtkuyruguBackArt = PartArt(
  id: 'hair.atkuyrugu.back',
  layer: 'hair.back',
  zIndex: 20,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairAtkuyruguBack,
  figures: <String>['figure.kiz', 'figure.kadin'],
);

final List<Path> _pathshairAtkuyruguBack = <Path>[
  buildVectorPath('MCCCCCCCZ', <double>[182, 82, 206, 78, 226, 90, 229.5, 111, 230, 117, 231, 122, 232, 127, 237, 152, 231, 176, 215, 191, 216, 181, 214, 174, 210, 168, 208, 182, 203, 192, 193, 199, 198, 178, 193, 160, 191, 140, 189, 118, 190, 98, 182, 82]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[208, 103, 208.5, 130, 213.5, 150, 210, 174, 216.5, 150, 211.5, 130, 208, 103, 219, 106, 220.5, 130.1, 222.5, 146.1, 221, 164, 225.5, 145.9, 223.5, 129.9, 219, 106, 198, 102, 197.5, 126, 194.5, 146, 199, 170, 197.5, 146, 200.5, 126, 198, 102]),
];

void _painthairAtkuyruguBack(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x14000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathshairAtkuyruguBack[0], fills[0]!);
  canvas.drawPath(_pathshairAtkuyruguBack[0], fills[1]!);
  canvas.drawPath(_pathshairAtkuyruguBack[1], fills[2]!);
}
