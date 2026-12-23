// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.tisort.erkek_cocuk.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.tisort.erkek_cocuk.svg` çizimi (katman `outfit`).
const PartArt outfitTisortErkekCocukArt = PartArt(
  id: 'outfit.tisort.erkek_cocuk',
  layer: 'outfit',
  zIndex: 40,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitTisortErkekCocuk,
  figures: <String>['figure.erkek_cocuk'],
);

final List<Path> _pathsoutfitTisortErkekCocuk = <Path>[
  buildVectorPath('MCCLCCCCZ', <double>[112.3, 198, 98.9, 203.6, 81.5, 206, 69.7, 215.6, 58.6, 226, 54.7, 247.6, 52.3, 287.6, 227.7, 287.6, 225.3, 247.6, 221.4, 226, 210.3, 215.6, 198.5, 206, 181.1, 203.6, 167.7, 198, 164.5, 207.6, 152.6, 213.2, 140, 213.2, 127.4, 213.2, 115.5, 207.6, 112.3, 198]),
  buildVectorPath('MCCLCCZ', <double>[112.3, 198, 115.5, 207.6, 127.4, 213.2, 140, 213.2, 152.6, 213.2, 164.5, 207.6, 167.7, 198, 172, 199.8, 168.4, 212.4, 154.2, 218.4, 140, 218.4, 125.8, 218.4, 111.6, 212.4, 108, 199.8]),
  buildVectorPath('MCLCCZ', <double>[85.5, 234.8, 83.1, 244.4, 82.3, 263.6, 82.3, 287.6, 52.3, 287.6, 54.7, 247.6, 58.6, 226, 69.7, 215.6, 75.2, 218.8, 83.1, 225.2, 85.5, 234.8]),
  buildVectorPath('MC', <double>[85.5, 235.6, 83.5, 244.4, 82.3, 257.2, 81.9, 278]),
  buildVectorPath('MCLCCZ', <double>[194.5, 234.8, 196.9, 244.4, 197.7, 263.6, 197.7, 287.6, 227.7, 287.6, 225.3, 247.6, 221.4, 226, 210.3, 215.6, 204.8, 218.8, 196.9, 225.2, 194.5, 234.8]),
  buildVectorPath('MC', <double>[194.5, 235.6, 196.5, 244.4, 197.7, 257.2, 198.1, 278]),
];

void _paintoutfitTisortErkekCocuk(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.primary)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x21000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x11000000)),
    null,
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    null,
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x38000000)..strokeWidth = 1.8..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsoutfitTisortErkekCocuk[0], fills[0]!);
  canvas.drawPath(_pathsoutfitTisortErkekCocuk[1], fills[1]!);
  canvas.drawPath(_pathsoutfitTisortErkekCocuk[2], fills[2]!);
  canvas.drawPath(_pathsoutfitTisortErkekCocuk[3], strokes[3]!);
  canvas.drawPath(_pathsoutfitTisortErkekCocuk[4], fills[2]!);
  canvas.drawPath(_pathsoutfitTisortErkekCocuk[5], strokes[3]!);
}
