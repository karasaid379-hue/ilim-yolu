import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/font_cmap.dart';

/// Gömülü yazı tiplerinin karakter kapsamı: Türkçe harfler temanın yazı
/// tiplerinde, Arapça harfler ve harekeler Amiri yedeğinde.
void main() {
  const fonts = 'assets/fonts';
  final latin = Directory(fonts)
      .listSync(recursive: true)
      .whereType<File>()
      .map((f) => f.path.replaceAll(r'\', '/'))
      .where((p) => p.endsWith('.ttf') && !p.contains('/Amiri/'))
      .toList();
  final amiri = [
    '$fonts/Amiri/Amiri-Regular.ttf',
    '$fonts/Amiri/Amiri-Bold.ttf',
  ];

  const turkish =
      'ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZabcçdefgğhıijklmnoöprsştuüvyz'
      'QWXqwxÂÎÛâîû0123456789';
  const punctuation = '.,;:!?\'"()-+=/%…–—’‘“”«»×';

  String hex(int c) => 'U+${c.toRadixString(16).toUpperCase().padLeft(4, '0')}';

  List<String> missing(Set<int> have, Iterable<int> wanted) => [
    for (final c in wanted)
      if (!have.contains(c)) hex(c),
  ];

  test('yazı tipi dosyaları bulundu', () {
    expect(latin, hasLength(greaterThan(15)));
  });

  for (final path in latin) {
    test('Türkçe harfler ve noktalama: ${path.split('/').last}', () {
      final have = fontCodePoints(path);
      expect(missing(have, '$turkish$punctuation'.runes), isEmpty);
    });
  }

  for (final path in amiri) {
    test('Arapça harf, hareke ve işaretler: ${path.split('/').last}', () {
      final wanted = <int>[
        // Harfler (hemzeli biçimler dahil) ve uzatma.
        for (var c = 0x0621; c <= 0x063A; c++) c,
        for (var c = 0x0640; c <= 0x064A; c++) c,
        // Harekeler: tenvin, üstün, ötre, esre, şedde, cezm, med, hemze.
        for (var c = 0x064B; c <= 0x0655; c++) c,
        0x0670, 0x0671,
        // Rakamlar ve noktalama.
        for (var c = 0x0660; c <= 0x0669; c++) c,
        0x060C, 0x061B, 0x061F,
        // Vakıf işaretleri, süslü ayraçlar ve kalıp bitişikleri (ADR 0028).
        for (var c = 0x06D6; c <= 0x06DC; c++) c,
        0xFD3E, 0xFD3F, 0xFDF2, 0xFDFA,
      ];
      expect(missing(fontCodePoints(path), wanted), isEmpty);
    });
  }

  test(
    'content/ altındaki her karakter temanın yazı tipinde ya da Amiri\'de',
    () {
      final used = <int>{};
      final files = Directory('../../content')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.yaml'));
      for (final file in files) {
        used.addAll(file.readAsStringSync().runes.where((c) => c > 0x20));
      }
      expect(used, isNotEmpty);
      final fallback = fontCodePoints(amiri.first);
      for (final path in latin) {
        final have = fontCodePoints(path)..addAll(fallback);
        // U+FEFF (bayt sırası işareti) çizilmez.
        expect(
          missing(have, used.where((c) => c != 0xFEFF)),
          isEmpty,
          reason: path,
        );
      }
    },
  );
}
