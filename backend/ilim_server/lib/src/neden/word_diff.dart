/// Sözcük düzeyinde fark (B5 görev 47).
///
/// Elle yazılmış en uzun ortak alt dizi (LCS) farkıdır; dış paket
/// (`diff_match_patch` vb.) kullanılmaz. Metinler kısa olduğu için
/// (açıklama ≤ 400, sade ≤ 240 karakter) O(n·m) tablo yeterlidir.
///
/// Belirteçler sözcükler ve aradaki boşluk/noktalama parçalarıdır;
/// belirteçlerin birleşimi özgün metni birebir verir.
library;

/// Fark parçasının türü.
enum DiffKind {
  /// İki metinde de aynı.
  equal,

  /// Yalnız eski metinde (silindi).
  delete,

  /// Yalnız yeni metinde (eklendi).
  insert,
}

/// Fark parçası.
final class DiffPart {
  /// Bir parça oluşturur.
  const DiffPart(this.kind, this.text);

  /// Tür.
  final DiffKind kind;

  /// Metin.
  final String text;

  @override
  bool operator ==(Object other) =>
      other is DiffPart && other.kind == kind && other.text == text;

  @override
  int get hashCode => Object.hash(kind, text);

  @override
  String toString() => '${kind.name}(${text.replaceAll('\n', r'\n')})';
}

final RegExp _token = RegExp(
  r"[\p{L}\p{M}\p{N}]+(?:['’][\p{L}\p{M}\p{N}]+)*|\s+|[^\p{L}\p{M}\p{N}\s]",
  unicode: true,
);

/// Metni belirteçlere böler; birleşimleri metni birebir verir.
List<String> tokenize(String text) => [
  for (final m in _token.allMatches(text)) m.group(0)!,
];

/// [before] ile [after] arasındaki sözcük farkı. Ardışık aynı türdeki
/// parçalar birleştirilir.
List<DiffPart> wordDiff(String before, String after) {
  final a = tokenize(before);
  final b = tokenize(after);
  final n = a.length;
  final m = b.length;
  // lcs[i][j]: a[i..] ile b[j..] arasındaki en uzun ortak alt dizi.
  final lcs = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      lcs[i][j] = a[i] == b[j]
          ? lcs[i + 1][j + 1] + 1
          : (lcs[i + 1][j] >= lcs[i][j + 1] ? lcs[i + 1][j] : lcs[i][j + 1]);
    }
  }

  final parts = <DiffPart>[];
  void push(DiffKind kind, String text) {
    if (parts.isNotEmpty && parts.last.kind == kind) {
      parts[parts.length - 1] = DiffPart(kind, parts.last.text + text);
    } else {
      parts.add(DiffPart(kind, text));
    }
  }

  var i = 0;
  var j = 0;
  while (i < n && j < m) {
    if (a[i] == b[j]) {
      push(DiffKind.equal, a[i]);
      i++;
      j++;
    } else if (lcs[i + 1][j] >= lcs[i][j + 1]) {
      push(DiffKind.delete, a[i]);
      i++;
    } else {
      push(DiffKind.insert, b[j]);
      j++;
    }
  }
  while (i < n) {
    push(DiffKind.delete, a[i++]);
  }
  while (j < m) {
    push(DiffKind.insert, b[j++]);
  }
  return parts;
}
