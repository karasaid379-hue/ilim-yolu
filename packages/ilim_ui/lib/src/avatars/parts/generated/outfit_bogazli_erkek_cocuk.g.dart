// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.bogazli.erkek_cocuk.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.bogazli.erkek_cocuk.svg` çizimi (katman `outfit`).
const PartArt outfitBogazliErkekCocukArt = PartArt(
  id: 'outfit.bogazli.erkek_cocuk',
  layer: 'outfit',
  zIndex: 40,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitBogazliErkekCocuk,
  figures: <String>['figure.erkek_cocuk'],
);

final List<Path> _pathsoutfitBogazliErkekCocuk = <Path>[
  buildVectorPath('MCCLCCZ', <double>[112.3, 198, 98.9, 203.6, 81.5, 206, 69.7, 215.6, 58.6, 226, 54.7, 247.6, 52.3, 287.6, 227.7, 287.6, 225.3, 247.6, 221.4, 226, 210.3, 215.6, 198.5, 206, 181.1, 203.6, 167.7, 198]),
  buildVectorPath('MCLCZ', <double>[116.7, 182.8, 123.4, 188.4, 156.6, 188.4, 163.3, 182.8, 166.1, 201.2, 160.5, 211.6, 119.5, 211.6, 113.9, 201.2]),
  buildVectorPath('MCLCZ', <double>[116.3, 186, 123.4, 192.4, 156.6, 192.4, 163.7, 186, 164.9, 193.2, 156.6, 200.4, 123.4, 200.4, 115.1, 193.2]),
  buildVectorPath('MCCZ', <double>[113.9, 201.2, 119.5, 212, 160.5, 212, 166.1, 201.2, 160.5, 209.6, 119.5, 209.6, 113.9, 201.2]),
  buildVectorPath('MLMLMLMLML', <double>[125, 191.6, 125, 197.2, 132.9, 193.2, 132.9, 198.8, 140, 193.6, 140, 199.2, 147.1, 193.2, 147.1, 198.8, 155, 191.6, 155, 197.2]),
  buildVectorPath('MLMLMLMLML', <double>[108.4, 226.8, 108.4, 287.6, 124.2, 230, 124.2, 287.6, 140, 231.6, 140, 287.6, 155.8, 230, 155.8, 287.6, 171.6, 226.8, 171.6, 287.6]),
  buildVectorPath('MCLCCZ', <double>[85.5, 234.8, 83.1, 244.4, 82.3, 263.6, 82.3, 287.6, 52.3, 287.6, 54.7, 247.6, 58.6, 226, 69.7, 215.6, 75.2, 218.8, 83.1, 225.2, 85.5, 234.8]),
  buildVectorPath('MC', <double>[85.5, 235.6, 83.5, 244.4, 82.3, 257.2, 81.9, 278]),
  buildVectorPath('MCLCCZ', <double>[194.5, 234.8, 196.9, 244.4, 197.7, 263.6, 197.7, 287.6, 227.7, 287.6, 225.3, 247.6, 221.4, 226, 210.3, 215.6, 204.8, 218.8, 196.9, 225.2, 194.5, 234.8]),
  buildVectorPath('MC', <double>[194.5, 235.6, 196.5, 244.4, 197.7, 257.2, 198.1, 278]),
];

void _paintoutfitBogazliErkekCocuk(Canvas canvas, AvatarColors colors) {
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
    (Paint()..style = PaintingStyle.stroke..color = Color(0x16000000)..strokeWidth = 1.3..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x38000000)..strokeWidth = 1.8..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[0], fills[0]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[1], fills[0]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[1], fills[1]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[2], fills[2]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[3], fills[3]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[4], strokes[4]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[5], strokes[5]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[6], fills[6]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[7], strokes[7]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[8], fills[6]!);
  canvas.drawPath(_pathsoutfitBogazliErkekCocuk[9], strokes[7]!);
}
