/// Turun özeti (K5 ve karar 11, 16).
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../scoring/score_bar_geometry.dart';
import 'round_state.dart';

/// Bir turun puan özeti. Sonuçlardan ([RoundSummary.fromOutcomes]) türetilir;
/// tur sürerken de canlıdır.
///
/// - `rawScore = Σ doğru puanı − Σ ceza` (eksi olabilir);
/// - `penaltyPoints = Σ ceza` (bilgi amaçlı; toplama ayrıca girmez);
/// - `streakBonus = Σ bonus`;
/// - `totalScore = max(0, rawScore + streakBonus)`;
/// - `overflow = max(0, totalScore − barCapacity)`.
///
/// Toplam ve yıldızlar [ScoreBarGeometry] ile hesaplanır (tek kaynak).
@immutable
final class RoundSummary {
  /// Özet. Alanlar birbirleriyle tutarlı olmalıdır; olağan yol
  /// [RoundSummary.fromOutcomes]'tır.
  const RoundSummary({
    required this.rawScore,
    required this.streakBonus,
    required this.penaltyPoints,
    required this.totalScore,
    required this.barCapacity,
    required this.questionCount,
    required this.overflow,
    required this.correctCount,
    required this.wrongCount,
    required this.timeoutCount,
    required this.longestStreak,
    required this.stars,
    required this.averageResponseMs,
    required this.medianCorrectMs,
    required this.wasPaused,
  });

  /// [outcomes]'tan özet. Kapasite [questionCount] × 100'dür.
  factory RoundSummary.fromOutcomes(
    List<QuestionOutcome> outcomes, {
    required int questionCount,
    bool wasPaused = false,
  }) {
    var correctPoints = 0;
    var penalties = 0;
    var bonus = 0;
    var correct = 0;
    var wrong = 0;
    var timeout = 0;
    var longest = 0;
    var answeredMsSum = 0;
    var answered = 0;
    final correctMs = <int>[];
    for (final o in outcomes) {
      correctPoints += o.points;
      penalties += o.penalty;
      bonus += o.bonus;
      longest = math.max(longest, o.streakAfter);
      switch (o.result) {
        case AnswerResult.correct:
          correct++;
        case AnswerResult.wrong:
          wrong++;
        case AnswerResult.timeout:
          timeout++;
      }
      final ms = o.answerMs;
      if (ms != null && o.result != AnswerResult.timeout) {
        answeredMsSum += ms;
        answered++;
        if (o.result == AnswerResult.correct) correctMs.add(ms);
      }
    }
    final raw = correctPoints - penalties;
    final bar = ScoreBarGeometry.forQuestions(
      rawScore: raw,
      streakBonus: bonus,
      questionCount: questionCount,
    );
    return RoundSummary(
      rawScore: raw,
      streakBonus: bonus,
      penaltyPoints: penalties,
      totalScore: bar.total,
      barCapacity: bar.capacity,
      questionCount: questionCount,
      overflow: math.max(0, bar.total - bar.capacity),
      correctCount: correct,
      wrongCount: wrong,
      timeoutCount: timeout,
      longestStreak: longest,
      stars: bar.stars,
      averageResponseMs: answered == 0 ? null : answeredMsSum ~/ answered,
      medianCorrectMs: _median(correctMs),
      wasPaused: wasPaused,
    );
  }

  static int? _median(List<int> values) {
    if (values.isEmpty) return null;
    final sorted = [...values]..sort();
    final mid = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[mid]
        : (sorted[mid - 1] + sorted[mid]) ~/ 2;
  }

  /// Ham puan: doğru puanları eksi cezalar (eksi olabilir).
  final int rawScore;

  /// Seri bonuslarının toplamı.
  final int streakBonus;

  /// Cezaların toplamı (pozitif; ham puandan zaten çıkmıştır).
  final int penaltyPoints;

  /// Toplam: `max(0, ham + bonus)`. Tur sırasında ekrandaki sayı budur.
  final int totalScore;

  /// Bar kapasitesi: soru sayısı × 100. Ekranda "en yüksek puan" olarak
  /// gösterilmez.
  final int barCapacity;

  /// Turdaki soru sayısı (kayıtta `question_count`). Kapasiteden geri
  /// türetilmez: kapasite kuralı değişse de soru sayısı doğru kalır.
  final int questionCount;

  /// Kapasiteyi aşan puan (taşma).
  final int overflow;

  /// Doğru sayısı.
  final int correctCount;

  /// Yanlış sayısı.
  final int wrongCount;

  /// Süre dolan soru sayısı.
  final int timeoutCount;

  /// En uzun seri.
  final int longestStreak;

  /// Yıldız (0–3): toplam / kapasite %30, %60, %80.
  final int stars;

  /// Doğru ve yanlış cevapların ortalama süresi (ms, aşağı yuvarlanır);
  /// cevap yoksa `null`. Süre dolanlar girmez.
  final int? averageResponseMs;

  /// Doğru cevapların ortanca süresi (ms); doğru yoksa `null`.
  final int? medianCorrectMs;

  /// Turda ara verildi mi ("Devam Et" ekranı görüldü). Yalnız donma
  /// (`inactive`) işaret koymaz.
  final bool wasPaused;

  @override
  bool operator ==(Object other) =>
      other is RoundSummary &&
      other.rawScore == rawScore &&
      other.streakBonus == streakBonus &&
      other.penaltyPoints == penaltyPoints &&
      other.totalScore == totalScore &&
      other.barCapacity == barCapacity &&
      other.questionCount == questionCount &&
      other.overflow == overflow &&
      other.correctCount == correctCount &&
      other.wrongCount == wrongCount &&
      other.timeoutCount == timeoutCount &&
      other.longestStreak == longestStreak &&
      other.stars == stars &&
      other.averageResponseMs == averageResponseMs &&
      other.medianCorrectMs == medianCorrectMs &&
      other.wasPaused == wasPaused;

  @override
  int get hashCode => Object.hash(
    rawScore,
    streakBonus,
    penaltyPoints,
    totalScore,
    barCapacity,
    questionCount,
    overflow,
    correctCount,
    wrongCount,
    timeoutCount,
    longestStreak,
    stars,
    averageResponseMs,
    medianCorrectMs,
    wasPaused,
  );

  @override
  String toString() =>
      'RoundSummary(ham $rawScore, bonus $streakBonus, ceza $penaltyPoints, '
      'toplam $totalScore/$barCapacity, $questionCount soru, taşma $overflow, '
      '$correctCount doğru, $wrongCount yanlış, $timeoutCount boş, '
      'seri $longestStreak, $stars yıldız, ort. $averageResponseMs ms, '
      'ortanca $medianCorrectMs ms${wasPaused ? ', ara verildi' : ''})';
}
