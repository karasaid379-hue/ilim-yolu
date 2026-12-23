// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.atki.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.atki.svg` çizimi (katman `accessory.neck`).
const PartArt accAtkiArt = PartArt(
  id: 'acc.atki',
  layer: 'accessory.neck',
  zIndex: 45,
  anchor: PartAnchor.neck,
  covers: <String>[],
  paint: _paintaccAtki,
);

final List<Path> _pathsaccAtki = <Path>[
  buildVectorPath('MCCLCZ', <double>[150, 214, 162, 214, 172, 218, 175, 226, 180, 246, 181, 268, 178, 292, 146, 292, 150, 268, 149, 244, 142, 226]),
  buildVectorPath('MLMLML', <double>[138, 240, 184, 236, 139, 262, 184, 258, 140, 284, 184, 280]),
  buildVectorPath('MLML', <double>[138, 247, 184, 243, 139, 269, 184, 265]),
  buildVectorPath('MCCZ', <double>[156, 222, 160.4, 238.2, 162.4, 258.2, 163, 284, 165.6, 257.8, 163.6, 237.8, 156, 222]),
  buildVectorPath('MCCCCCZ', <double>[106, 182, 98, 188, 95, 197, 98, 206, 108, 220, 124, 226, 142, 226, 160, 226, 175, 220, 183, 207, 186, 197, 182, 188, 174, 182, 160, 190, 120, 190, 106, 182]),
  buildVectorPath('MLML', <double>[112, 178, 104, 224, 168, 178, 178, 224]),
  buildVectorPath('MLML', <double>[120, 180, 114, 228, 160, 180, 168, 228]),
  buildVectorPath('MCCZMCCZ', <double>[101, 196, 116, 211.8, 158, 213.8, 181, 197, 158, 210.2, 116, 208.2, 101, 196, 104, 210, 119.9, 221.8, 151.9, 223.8, 172, 215, 152.1, 220.2, 120.1, 218.2, 104, 210]),
  buildVectorPath('MCCCCZ', <double>[136, 210, 142, 205, 154, 205, 160, 210, 164, 216, 163, 226, 158, 230, 152, 234, 142, 234, 137, 230, 133, 225, 132, 216, 136, 210]),
  buildVectorPath('MCCZMCCZ', <double>[139, 212, 141.7, 218.1, 141.7, 225.1, 140, 230, 144.3, 224.9, 144.3, 217.9, 139, 212, 155, 210, 155.7, 215.9, 155.7, 222.9, 154, 230, 158.3, 223.1, 158.3, 216.1, 155, 210]),
];

void _paintaccAtki(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    (Paint()..style = PaintingStyle.fill..color = colors.of(AvatarColorSlot.secondary)),
    null,
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x11000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x28000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x16000000)),
    (Paint()..style = PaintingStyle.fill..color = Color(0x33000000)),
  ];
  final List<Paint?> strokes = <Paint?>[
    null,
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.accent).withAlpha(242)..strokeWidth = 7..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.primary).withAlpha(178)..strokeWidth = 2.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
    null,
    null,
    null,
  ];
  canvas.drawPath(_pathsaccAtki[0], fills[0]!);
  canvas.save();
  canvas.clipPath(_pathsaccAtki[0]);
  canvas.drawPath(_pathsaccAtki[1], strokes[1]!);
  canvas.drawPath(_pathsaccAtki[2], strokes[2]!);
  canvas.restore();
  canvas.drawPath(_pathsaccAtki[0], fills[3]!);
  canvas.drawPath(_pathsaccAtki[3], fills[4]!);
  canvas.drawPath(_pathsaccAtki[4], fills[0]!);
  canvas.save();
  canvas.clipPath(_pathsaccAtki[4]);
  canvas.drawPath(_pathsaccAtki[5], strokes[1]!);
  canvas.drawPath(_pathsaccAtki[6], strokes[2]!);
  canvas.restore();
  canvas.drawPath(_pathsaccAtki[7], fills[4]!);
  canvas.drawPath(_pathsaccAtki[8], fills[0]!);
  canvas.drawPath(_pathsaccAtki[8], fills[5]!);
  canvas.drawPath(_pathsaccAtki[9], fills[6]!);
}
