/// Yerel uygunsuz sözcük süzgeci (B5 görev 8; ADR 0024 §2 adım 5).
///
/// Liste `assets/guard/uygunsuz-tr.txt` dosyasındadır (aksansız yazım).
/// Metin hiçbir ikinci tarafa gönderilmez. Eşleşme katlanmış metnin tam
/// parçasıyla (ya da `*` ile işaretli kökle) yapılır; sözcük içinde alt dizi
/// aranmaz, böylece "şık" ya da dinî terimler yanlışlıkla yakalanmaz.
library;

import 'dart:io';

import 'turkish_text.dart';

/// Uygunsuz sözcük süzgeci.
final class InappropriateFilter {
  /// Satırlardan oluşturur (`#` yorum, boş satır yok sayılır).
  factory InappropriateFilter.fromLines(Iterable<String> lines) {
    final exact = <String>{};
    final prefixes = <String>[];
    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      if (!RegExp(r'^[a-z0-9]+\*?$').hasMatch(line)) {
        throw const FormatException(
          'uygunsuz listesinde aksanlı ya da bozuk satır',
        );
      }
      if (line.endsWith('*')) {
        prefixes.add(line.substring(0, line.length - 1));
      } else {
        exact.add(line);
      }
    }
    return InappropriateFilter._(
      Set.unmodifiable(exact),
      List.unmodifiable(prefixes),
    );
  }

  /// Dosyadan yükler.
  factory InappropriateFilter.load(File file) =>
      InappropriateFilter.fromLines(file.readAsLinesSync());

  const InappropriateFilter._(this._exact, this._prefixes);

  final Set<String> _exact;
  final List<String> _prefixes;

  /// Listedeki girdi sayısı.
  int get size => _exact.length + _prefixes.length;

  /// Metinde uygunsuz sözcük var mı.
  bool matches(String text) {
    for (final token in foldedTokens(text)) {
      if (_exact.contains(token)) return true;
      for (final prefix in _prefixes) {
        if (token.startsWith(prefix)) return true;
      }
    }
    return false;
  }
}
