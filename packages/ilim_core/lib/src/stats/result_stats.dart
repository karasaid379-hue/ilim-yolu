/// Sonuç ekranının tur istatistikleri ve puan açılışı. Yeni puan formülü
/// yoktur; kayıtlı değerler sayılır ve ara değerleri verilir.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../round/round_state.dart';
import '../scoring/score_bar_geometry.dart';
import '../user/models.dart';
import 'answer_order.dart';
import 'score_breakdown.dart';

/// Bir sorunun cevap süresi ve sonucu.
typedef AnswerTime = ({AnswerResult result, int ms});

/// Bir sorunun puanı: net puan (doğru puanı − soru cezası, eksi olabilir) ve
/// seri bonusu. Satır payı `points + bonus` ([answerShare]).
typedef AnswerScore = ({int points, int bonus});

/// Bir turun sonuç istatistikleri.
@immutable
final class ResultStats {
  /// [round]'un istatistikleri. Süre dolması: doğru olmayan ve şık
  /// seçilmemiş cevap.
  factory ResultStats.of(FinishedRound round) {
    final times = [
      for (final answer in answersInOrder(round))
        (
          result: answer.correct
              ? AnswerResult.correct
              : answer.choice == null
              ? AnswerResult.timeout
              : AnswerResult.wrong,
          ms: answer.answerMs,
        ),
    ];
    final scores = [
      for (final answer in answersInOrder(round))
        (points: answer.points, bonus: answer.bonus),
    ];
    final limit = round.mode.answerSeconds;
    return ResultStats._(
      correct: round.correctCount,
      wrong: round.wrongCount,
      late: round.lateCount,
      bestStreak: round.bestStreak,
      averageMs: round.averageResponseMs,
      questionCount: round.questionCount,
      stars: ScoreBarGeometry(
        rawScore: round.rawScore,
        streakBonus: round.streakBonus,
        capacity: round.barCapacity,
      ).stars,
      answerTimes: List.unmodifiable(times),
      answerScores: List.unmodifiable(scores),
      timeScaleMs: limit != null
          ? limit * 1000
          : times.fold(1, (max, a) => math.max(max, a.ms)),
    );
  }

  const ResultStats._({
    required this.correct,
    required this.wrong,
    required this.late,
    required this.bestStreak,
    required this.averageMs,
    required this.questionCount,
    required this.stars,
    required this.answerTimes,
    required this.answerScores,
    required this.timeScaleMs,
  });

  /// Doğru, yanlış ve süresi dolan soru sayısı.
  final int correct, wrong, late;

  /// En uzun seri.
  final int bestStreak;

  /// Ortalama cevap süresi (ms); bilinmiyorsa `null`.
  final int? averageMs;

  /// Soru sayısı.
  final int questionCount;

  /// Yıldız (0–3).
  final int stars;

  /// Soru sırasıyla cevap süreleri.
  final List<AnswerTime> answerTimes;

  /// Soru sırasıyla net puan ve seri bonusu; [answerTimes] ile aynı sırada.
  final List<AnswerScore> answerScores;

  /// Süre grafiğinin tam boyu (ms): süreli modda süre sınırı, süresizde en
  /// uzun cevap.
  final int timeScaleMs;
}

/// Puan açılışının bir anı: brüt sayım, ceza, bonus, toplam.
@immutable
final class ScoreReveal {
  /// [breakdown]'ın [gross] ve [penalty] ilerlemesindeki (0–1) hâli;
  /// [bonusLanded] ise seri bonusu toplama girmiştir. İkisi de 1 ve bonus
  /// inmişken değerler [breakdown] ile aynıdır.
  factory ScoreReveal.at(
    ScoreBreakdown breakdown, {
    required double gross,
    required double penalty,
    required bool bonusLanded,
  }) {
    final shownGross = (breakdown.gross * gross.clamp(0, 1)).round();
    final shownPenalty = (breakdown.penalty * penalty.clamp(0, 1)).round();
    final shownBonus = bonusLanded ? breakdown.bonus : 0;
    return ScoreReveal._(
      gross: shownGross,
      penalty: shownPenalty,
      bonus: shownBonus,
      raw: shownGross - shownPenalty,
    );
  }

  const ScoreReveal._({
    required this.gross,
    required this.penalty,
    required this.bonus,
    required this.raw,
  });

  /// Gösterilen brüt puan, ceza ve bonus.
  final int gross, penalty, bonus;

  /// Ham puan: brüt − ceza (eksi olabilir).
  final int raw;

  /// Toplam: `max(0, ham + bonus)`.
  int get total => math.max(0, raw + bonus);
}
