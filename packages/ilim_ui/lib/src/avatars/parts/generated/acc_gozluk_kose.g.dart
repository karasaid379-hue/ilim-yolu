// GENERATED CODE - DO NOT MODIFY BY HAND.
// Kaynak: design/assets/avatar-parts/acc/acc.gozluk_kose.svg (tools/svg_kod --mode parts ile üretildi).
// ignore_for_file: type=lint
// dart format off

import 'dart:typed_data';
import 'dart:ui';

import '../avatar_colors.dart';
import '../part_art.dart';
import '../../vector_art.dart';

/// `design/assets/avatar-parts/acc/acc.gozluk_kose.svg` çizimi (katman `accessory.face`).
const PartArt accGozlukKoseArt = PartArt(
  id: 'acc.gozluk_kose',
  layer: 'accessory.face',
  zIndex: 75,
  anchor: PartAnchor.faceCenter,
  covers: <String>[],
  paint: _paintaccGozlukKose,
);

final List<Path> _pathsaccGozlukKose = <Path>[
  buildVectorPath('MLCLCCLCZ', <double>[107.5, 102.5, 129, 102.5, 132.5, 102.5, 134.5, 105, 134.3, 108.5, 133.5, 118, 132.8, 125.5, 127.5, 129, 118.5, 129, 109.5, 129, 103.7, 125.5, 103, 118, 102.2, 108.5, 102, 105, 104, 102.5, 107.5, 102.5]),
  buildVectorPath('ML', <double>[102.5, 109, 92.5, 107.5]),
  buildVectorPath('MLCLCCLCZ', <double>[172.5, 102.5, 151, 102.5, 147.5, 102.5, 145.5, 105, 145.7, 108.5, 146.5, 118, 147.2, 125.5, 152.5, 129, 161.5, 129, 170.5, 129, 176.3, 125.5, 177, 118, 177.8, 108.5, 178, 105, 176, 102.5, 172.5, 102.5]),
  buildVectorPath('ML', <double>[177.5, 109, 187.5, 107.5]),
  buildVectorPath('MC', <double>[134, 112.5, 137, 109.8, 143, 109.8, 146, 112.5]),
  buildVectorPath('MCCZ', <double>[106.5, 112, 106.8, 108.6, 108.8, 106.1, 112, 105, 107.2, 104.9, 105.2, 107.4, 106.5, 112]),
  buildVectorPath('MCCZ', <double>[173.5, 112, 173.2, 108.6, 171.2, 106.1, 168, 105, 172.8, 104.9, 174.8, 107.4, 173.5, 112]),
];

void _paintaccGozlukKose(Canvas canvas, AvatarColors colors) {
  final List<Paint?> fills = <Paint?>[
    null,
    (Paint()..style = PaintingStyle.fill..color = Color(0x72FFFFFF)),
  ];
  final List<Paint?> strokes = <Paint?>[
    (Paint()..style = PaintingStyle.stroke..color = colors.of(AvatarColorSlot.detail)..strokeWidth = 2.7..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeMiterLimit = 4),
    null,
  ];
  canvas.drawPath(_pathsaccGozlukKose[0], strokes[0]!);
  canvas.drawPath(_pathsaccGozlukKose[1], strokes[0]!);
  canvas.drawPath(_pathsaccGozlukKose[2], strokes[0]!);
  canvas.drawPath(_pathsaccGozlukKose[3], strokes[0]!);
  canvas.drawPath(_pathsaccGozlukKose[4], strokes[0]!);
  canvas.drawPath(_pathsaccGozlukKose[5], fills[1]!);
  canvas.drawPath(_pathsaccGozlukKose[6], fills[1]!);
}
