/// Koruma denetimleri için Türkçe metin normalleştirme.
///
/// `toLowerCase()` Türkçede yanlıştır (İ/I); burada önce Türkçe kurala göre
/// küçük harfe çevrilir, sonra şapka ve Türkçe harfler ASCII'ye katlanır
/// ("Yaşındayım" → "yasindayim"). Normalleştirilmiş metin yalnız eşleştirme
/// içindir; hiçbir yere yazılmaz.
library;

const Map<String, String> _fold = {
  'ç': 'c',
  'ğ': 'g',
  'ı': 'i',
  'ö': 'o',
  'ş': 's',
  'ü': 'u',
  'â': 'a',
  'î': 'i',
  'û': 'u',
  'ê': 'e',
  'ô': 'o',
};

/// Türkçe kurala göre küçük harf (İ → i, I → ı), diğer harfler Dart'ın
/// küçük harf dönüşümüyle.
String turkishLower(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(switch (char) {
      'İ' => 'i',
      'I' => 'ı',
      _ => char.toLowerCase(),
    });
  }
  // Ayrışık "i̇" (i + U+0307) birleşik İ'nin küçük biçiminden kalabilir.
  return buffer.toString().replaceAll('̇', '');
}

/// Küçük harf + ASCII'ye katlanmış metin.
String foldTurkish(String text) {
  final lower = turkishLower(text);
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_fold[char] ?? char);
  }
  return buffer.toString();
}

/// Katlanmış metnin harf/rakam parçaları (kesme işareti ve noktalama ayırır).
List<String> foldedTokens(String text) =>
    RegExp(r'[a-z0-9]+')
        .allMatches(foldTurkish(text))
        .map((m) => m.group(0)!)
        .toList();
