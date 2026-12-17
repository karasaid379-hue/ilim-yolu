import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/finished_round_support.dart';
import 'support/scoring_vectors.dart';
import 'support/stats_support.dart';

/// Ortak vektör örneğini (A, B, C) [RoundScorer] ile oynatıp kayda çevirir;
/// cezalı oynatmada yanlışlar ceza alır.
FinishedRound _replay(Map<String, Object?> example, {required bool penalty}) {
  final steps = (example['steps']! as List<Object?>)
      .cast<Map<String, Object?>>();
  final replay = RoundScorer.replay(
    [
      for (final (i, step) in steps.indexed)
        AnswerInput(
          questionId: 'kukla-$i',
          choiceCount: 4,
          correctIndex: 0,
          chosenIndex: switch (step['result']) {
            'correct' => 0,
            'wrong' => 1,
            _ => null,
          },
          answerMs: step['result'] == 'timeout'
              ? null
              : (step['ms'] as int? ?? 1000),
        ),
    ],
    ScoringPolicy(guaranteePercent: example['c']! as int),
    mode: QuizMode.classic,
    penalty: penalty,
  );
  final summary = replay.summary;
  return directRound(
    penaltyEnabled: penalty,
    rawScore: summary.rawScore,
    streakBonus: summary.streakBonus,
    totalScore: summary.totalScore,
    penaltyPoints: summary.penaltyPoints,
    answers: [
      for (final (i, o) in replay.outcomes.indexed)
        answer(
          i,
          correct: o.result == AnswerResult.correct,
          // Kayıttaki değer net katkıdır (`round_controller`).
          points: o.points - o.penalty,
          bonus: o.bonus,
        ),
    ],
  );
}

void main() {
  test('727 − 33 + 21 = 715', () {
    final breakdown = ScoreBreakdown.of(
      directRound(
        rawScore: 694,
        streakBonus: 21,
        totalScore: 715,
        penaltyPoints: 33,
        penaltyEnabled: true,
      ),
    );
    expect(breakdown.gross, 727);
    expect(breakdown.penalty, 33);
    expect(breakdown.bonus, 21);
    expect(breakdown.total, 715);
    expect(breakdown.showPenalty, isTrue);
    expect(breakdown.toString(), 'ScoreBreakdown(727 − 33 + 21 = 715)');
  });

  test('eksi puan kapalıyken ceza satırı gösterilmez; eşitlik', () {
    final round = directRound(penaltyEnabled: false, penaltyPoints: 0);
    expect(ScoreBreakdown.of(round).showPenalty, isFalse);
    expect(ScoreBreakdown.of(round), ScoreBreakdown.of(round));
    expect(
      ScoreBreakdown.of(round).hashCode,
      ScoreBreakdown.of(round).hashCode,
    );
  });

  group('answerShare ve filteredRoundScore', () {
    for (final example in vectorList('examples')) {
      for (final penalty in [false, true]) {
        test('${example['name']}, eksi puan $penalty: filtresiz toplam = '
            'totalScore', () {
          final round = _replay(example, penalty: penalty);
          expect(filteredRoundScore(round.answers), round.totalScore);
          final breakdown = ScoreBreakdown.of(round);
          expect(
            breakdown.gross - breakdown.penalty + breakdown.bonus,
            breakdown.total,
          );
          if (penalty && example['name'] == 'A') {
            expect(round.penaltyPoints, 33);
          }
        });
      }
    }

    test('ceza ikinci kez çıkarılmaz: points zaten net', () {
      expect(answerShare(answer(0, correct: false, points: -33)), -33);
      expect(answerShare(answer(1, points: 91, bonus: 3)), 94);
    });

    test('ham −40 + bonus 15 → 0', () {
      expect(
        filteredRoundScore([
          answer(0, correct: false, points: -40),
          answer(1, points: 0, bonus: 15),
        ]),
        0,
      );
      expect(filteredRoundScore(const []), 0);
    });
  });
}
