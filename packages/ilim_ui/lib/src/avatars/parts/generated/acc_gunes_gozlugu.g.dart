// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.gunes_gozlugu.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.gunes_gozlugu.svg` çizimi (katman `accessory.face`).
const PartArt accGunesGozluguArt = PartArt(
  id: 'acc.gunes_gozlugu',
  layer: 'accessory.face',
  zIndex: 75,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintaccGunesGozlugu,
);

final List<Path> _pathsaccGunesGozlugu = <Path>[
  buildVectorPath('MCCZMLLLZ', <double>[103, 107.5, 98.9, 105.2, 94.9, 105.4, 90.5, 108.5, 95.1, 108.8, 99.1, 108.6, 103, 107.5, 103.5, 105.9, 91, 106.9, 91, 109.3, 103.5, 109.1]),
  buildVectorPath('MLCCCCZ', <double>[105, 103.5, 129.5, 103.5, 134, 103.5, 136, 106, 135.6, 110, 134.8, 121, 130, 131, 118.5, 131, 107.5, 131, 102, 122, 101.2, 110, 101, 106, 102, 103.5, 105, 103.5]),
  buildVectorPath('MLCCCCZ', <double>[106.5, 106.5, 129, 106.5, 132, 106.5, 133, 108, 132.7, 110.5, 131.8, 120, 127.5, 128, 118.5, 128, 109.5, 128, 105, 120.5, 104.2, 110.5, 104, 108, 104.5, 106.5, 106.5, 106.5]),
  buildVectorPath('MCCZMLLLZ', <double>[177, 107.5, 181.1, 105.2, 185.1, 105.4, 189.5, 108.5, 184.9, 108.8, 180.9, 108.6, 177, 107.5, 176.5, 105.9, 189, 106.9, 189, 109.3, 176.5, 109.1]),
  buildVectorPath('MLCCCCZ', <double>[175, 103.5, 150.5, 103.5, 146, 103.5, 144, 106, 144.4, 110, 145.2, 121, 150, 131, 161.5, 131, 172.5, 131, 178, 122, 178.8, 110, 179, 106, 178, 103.5, 175, 103.5]),
  buildVectorPath('MLCCCCZ', <double>[173.5, 106.5, 151, 106.5, 148, 106.5, 147, 108, 147.3, 110.5, 148.2, 120, 152.5, 128, 161.5, 128, 170.5, 128, 175, 120.5, 175.8, 110.5, 176, 108, 175.5, 106.5, 173.5, 106.5]),
  buildVectorPath('MLLCCZ', <double>[110, 108.5, 117, 108.5, 108.5, 121, 107, 118, 106.3, 114.5, 106.2, 111.5, 106.2, 109.5, 107.5, 108.5, 110, 108.5]),
  buildVectorPath('MLLCZ', <double>[153, 108.5, 160, 108.5, 151.5, 121.5, 150, 119.5, 149, 116.5, 148.6, 113]),
  buildVectorPath('MC', <double>[134, 109, 137, 106, 143, 106, 146, 109]),
];

void _paintaccGunesGozlugu(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = Color(0xFF29262D)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFFFFFFF)..shader = Gradient.linear(Offset(104, 106.5), Offset(104, 128), <Color>[Color(0xFF2B2730), Color(0xFF5A4A48)], <double>[0, 1], TileMode.clamp)),
    (Paint()..style = PaintingStyle.fill..color = Color(0xFFFFFFFF)..shader = Gradient.linear(Offset(176, 106.5), Offset(176, 128), <Color>[Color(0xFF2B2730), Color(0xFF5A4A48)], <double>[0, 1], TileMode.clamp)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x42FFFFFF)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0xFF29262D)..strokeWidth = 3.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsaccGunesGozlugu[0], fills[0]!);
  canvas.drawPath(_pathsaccGunesGozlugu[1], fills[0]!);
  canvas.drawPath(_pathsaccGunesGozlugu[2], fills[1]!);
  canvas.drawPath(_pathsaccGunesGozlugu[3], fills[0]!);
  canvas.drawPath(_pathsaccGunesGozlugu[4], fills[0]!);
  canvas.drawPath(_pathsaccGunesGozlugu[5], fills[2]!);
  canvas.drawPath(_pathsaccGunesGozlugu[6], fills[3]!);
  canvas.drawPath(_pathsaccGunesGozlugu[7], fills[3]!);
  canvas.drawPath(_pathsaccGunesGozlugu[8], strokes[4]!);
}
