import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/stats_support.dart';

void main() {
  test('sabitler', () {
    expect(RoundRules.fastestQuestionCount, 10);
    expect(RoundRules.fastestMinCorrect, 8);
    expect(RoundRules.fastestMinFilteredCorrect, 2);
    expect(RoundRules.untimedBadgeMinQuestions, 10);
  });

  test('tekrar turu olağan değildir ve genel puana girmez', () {
    final review = statsRound('a', source: RoundSource.review);
    expect(RoundRules.isRegular(review), isFalse);
    expect(RoundRules.countsTowardScore(review), isFalse);
    expect(RoundRules.isSpeedStandard(review), isFalse);
  });

  test('genel puan: klasik ve rahat girer, süresiz girmez', () {
    for (final (mode, counts) in [
      (QuizMode.classic, true),
      (QuizMode.relaxed, true),
      (QuizMode.untimed, false),
    ]) {
      final round = statsRound('a', mode: mode);
      expect(RoundRules.countsTowardScore(round), counts, reason: mode.name);
      expect(RoundRules.isRegular(round), isTrue);
    }
  });

  test('hız standardı: 10 soru, klasik, ara verilmemiş', () {
    expect(RoundRules.isSpeedStandard(statsRound('a')), isTrue);
    for (final other in [
      statsRound('a', items: answers(9)),
      statsRound('a', items: answers(15)),
      statsRound('a', mode: QuizMode.relaxed),
      statsRound('a', paused: true),
      // Şema v4 öncesi kayıt: ara bilgisi güvenilir değil.
      statsRound('a', guaranteePercent: null),
    ]) {
      expect(RoundRules.isSpeedStandard(other), isFalse);
    }
  });

  test('En hızlı adayı en az 8 doğru ister', () {
    final seven = statsRound('a', items: answers(7, wrong: 3));
    final eight = statsRound('a', items: answers(8, wrong: 2));
    expect(RoundRules.qualifiesForFastest(seven), isFalse);
    expect(RoundRules.qualifiesForFastest(eight), isTrue);
  });

  test('süresiz standart tur: en az 10 soru, tekrar değil', () {
    bool standard(int count, {RoundSource source = RoundSource.standard}) =>
        RoundRules.isStandardUntimed(
          statsRound(
            'a',
            mode: QuizMode.untimed,
            source: source,
            items: answers(count),
          ),
        );
    expect(standard(9), isFalse);
    expect(standard(10), isTrue);
    expect(standard(20), isTrue);
    expect(standard(10, source: RoundSource.review), isFalse);
    expect(RoundRules.isStandardUntimed(statsRound('a')), isFalse);
  });
}
