/// Çok benzer soru ölçüsü (yöntem ve eşik: ADR 0028).
library;

import 'package:ilim_core/ilim_core.dart';

/// Aynı doğru cevaba sahip iki sorunun "çok benzer" sayıldığı en küçük oran.
const double similarityThreshold = 0.70;

final RegExp _digits = RegExp(r'\p{Nd}+', unicode: true);

/// Bir sorunun karşılaştırma imzası.
final class QuestionSignature {
  /// [text] soru metni, [answer] doğru şık.
  QuestionSignature(String text, String answer)
    : answer = normalizeForSearch(answer),
      numbers = ([
        for (final match in _digits.allMatches(text)) match[0]!,
      ]..sort()).join(' '),
      _grams = _trigrams(normalizeForSearch(text));

  /// Karşılaştırma biçimindeki doğru cevap.
  final String answer;

  /// Metindeki sayılar.
  final String numbers;

  final Map<String, int> _grams;

  // Sözcük başına üçlü harf dizileri: sözcük sırası sonucu değiştirmez, ek
  // farkı küçük fark sayılır.
  static Map<String, int> _trigrams(String normalized) {
    final grams = <String, int>{};
    for (final word in normalized.split(' ')) {
      if (word.isEmpty) continue;
      final padded = ' $word ';
      for (var i = 0; i + 3 <= padded.length; i++) {
        grams.update(
          padded.substring(i, i + 3),
          (n) => n + 1,
          ifAbsent: () => 1,
        );
      }
    }
    return grams;
  }

  /// Metinlerin Dice benzerliği (0–1).
  double textSimilarity(QuestionSignature other) {
    var mine = 0;
    var theirs = 0;
    var common = 0;
    for (final MapEntry(:key, :value) in _grams.entries) {
      mine += value;
      final match = other._grams[key] ?? 0;
      common += value < match ? value : match;
    }
    for (final value in other._grams.values) {
      theirs += value;
    }
    return mine + theirs == 0 ? 0 : 2 * common / (mine + theirs);
  }

  /// Aynı sayılar ve eşiği aşan metin benzerliği, ama farklı doğru cevap.
  bool isSimilarWithOtherAnswer(QuestionSignature other) =>
      numbers == other.numbers &&
      answer != other.answer &&
      textSimilarity(other) >= similarityThreshold;

  /// Aynı sayılar, aynı doğru cevap ve eşiği aşan metin benzerliği.
  bool isNearDuplicateOf(QuestionSignature other) =>
      numbers == other.numbers &&
      answer == other.answer &&
      textSimilarity(other) >= similarityThreshold;
}
