// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.dalgali_kisa.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.dalgali_kisa.front.svg` çizimi (katman `hair.front`).
const PartArt hairDalgaliKisaFrontArt = PartArt(
  id: 'hair.dalgali_kisa.front',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairDalgaliKisaFront,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathshairDalgaliKisaFront = <Path>[
  buildVectorPath('MCCCCLLZ', <double>[98, 102, 102, 94, 106, 90, 112, 87, 124, 92, 134, 88, 140, 80, 150, 88, 160, 90, 171, 86, 177, 90, 181, 96, 182, 102, 182, 74, 98, 74]),
  buildVectorPath('MCCCCCCCCCCCCCCZ', <double>[94, 121, 90, 113, 87, 105, 86, 96, 77, 90, 75, 78, 80.5, 69, 78, 57, 86, 45, 98, 42, 104, 31, 120, 26, 133, 29.5, 146, 23, 162, 25, 171, 33.5, 184, 34, 195, 44, 195, 57, 203, 66, 203, 80, 195, 89, 194, 100, 191, 112, 186, 121, 184, 113, 184, 106, 182, 98, 180, 91, 176, 86, 170, 82, 160, 86, 148, 84, 140, 76, 134, 84, 122, 88, 112, 84, 104, 88, 99, 94, 98, 102, 97, 110, 96, 116, 94, 121]),
  buildVectorPath('MCCZMCCZMCCZMCCZ', <double>[112, 84, 103.9, 66.7, 127.9, 58.7, 133, 29.5, 124.1, 57.3, 100.1, 65.3, 112, 84, 140, 76, 133.6, 59.2, 165.6, 55.2, 171, 33.5, 162.4, 52.8, 130.4, 56.8, 140, 76, 170, 82, 165.4, 69.4, 189.4, 71.4, 195, 57, 186.6, 68.6, 162.6, 66.6, 170, 82, 87, 96, 96, 82.4, 84, 78.4, 98, 42, 80, 77.6, 92, 81.6, 87, 96]),
  buildVectorPath('MCCZMCCZMCCZMCCZMCCZ', <double>[106, 76, 103.3, 60.5, 119.3, 54.5, 122, 34, 116.7, 53.5, 100.7, 59.5, 106, 76, 134, 72, 131.1, 54.7, 155.1, 48.7, 160, 31, 152.9, 47.3, 128.9, 53.3, 134, 72, 164, 76, 165.1, 62.8, 183.1, 60.8, 187, 46, 180.9, 59.2, 162.9, 61.2, 164, 76, 122, 82, 117.2, 68.6, 137.2, 60.6, 143, 36, 134.8, 59.4, 114.8, 67.4, 122, 82, 152, 79, 147.1, 64.8, 173.1, 58.8, 179, 40, 170.9, 57.2, 144.9, 63.2, 152, 79]),
];

void _painthairDalgaliKisaFront(Canvas canvas, AvatarColors colors) {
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
  canvas.drawPath(_pathshairDalgaliKisaFront[0], fills[0]!);
  canvas.drawPath(_pathshairDalgaliKisaFront[1], fills[1]!);
  canvas.drawPath(_pathshairDalgaliKisaFront[2], fills[2]!);
  canvas.drawPath(_pathshairDalgaliKisaFront[3], fills[3]!);
}
