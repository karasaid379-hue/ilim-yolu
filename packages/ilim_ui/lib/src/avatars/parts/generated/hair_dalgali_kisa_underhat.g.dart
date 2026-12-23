// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.dalgali_kisa.underhat.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.dalgali_kisa.underhat.svg` çizimi (katman `hair.front`).
const PartArt hairDalgaliKisaUnderhatArt = PartArt(
  id: 'hair.dalgali_kisa.underhat',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairDalgaliKisaUnderhat,
  onlyWhenCovered: true,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathshairDalgaliKisaUnderhat = <Path>[
  buildVectorPath('MLLCCLLLCCZ', <double>[96, 74, 184, 74, 184, 84, 194, 84, 203, 92, 209, 108, 215, 122, 250, 130, 250, 150, 250, 300, 30, 300, 30, 150, 30, 130, 65, 122, 71, 108, 77, 92, 86, 84, 96, 84]),
  buildVectorPath('MCCCCLLZ', <double>[98, 102, 102, 94, 106, 90, 112, 87, 124, 92, 134, 88, 140, 80, 150, 88, 160, 90, 171, 86, 177, 90, 181, 96, 182, 102, 182, 74, 98, 74]),
  buildVectorPath('MCCCCCCCCCCCCCCZ', <double>[94, 121, 90, 113, 87, 105, 86, 96, 77, 90, 75, 78, 80.5, 69, 78, 57, 86, 45, 98, 42, 104, 31, 120, 26, 133, 29.5, 146, 23, 162, 25, 171, 33.5, 184, 34, 195, 44, 195, 57, 203, 66, 203, 80, 195, 89, 194, 100, 191, 112, 186, 121, 184, 113, 184, 106, 182, 98, 180, 91, 176, 86, 170, 82, 160, 86, 148, 84, 140, 76, 134, 84, 122, 88, 112, 84, 104, 88, 99, 94, 98, 102, 97, 110, 96, 116, 94, 121]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[112, 84, 103.9, 66.7, 127.9, 58.7, 133, 29.5, 124.1, 57.3, 100.1, 65.3, 112, 84, 170, 82, 165.4, 69.4, 189.4, 71.4, 195, 57, 186.6, 68.6, 162.6, 66.6, 170, 82, 87, 96, 96, 82.4, 84, 78.4, 98, 42, 80, 77.6, 92, 81.6, 87, 96]),
  buildVectorPath('MCCZ', <double>[122, 82, 117.2, 68.6, 137.2, 60.6, 143, 36, 134.8, 59.4, 114.8, 67.4, 122, 82]),
];

void _painthairDalgaliKisaUnderhat(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D6E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x51000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x23FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
  ];
  canvas.save();
  canvas.clipPath(_pathshairDalgaliKisaUnderhat[0]);
  canvas.drawPath(_pathshairDalgaliKisaUnderhat[1], fills[0]!);
  canvas.drawPath(_pathshairDalgaliKisaUnderhat[2], fills[1]!);
  canvas.drawPath(_pathshairDalgaliKisaUnderhat[3], fills[2]!);
  canvas.drawPath(_pathshairDalgaliKisaUnderhat[4], fills[3]!);
  canvas.restore();
}
