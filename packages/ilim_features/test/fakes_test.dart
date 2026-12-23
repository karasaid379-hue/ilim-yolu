import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';

import 'support/fakes.dart';

/// Kukla soru (dinî bilgi içermez).
Question _question(
  String id,
  String topicId,
  Difficulty difficulty, [
  List<AgeLevel> levels = AgeLevel.values,
]) => Question(
  id: id,
  topicId: topicId,
  levels: levels,
  difficulty: difficulty,
  text: 'Kukla soru $id',
  choices: const ['Kukla A', 'Kukla B'],
  answerIndex: 0,
  explanation: 'Kukla açıklama.',
  status: QuestionStatus.approved,
  version: 1,
);

/// Kukla bitmiş tur. FinishedRound kurucusu P4'te değişti (puanlama ayarı
/// alanları); yalnız burası güncellenir.
FinishedRound _round(
  String runId, {
  int profileId = 1,
  int day = 1,
  List<String> questions = const [],
}) => FinishedRound(
  runId: runId,
  profileId: profileId,
  topicIds: const {},
  difficulty: Difficulty.mixed,
  questionCount: questions.length,
  penaltyEnabled: false,
  mode: QuizMode.classic,
  source: RoundSource.standard,
  packVersion: '9.9.9',
  startedAt: DateTime.utc(2026, 12, day, 10),
  finishedAt: DateTime.utc(2026, 12, day, 11),
  paused: false,
  rawScore: 0,
  streakBonus: 0,
  totalScore: 0,
  barCapacity: questions.length * 100,
  correctCount: 0,
  wrongCount: 0,
  lateCount: 0,
  bestStreak: 0,
  medianCorrectMs: null,
  scoringVersion: ScoringPolicy.version,
  penaltyPoints: 0,
  averageResponseMs: null,
  guaranteePercent: 60,
  streakStep: 3,
  streakCap: 5,
  answers: [
    for (final (index, id) in questions.indexed)
      RoundAnswerRecord(
        index: index,
        questionId: id,
        choice: null,
        correct: false,
        readingMs: 0,
        answerMs: 0,
        points: 0,
        bonus: 0,
      ),
  ],
);

QuestionCriteria _criteria({
  AgeLevel level = AgeLevel.genc,
  int count = 10,
  Difficulty difficulty = Difficulty.mixed,
  TopicSelection topics = TopicSelection.mixed,
}) => QuestionCriteria.forRound(
  level: level,
  topics: topics,
  difficulty: difficulty,
  count: count,
);

void main() {
  group('FakeQuestions', () {
    final bank = [
      for (final topic in ['ilmihal.namaz', 'ilmihal.oruc', 'iman.melekler'])
        for (final difficulty in Difficulty.concrete)
          for (var i = 0; i < 4; i++)
            _question(
              '$topic.${difficulty.name}.$i',
              topic,
              difficulty,
              topic == 'iman.melekler'
                  ? const [AgeLevel.genc, AgeLevel.yetiskin]
                  : AgeLevel.values,
            ),
    ];

    test('sayı kipi eskisi gibi: ölçüte göre sayar, pick boş döner', () async {
      final questions = FakeQuestions(available: (c) => c.count + 1);
      expect(await questions.count(_criteria(count: 20)), 21);
      expect(await questions.pick(_criteria()), isEmpty);
      expect(await FakeQuestions().count(_criteria()), 100);
      expect(questions.countCalls, hasLength(1));
      expect(questions.pickCalls, hasLength(1));
    });

    test(
      'liste kipi: pick(...).length == min(n, count(...)) ve süzgeç',
      () async {
        final questions = FakeQuestions.fromList(bank);
        for (final level in AgeLevel.values) {
          for (final difficulty in Difficulty.values) {
            for (final n in [1, 5, 10, 50]) {
              final criteria = _criteria(
                level: level,
                count: n,
                difficulty: difficulty,
                topics: SelectedTopics(['ilmihal.namaz', 'iman.melekler']),
              );
              final picked = await questions.pick(criteria);
              final available = await questions.count(criteria);
              expect(picked, hasLength(n < available ? n : available));
              expect(picked.map((q) => q.id).toSet(), hasLength(picked.length));
              for (final q in picked) {
                expect(q.levels, contains(level));
                expect(['ilmihal.namaz', 'iman.melekler'], contains(q.topicId));
                if (difficulty != Difficulty.mixed) {
                  expect(q.difficulty, difficulty);
                }
              }
            }
          }
        }
      },
    );

    test('liste kipi: sayılar bankayla uyumlu', () async {
      final questions = FakeQuestions.fromList(bank);
      expect(await questions.count(_criteria()), 36);
      expect(await questions.count(_criteria(level: AgeLevel.fidan)), 24);
      expect(
        await questions.count(
          _criteria(
            difficulty: Difficulty.hard,
            topics: SelectedTopics(['ilmihal.oruc']),
          ),
        ),
        4,
      );
      expect(
        await questions.count(_criteria(topics: SelectedTopics(['yok.konu']))),
        0,
      );
    });

    test(
      'liste kipi: byIds sırayı korur, bilinmeyeni atlar; çağrılar kayıtlı',
      () async {
        final questions = FakeQuestions.fromList(bank);
        final found = await questions.byIds([
          'ilmihal.oruc.hard.1',
          'yok',
          'ilmihal.namaz.easy.0',
        ]);
        expect(found.map((q) => q.id), [
          'ilmihal.oruc.hard.1',
          'ilmihal.namaz.easy.0',
        ]);
        await questions.pick(_criteria(count: 5));
        await questions.count(_criteria(count: 7));
        expect(questions.pickCalls.single.count, 5);
        expect(questions.countCalls.single.count, 7);
      },
    );
  });

  group('FakeRounds', () {
    test('eski kullanım: yalnızca bitiş anları, boş geçmiş', () async {
      final times = [DateTime.utc(2026, 12, 15, 9), DateTime.utc(2026, 12, 14)];
      final rounds = FakeRounds(times: times);
      expect(await rounds.finishedTimes(1), times);
      expect(await rounds.history(1), isEmpty);
      expect(await rounds.byRunId('yok'), isNull);
      expect(await rounds.recentRoundQuestionIds(1), isEmpty);
    });

    test('kayıtları saklar; aynı runId tek kayıttır (idempotent)', () async {
      final rounds = FakeRounds();
      await rounds.saveFinished(_round('a', questions: ['q1']));
      await rounds.saveFinished(_round('a', questions: ['q1']));
      await rounds.saveFinished(_round('b', day: 2, questions: ['q2']));

      expect(rounds.saveCalls, 3);
      expect(rounds.saved.map((r) => r.runId), ['a', 'b']);
      expect((await rounds.byRunId('b'))?.runId, 'b');
      expect((await rounds.history(1)).map((r) => r.runId), ['b', 'a']);
      expect((await rounds.history(1, limit: 1)).map((r) => r.runId), ['b']);
    });

    test(
      'ilk N saveFinished hata atar ve hiçbir şey yazmaz; sonra yazar',
      () async {
        final rounds = FakeRounds(failSaves: 2);
        final round = _round('a', questions: ['q1']);

        await expectLater(rounds.saveFinished(round), throwsStateError);
        await expectLater(rounds.saveFinished(round), throwsStateError);
        expect(rounds.saved, isEmpty);
        expect(await rounds.byRunId('a'), isNull);

        await rounds.saveFinished(round);
        expect(rounds.saved.map((r) => r.runId), ['a']);
        expect(rounds.saveCalls, 3);
        expect(rounds.failSaves, 0);
      },
    );

    test('recentRoundQuestionIds: tur başına küme, yeniden eskiye, profil '
        'ayrımı, sınır', () async {
      final rounds = FakeRounds();
      for (var day = 1; day <= 7; day++) {
        await rounds.saveFinished(
          _round('t$day', day: day, questions: ['a$day', 'ortak']),
        );
      }
      await rounds.saveFinished(
        _round('baska', profileId: 2, day: 20, questions: ['b']),
      );

      expect(await rounds.recentRoundQuestionIds(1), [
        for (final day in [7, 6, 5, 4, 3]) {'a$day', 'ortak'},
      ]);
      expect(await rounds.recentRoundQuestionIds(1, rounds: 2), [
        {'a7', 'ortak'},
        {'a6', 'ortak'},
      ]);
      expect(await rounds.recentRoundQuestionIds(1, rounds: 0), isEmpty);
      expect(await rounds.recentRoundQuestionIds(2), [
        {'b'},
      ]);
      expect(await rounds.recentRoundQuestionIds(3), isEmpty);
      expect(rounds.recentCalls.first, (1, 5));
    });

    test('hazır geçmiş kayıtlardan sonra gelir', () async {
      final rounds = FakeRounds(
        recent: [
          {'eski-1'},
          {'eski-2'},
        ],
      );
      await rounds.saveFinished(_round('yeni', questions: ['q']));

      expect(await rounds.recentRoundQuestionIds(1), [
        {'q'},
        {'eski-1'},
        {'eski-2'},
      ]);
      expect(await rounds.recentRoundQuestionIds(1, rounds: 2), [
        {'q'},
        {'eski-1'},
      ]);
    });

    test('kaydedilen turlar bitiş anlarına da yansır', () async {
      final rounds = FakeRounds();
      await rounds.saveFinished(_round('a', day: 3));
      await rounds.saveFinished(_round('b', day: 5));

      expect(await rounds.finishedTimes(1), [
        DateTime.utc(2026, 12, 5, 11),
        DateTime.utc(2026, 12, 3, 11),
      ]);
      expect(await rounds.finishedTimes(1, since: DateTime.utc(2026, 12, 4)), [
        DateTime.utc(2026, 12, 5, 11),
      ]);
    });
  });
}
