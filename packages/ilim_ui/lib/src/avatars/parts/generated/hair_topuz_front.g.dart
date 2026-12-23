// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.topuz.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.topuz.front.svg` çizimi (katman `hair.front`).
const PartArt hairTopuzFrontArt = PartArt(
  id: 'hair.topuz.front',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairTopuzFront,
  figures: <String>['figure.kiz', 'figure.kadin'],
);

final List<Path> _pathshairTopuzFront = <Path>[
  buildVectorPath('MCCCCLLZ', <double>[96, 104, 98, 94, 101, 89, 107, 84, 116, 76, 128, 72, 140, 72, 152, 72, 164, 76, 173, 84, 179, 89, 182, 94, 184, 104, 188, 58, 92, 58]),
  buildVectorPath('MCCCZ', <double>[120, 30, 113, 18, 122, 6, 140, 5, 158, 6, 167, 18, 160, 30, 156, 38, 124, 38, 120, 30]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[124, 26, 124.9, 15.1, 134.9, 9.1, 146, 8, 133.1, 6.9, 123.1, 12.9, 124, 26, 130, 32, 130.8, 21.3, 142.8, 14.3, 156, 16, 141.2, 11.7, 129.2, 18.7, 130, 32, 140, 33, 146.6, 29.3, 154.6, 26.3, 160, 24, 153.4, 23.7, 145.4, 26.7, 140, 33]),
  buildVectorPath('MCCZ', <double>[126, 15, 130.7, 11.6, 137.7, 9.6, 143, 8, 136.3, 6.4, 129.3, 8.4, 126, 15]),
  buildVectorPath('MCCCCCCCCZ', <double>[92, 114, 87, 102, 85, 85, 89, 71, 96, 46, 117, 33, 140, 33, 163, 33, 184, 46, 191, 71, 195, 85, 193, 102, 188, 114, 187, 101, 184, 91, 176, 83, 166, 73, 153, 68, 140, 68, 127, 68, 114, 73, 104, 83, 96, 91, 93, 101, 92, 114]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZMCCZ', <double>[139, 36, 117, 43.2, 103, 61.2, 97, 84, 105, 62.8, 119, 44.8, 139, 36, 132, 35, 107, 41.2, 94, 59.2, 91, 86, 96, 60.8, 109, 42.8, 132, 35, 140, 36, 130.9, 45.4, 124.9, 55.4, 123, 69, 127.1, 56.6, 133.1, 46.6, 140, 36, 141, 36, 161, 44.8, 175, 62.8, 183, 84, 177, 61.2, 163, 43.2, 141, 36, 148, 35, 171, 42.8, 184, 60.8, 189, 86, 186, 59.2, 173, 41.2, 148, 35, 140, 36, 146.9, 46.6, 152.9, 56.6, 157, 69, 155.1, 55.4, 149.1, 45.4, 140, 36]),
  buildVectorPath('MCCZ', <double>[112, 46, 122.4, 41.7, 134.4, 39.7, 142, 38, 133.6, 36.3, 121.6, 38.3, 112, 46]),
  buildVectorPath('MCCZ', <double>[122, 34.5, 132, 42.1, 148, 42.1, 158, 34.5, 148, 35.9, 132, 35.9, 122, 34.5]),
  buildVectorPath('MCCZ', <double>[91.5, 100, 90, 110, 91, 119, 95.5, 126, 95, 118, 95.5, 110, 97, 102]),
  buildVectorPath('MCCZ', <double>[188.5, 100, 190, 110, 189, 119, 184.5, 126, 185, 118, 184.5, 110, 183, 102]),
];

void _painthairTopuzFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x286E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x42000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.accent)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathshairTopuzFront[0], fills[0]!);
  canvas.drawPath(_pathshairTopuzFront[1], fills[1]!);
  canvas.drawPath(_pathshairTopuzFront[2], fills[2]!);
  canvas.drawPath(_pathshairTopuzFront[3], fills[3]!);
  canvas.drawPath(_pathshairTopuzFront[4], fills[1]!);
  canvas.drawPath(_pathshairTopuzFront[5], fills[4]!);
  canvas.drawPath(_pathshairTopuzFront[6], fills[5]!);
  canvas.drawPath(_pathshairTopuzFront[7], fills[6]!);
  canvas.drawPath(_pathshairTopuzFront[8], fills[1]!);
  canvas.drawPath(_pathshairTopuzFront[9], fills[1]!);
}
