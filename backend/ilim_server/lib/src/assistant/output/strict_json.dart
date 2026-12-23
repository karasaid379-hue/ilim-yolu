/// Sıkı JSON çözümleme yardımcıları (B5 çıktı kapısından B6-D5'te ayrıldı;
/// davranış değişmeden).
///
/// Sıra: geçerli JSON (tek değer, sonda artık metin yok) → kök nesne →
/// yinelenen anahtar yok. Sonuçlar yalnız neden kodu taşır, metin taşımaz.
library;

import 'dart:convert';

/// Ret nedeni.
enum StrictJsonError {
  /// Geçerli JSON değil ya da sonda artık metin var.
  notJson,

  /// Kök değer nesne değil (dizi, metin, sayı, null).
  notObject,

  /// Aynı anahtar birden çok kez yazılmış.
  duplicateKey,
}

/// Çözümleme sonucu.
sealed class StrictJsonResult {
  const StrictJsonResult();
}

/// Geçerli kök nesne.
final class StrictJsonObject extends StrictJsonResult {
  /// Bir sonuç oluşturur.
  const StrictJsonObject(this.value);

  /// Nesne.
  final Map<String, Object?> value;

  @override
  String toString() => 'StrictJsonObject()';
}

/// Geçersiz metin.
final class StrictJsonFailure extends StrictJsonResult {
  /// Bir sonuç oluşturur.
  const StrictJsonFailure(this.error);

  /// Neden.
  final StrictJsonError error;

  @override
  String toString() => 'StrictJsonFailure(${error.name})';
}

/// [text]'i tek bir JSON nesnesi olarak çözer. Yinelenen anahtar denetimi
/// [hasDuplicateKey] ile yapılır: düz nesne için [hasFlatDuplicateKey], iç
/// içe nesneler için [hasNestedDuplicateKey].
StrictJsonResult decodeStrictJsonObject(
  String text, {
  required bool Function(String text) hasDuplicateKey,
}) {
  final Object? decoded;
  try {
    // jsonDecode tek değer bekler; sonda artık metin FormatException verir.
    decoded = jsonDecode(text);
  } on FormatException {
    return const StrictJsonFailure(StrictJsonError.notJson);
  }
  if (decoded is! Map<String, Object?>) {
    return const StrictJsonFailure(StrictJsonError.notObject);
  }
  if (hasDuplicateKey(text)) {
    return const StrictJsonFailure(StrictJsonError.duplicateKey);
  }
  return StrictJsonObject(decoded);
}

final RegExp _keyToken = RegExp(r'(?<!\\)"((?:[^"\\]|\\.)*)"\s*:');

/// `jsonDecode` yinelenen anahtarda son değeri sessizce alır. Kök nesne
/// iç içe nesne içermediğinde (niyet şeması) anahtar dizgilerini saymak
/// yeter; iç içe nesne varsa doğrulayıcı zaten reddeder.
///
/// Anahtar, kaçışları çözüldükten sonra karşılaştırılır: `"intent"` ile
/// `"\u0069ntent"` aynı anahtardır (kod incelemesi küçük 3).
bool hasFlatDuplicateKey(String text) {
  final seen = <String>{};
  for (final match in _keyToken.allMatches(text)) {
    if (!seen.add(_unescape(match.group(1)!))) return true;
  }
  return false;
}

/// İç içe nesneli JSON'da **her nesnenin kendi içinde** yinelenen anahtar
/// var mı. [text] `jsonDecode` ile çözülebilen (geçerli) JSON olmalıdır.
bool hasNestedDuplicateKey(String text) {
  // Her açık kap için: nesneyse görülen anahtarlar, diziyse null.
  final open = <Set<String>?>[];
  var i = 0;
  while (i < text.length) {
    final char = text[i];
    if (char == '{') {
      open.add(<String>{});
    } else if (char == '[') {
      open.add(null);
    } else if (char == '}' || char == ']') {
      if (open.isNotEmpty) open.removeLast();
    } else if (char == '"') {
      var end = i + 1;
      while (end < text.length && text[end] != '"') {
        end += text[end] == r'\' ? 2 : 1;
      }
      if (end >= text.length) return false;
      var next = end + 1;
      while (next < text.length && text[next].trim().isEmpty) {
        next++;
      }
      final keys = open.isEmpty ? null : open.last;
      if (keys != null && next < text.length && text[next] == ':') {
        if (!keys.add(_unescape(text.substring(i + 1, end)))) return true;
      }
      i = end;
    }
    i++;
  }
  return false;
}

String _unescape(String raw) {
  try {
    return jsonDecode('"$raw"') as String;
  } on FormatException {
    return raw;
  }
}
