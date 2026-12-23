// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.tarak.front.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.tarak.front.svg` çizimi (katman `hair.front`).
const PartArt hairTarakFrontArt = PartArt(
  id: 'hair.tarak.front',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairTarakFront,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathshairTarakFront = <Path>[
  buildVectorPath('MCCCLLLZ', <double>[100, 99, 102, 86, 110, 80, 122, 81, 140, 83, 160, 83, 172, 80, 178, 84, 180, 92, 180, 99, 186, 90, 186, 66, 96, 66]),
  buildVectorPath('MCCLCCZ', <double>[94, 117, 90, 108, 88, 98, 88, 88, 88, 70, 94, 58, 106, 52, 116, 74, 106, 78, 101, 84, 100, 94, 99, 102, 98, 110, 94, 117]),
  buildVectorPath('MCCCCCZ', <double>[94, 117, 90, 108, 88, 98, 88, 88, 88, 84, 88.3, 80, 89, 77, 93, 80, 98, 82, 102.5, 82, 100.5, 86, 100, 90, 100, 94, 99, 102, 98, 110, 94, 117]),
  buildVectorPath('MCCLCCZ', <double>[186, 117, 190, 108, 192, 98, 192, 88, 192, 70, 186, 58, 174, 52, 164, 74, 174, 78, 179, 84, 180, 94, 181, 102, 182, 110, 186, 117]),
  buildVectorPath('MCCCCCZ', <double>[186, 117, 190, 108, 192, 98, 192, 88, 192, 84, 191.7, 80, 191, 77, 187, 80, 182, 82, 177.5, 82, 179.5, 86, 180, 90, 180, 94, 181, 102, 182, 110, 186, 117]),
  buildVectorPath('MCCCCCCCZ', <double>[96, 84, 86, 76, 85, 60, 92, 50, 98, 38, 114, 31, 134, 30, 156, 27, 178, 32, 187, 46, 195, 57, 194, 72, 184, 84, 182, 80, 178, 77, 173, 75, 158, 80, 140, 79, 124, 76, 112, 74, 102, 77, 96, 84]),
  buildVectorPath('MCCZMCCZMCCZMCCZ', <double>[108, 72, 112.7, 55.1, 130.7, 43.1, 156, 40, 129.3, 40.9, 111.3, 52.9, 108, 72, 122, 74, 128.6, 59.2, 146.6, 49.2, 172, 48, 145.4, 46.8, 127.4, 56.8, 122, 74, 140, 77, 146.5, 65.2, 162.5, 57.2, 184, 60, 161.5, 54.8, 145.5, 62.8, 140, 77, 98, 72, 101.1, 58.8, 109.1, 48.8, 120, 42, 106.9, 47.2, 98.9, 57.2, 98, 72]),
  buildVectorPath('MCCZ', <double>[104, 52, 114.6, 41.9, 136.6, 36.9, 160, 36, 135.4, 33.1, 113.4, 38.1, 104, 52]),
];

void _painthairTarakFront(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D6E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x38000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathshairTarakFront[0], fills[0]!);
  canvas.drawPath(_pathshairTarakFront[1], fills[1]!);
  canvas.drawPath(_pathshairTarakFront[2], fills[2]!);
  canvas.drawPath(_pathshairTarakFront[3], fills[1]!);
  canvas.drawPath(_pathshairTarakFront[4], fills[2]!);
  canvas.drawPath(_pathshairTarakFront[5], fills[1]!);
  canvas.drawPath(_pathshairTarakFront[6], fills[3]!);
  canvas.drawPath(_pathshairTarakFront[7], fills[4]!);
}
