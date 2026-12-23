/// TrueType `cmap` okuyucu: yazı tipinin kapsadığı kod noktaları.
library;

import 'dart:io';
import 'dart:typed_data';

/// [path] dosyasında glifi olan (0 dışında) kod noktaları. Unicode alt
/// tablolarının biçim 4 ve 12'si okunur.
Set<int> fontCodePoints(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  final tableCount = data.getUint16(4);
  var cmap = -1;
  for (var i = 0; i < tableCount; i++) {
    final record = 12 + i * 16;
    final tag = String.fromCharCodes(bytes, record, record + 4);
    if (tag == 'cmap') cmap = data.getUint32(record + 8);
  }
  if (cmap < 0) throw StateError('cmap yok: $path');

  final result = <int>{};
  final subtables = data.getUint16(cmap + 2);
  for (var i = 0; i < subtables; i++) {
    final platform = data.getUint16(cmap + 4 + i * 8);
    final encoding = data.getUint16(cmap + 6 + i * 8);
    final unicode =
        platform == 0 || (platform == 3 && (encoding == 1 || encoding == 10));
    if (!unicode) continue;
    final table = cmap + data.getUint32(cmap + 8 + i * 8);
    switch (data.getUint16(table)) {
      case 4:
        _format4(data, table, result);
      case 12:
        final groups = data.getUint32(table + 12);
        for (var g = 0; g < groups; g++) {
          final group = table + 16 + g * 12;
          final start = data.getUint32(group);
          final end = data.getUint32(group + 4);
          final glyph = data.getUint32(group + 8);
          for (var c = start; c <= end; c++) {
            if (glyph + (c - start) != 0) result.add(c);
          }
        }
    }
  }
  return result;
}

void _format4(ByteData data, int table, Set<int> result) {
  final segments = data.getUint16(table + 6) ~/ 2;
  final ends = table + 14;
  final starts = ends + segments * 2 + 2;
  final deltas = starts + segments * 2;
  final ranges = deltas + segments * 2;
  for (var s = 0; s < segments; s++) {
    final start = data.getUint16(starts + s * 2);
    final end = data.getUint16(ends + s * 2);
    final delta = data.getUint16(deltas + s * 2);
    final range = data.getUint16(ranges + s * 2);
    for (var c = start; c <= end && c != 0xFFFF; c++) {
      int glyph;
      if (range == 0) {
        glyph = (c + delta) & 0xFFFF;
      } else {
        final at = ranges + s * 2 + range + (c - start) * 2;
        glyph = data.getUint16(at);
        if (glyph != 0) glyph = (glyph + delta) & 0xFFFF;
      }
      if (glyph != 0) result.add(c);
    }
  }
}
