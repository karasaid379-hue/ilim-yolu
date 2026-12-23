/// Ortanca süre; tek tanım (tur özeti ve "En hızlı" aynısını kullanır).
library;

/// [values]'un ortancası; boşsa `null`. Çift sayıda değerde ortadaki iki
/// değerin ortalaması aşağı yuvarlanır. Girdi değiştirilmez.
int? medianMs(Iterable<int> values) {
  final sorted = values.toList()..sort();
  if (sorted.isEmpty) return null;
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid]
      : (sorted[mid - 1] + sorted[mid]) ~/ 2;
}
