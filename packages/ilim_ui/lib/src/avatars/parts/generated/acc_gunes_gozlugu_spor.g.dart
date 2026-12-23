// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.gunes_gozlugu_spor.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.gunes_gozlugu_spor.svg` çizimi (katman `accessory.face`).
const PartArt accGunesGozluguSporArt = PartArt(
  id: 'acc.gunes_gozlugu_spor',
  layer: 'accessory.face',
  zIndex: 75,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintaccGunesGozluguSpor,
);

final List<Path> _pathsaccGunesGozluguSpor = <Path>[
  buildVectorPath('MCCCCCCCZ', <double>[94, 105.5, 108, 102.5, 127, 103.5, 140, 106.5, 153, 103.5, 172, 102.5, 186, 105.5, 187.5, 117, 183, 128.5, 171, 132.5, 160, 135, 151, 131.5, 146.5, 123.5, 144, 119.5, 136, 119.5, 133.5, 123.5, 129, 131.5, 120, 135, 109, 132.5, 97, 128.5, 92.5, 117, 94, 105.5]),
  buildVectorPath('MCCCCCCZ', <double>[94, 105.5, 108, 102.5, 127, 103.5, 140, 106.5, 153, 103.5, 172, 102.5, 186, 105.5, 186.5, 107.5, 186.2, 109, 186, 110, 171, 107.3, 153, 108.2, 140, 111, 127, 108.2, 109, 107.3, 94, 110, 93.8, 109, 93.5, 107.5, 94, 105.5]),
  buildVectorPath('MLLLZ', <double>[97, 105, 90, 106.5, 90, 112, 96, 113]),
  buildVectorPath('MLLLZ', <double>[183, 105, 190, 106.5, 190, 112, 184, 113]),
  buildVectorPath('MCLCZ', <double>[133.5, 123.5, 136, 119.5, 144, 119.5, 146.5, 123.5, 148, 120.5, 145, 115.5, 135, 115.5, 132, 120]),
  buildVectorPath('MCLCZ', <double>[112, 110.5, 117, 110, 122, 110, 127, 110.6, 111, 131, 108, 130.8, 105, 129.5, 102.5, 127.5]),
];

void _paintaccGunesGozluguSpor(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFFFFFFF)..shader = Gradient.linear(Offset(92.5, 102.5), Offset(187.5, 113.875), <Color>[Color(0xFF24566F), Color(0xFF3F97A0), Color(0xFFE8B873), Color(0xFFD3705A)], <double>[0, 0.38, 0.68, 1], TileMode.clamp)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFF29262D)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x4CFFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathsaccGunesGozluguSpor[0], fills[0]!);
  canvas.drawPath(_pathsaccGunesGozluguSpor[1], fills[1]!);
  canvas.drawPath(_pathsaccGunesGozluguSpor[2], fills[1]!);
  canvas.drawPath(_pathsaccGunesGozluguSpor[3], fills[1]!);
  canvas.drawPath(_pathsaccGunesGozluguSpor[4], fills[1]!);
  canvas.drawPath(_pathsaccGunesGozluguSpor[5], fills[2]!);
}
