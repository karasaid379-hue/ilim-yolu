import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/fake_review.dart';
import 'support/stats_support.dart';

void main() {
  test('art arda gün: 6 + boşluk + 1 sayılmaz, 7 ardışık sayılır', () {
    List<LocalDay> days(Iterable<int> numbers) => [
      for (final n in numbers) LocalDay.of(DateTime(2026, 3, n)),
    ];
    expect(BadgeRules.hasConsecutiveDays(days([1, 2, 3, 4, 5, 6, 8])), isFalse);
    expect(BadgeRules.hasConsecutiveDays(days([8, 3, 4, 4, 5, 6, 7])), isFalse);
    expect(
      BadgeRules.hasConsecutiveDays(days([9, 3, 4, 4, 5, 6, 7, 8])),
      isTrue,
    );
    expect(BadgeRules.hasConsecutiveDays(const []), isFalse);
  });

  test('"Bar taştı!" yalnız toplam kapasiteyi aşınca', () {
    final full = statsRound('dolu', items: answers(10, prefix: 'a'));
    expect(full.totalScore, 900);
    expect(ScoreBreakdown.of(full).overflowed, isFalse);
    final over = statsRound(
      'tasan',
      items: [for (var i = 0; i < 10; i++) answer(i, points: 100, bonus: 1)],
    );
    expect(ScoreBreakdown.of(over).overflowed, isTrue);
    final exact = statsRound(
      'tam',
      items: [for (var i = 0; i < 10; i++) answer(i, points: 100)],
    );
    expect(ScoreBreakdown.of(exact).overflowed, isFalse);
  });

  test('genel puana katkı: sayılmayan turda 0', () {
    expect(RoundRules.scoreContribution(statsRound('a')), 900);
    expect(
      RoundRules.scoreContribution(statsRound('b', mode: QuizMode.untimed)),
      0,
    );
    expect(
      RoundRules.scoreContribution(statsRound('c', source: RoundSource.review)),
      0,
    );
  });

  test('"bu soruları tekrar çöz": yalnız o sorular, dolgu yok', () async {
    final bank = ReviewBank([
      for (var i = 0; i < 6; i++) reviewQuestion('q$i'),
    ]);
    final planner = ReviewPlanner(
      bank,
      FakeMistakes(unresolved: ['q3', 'q1', 'q2'], weak: ['ilmihal.namaz']),
      const FixedClock(),
    );
    RoundConfig config(Set<String> only) => RoundConfig(
      topics: TopicSelection.mixed,
      difficulty: Difficulty.mixed,
      requestedCount: 10,
      availableCount: 2,
      timeMode: QuizMode.classic,
      penalty: false,
      level: AgeLevel.yetiskin,
      agePreset: AgePreset.thirteenAndUp,
      source: RoundSource.review,
      onlyQuestionIds: only,
    );

    final loaded = await ReviewRoundQuestionSource(planner)
        .load(config({'q1', 'q2', 'q5'}), profileId: 1);
    expect([for (final q in loaded) q.id], ['q1', 'q2']);
    expect(bank.picks, isEmpty);

    expect(config({'q1', 'q2'}), config({'q2', 'q1'}));
    expect(config({'q1'}).hashCode, config({'q1'}).hashCode);
    expect(config({'q1'}), isNot(config(const {})));
  });
}
