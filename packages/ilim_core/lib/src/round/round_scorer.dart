/// Turun puanlama çekirdeği: bir cevabın sınıflandırılması (doğru, yanlış,
/// süre doldu), puanı, cezası, seri bonusu ve tur özeti.
///
/// İlke 5 ("puan tek yerde"): yarışma motoru (`RoundEngine`) cevapları canlı
/// olarak bu çekirdekten geçirir; Dal 2 sunucusu ve testler aynı cevapları
/// [RoundScorer.replay] ile yeniden oynatır. İkisi aynı kodu kullandığı için
/// aynı girdi aynı özeti verir.
library;

import 'package:meta/meta.dart';

import '../content/question.dart';
import '../scoring/scoring_policy.dart';
import '../user/models.dart';
import 'round_state.dart';
import 'round_summary.dart';

/// Bir sorunun cevabı (puanlanmadan önce).
///
/// [chosenIndex] ya da [answerMs] `null` ise süre dolmuştur. [answerMs]
/// cevap evresinin başından dokunuşa kadar geçen süredir (okuma, ara verme
/// ve donma hariç; tam ms, aşağı yuvarlanmış).
@immutable
final class AnswerInput {
  /// Cevap. [choiceCount] en az 2 olmalı; [correctIndex] ve verilmişse
  /// [chosenIndex] şık aralığında olmalıdır ([RangeError]). [answerMs]
  /// negatif olamaz.
  AnswerInput({
    required this.questionId,
    required this.choiceCount,
    required this.correctIndex,
    this.chosenIndex,
    this.answerMs,
  }) {
    RangeError.checkValueInInterval(choiceCount, 2, 1 << 16, 'choiceCount');
    RangeError.checkValueInInterval(
      correctIndex,
      0,
      choiceCount - 1,
      'correctIndex',
    );
    final chosen = chosenIndex;
    if (chosen != null) {
      RangeError.checkValueInInterval(
        chosen,
        0,
        choiceCount - 1,
        'chosenIndex',
      );
    }
    final ms = answerMs;
    if (ms != null) RangeError.checkNotNegative(ms, 'answerMs');
  }

  /// [question] için cevap; [chosenIndex] `null` ise süre doldu.
  factory AnswerInput.forQuestion(
    Question question, {
    int? chosenIndex,
    int? answerMs,
  }) => AnswerInput(
    questionId: question.id,
    choiceCount: question.choices.length,
    correctIndex: question.answerIndex,
    chosenIndex: chosenIndex,
    answerMs: answerMs,
  );

  /// Soru kimliği.
  final String questionId;

  /// Sorunun şık sayısı (ceza bundan hesaplanır).
  final int choiceCount;

  /// Doğru şık.
  final int correctIndex;

  /// Seçilen şık; süre dolduysa `null`.
  final int? chosenIndex;

  /// Cevap süresi (ms); süre dolduysa `null`.
  final int? answerMs;

  @override
  bool operator ==(Object other) =>
      other is AnswerInput &&
      other.questionId == questionId &&
      other.choiceCount == choiceCount &&
      other.correctIndex == correctIndex &&
      other.chosenIndex == chosenIndex &&
      other.answerMs == answerMs;

  @override
  int get hashCode =>
      Object.hash(questionId, choiceCount, correctIndex, chosenIndex, answerMs);

  @override
  String toString() =>
      'AnswerInput($questionId, şık $chosenIndex/$choiceCount, '
      'doğru $correctIndex, $answerMs ms)';
}

/// [RoundScorer.replay] sonucu: soru sonuçları (sırayla) ve tur özeti.
typedef RoundReplay = ({List<QuestionOutcome> outcomes, RoundSummary summary});

/// Bir turun puanlayıcısı. Cevaplar sırayla [score] ile verilir; seri
/// içeride tutulur. Her tur için yeni bir örnek kurulur.
///
/// Kurallar (K1, K2; `docs/03-puanlama-ve-siralama.md`):
/// - Süreli modda `answerMs > L` (L = `mode.answerSeconds × 1000`) olan
///   cevap süre dolması sayılır; `answerMs == L` oyuncu lehine kabul edilir.
/// - Doğru: [ScoringPolicy.correctPoints] ve seri bonusu.
/// - Yanlış: 0; [penalty] açıksa şık sayısına göre ceza. Seri sıfırlanır.
/// - Süre doldu: 0, ceza yok; seri sıfırlanır.
final class RoundScorer {
  /// Puanlayıcı.
  RoundScorer({
    required this.policy,
    required this.mode,
    required this.penalty,
  });

  /// Puanlama politikası (garanti payı, seri adımı ve tavanı, sürüm).
  final ScoringPolicy policy;

  /// Süre modu (sınır ve süresiz kuralı).
  final QuizMode mode;

  /// Eksi puan açık mı.
  final bool penalty;

  int _streak = 0;
  final List<QuestionOutcome> _outcomes = [];

  /// Şu anki seri (art arda doğru sayısı).
  int get streak => _streak;

  /// Şimdiye kadarki sonuçlar (sırayla).
  List<QuestionOutcome> get outcomes => List.unmodifiable(_outcomes);

  /// Cevap süresi sınırı (ms); süresizde `null`.
  int? get limitMs {
    final seconds = mode.answerSeconds;
    return seconds == null ? null : seconds * Duration.millisecondsPerSecond;
  }

  /// [answerMs] süresindeki cevap kabul edilir mi (`0 ≤ t ≤ L`; süresizde
  /// her zaman).
  bool accepts(int answerMs) {
    final limit = limitMs;
    return limit == null || answerMs <= limit;
  }

  /// [input]'u sınıflandırır, puanlar ve sonuca ekler.
  QuestionOutcome score(AnswerInput input) {
    final chosen = input.chosenIndex;
    final ms = input.answerMs;
    final AnswerResult result;
    if (chosen == null || ms == null || !accepts(ms)) {
      result = AnswerResult.timeout;
    } else if (chosen == input.correctIndex) {
      result = AnswerResult.correct;
    } else {
      result = AnswerResult.wrong;
    }

    var points = 0;
    var deduction = 0;
    var bonus = 0;
    switch (result) {
      case AnswerResult.correct:
        _streak++;
        points = policy.correctPoints(ms!, mode: mode);
        bonus = policy.streakBonus(_streak);
      case AnswerResult.wrong:
        _streak = 0;
        if (penalty) deduction = policy.penaltyFor(input.choiceCount);
      case AnswerResult.timeout:
        _streak = 0;
    }
    final timedOut = result == AnswerResult.timeout;
    final outcome = QuestionOutcome(
      questionId: input.questionId,
      result: result,
      chosenIndex: timedOut ? null : chosen,
      answerMs: timedOut ? null : ms,
      points: points,
      penalty: deduction,
      bonus: bonus,
      streakAfter: _streak,
    );
    _outcomes.add(outcome);
    return outcome;
  }

  /// Şimdiye kadarki sonuçların özeti. Kapasite [questionCount] × 100'dür.
  RoundSummary summary({required int questionCount, bool wasPaused = false}) =>
      RoundSummary.fromOutcomes(
        _outcomes,
        questionCount: questionCount,
        wasPaused: wasPaused,
      );

  /// Kaydedilmiş cevapları baştan puanlar (Dal 2 sunucusu ve testler).
  ///
  /// [questionCount] verilmezse cevap sayısıdır; cevap sayısından az
  /// olamaz ([RangeError]). Sonuç, aynı cevaplarla motorun ürettiğiyle
  /// aynıdır.
  static RoundReplay replay(
    List<AnswerInput> answers,
    ScoringPolicy policy, {
    required QuizMode mode,
    required bool penalty,
    int? questionCount,
    bool wasPaused = false,
  }) {
    final count = questionCount ?? answers.length;
    RangeError.checkValueInInterval(
      count,
      answers.length,
      1 << 16,
      'questionCount',
    );
    final scorer = RoundScorer(policy: policy, mode: mode, penalty: penalty);
    answers.forEach(scorer.score);
    return (
      outcomes: scorer.outcomes,
      summary: scorer.summary(questionCount: count, wasPaused: wasPaused),
    );
  }
}
