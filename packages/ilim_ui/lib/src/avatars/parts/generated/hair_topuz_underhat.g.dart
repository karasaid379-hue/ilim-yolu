// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/hair/hair.topuz.underhat.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/hair/hair.topuz.underhat.svg` çizimi (katman `hair.front`).
const PartArt hairTopuzUnderhatArt = PartArt(
  id: 'hair.topuz.underhat',
  layer: 'hair.front',
  zIndex: 80,
  anchor: PartAnchor.headTop,
  covers: <String>[],
  paint: _painthairTopuzUnderhat,
  onlyWhenCovered: true,
  figures: <String>['figure.kiz', 'figure.kadin'],
);

final List<Path> _pathshairTopuzUnderhat = <Path>[
  buildVectorPath('MLLCCLLLCCZ', <double>[96, 74, 184, 74, 184, 84, 194, 84, 203, 92, 209, 108, 215, 122, 250, 130, 250, 150, 250, 300, 30, 300, 30, 150, 30, 130, 65, 122, 71, 108, 77, 92, 86, 84, 96, 84]),
  buildVectorPath('MCCLZ', <double>[88, 82, 84, 96, 84, 110, 88, 118, 90, 112, 94, 100, 102, 90, 102, 80]),
  buildVectorPath('MCCLZ', <double>[192, 82, 196, 96, 196, 110, 192, 118, 190, 112, 186, 100, 178, 90, 178, 80]),
  buildVectorPath('MCCCCZ', <double>[186, 128, 194, 122, 209, 126, 214, 137, 219, 149, 214, 163, 203, 167, 193, 170, 183, 166, 179, 158, 182, 149, 185, 139, 186, 128]),
  buildVectorPath('MCCZMCCZMCCZ', <double>[188, 132, 198.9, 129.1, 209.9, 139.1, 208, 152, 212.1, 136.9, 201.1, 126.9, 188, 132, 184, 146, 193.1, 137.3, 205.1, 145.3, 202, 158, 206.9, 142.7, 194.9, 134.7, 184, 146, 182, 158, 189.2, 151.3, 198.2, 157.3, 196, 166, 199.8, 154.7, 190.8, 148.7, 182, 158]),
  buildVectorPath('MCCZ', <double>[195, 128, 202.8, 130.3, 208.8, 136.3, 212, 143, 211.2, 133.7, 205.2, 127.7, 195, 128]),
  buildVectorPath('MCCCCZ', <double>[97, 86, 90, 98, 88, 112, 90.5, 126, 91.5, 135, 89, 143, 84.5, 149, 92, 147, 97.5, 139, 96.5, 128, 95, 114, 97, 101, 103.5, 90]),
  buildVectorPath('MCCZ', <double>[97, 92, 91, 103.9, 91, 117.9, 93.5, 130, 93, 118.1, 93, 104.1, 97, 92]),
  buildVectorPath('MCCCCZ', <double>[183, 86, 190, 98, 192, 112, 189.5, 126, 188.5, 135, 191, 143, 195.5, 149, 188, 147, 182.5, 139, 183.5, 128, 185, 114, 183, 101, 176.5, 90]),
  buildVectorPath('MCCZ', <double>[183, 92, 189, 103.9, 189, 117.9, 186.5, 130, 187, 118.1, 187, 104.1, 183, 92]),
];

void _painthairTopuzUnderhat(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.hair)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x42000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x28FFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x2D000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
  ];
  canvas.save();
  canvas.clipPath(_pathshairTopuzUnderhat[0]);
  canvas.drawPath(_pathshairTopuzUnderhat[1], fills[0]!);
  canvas.drawPath(_pathshairTopuzUnderhat[2], fills[0]!);
  canvas.restore();
  canvas.drawPath(_pathshairTopuzUnderhat[3], fills[0]!);
  canvas.drawPath(_pathshairTopuzUnderhat[4], fills[1]!);
  canvas.drawPath(_pathshairTopuzUnderhat[5], fills[2]!);
  canvas.drawPath(_pathshairTopuzUnderhat[6], fills[0]!);
  canvas.drawPath(_pathshairTopuzUnderhat[7], fills[3]!);
  canvas.drawPath(_pathshairTopuzUnderhat[8], fills[0]!);
  canvas.drawPath(_pathshairTopuzUnderhat[9], fills[3]!);
}
