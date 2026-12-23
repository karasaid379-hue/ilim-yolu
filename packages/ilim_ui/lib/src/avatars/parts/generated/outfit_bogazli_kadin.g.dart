// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.bogazli.kadin.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.bogazli.kadin.svg` çizimi (katman `outfit`).
const PartArt outfitBogazliKadinArt = PartArt(
  id: 'outfit.bogazli.kadin',
  layer: 'outfit',
  zIndex: 40,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitBogazliKadin,
  figures: <String>['figure.kadin'],
);

final List<Path> _pathsoutfitBogazliKadin = <Path>[
  buildVectorPath('MCCLCCZ', <double>[110.3, 201, 95.8, 208, 77.1, 211, 64.4, 223, 52.5, 236, 48.2, 263, 45.7, 313, 234.3, 313, 231.8, 263, 227.6, 236, 215.6, 223, 202.9, 211, 184.2, 208, 169.8, 201]),
  buildVectorPath('MCLCZ', <double>[114.9, 182, 122.2, 189, 157.8, 189, 165.1, 182, 168.1, 205, 162.1, 218, 117.9, 218, 112, 205]),
  buildVectorPath('MCLCZ', <double>[114.5, 186, 122.2, 194, 157.8, 194, 165.5, 186, 166.8, 195, 157.8, 204, 122.2, 204, 113.2, 195]),
  buildVectorPath('MCCZ', <double>[112, 205, 117.9, 218.5, 162.1, 218.5, 168.1, 205, 162.1, 215.5, 117.9, 215.5, 112, 205]),
  buildVectorPath('MLMLMLMLML', <double>[123.8, 193, 123.8, 200, 132.3, 195, 132.3, 202, 140, 195.5, 140, 202.5, 147.7, 195, 147.7, 202, 156.2, 193, 156.2, 200]),
  buildVectorPath('MLMLMLMLML', <double>[106, 237, 106, 313, 123, 241, 123, 313, 140, 243, 140, 313, 157, 241, 157, 313, 174, 237, 174, 313]),
  buildVectorPath('MCLCCZ', <double>[81.3, 247, 78.8, 259, 78, 283, 78, 313, 45.7, 313, 48.2, 263, 52.5, 236, 64.4, 223, 70.3, 227, 78.8, 235, 81.3, 247]),
  buildVectorPath('MC', <double>[81.3, 248, 79.2, 259, 78, 275, 77.5, 301]),
  buildVectorPath('MCLCCZ', <double>[198.7, 247, 201.2, 259, 202, 283, 202, 313, 234.3, 313, 231.8, 263, 227.5, 236, 215.6, 223, 209.7, 227, 201.2, 235, 198.7, 247]),
  buildVectorPath('MC', <double>[198.7, 248, 200.8, 259, 202, 275, 202.5, 301]),
];

void _paintoutfitBogazliKadin(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x1EFFFFFF)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x19000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x42000000)),
    null,
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x11000000)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x26000000)..strokeWidth = 1.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    (Paint()..style = PaintingStyle.stroke..color = Color(0x16000000)..strokeWidth = 1.4..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x38000000)..strokeWidth = 1.9..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsoutfitBogazliKadin[0], fills[0]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[1], fills[0]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[1], fills[1]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[2], fills[2]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[3], fills[3]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[4], strokes[4]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[5], strokes[5]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[6], fills[6]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[7], strokes[7]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[8], fills[6]!);
  canvas.drawPath(_pathsoutfitBogazliKadin[9], strokes[7]!);
}
