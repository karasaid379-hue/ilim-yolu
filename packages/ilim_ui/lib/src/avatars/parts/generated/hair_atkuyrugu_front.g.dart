// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.atkuyrugu.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.atkuyrugu.front.svg` çizimi (katman `hair.front`).
const PartArt hairAtkuyruguFrontArt = PartArt(
  id: 'hair.atkuyrugu.front',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairAtkuyruguFront,
  figures: <String>['figure.kiz', 'figure.kadin'],
);

final List<Path> _pathshairAtkuyruguFront = <Path>[
  buildVectorPath('MCCCCZ', <double>[160, 40, 178, 20, 210, 28, 221, 54, 227, 72, 228, 90, 229.5, 112, 222, 106, 210, 101, 197, 103, 192, 96, 188, 88, 184, 80]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[180, 36, 200.8, 46.5, 204.8, 74.5, 208, 103, 207.2, 73.5, 203.2, 45.5, 180, 36, 190, 33, 210.8, 44.5, 214.8, 74.5, 219, 106, 217.2, 73.5, 213.2, 43.5, 190, 33, 190, 60, 194.7, 76.3, 196.7, 88.3, 198, 102, 199.3, 87.7, 197.3, 75.7, 190, 60]),
  buildVectorPath('MCCZ', <double>[202, 37, 212.3, 46.7, 217.3, 62.7, 220, 82, 220.7, 61.3, 215.7, 45.3, 202, 37]),
  buildVectorPath('MCCCCLLZ', <double>[96, 104, 98, 94, 101, 89, 107, 84, 116, 76, 128, 72, 140, 72, 152, 72, 164, 76, 173, 84, 179, 89, 182, 94, 184, 104, 188, 58, 92, 58]),
  buildVectorPath('MCCCCCCCCZ', <double>[92, 114, 87, 102, 85, 85, 89, 71, 96, 46, 117, 33, 140, 33, 163, 33, 184, 46, 191, 71, 195, 85, 193, 102, 188, 114, 187, 101, 184, 91, 176, 83, 166, 73, 153, 68, 140, 68, 127, 68, 114, 73, 104, 83, 96, 91, 93, 101, 92, 114]),
  buildVectorPath('MCCCCCZ', <double>[92, 114, 87, 102, 85, 85, 89, 71, 96, 46, 117, 33, 140, 33, 166, 33, 187, 48, 191, 71, 176, 60, 160, 58, 146, 62, 124, 68, 104, 82, 92, 114]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZ', <double>[184, 56, 155.6, 42.8, 115.6, 48.8, 98, 86, 116.4, 51.2, 156.4, 45.2, 184, 56, 180, 50, 147.6, 34.8, 105.6, 44.8, 91, 80, 106.4, 47.2, 148.4, 37.2, 180, 50, 186, 62, 163.8, 52.7, 137.8, 56.7, 120, 74, 138.2, 59.3, 164.2, 55.3, 186, 62, 188, 66, 177.8, 64.7, 167.8, 64.7, 160, 70, 168.2, 67.3, 178.2, 67.3, 188, 66, 189, 74, 188.7, 84, 187.7, 94, 188, 104, 190.3, 94, 191.3, 84, 189, 74]),
  buildVectorPath('MCCZ', <double>[112, 46, 124.2, 40.7, 142.2, 38.7, 156, 41, 141.8, 35.3, 123.8, 37.3, 112, 46]),
  buildVectorPath('MCCZ', <double>[91.5, 100, 90, 110, 91, 119, 95.5, 126, 95, 118, 95.5, 110, 97, 102]),
  buildVectorPath('MCCZ', <double>[188.5, 100, 190, 110, 189, 119, 184.5, 126, 185, 118, 184.5, 110, 183, 102]),
  buildVectorPath('MC', <double>[173, 38.5, 183, 43, 190.5, 52.5, 193.5, 64]),
];

void _painthairAtkuyruguFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x14000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3D000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x23FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x286E2612)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x0FFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21FFFFFF)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.accent)..strokeWidth = 6..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathshairAtkuyruguFront[0], fills[0]!);
  canvas.drawPath(_pathshairAtkuyruguFront[0], fills[1]!);
  canvas.drawPath(_pathshairAtkuyruguFront[1], fills[2]!);
  canvas.drawPath(_pathshairAtkuyruguFront[2], fills[3]!);
  canvas.drawPath(_pathshairAtkuyruguFront[3], fills[4]!);
  canvas.drawPath(_pathshairAtkuyruguFront[4], fills[0]!);
  canvas.drawPath(_pathshairAtkuyruguFront[5], fills[5]!);
  canvas.drawPath(_pathshairAtkuyruguFront[6], fills[6]!);
  canvas.drawPath(_pathshairAtkuyruguFront[7], fills[7]!);
  canvas.drawPath(_pathshairAtkuyruguFront[8], fills[0]!);
  canvas.drawPath(_pathshairAtkuyruguFront[9], fills[0]!);
  canvas.drawPath(_pathshairAtkuyruguFront[10], strokes[8]!);
}
