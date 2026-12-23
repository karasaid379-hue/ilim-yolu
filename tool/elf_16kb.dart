// 16 KB sayfa boyu için ELF denetimi (A7; NDK gerektirmez).
//
//   dart tool/elf_16kb.dart <klasör>
//       Klasördeki bütün .so dosyalarını (ABI = üst klasör adı) denetler.
//       64 bit: her LOAD segmenti hizası >= 2^14, dosya ve bellek adresi 16 KB
//       kipinde uyumlu, RELRO sonu yazılabilir veriyle aynı sayfayı paylaşmaz.
//       32 bit yalnız raporlanır. ABI klasörleri aynı kütüphane kümesini ve
//       Flutter motorunu (libflutter.so, libapp.so) taşımalıdır.
//       ELF sınıfı ve e_machine ABI klasörüne uymalıdır.
//   dart tool/elf_16kb.dart --ornek <hizali|hizasiz|relro|32bit|x86_64> <dosya>
//       Öz test için sahte ELF yazar (tool/test/16kb_kontrol_test.sh).
//
// Çıkış: 0 uyumlu, 1 ihlal, 64 kullanım.
import 'dart:io';
import 'dart:typed_data';

const int _page = 0x4000;
const int _ptLoad = 1;
const int _ptRelro = 0x6474e552;
const int _writable = 2;

/// ABI klasörünün beklediği ELF sınıfı (64 bit mi) ve e_machine.
const Map<String, ({bool is64, int machine})> _abis = {
  'arm64-v8a': (is64: true, machine: 183),
  'x86_64': (is64: true, machine: 62),
  'armeabi-v7a': (is64: false, machine: 40),
};

typedef _Segment = ({
  int type,
  int flags,
  int offset,
  int vaddr,
  int memsz,
  int align,
});

({bool is64, int machine, List<_Segment> segments}) _parse(Uint8List bytes) {
  if (bytes.length < 52 ||
      bytes[0] != 0x7f ||
      bytes[1] != 0x45 ||
      bytes[2] != 0x4c ||
      bytes[3] != 0x46) {
    throw const FormatException('ELF değil');
  }
  if (bytes[4] != 1 && bytes[4] != 2) {
    throw FormatException('ELF sınıfı geçersiz (${bytes[4]})');
  }
  final is64 = bytes[4] == 2;
  if (is64 && bytes.length < 64) {
    throw const FormatException('dosya kısa (ELF başlığı eksik)');
  }
  if (bytes[5] != 1) throw const FormatException('little-endian değil');
  final data = ByteData.sublistView(bytes);
  int u16(int at) => data.getUint16(at, Endian.little);
  int u32(int at) => data.getUint32(at, Endian.little);
  int word(int at) => is64 ? data.getUint64(at, Endian.little) : u32(at);
  final table = word(is64 ? 32 : 28);
  final size = u16(is64 ? 54 : 42);
  final count = u16(is64 ? 56 : 44);
  if (count == 0 ||
      size < (is64 ? 56 : 32) ||
      table < 0 ||
      table > bytes.length ||
      size * count > bytes.length - table) {
    throw const FormatException('program başlığı tablosu bozuk');
  }
  return (
    is64: is64,
    machine: u16(18),
    segments: [
      for (var i = 0; i < count; i++)
        () {
          final at = table + i * size;
          return (
            type: u32(at),
            flags: u32(at + (is64 ? 4 : 24)),
            offset: word(at + (is64 ? 8 : 4)),
            vaddr: word(at + (is64 ? 16 : 8)),
            memsz: word(at + (is64 ? 40 : 20)),
            align: word(at + (is64 ? 48 : 28)),
          );
        }(),
    ],
  );
}

/// 16 KB sorunları; boşsa uyumlu.
List<String> _problems(List<_Segment> segments) {
  final loads = [
    for (final s in segments)
      if (s.type == _ptLoad) s,
  ];
  final problems = <String>[if (loads.isEmpty) 'LOAD segmenti yok'];
  for (final load in loads) {
    if (load.align < _page) {
      problems.add('LOAD hizası 0x${load.align.toRadixString(16)} < 0x4000');
    } else if ((load.vaddr - load.offset) % _page != 0) {
      problems.add('LOAD adresi dosya konumuyla 16 KB uyumsuz');
    }
  }
  for (final relro in segments) {
    if (relro.type != _ptRelro) continue;
    final end = relro.vaddr + relro.memsz;
    final boundary = (end + _page - 1) ~/ _page * _page;
    // [end, boundary) salt okunur yapılır; orada yazılabilir veri olmamalı.
    final overlaps = loads.any(
      (l) =>
          l.flags & _writable != 0 &&
          l.vaddr < boundary &&
          l.vaddr + l.memsz > end,
    );
    if (overlaps) {
      problems.add(
        'RELRO sonu (0x${end.toRadixString(16)}) 16 KB sınırında değil ve '
        'sayfada yazılabilir veri var',
      );
    }
  }
  return problems;
}

Uint8List _sample(String kind) {
  final is64 = kind != '32bit';
  final align = kind == 'hizasiz' || kind == '32bit' ? 0x1000 : _page;
  // Kod, ardından RELRO'yu taşıyan yazılabilir segment.
  final segments = <_Segment>[
    (type: _ptLoad, flags: 5, offset: 0, vaddr: 0, memsz: 0x1000, align: align),
    (
      type: _ptLoad,
      flags: 6,
      offset: 0x1000,
      vaddr: 0x1000 + align,
      memsz: kind == 'relro' ? 0x2000 : 0x100,
      align: align,
    ),
    (
      type: _ptRelro,
      flags: 4,
      offset: 0x1000,
      vaddr: 0x1000 + align,
      memsz: 0x100,
      align: 1,
    ),
  ];
  final header = is64 ? 64 : 52;
  final size = is64 ? 56 : 32;
  final bytes = Uint8List(header + size * segments.length);
  final data = ByteData.sublistView(bytes);
  bytes.setAll(0, [0x7f, 0x45, 0x4c, 0x46, if (is64) 2 else 1, 1, 1]);
  void word(int at, int value) => is64
      ? data.setUint64(at, value, Endian.little)
      : data.setUint32(at, value, Endian.little);
  word(is64 ? 32 : 28, header);
  data
    ..setUint16(18, kind == 'x86_64' ? 62 : (is64 ? 183 : 40), Endian.little)
    ..setUint16(is64 ? 54 : 42, size, Endian.little)
    ..setUint16(is64 ? 56 : 44, segments.length, Endian.little);
  for (final (i, s) in segments.indexed) {
    final at = header + i * size;
    data
      ..setUint32(at, s.type, Endian.little)
      ..setUint32(at + (is64 ? 4 : 24), s.flags, Endian.little);
    word(at + (is64 ? 8 : 4), s.offset);
    word(at + (is64 ? 16 : 8), s.vaddr);
    word(at + (is64 ? 40 : 20), s.memsz);
    word(at + (is64 ? 48 : 28), s.align);
  }
  return bytes;
}

void main(List<String> args) {
  if (args.length == 3 && args[0] == '--ornek') {
    File(args[2]).writeAsBytesSync(_sample(args[1]));
    return;
  }
  if (args.length != 1 || !Directory(args.single).existsSync()) {
    stderr.writeln('kullanım: elf_16kb.dart <klasör>');
    exitCode = 64;
    return;
  }
  final libraries = [
    for (final entry in Directory(args.single).listSync(recursive: true))
      if (entry is File && entry.path.endsWith('.so')) entry,
  ]..sort((a, b) => a.path.compareTo(b.path));
  if (libraries.isEmpty) {
    stdout.writeln('HATA: hiç .so dosyası yok');
    exitCode = 1;
    return;
  }
  final abis = <String, Set<String>>{};
  var failed = false;
  for (final file in libraries) {
    final parts = file.path.replaceAll(r'\', '/').split('/');
    final abi = parts[parts.length - 2];
    final name = parts.last;
    abis.putIfAbsent(abi, () => {}).add(name);
    try {
      final elf = _parse(file.readAsBytesSync());
      final problems = _problems(elf.segments);
      final aligns = {
        for (final s in elf.segments)
          if (s.type == _ptLoad) '0x${s.align.toRadixString(16)}',
      }.join(',');
      final verdict = problems.isEmpty
          ? 'uyumlu'
          : elf.is64
          ? 'HATA: ${problems.join('; ')}'
          : 'rapor (32 bit): ${problems.join('; ')}';
      stdout.writeln('  $abi/$name LOAD=$aligns $verdict');
      if (problems.isNotEmpty && elf.is64) failed = true;
      final expected = _abis[abi];
      if (expected == null) {
        stdout.writeln('  $abi/$name HATA: tanınmayan ABI klasörü');
        failed = true;
      } else if (expected.is64 != elf.is64 || expected.machine != elf.machine) {
        stdout.writeln(
          '  $abi/$name HATA: ELF ${elf.is64 ? 64 : 32} bit, e_machine '
          '${elf.machine}; ABI ${expected.is64 ? 64 : 32} bit, e_machine '
          '${expected.machine} ister',
        );
        failed = true;
      }
    } on FormatException catch (e) {
      stdout.writeln('  $abi/$name HATA: ${e.message}');
      failed = true;
    }
  }
  final all = {for (final names in abis.values) ...names};
  for (final MapEntry(key: abi, value: names) in abis.entries) {
    final missing = {'libflutter.so', 'libapp.so', ...all}.difference(names);
    if (missing.isNotEmpty) {
      stdout.writeln(
        'HATA: yarım ABI klasörü $abi; eksik: ${(missing.toList()..sort()).join(', ')}',
      );
      failed = true;
    }
  }
  stdout.writeln(
    failed
        ? '16 KB ELF denetimi: BAŞARISIZ'
        : '16 KB ELF denetimi: ${libraries.length} kütüphane, ABI: ${(abis.keys.toList()..sort()).join(', ')}',
  );
  if (failed) exitCode = 1;
}
