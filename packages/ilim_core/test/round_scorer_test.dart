/// Puanlama çekirdeği ([RoundScorer]) ve yeniden oynatma (ilke 5: puan tek
/// yerde). Motor ile yeniden oynatma aynı cevaplarla aynı özeti üretmelidir;
/// Dal 2 sunucusu puanı bu yolla yeniden hesaplar.
library;

import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/round_harness.dart';
import 'support/scoring_vectors.dart';

AnswerInput _input(
  int index, {
  int? chosen,
  int? ms,
  int choices = 4,
  int correct = 0,
}) => AnswerInput(
  questionId: 'kukla-$index',
  choiceCount: choices,
  correctIndex: correct,
  chosenIndex: chosen,
  answerMs: ms,
);

/// Motorun sonuçlarından, sunucuya giden yükteki gibi cevap listesi.
List<AnswerInput> _inputsFrom(RoundEngine engine) => [
  for (final (i, o) in engine.outcomes.indexed)
    AnswerInput.forQuestion(
      engine.questions[i],
      chosenIndex: o.chosenIndex,
      answerMs: o.answerMs,
    ),
];

void main() {
  group('RoundScorer.score: sınıflandırma (K2)', () {
    final policy = ScoringPolicy(guaranteePercent: 60);

    test('t = L kabul (oyuncu lehine), t = L + 1 süre doldu, ceza yok', () {
      final scorer = RoundScorer(
        policy: policy,
        mode: QuizMode.classic,
        penalty: true,
      );
      expect(scorer.limitMs, 10000);
      expect(scorer.accepts(10000), isTrue);
      expect(scorer.accepts(10001), isFalse);

      final onTime = scorer.score(_input(0, chosen: 0, ms: 10000));
      expect(onTime.result, AnswerResult.correct);
      expect(onTime.points, 60);

      final late = scorer.score(_input(1, chosen: 1, ms: 10001));
      expect(late.result, AnswerResult.timeout);
      expect(late.penalty, 0, reason: 'süre dolması ceza almaz');
      expect(late.chosenIndex, isNull, reason: 'geç dokunuş reddedilir');
      expect(late.answerMs, isNull);
      expect(late.streakAfter, 0);
    });

    test('rahat modda tam 20000 ms kabul, 20001 süre doldu', () {
      final scorer = RoundScorer(
        policy: policy,
        mode: QuizMode.relaxed,
        penalty: false,
      );
      expect(scorer.score(_input(0, chosen: 0, ms: 20000)).points, 60);
      expect(
        scorer.score(_input(1, chosen: 0, ms: 20001)).result,
        AnswerResult.timeout,
      );
    });

    test('süresizde sınır yok: 30 sn doğru 100', () {
      final scorer = RoundScorer(
        policy: policy,
        mode: QuizMode.untimed,
        penalty: false,
      );
      expect(scorer.limitMs, isNull);
      expect(scorer.accepts(1 << 30), isTrue);
      expect(scorer.score(_input(0, chosen: 0, ms: 30000)).points, 100);
    });

    test('şık yoksa ya da süre yoksa süre doldu', () {
      final scorer = RoundScorer(
        policy: policy,
        mode: QuizMode.classic,
        penalty: true,
      );
      expect(scorer.score(_input(0)).result, AnswerResult.timeout);
      expect(scorer.score(_input(1, ms: 500)).result, AnswerResult.timeout);
      expect(scorer.score(_input(2, chosen: 0)).result, AnswerResult.timeout);
    });

    test('ceza şık sayısına göre: 4 şık 33, 3 şık 50, 2 şık 0; kapalıyken '
        '0', () {
      RoundScorer make({required bool penalty}) =>
          RoundScorer(policy: policy, mode: QuizMode.classic, penalty: penalty);
      final on = make(penalty: true);
      expect(on.score(_input(0, chosen: 1, ms: 500)).penalty, 33);
      expect(on.score(_input(1, chosen: 1, ms: 500, choices: 3)).penalty, 50);
      expect(on.score(_input(2, chosen: 1, ms: 500, choices: 2)).penalty, 0);
      final off = make(penalty: false);
      expect(off.score(_input(0, chosen: 1, ms: 500)).penalty, 0);
    });

    test('seri ve bonus: 3 × min(k − 1, 5); yanlış sıfırlar', () {
      final scorer = RoundScorer(
        policy: policy,
        mode: QuizMode.classic,
        penalty: false,
      );
      final bonuses = [
        for (var k = 0; k < 8; k++)
          scorer.score(_input(k, chosen: 0, ms: 500)).bonus,
      ];
      expect(bonuses, [0, 3, 6, 9, 12, 15, 15, 15]);
      expect(scorer.streak, 8);
      scorer.score(_input(8, chosen: 2, ms: 500));
      expect(scorer.streak, 0);
      expect(scorer.score(_input(9, chosen: 0, ms: 500)).bonus, 0);
    });

    test('girdi doğrulaması: şık aralığı, negatif süre', () {
      expect(() => _input(0, chosen: 4), throwsRangeError);
      expect(() => _input(0, chosen: -1), throwsRangeError);
      expect(() => _input(0, correct: 4), throwsRangeError);
      expect(() => _input(0, choices: 1), throwsRangeError);
      expect(() => _input(0, chosen: 0, ms: -1), throwsRangeError);
    });
  });

  group('AnswerInput değer eşitliği', () {
    test('aynı alanlar eşit; herhangi bir alan farklıysa eşit değil', () {
      AnswerInput make({
        int index = 0,
        int choices = 4,
        int correct = 0,
        int? chosen = 1,
        int? ms = 500,
      }) => _input(
        index,
        choices: choices,
        correct: correct,
        chosen: chosen,
        ms: ms,
      );
      final base = make();
      expect(make(), base);
      expect(make().hashCode, base.hashCode);
      for (final other in [
        make(index: 1),
        make(choices: 3),
        make(correct: 2),
        make(chosen: 2),
        make(chosen: null),
        make(ms: 501),
        make(ms: null),
      ]) {
        expect(other, isNot(base), reason: '$other');
      }
    });

    test('hata iletisinde soru, seçim ve süre okunur', () {
      expect(
        '${_input(3, chosen: 1, ms: 700)}',
        'AnswerInput(kukla-3, şık 1/4, doğru 0, 700 ms)',
      );
    });
  });

  group('RoundScorer.replay: A, B, C vektörleri', () {
    for (final example in vectorList('examples')) {
      final name = example['name']! as String;
      test('Örnek $name yeniden oynatma ile belgedeki özeti verir', () {
        final rows = (example['steps']! as List<Object?>)
            .cast<Map<String, Object?>>();
        final answers = [
          for (final (i, row) in rows.indexed)
            _input(
              i,
              chosen: switch (row['result']) {
                'correct' => 0,
                'wrong' => 1,
                _ => null,
              },
              ms: row['ms'] as int?,
            ),
        ];
        final replay = RoundScorer.replay(
          answers,
          ScoringPolicy(guaranteePercent: example['c']! as int),
          mode: QuizMode.values.byName(example['mode']! as String),
          penalty: false,
        );
        for (final (i, row) in rows.indexed) {
          final o = replay.outcomes[i];
          expect(o.points, row['points'], reason: '$name adım ${i + 1} puan');
          expect(o.bonus, row['bonus'], reason: '$name adım ${i + 1} bonus');
          expect(o.streakAfter, row['streak'], reason: '$name adım ${i + 1}');
        }
        final s = replay.summary;
        final e = example['expected']! as Map<String, Object?>;
        expect(s.rawScore, e['rawScore']);
        expect(s.streakBonus, e['streakBonus']);
        expect(s.penaltyPoints, e['penaltyPoints']);
        expect(s.totalScore, e['totalScore']);
        expect(s.barCapacity, e['barCapacity']);
        expect(s.questionCount, 10);
        expect(s.overflow, e['overflow']);
        expect(s.correctCount, e['correctCount']);
        expect(s.wrongCount, e['wrongCount']);
        expect(s.timeoutCount, e['timeoutCount']);
        expect(s.longestStreak, e['longestStreak']);
        expect(s.averageResponseMs, e['averageResponseMs']);
        expect(s.medianCorrectMs, e['medianCorrectMs']);
        expect(s.stars, e['stars']);
      });
    }

    test(
      'soru sayısı cevap sayısından az olamaz; fazlası kapasiteye girer',
      () {
        final policy = ScoringPolicy(guaranteePercent: 60);
        final answers = [_input(0, chosen: 0, ms: 500)];
        expect(
          () => RoundScorer.replay(
            answers,
            policy,
            mode: QuizMode.classic,
            penalty: false,
            questionCount: 0,
          ),
          throwsRangeError,
        );
        final replay = RoundScorer.replay(
          answers,
          policy,
          mode: QuizMode.classic,
          penalty: false,
          questionCount: 4,
        );
        expect(replay.summary.barCapacity, 400);
        expect(replay.summary.questionCount, 4);
      },
    );
  });

  group('motor = yeniden oynatma (aynı çekirdek)', () {
    void expectSame(RoundHarness h, {required bool penalty}) {
      expect(h.phase, RoundPhase.finished);
      final replay = RoundScorer.replay(
        _inputsFrom(h.engine),
        h.engine.policy,
        mode: h.config.timeMode,
        penalty: penalty,
        questionCount: h.engine.questions.length,
        wasPaused: h.engine.summary.wasPaused,
      );
      expect(replay.outcomes, h.engine.outcomes);
      expect(replay.summary, h.engine.summary);
    }

    for (final example in vectorList('examples')) {
      final name = example['name']! as String;
      test('Örnek $name', () {
        final preset = AgePreset.values.byName(example['preset']! as String);
        final h = RoundHarness(
          preset: preset,
          mode: QuizMode.values.byName(example['mode']! as String),
        );
        h.playAll(
          stepsFrom(
            (example['steps']! as List<Object?>).cast<Map<String, Object?>>(),
          ),
        );
        expectSame(h, penalty: false);
      });
    }

    test('eksi puanlı, karışık şık sayılı, geç dokunuşlu tur', () {
      final h = RoundHarness(
        preset: AgePreset.thirteenAndUp,
        penalty: true,
        questions: questionsWith(6, {
          1: testQuestion(1, choices: 3),
          2: testQuestion(2, choices: 2),
        }),
      );
      h.playAll(const [
        Step.wrong(800),
        Step.wrong(900),
        Step.wrong(1000),
        Step.correct(10000),
        Step.timeout(),
        Step.correct(2500),
      ]);
      expect(h.engine.summary.penaltyPoints, 33 + 50 + 0);
      expectSame(h, penalty: true);
    });

    test('süresiz tur', () {
      final h = RoundHarness(mode: QuizMode.untimed, count: 3);
      h.playAll(const [
        Step.correct(45000),
        Step.wrong(1000),
        Step.correct(200),
      ]);
      expectSame(h, penalty: false);
    });
  });

  group('ScoringPolicy: kayıttaki ayardan kurulum', () {
    test('giden kutusu yükündeki alanlardan aynı politika kurulur', () {
      final policy = ScoringPolicy.forPreset(AgePreset.upToTen);
      final h = RoundHarness(preset: AgePreset.upToTen, count: 2)
        ..playAll(const [Step.correct(500), Step.correct(900)]);
      final round = FinishedRound.fromSummary(
        h.engine.summary,
        h.config,
        policy,
        profileId: 1,
        runId: 'run-1',
        packVersion: 'p',
        startedAt: DateTime.utc(2026, 12, 15),
        finishedAt: DateTime.utc(2026, 12, 15, 0, 1),
        answers: const [],
      );
      final payload =
          jsonDecode(encodeRoundPayload(round)) as Map<String, Object?>;
      expect(ScoringPolicy.fromPayload(payload), policy);
    });

    test('seri adımı ve tavanı kurucudan gelir; bonus onlarla hesaplanır', () {
      final policy = ScoringPolicy.fromPayload(const {
        'scoring_version': 2,
        'guarantee_percent': 60,
        'streak_step': 2,
        'streak_cap': 3,
      });
      expect(policy.streakStep, 2);
      expect(policy.streakCap, 3);
      expect(
        [for (var k = 1; k <= 6; k++) policy.streakBonus(k)],
        [0, 2, 4, 6, 6, 6],
      );
      expect(policy, isNot(ScoringPolicy(guaranteePercent: 60)));
      final replay = RoundScorer.replay(
        [for (var i = 0; i < 5; i++) _input(i, chosen: 0, ms: 500)],
        policy,
        mode: QuizMode.classic,
        penalty: false,
      );
      expect(replay.summary.streakBonus, 2 + 4 + 6 + 6);
    });

    test('desteklenmeyen sürüm hata verir', () {
      expect(
        () => ScoringPolicy.fromPayload(const {
          'scoring_version': 3,
          'guarantee_percent': 60,
          'streak_step': 3,
          'streak_cap': 5,
        }),
        throwsUnsupportedError,
      );
      expect(
        () => ScoringPolicy(guaranteePercent: 60, scoringVersion: 1),
        throwsUnsupportedError,
      );
    });

    test('eksik ya da tam sayı olmayan alan FormatException', () {
      expect(
        () => ScoringPolicy.fromPayload(const {
          'scoring_version': 2,
          'guarantee_percent': 60,
          'streak_step': 3,
        }),
        throwsFormatException,
      );
      expect(
        () => ScoringPolicy.fromPayload(const {
          'scoring_version': 2,
          'guarantee_percent': '60',
          'streak_step': 3,
          'streak_cap': 5,
        }),
        throwsFormatException,
      );
    });

    test('aralık dışı seri adımı ve tavanı RangeError', () {
      expect(
        () => ScoringPolicy(guaranteePercent: 60, streakStep: -1),
        throwsRangeError,
      );
      expect(
        () => ScoringPolicy(guaranteePercent: 60, streakCap: -1),
        throwsRangeError,
      );
      expect(
        () => ScoringPolicy(guaranteePercent: 60, streakCap: 51),
        throwsRangeError,
      );
    });

    test('forPreset v2 varsayılanlarını korur', () {
      for (final preset in AgePreset.values) {
        final policy = ScoringPolicy.forPreset(preset);
        expect(policy.scoringVersion, ScoringPolicy.version);
        expect(policy.streakStep, StreakRules.step);
        expect(policy.streakCap, StreakRules.cap);
        expect(policy.guaranteePercent, preset.guaranteePercent);
      }
    });
  });
}
