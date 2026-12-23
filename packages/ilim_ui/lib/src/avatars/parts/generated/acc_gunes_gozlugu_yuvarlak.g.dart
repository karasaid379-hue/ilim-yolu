// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.gunes_gozlugu_yuvarlak.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.gunes_gozlugu_yuvarlak.svg` çizimi (katman `accessory.face`).
const PartArt accGunesGozluguYuvarlakArt = PartArt(
  id: 'acc.gunes_gozlugu_yuvarlak',
  layer: 'accessory.face',
  zIndex: 75,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintaccGunesGozluguYuvarlak,
);

final List<Path> _pathsaccGunesGozluguYuvarlak = <Path>[
  buildVectorPath('MCCZMLLLZ', <double>[103, 111.5, 98.9, 109.9, 94.9, 110.1, 90.5, 112.5, 95.1, 112.1, 99.1, 111.9, 103, 111.5, 103.5, 110.6, 91, 111.5, 91, 112.7, 103.5, 112.4]),
  buildVectorPath('MCCCCZ', <double>[104.2, 118, 104.199, 110.101, 110.601, 103.698, 118.5, 103.698, 126.399, 103.698, 132.801, 110.101, 132.8, 118, 132.801, 125.899, 126.399, 132.302, 118.5, 132.302, 110.601, 132.302, 104.199, 125.899, 104.2, 118]),
  buildVectorPath('MCCCZ', <double>[104.2, 118, 104.201, 110.103, 110.603, 103.702, 118.5, 103.702, 126.397, 103.702, 132.799, 110.103, 132.8, 118, 126, 112.5, 111, 112.5, 104.2, 118]),
  buildVectorPath('MCCZMLLLZ', <double>[177, 111.5, 181.1, 109.9, 185.1, 110.1, 189.5, 112.5, 184.9, 112.1, 180.9, 111.9, 177, 111.5, 176.5, 110.6, 189, 111.5, 189, 112.7, 176.5, 112.4]),
  buildVectorPath('MCCCCZ', <double>[175.8, 118, 175.801, 110.101, 169.399, 103.698, 161.5, 103.698, 153.601, 103.698, 147.199, 110.101, 147.2, 118, 147.199, 125.899, 153.601, 132.302, 161.5, 132.302, 169.399, 132.302, 175.801, 125.899, 175.8, 118]),
  buildVectorPath('MCCCZ', <double>[175.8, 118, 175.799, 110.103, 169.397, 103.702, 161.5, 103.702, 153.603, 103.702, 147.201, 110.103, 147.2, 118, 154, 112.5, 169, 112.5, 175.8, 118]),
  buildVectorPath('MLLCZ', <double>[112.5, 107, 119.5, 106, 108.5, 125, 106.8, 123, 105.8, 120.5, 105.7, 118]),
  buildVectorPath('MLLCZ', <double>[155.5, 107, 162.5, 106, 151.5, 125, 149.8, 123, 148.8, 120.5, 148.7, 118]),
  buildVectorPath('MC', <double>[132.5, 114, 136, 109.5, 144, 109.5, 147.5, 114]),
];

void _paintaccGunesGozluguYuvarlak(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0xFF8C929A)),
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary).withAlpha(219)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x51FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0xFF8C929A)..strokeWidth = 1.9..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[0], fills[0]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[1], fills[1]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[2], fills[2]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[1], strokes[3]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[3], fills[0]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[4], fills[1]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[5], fills[2]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[4], strokes[3]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[6], fills[4]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[7], fills[4]!);
  canvas.drawPath(_pathsaccGunesGozluguYuvarlak[8], strokes[3]!);
}
