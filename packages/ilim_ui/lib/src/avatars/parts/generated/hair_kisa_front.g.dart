// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.kisa.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.kisa.front.svg` çizimi (katman `hair.front`).
const PartArt hairKisaFrontArt = PartArt(
  id: 'hair.kisa.front',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairKisaFront,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathshairKisaFront = <Path>[
  buildVectorPath('MCCCLLLZ', <double>[97, 98, 102, 92, 112, 86, 120, 77, 130, 88, 146, 90, 152, 89, 162, 90, 172, 92, 179, 92, 184, 100, 184, 70, 98, 70]),
  buildVectorPath('MCCLCCZ', <double>[93.5, 121, 90, 113, 86.5, 101, 86.5, 88, 86.5, 70, 92, 58, 104, 52, 119, 70, 109, 79, 101.5, 88, 99.5, 99, 98.5, 108, 97, 115, 93.5, 121]),
  buildVectorPath('MCCLCCZ', <double>[186.5, 121, 190, 113, 193.5, 101, 193.5, 88, 193.5, 70, 188, 58, 176, 52, 161, 70, 171, 79, 178.5, 88, 180.5, 99, 181.5, 108, 183, 115, 186.5, 121]),
  buildVectorPath('MCCCCCCCCCCCCZ', <double>[94, 91, 83, 81, 81.5, 64, 89, 52, 96, 40, 110, 32.5, 126, 29.5, 142, 26, 156, 26.5, 166, 30.5, 174, 32.5, 182, 32, 189, 29, 188.5, 34.5, 187, 38, 184.5, 41, 197, 52, 198, 72, 189, 91, 187, 86, 184, 82, 180, 79, 180, 82, 180, 85.5, 179.5, 88.5, 165, 88, 152, 83, 144, 76, 145.5, 80, 148, 84.5, 151, 87, 138, 86.5, 126, 80, 119, 70, 112, 79, 103, 86, 94, 91]),
  buildVectorPath('MCCZMCCZMCCZMCCZ', <double>[104, 48, 125.7, 36.3, 153.7, 41.3, 182, 68, 154.3, 38.7, 126.3, 33.7, 104, 48, 112, 58, 129.6, 50.3, 151.6, 57.3, 170, 78, 152.4, 54.7, 130.4, 47.7, 112, 58, 96, 60, 104.7, 48.1, 118.7, 40.1, 134, 37, 117.3, 37.9, 103.3, 45.9, 96, 60, 184.5, 41, 188.7, 52.1, 189.7, 66.1, 188, 80, 192.3, 65.9, 191.3, 51.9, 184.5, 41]),
  buildVectorPath('MCCZ', <double>[126, 41, 145.6, 38.1, 167.6, 45.1, 184, 62, 168.4, 42.9, 146.4, 35.9, 126, 41]),
];

void _painthairKisaFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D6E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x2BFFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathshairKisaFront[0], fills[0]!);
  canvas.drawPath(_pathshairKisaFront[1], fills[1]!);
  canvas.drawPath(_pathshairKisaFront[2], fills[1]!);
  canvas.drawPath(_pathshairKisaFront[3], fills[1]!);
  canvas.drawPath(_pathshairKisaFront[4], fills[2]!);
  canvas.drawPath(_pathshairKisaFront[5], fills[3]!);
}
