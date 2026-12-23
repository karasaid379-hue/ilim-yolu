// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.gozluk.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.gozluk.svg` çizimi (katman `accessory.face`).
const PartArt accGozlukArt = PartArt(
  id: 'acc.gozluk',
  layer: 'accessory.face',
  zIndex: 75,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintaccGozluk,
);

final List<Path> _pathsaccGozluk = <Path>[
  buildVectorPath('MCCCCZ', <double>[134, 114.5, 134, 123, 127, 129.8, 118.5, 129.8, 110, 129.8, 103, 123, 103, 114.5, 103, 106, 109.5, 101.8, 118.5, 101.8, 127.5, 101.8, 134, 106, 134, 114.5]),
  buildVectorPath('ML', <double>[103, 111.5, 96.5, 109.5]),
  buildVectorPath('MCCCCZ', <double>[146, 114.5, 146, 123, 153, 129.8, 161.5, 129.8, 170, 129.8, 177, 123, 177, 114.5, 177, 106, 170.5, 101.8, 161.5, 101.8, 152.5, 101.8, 146, 106, 146, 114.5]),
  buildVectorPath('ML', <double>[177, 111.5, 183.5, 109.5]),
  buildVectorPath('MC', <double>[134, 112.5, 137, 109.8, 143, 109.8, 146, 112.5]),
  buildVectorPath('MCCZ', <double>[107, 111, 108.6, 106.8, 112.6, 104.8, 117, 103.5, 111.4, 103.2, 107.4, 105.2, 107, 111]),
  buildVectorPath('MCCZ', <double>[173, 111, 171.4, 106.8, 167.4, 104.8, 163, 103.5, 168.6, 103.2, 172.6, 105.2, 173, 111]),
];

void _paintaccGozluk(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x7FFFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.detail)..strokeWidth = 1.9..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsaccGozluk[0], strokes[0]!);
  canvas.drawPath(_pathsaccGozluk[1], strokes[0]!);
  canvas.drawPath(_pathsaccGozluk[2], strokes[0]!);
  canvas.drawPath(_pathsaccGozluk[3], strokes[0]!);
  canvas.drawPath(_pathsaccGozluk[4], strokes[0]!);
  canvas.drawPath(_pathsaccGozluk[5], fills[1]!);
  canvas.drawPath(_pathsaccGozluk[6], fills[1]!);
}
