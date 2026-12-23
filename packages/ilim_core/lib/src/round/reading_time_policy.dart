/// Okuma evresinin süresi (karar 1 ve 17).
///
/// `clamp(karakter × 100 ms, 3 sn, 20 sn)`. Sayıma soru metni ve bütün
/// şıklar girer; boşluklar sayılmaz. Karakter, Unicode grapheme cluster'dır:
/// Arapça harekeler, birleşik emojiler ve birleştirici işaretler ayrı
/// sayılmaz.
library;

import 'package:characters/characters.dart';
import 'package:meta/meta.dart';

import '../content/question.dart';

/// Okuma süresi politikası.
@immutable
final class ReadingTimePolicy {
  /// Politika. Varsayılanlar: karakter başına 100 ms, en az 3 sn, en çok
  /// 20 sn.
  const ReadingTimePolicy({
    this.msPerChar = defaultMsPerChar,
    this.minMs = defaultMinMs,
    this.maxMs = defaultMaxMs,
  }) : assert(msPerChar >= 0, 'msPerChar negatif olamaz'),
       assert(minMs >= 0 && minMs <= maxMs, 'minMs 0–maxMs arası olmalı');

  /// Varsayılan karakter başına okuma süresi (ms).
  static const int defaultMsPerChar = 100;

  /// Varsayılan en kısa okuma süresi (ms); `motion.readingMin` tokenı.
  static const int defaultMinMs = 3000;

  /// Varsayılan en uzun okuma süresi (ms); `motion.readingMax` tokenı.
  static const int defaultMaxMs = 20000;

  /// Karakter başına okuma süresi (ms).
  final int msPerChar;

  /// En kısa okuma süresi (ms).
  final int minMs;

  /// En uzun okuma süresi (ms). Sesli okuma başlarsa okuma evresi en çok bu
  /// kadar sürer.
  final int maxMs;

  /// En uzun okuma süresi.
  Duration get maxDuration => Duration(milliseconds: maxMs);

  /// [question]'ın soru metni ve bütün şıklarındaki boşluksuz grapheme
  /// sayısı.
  int characterCount(Question question) {
    var count = _count(question.text);
    for (final choice in question.choices) {
      count += _count(choice);
    }
    return count;
  }

  /// [question]'ın okuma süresi.
  Duration durationFor(Question question) {
    final ms = (characterCount(question) * msPerChar).clamp(minMs, maxMs);
    return Duration(milliseconds: ms);
  }

  static int _count(String text) {
    var count = 0;
    for (final grapheme in text.characters) {
      if (grapheme.trim().isNotEmpty) count++;
    }
    return count;
  }

  @override
  bool operator ==(Object other) =>
      other is ReadingTimePolicy &&
      other.msPerChar == msPerChar &&
      other.minMs == minMs &&
      other.maxMs == maxMs;

  @override
  int get hashCode => Object.hash(msPerChar, minMs, maxMs);

  @override
  String toString() =>
      'ReadingTimePolicy($msPerChar ms/karakter, $minMs–$maxMs ms)';
}
