// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/face/face.kahkaha.erkek.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/face/face.kahkaha.erkek.svg` çizimi (katman `face`).
const PartArt faceKahkahaErkekArt = PartArt(
  id: 'face.kahkaha.erkek',
  layer: 'face',
  zIndex: 60,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintfaceKahkahaErkek,
  figures: <String>['figure.erkek'],
);

final List<Path> _pathsfaceKahkahaErkek = <Path>[
  buildVectorPath('MCCCCZ', <double>[107, 128.1, 112.078, 128.1, 116.2, 130.744, 116.2, 134, 116.2, 137.256, 112.078, 139.9, 107, 139.9, 101.922, 139.9, 97.8, 137.256, 97.8, 134, 97.8, 130.744, 101.922, 128.1, 107, 128.1]),
  buildVectorPath('MCCCCZ', <double>[173, 128.1, 167.922, 128.1, 163.8, 130.744, 163.8, 134, 163.8, 137.256, 167.922, 139.9, 173, 139.9, 178.078, 139.9, 182.2, 137.256, 182.2, 134, 182.2, 130.744, 178.078, 128.1, 173, 128.1]),
  buildVectorPath('MCCCCZ', <double>[107, 97.1, 110.7, 91.2, 119.7, 89.3, 129.9, 92.6, 131.8, 93.4, 131.5, 96.5, 129.5, 96.3, 121, 95, 114.5, 95.6, 109.4, 98.5, 107.4, 99.5, 106.1, 98.6, 107, 97.1]),
  buildVectorPath('MCCCCZ', <double>[173, 97.1, 169.3, 91.2, 160.3, 89.3, 150.1, 92.6, 148.2, 93.4, 148.5, 96.5, 150.5, 96.3, 159, 95, 165.5, 95.6, 170.6, 98.5, 172.6, 99.5, 173.9, 98.6, 173, 97.1]),
  buildVectorPath('MCCCCZ', <double>[109.9, 118, 113, 109.6, 124, 109.6, 127.1, 118, 127.4, 119.2, 126.1, 119.6, 125.4, 118.6, 122.5, 113.3, 114.5, 113.3, 111.6, 118.6, 110.9, 119.6, 109.6, 119.2, 109.9, 118]),
  buildVectorPath('MCCCCZ', <double>[170.1, 118, 167, 109.6, 156, 109.6, 152.9, 118, 152.6, 119.2, 153.9, 119.6, 154.6, 118.6, 157.5, 113.3, 165.5, 113.3, 168.4, 118.6, 169.1, 119.6, 170.4, 119.2, 170.1, 118]),
  buildVectorPath('MCC', <double>[141.5, 117, 142, 121.5, 145, 126.5, 144.5, 129.5, 144, 132, 139.5, 132.5, 136.8, 130.8]),
  buildVectorPath('MCCCZ', <double>[122.8, 143.1, 131.2, 145.1, 148.8, 145.1, 157.2, 143.1, 157.6, 155.3, 149.8, 162.2, 140, 162.2, 130.2, 162.2, 122.4, 155.3, 122.8, 143.1]),
  buildVectorPath('MCCCCZ', <double>[125, 144.8, 133.1, 146.4, 146.9, 146.4, 155, 144.8, 154.7, 147.6, 154.2, 149.2, 153.4, 150.6, 144.9, 151.8, 135.1, 151.8, 126.6, 150.6, 125.8, 149.2, 125.3, 147.6, 125, 144.8]),
  buildVectorPath('MCCCCZ', <double>[129.7, 158, 132.7, 153.5, 137.6, 154.1, 140, 155.4, 142.4, 154.1, 147.3, 153.5, 150.3, 158, 147.3, 160.9, 143.9, 162.2, 140, 162.2, 136.1, 162.2, 132.7, 160.9, 129.7, 158]),
];

void _paintfaceKahkahaErkek(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x56E2685C)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.detail)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0xFF6B2320)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.eyeWhite)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFE2685C)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x7F8A3414)..strokeWidth = 2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathsfaceKahkahaErkek[0], fills[0]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[1], fills[0]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[2], fills[1]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[2], fills[2]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[3], fills[1]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[3], fills[2]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[4], fills[3]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[5], fills[3]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[6], strokes[4]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[7], fills[5]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[8], fills[6]!);
  canvas.drawPath(_pathsfaceKahkahaErkek[9], fills[7]!);
}
