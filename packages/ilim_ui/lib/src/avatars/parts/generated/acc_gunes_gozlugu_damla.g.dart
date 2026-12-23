// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.gunes_gozlugu_damla.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.gunes_gozlugu_damla.svg` çizimi (katman `accessory.face`).
const PartArt accGunesGozluguDamlaArt = PartArt(
  id: 'acc.gunes_gozlugu_damla',
  layer: 'accessory.face',
  zIndex: 75,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintaccGunesGozluguDamla,
);

final List<Path> _pathsaccGunesGozluguDamla = <Path>[
  buildVectorPath('MCCZMLLLZ', <double>[103, 109, 98.9, 107.4, 94.9, 107.6, 90.5, 110, 95.1, 109.6, 99.1, 109.4, 103, 109, 103.5, 108, 91, 108.9, 91, 110.3, 103.5, 110]),
  buildVectorPath('MCCCCCZ', <double>[131.5, 106.5, 135, 107.8, 135.7, 113, 133.7, 118.5, 130.5, 127.5, 123.5, 133, 115.5, 132, 106.5, 131, 101.5, 123, 101.5, 114, 101.5, 108.5, 104, 106.2, 109, 105.7, 117, 105, 125, 105, 131.5, 106.5]),
  buildVectorPath('MCCZMLLLZ', <double>[177, 109, 181.1, 107.4, 185.1, 107.6, 189.5, 110, 184.9, 109.6, 180.9, 109.4, 177, 109, 176.5, 108, 189, 108.9, 189, 110.3, 176.5, 110]),
  buildVectorPath('MCCCCCZ', <double>[148.5, 106.5, 145, 107.8, 144.3, 113, 146.3, 118.5, 149.5, 127.5, 156.5, 133, 164.5, 132, 173.5, 131, 178.5, 123, 178.5, 114, 178.5, 108.5, 176, 106.2, 171, 105.7, 163, 105, 155, 105, 148.5, 106.5]),
  buildVectorPath('MLLCZ', <double>[112, 107.8, 119, 107.8, 107.5, 125, 105.3, 122.5, 104, 119, 103.8, 115.5]),
  buildVectorPath('MLLCZ', <double>[155, 107.8, 162, 107.8, 150.5, 125, 149, 123, 147.5, 120.5, 146.8, 117.5]),
  buildVectorPath('MCMC', <double>[128, 105.7, 135, 103.3, 145, 103.3, 152, 105.7, 134.2, 113.5, 137, 111, 143, 111, 145.8, 113.5]),
];

void _paintaccGunesGozluguDamla(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFC79F4C)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFFFFFFF)..shader = Gradient.linear(Offset(101.5, 105), Offset(101.5, 133), <Color>[Color(0xF42F2A2A), Color(0xE56A4E3C), Color(0xB7C08E5C)], <double>[0, 0.55, 1], TileMode.clamp)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFFFFFFF)..shader = Gradient.linear(Offset(178.5, 105), Offset(178.5, 133), <Color>[Color(0xF42F2A2A), Color(0xE56A4E3C), Color(0xB7C08E5C)], <double>[0, 0.55, 1], TileMode.clamp)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x3DFFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0xFFC79F4C)..strokeWidth = 1.9..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
  ];
  canvas.drawPath(_pathsaccGunesGozluguDamla[0], fills[0]!);
  canvas.drawPath(_pathsaccGunesGozluguDamla[1], fills[1]!);
  canvas.drawPath(_pathsaccGunesGozluguDamla[1], strokes[2]!);
  canvas.drawPath(_pathsaccGunesGozluguDamla[2], fills[0]!);
  canvas.drawPath(_pathsaccGunesGozluguDamla[3], fills[3]!);
  canvas.drawPath(_pathsaccGunesGozluguDamla[3], strokes[2]!);
  canvas.drawPath(_pathsaccGunesGozluguDamla[4], fills[4]!);
  canvas.drawPath(_pathsaccGunesGozluguDamla[5], fills[4]!);
  canvas.drawPath(_pathsaccGunesGozluguDamla[6], strokes[2]!);
}
