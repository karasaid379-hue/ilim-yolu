// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.tarak.underhat.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.tarak.underhat.svg` çizimi (katman `hair.front`).
const PartArt hairTarakUnderhatArt = PartArt(
  id: 'hair.tarak.underhat',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairTarakUnderhat,
  onlyWhenCovered: true,
  figures: <String>['figure.erkek_cocuk', 'figure.erkek'],
);

final List<Path> _pathshairTarakUnderhat = <Path>[
  buildVectorPath('MLLCCLLLCCZ', <double>[96, 74, 184, 74, 184, 84, 194, 84, 203, 92, 209, 108, 215, 122, 250, 130, 250, 150, 250, 300, 30, 300, 30, 150, 30, 130, 65, 122, 71, 108, 77, 92, 86, 84, 96, 84]),
  buildVectorPath('MCCCLLLZ', <double>[100, 99, 102, 86, 110, 80, 122, 81, 140, 83, 160, 83, 172, 80, 178, 84, 180, 92, 180, 99, 186, 90, 186, 66, 96, 66]),
  buildVectorPath('MCCLCCZ', <double>[94, 117, 90, 108, 88, 98, 88, 88, 88, 70, 94, 58, 106, 52, 116, 74, 106, 78, 101, 84, 100, 94, 99, 102, 98, 110, 94, 117]),
  buildVectorPath('MCCCCCZ', <double>[94, 117, 90, 108, 88, 98, 88, 88, 88, 84, 88.3, 80, 89, 77, 93, 80, 98, 82, 102.5, 82, 100.5, 86, 100, 90, 100, 94, 99, 102, 98, 110, 94, 117]),
  buildVectorPath('MCCLCCZ', <double>[186, 117, 190, 108, 192, 98, 192, 88, 192, 70, 186, 58, 174, 52, 164, 74, 174, 78, 179, 84, 180, 94, 181, 102, 182, 110, 186, 117]),
  buildVectorPath('MCCCCCZ', <double>[186, 117, 190, 108, 192, 98, 192, 88, 192, 84, 191.7, 80, 191, 77, 187, 80, 182, 82, 177.5, 82, 179.5, 86, 180, 90, 180, 94, 181, 102, 182, 110, 186, 117]),
  buildVectorPath('MCCCCCCCZ', <double>[96, 84, 86, 76, 85, 60, 92, 50, 98, 38, 114, 31, 134, 30, 156, 27, 178, 32, 187, 46, 195, 57, 194, 72, 184, 84, 182, 80, 178, 77, 173, 75, 158, 80, 140, 79, 124, 76, 112, 74, 102, 77, 96, 84]),
];

void _painthairTarakUnderhat(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D6E2612)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
  ];
  canvas.save();
  canvas.clipPath(_pathshairTarakUnderhat[0]);
  canvas.drawPath(_pathshairTarakUnderhat[1], fills[0]!);
  canvas.drawPath(_pathshairTarakUnderhat[2], fills[1]!);
  canvas.drawPath(_pathshairTarakUnderhat[3], fills[2]!);
  canvas.drawPath(_pathshairTarakUnderhat[4], fills[1]!);
  canvas.drawPath(_pathshairTarakUnderhat[5], fills[2]!);
  canvas.drawPath(_pathshairTarakUnderhat[6], fills[1]!);
  canvas.restore();
}
