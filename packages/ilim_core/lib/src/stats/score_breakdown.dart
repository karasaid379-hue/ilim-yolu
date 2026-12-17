/// Sonuç satırları ve cevap bazlı puan payı. Yeni puan formülü yoktur; kayıtlı
/// değerler yeniden düzenlenir.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../user/models.dart';

/// Sonuç ekranının satırları: "Doğru cevap puanları" (brüt), "Yanlış cevap
/// cezası", "Seri bonusu", "Toplam".
@immutable
final class ScoreBreakdown {
  /// [round]'un satırları.
  factory ScoreBreakdown.of(FinishedRound round) => ScoreBreakdown._(
    gross: round.rawScore + round.penaltyPoints,
    penalty: round.penaltyPoints,
    bonus: round.streakBonus,
    total: round.totalScore,
    showPenalty: round.penaltyEnabled,
    overflowed: round.totalScore > round.barCapacity,
  );

  const ScoreBreakdown._({
    required this.gross,
    required this.penalty,
    required this.bonus,
    required this.total,
    required this.showPenalty,
    required this.overflowed,
  });

  /// Brüt doğru cevap puanları: `ham puan + ceza`.
  final int gross;

  /// Cezaların toplamı (pozitif büyüklük).
  final int penalty;

  /// Seri bonusu.
  final int bonus;

  /// Toplam: `max(0, brüt − ceza + bonus)`.
  final int total;

  /// Ceza satırı gösterilsin mi (yalnız eksi puan açıkken).
  final bool showPenalty;

  /// "Bar taştı!": yalnız toplam bar kapasitesini aşınca.
  final bool overflowed;

  @override
  bool operator ==(Object other) =>
      other is ScoreBreakdown &&
      other.gross == gross &&
      other.penalty == penalty &&
      other.bonus == bonus &&
      other.total == total &&
      other.showPenalty == showPenalty &&
      other.overflowed == overflowed;

  @override
  int get hashCode =>
      Object.hash(gross, penalty, bonus, total, showPenalty, overflowed);

  @override
  String toString() => 'ScoreBreakdown($gross − $penalty + $bonus = $total)';
}

/// Bir cevabın tur toplamındaki payı: `points + bonus`.
///
/// [RoundAnswerRecord.points] zaten NET değerdir (doğru puanı − soru cezası);
/// ceza burada **ikinci kez çıkarılmaz**.
int answerShare(RoundAnswerRecord answer) => answer.points + answer.bonus;

/// Bir turdan filtreye uyan cevapların puanı: `max(0, Σ answerShare)`.
///
/// [matching] tek bir turun filtreye uyan cevaplarıdır. Turun bütün cevapları
/// verilirse sonuç `totalScore`'a eşittir. Sıfırlama filtre başına yapıldığı
/// için konu tablolarının toplamı genel puanı aşabilir.
int filteredRoundScore(Iterable<RoundAnswerRecord> matching) =>
    math.max(0, matching.fold(0, (sum, answer) => sum + answerShare(answer)));
