// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.yan_ayrik.underhat.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.yan_ayrik.underhat.svg` çizimi (katman `hair.front`).
const PartArt hairYanAyrikUnderhatArt = PartArt(
  id: 'hair.yan_ayrik.underhat',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairYanAyrikUnderhat,
  onlyWhenCovered: true,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathshairYanAyrikUnderhat = <Path>[
  buildVectorPath('MLLCCLLLCCZ', <double>[96, 74, 184, 74, 184, 84, 194, 84, 203, 92, 209, 108, 215, 122, 250, 130, 250, 150, 250, 300, 30, 300, 30, 150, 30, 130, 65, 122, 71, 108, 77, 92, 86, 84, 96, 84]),
  buildVectorPath('MCCCLLZ', <double>[99, 100, 104, 90, 112, 84, 122, 78, 140, 88, 162, 88, 176, 84, 180, 88, 182, 94, 183, 100, 183, 72, 98, 72]),
  buildVectorPath('MCCLCCZ', <double>[93.5, 121, 90, 113, 86.5, 101, 86.5, 88, 86.5, 70, 92, 58, 104, 52, 119, 70, 109, 79, 101.5, 88, 99.5, 99, 98.5, 108, 97, 115, 93.5, 121]),
  buildVectorPath('MCCLCCZ', <double>[186.5, 121, 190, 113, 193.5, 101, 193.5, 88, 193.5, 70, 188, 58, 176, 52, 161, 70, 171, 79, 178.5, 88, 180.5, 99, 181.5, 108, 183, 115, 186.5, 121]),
  buildVectorPath('MCCCZ', <double>[113, 47, 101, 46, 89, 56, 86, 70, 84, 80, 86, 88, 91, 95, 96, 86, 106, 79, 121, 74]),
  buildVectorPath('MCCCCCCZ', <double>[113, 47, 119, 34, 140, 27, 158, 28.5, 182, 31, 197, 48, 196, 70, 196, 80, 193, 89, 189, 95, 187, 87, 183, 82, 177, 79, 160, 84, 138, 84, 120, 73, 115, 65, 113, 56, 113, 47]),
  buildVectorPath('MCCZMCCZ', <double>[121, 63, 135.5, 59.2, 149.5, 67.2, 160, 80, 150.5, 64.8, 136.5, 56.8, 121, 63, 108, 52, 96.9, 57.3, 90.9, 65.3, 90, 80, 93.1, 66.7, 99.1, 58.7, 108, 52]),
];

void _painthairYanAyrikUnderhat(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D6E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x1E000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
  ];
  canvas.save();
  canvas.clipPath(_pathshairYanAyrikUnderhat[0]);
  canvas.drawPath(_pathshairYanAyrikUnderhat[1], fills[0]!);
  canvas.drawPath(_pathshairYanAyrikUnderhat[2], fills[1]!);
  canvas.drawPath(_pathshairYanAyrikUnderhat[2], fills[2]!);
  canvas.drawPath(_pathshairYanAyrikUnderhat[3], fills[1]!);
  canvas.drawPath(_pathshairYanAyrikUnderhat[3], fills[2]!);
  canvas.drawPath(_pathshairYanAyrikUnderhat[4], fills[1]!);
  canvas.drawPath(_pathshairYanAyrikUnderhat[5], fills[1]!);
  canvas.drawPath(_pathshairYanAyrikUnderhat[6], fills[3]!);
  canvas.restore();
}
