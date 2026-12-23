// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/outfit/outfit.bogazli.kiz.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/outfit/outfit.bogazli.kiz.svg` çizimi (katman `outfit`).
const PartArt outfitBogazliKizArt = PartArt(
  id: 'outfit.bogazli.kiz',
  layer: 'outfit',
  zIndex: 40,
  anchor: PartAnchor.body,
  covers: <String>[],
  paint: _paintoutfitBogazliKiz,
  figures: <String>['figure.kiz'],
);

final List<Path> _pathsoutfitBogazliKiz = <Path>[
  buildVectorPath('MCCLCCZ', <double>[115.5, 198.6, 103.6, 204.2, 88.2, 206.6, 77.7, 216.2, 67.9, 226.6, 64.4, 248.2, 62.3, 288.2, 217.7, 288.2, 215.6, 248.2, 212.1, 226.6, 202.3, 216.2, 191.8, 206.6, 176.4, 204.2, 164.5, 198.6]),
  buildVectorPath('MCLCZ', <double>[119.3, 183.4, 125.3, 189, 154.7, 189, 160.7, 183.4, 163.1, 201.8, 158.2, 212.2, 121.8, 212.2, 116.9, 201.8]),
  buildVectorPath('MCLCZ', <double>[119, 186.6, 125.3, 193, 154.7, 193, 161, 186.6, 162.1, 193.8, 154.7, 201, 125.3, 201, 118, 193.8]),
  buildVectorPath('MCCZ', <double>[116.9, 201.8, 121.8, 212.6, 158.2, 212.6, 163.1, 201.8, 158.2, 210.2, 121.8, 210.2, 116.9, 201.8]),
  buildVectorPath('MLMLMLMLML', <double>[126.7, 192.2, 126.7, 197.8, 133.7, 193.8, 133.7, 199.4, 140, 194.2, 140, 199.8, 146.3, 193.8, 146.3, 199.4, 153.3, 192.2, 153.3, 197.8]),
  buildVectorPath('MLMLMLMLML', <double>[112, 227.4, 112, 288.2, 126, 230.6, 126, 288.2, 140, 232.2, 140, 288.2, 154, 230.6, 154, 288.2, 168, 227.4, 168, 288.2]),
  buildVectorPath('MCLCCZ', <double>[91.7, 235.4, 89.6, 245, 88.9, 264.2, 88.9, 288.2, 62.3, 288.2, 64.4, 248.2, 67.9, 226.6, 77.7, 216.2, 82.6, 219.4, 89.6, 225.8, 91.7, 235.4]),
  buildVectorPath('MC', <double>[91.7, 236.2, 90, 245, 88.9, 257.8, 88.6, 278.6]),
  buildVectorPath('MCLCCZ', <double>[188.3, 235.4, 190.4, 245, 191.1, 264.2, 191.1, 288.2, 217.7, 288.2, 215.6, 248.2, 212.1, 226.6, 202.3, 216.2, 197.4, 219.4, 190.4, 225.8, 188.3, 235.4]),
  buildVectorPath('MC', <double>[188.3, 236.2, 190, 245, 191.1, 257.8, 191.4, 278.6]),
];

void _paintoutfitBogazliKiz(Canvas canvas, AvatarColors colors) {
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
    (Paint()..style = PaintingStyle.stroke..color = Color(0x26000000)..strokeWidth = 1.1..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    (Paint()..style = PaintingStyle.stroke..color = Color(0x16000000)..strokeWidth = 1.3..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    (Paint()..style = PaintingStyle.stroke..color = Color(0x38000000)..strokeWidth = 1.7..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
  ];
  canvas.drawPath(_pathsoutfitBogazliKiz[0], fills[0]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[1], fills[0]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[1], fills[1]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[2], fills[2]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[3], fills[3]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[4], strokes[4]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[5], strokes[5]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[6], fills[6]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[7], strokes[7]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[8], fills[6]!);
  canvas.drawPath(_pathsoutfitBogazliKiz[9], strokes[7]!);
}
