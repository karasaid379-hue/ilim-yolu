/// APK ve AAB (zip) içinden dosya okuma. Yalnız `stored` ve `deflate`;
/// ZIP64 desteklenmez. Bozuk arşiv [FormatException] verir.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const int _endSignature = 0x06054b50;
const int _centralSignature = 0x02014b50;
const int _localSignature = 0x04034b50;

/// Merkezî dizindeki bir girdi.
final class ZipEntry {
  ZipEntry._(this.name, this._method, this._size, this._length, this._offset);

  /// Arşiv içi yol.
  final String name;

  final int _method;
  final int _size;
  final int _length;
  final int _offset;
}

/// Bellekteki bir zip arşivi.
final class ZipReader {
  /// [bytes] arşivinin merkezî dizinini okur.
  factory ZipReader(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    // Sondaki açıklama en çok 65535 bayttır.
    var end = bytes.length - 22;
    final limit = end - 0xFFFF;
    while (end >= 0 &&
        end >= limit &&
        data.getUint32(end, Endian.little) != _endSignature) {
      end--;
    }
    if (end < 0 || end < limit) {
      throw const FormatException('zip: dizin sonu bulunamadı');
    }
    final count = data.getUint16(end + 10, Endian.little);
    var offset = data.getUint32(end + 16, Endian.little);
    if (count == 0xFFFF || offset == 0xFFFFFFFF) {
      throw const FormatException('zip: ZIP64 desteklenmiyor');
    }
    final entries = <ZipEntry>[];
    for (var i = 0; i < count; i++) {
      if (offset + 46 > bytes.length ||
          data.getUint32(offset, Endian.little) != _centralSignature) {
        throw const FormatException('zip: merkezî dizin bozuk');
      }
      int u16(int at) => data.getUint16(offset + at, Endian.little);
      int u32(int at) => data.getUint32(offset + at, Endian.little);
      final nameLength = u16(28);
      if (offset + 46 + nameLength > bytes.length) {
        throw const FormatException('zip: merkezî dizin bozuk');
      }
      entries.add(
        ZipEntry._(
          utf8.decode(
            Uint8List.sublistView(bytes, offset + 46, offset + 46 + nameLength),
            allowMalformed: true,
          ),
          u16(10),
          u32(20),
          u32(24),
          u32(42),
        ),
      );
      offset += 46 + nameLength + u16(30) + u16(32);
    }
    return ZipReader._(bytes, entries);
  }

  ZipReader._(this._bytes, this.entries);

  final Uint8List _bytes;

  /// Arşivdeki girdiler (yinelenen adlar korunur).
  final List<ZipEntry> entries;

  /// [entry] içeriği.
  Uint8List read(ZipEntry entry) {
    final data = ByteData.sublistView(_bytes);
    final header = entry._offset;
    if (header + 30 > _bytes.length ||
        data.getUint32(header, Endian.little) != _localSignature) {
      throw FormatException('zip: ${entry.name} başlığı bozuk');
    }
    final start =
        header +
        30 +
        data.getUint16(header + 26, Endian.little) +
        data.getUint16(header + 28, Endian.little);
    if (start + entry._size > _bytes.length) {
      throw FormatException('zip: ${entry.name} kesik');
    }
    final raw = Uint8List.sublistView(_bytes, start, start + entry._size);
    final content = switch (entry._method) {
      0 => raw,
      8 => Uint8List.fromList(ZLibDecoder(raw: true).convert(raw)),
      _ => throw FormatException('zip: ${entry.name} sıkıştırması tanınmıyor'),
    };
    if (content.length != entry._length) {
      throw FormatException('zip: ${entry.name} boyutu tutmuyor');
    }
    return content;
  }
}
