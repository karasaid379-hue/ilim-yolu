// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/beard/beard.dolgun.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/beard/beard.dolgun.svg` çizimi (katman `facialHair`).
const PartArt beardDolgunArt = PartArt(
  id: 'beard.dolgun',
  layer: 'facialHair',
  zIndex: 70,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintbeardDolgun,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsbeardDolgun = <Path>[
  buildVectorPath('MCCCCCCCCCCZMCCCCZ', <double>[91, 104, 89.5, 128, 89, 148, 99, 164, 109, 179, 124, 187.5, 140, 187.5, 156, 187.5, 171, 179, 181, 164, 191, 148, 190.5, 128, 189, 104, 187, 112, 185, 119, 184, 126, 181.5, 138, 174, 142, 165, 139.5, 157, 137, 149, 133.5, 140, 137.5, 131, 133.5, 123, 137, 115, 139.5, 106, 142, 98.5, 138, 96, 126, 95, 119, 93, 112, 91, 104, 120.5, 146.5, 127, 141.5, 134.5, 141, 140, 143.5, 145.5, 141, 153, 141.5, 159.5, 146.5, 161.5, 157, 152, 165, 140, 165, 128, 165, 118.5, 157, 120.5, 146.5], evenOdd: true),
  buildVectorPath('MCCCCZ', <double>[99, 164, 109, 179, 124, 187.5, 140, 187.5, 156, 187.5, 171, 179, 181, 164, 170, 175.5, 156, 180, 140, 180, 124, 180, 110, 175.5, 99, 164]),
  buildVectorPath('MCCZMCCZMCCZMCCZ', <double>[103, 144, 104, 157.6, 111, 167.6, 121, 173, 113, 166.4, 106, 156.4, 103, 144, 177, 144, 174, 156.4, 167, 166.4, 159, 173, 169, 167.6, 176, 157.6, 177, 144, 132, 168, 131.9, 173.4, 133.9, 177.4, 137, 181, 136.1, 176.6, 134.1, 172.6, 132, 168, 148, 168, 145.9, 172.6, 143.9, 176.6, 143, 181, 146.1, 177.4, 148.1, 173.4, 148, 168]),
  buildVectorPath('MCCZ', <double>[114, 143, 120.2, 141.3, 127.2, 139.8, 133, 139.5, 126.8, 137.2, 119.8, 138.7, 114, 143]),
];

void _paintbeardDolgun(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x28000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathsbeardDolgun[0], fills[0]!);
  canvas.drawPath(_pathsbeardDolgun[1], fills[1]!);
  canvas.drawPath(_pathsbeardDolgun[2], fills[2]!);
  canvas.drawPath(_pathsbeardDolgun[3], fills[3]!);
}
