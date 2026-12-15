import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'user_support.dart';

void main() {
  late UserDatabase database;
  late FakeClock clock;
  late DriftRoundRepository rounds;
  late int profileId;

  setUp(() async {
    database = memoryUserDatabase();
    clock = FakeClock();
    rounds = DriftRoundRepository(database, clock: clock);
    final profile = await DriftProfileRepository(
      database,
      clock: clock,
    ).create(name: 'Kukla', age: 30, avatarId: 'kukla-avatar');
    profileId = profile.id;
  });

  Future<void> expectCounts({
    required int roundRows,
    required int answerRows,
    required int outboxRows,
  }) async {
    expect(await rowCount(database, 'rounds'), roundRows);
    expect(await rowCount(database, 'round_answers'), answerRows);
    expect(await rowCount(database, 'outbox'), outboxRows);
  }

  test('tur, cevaplar ve giden kutusu yazılır ve geri okunur', () async {
    final round = sampleRound(profileId: profileId);

    await rounds.saveFinished(round);

    expect(await rounds.byRunId(round.runId), round);
    expect(await rounds.byRunId('yok'), isNull);
    await expectCounts(roundRows: 1, answerRows: 3, outboxRows: 1);
    final entry = (await DriftOutboxReader(database).pending()).single;
    expect(entry.kind, roundFinishedOutboxKind);
    expect(entry.payloadJson, encodeRoundPayload(round));
    expect(entry.createdAt, clock.time);
    final config = await database.select(database.rounds).getSingle();
    expect(jsonDecode(config.configJson), {
      'topics': ['kukla.ilk', 'ornek.iki'],
      'difficulty': 'mixed',
      'question_count': 10,
      'penalty': true,
    });
    expect(config.score, 192);
  });

  test('cevapsız ve doğrusu olmayan tur da geri okunur', () async {
    final round = sampleRound(
      profileId: profileId,
      topicIds: const {},
      medianCorrectMs: null,
      answers: const [],
    );

    await rounds.saveFinished(round);

    expect(await rounds.byRunId(round.runId), round);
  });

  group('atomiklik', () {
    test('yinelenen cevap sırası: hiçbir şey yazılmaz', () async {
      final round = sampleRound(
        profileId: profileId,
        answers: [answer(0, 'kukla-0001'), answer(0, 'ornek-0001')],
      );

      await expectLater(rounds.saveFinished(round), throwsA(anything));

      await expectCounts(roundRows: 0, answerRows: 0, outboxRows: 0);
    });

    test('yük üretimi hata atarsa hiçbir şey yazılmaz', () async {
      final failing = DriftRoundRepository(
        database,
        encodePayload: (_) => throw StateError('kukla hata'),
      );

      await expectLater(
        failing.saveFinished(sampleRound(profileId: profileId)),
        throwsStateError,
      );

      await expectCounts(roundRows: 0, answerRows: 0, outboxRows: 0);
    });

    test('aynı run_id ikinci kez yazılamaz, ilk kayıt kalır', () async {
      final round = sampleRound(profileId: profileId);
      await rounds.saveFinished(round);

      await expectLater(rounds.saveFinished(round), throwsA(anything));

      expect(await rounds.byRunId(round.runId), round);
      await expectCounts(roundRows: 1, answerRows: 3, outboxRows: 1);
    });

    test('olmayan profilin turu yazılmaz', () async {
      await expectLater(
        rounds.saveFinished(sampleRound(profileId: profileId + 1)),
        throwsA(anything),
      );

      await expectCounts(roundRows: 0, answerRows: 0, outboxRows: 0);
    });
  });

  group('geçmiş', () {
    FinishedRound numbered(int n) => sampleRound(
      profileId: profileId,
      runId: 'tur-$n',
      finishedAt: DateTime.utc(2026, 1, n),
      answers: [answer(0, 'soru-$n'), answer(1, 'ortak')],
    );

    setUp(() async {
      // Yazım sırası tarih sırasından farklı.
      for (final n in [2, 4, 1, 3]) {
        await rounds.saveFinished(numbered(n));
      }
    });

    test('history yeniden eskiye ve sınırlı döner', () async {
      expect(await rounds.history(profileId), [
        for (final n in [4, 3, 2, 1]) numbered(n),
      ]);
      expect(await rounds.history(profileId, limit: 2), [
        numbered(4),
        numbered(3),
      ]);
      expect(await rounds.history(profileId + 1), isEmpty);
    });

    test('recentQuestionIds son turların sorularını döner', () async {
      expect(await rounds.recentQuestionIds(profileId), {
        'soru-4',
        'soru-3',
        'soru-2',
        'ortak',
      });
      expect(await rounds.recentQuestionIds(profileId, rounds: 1), {
        'soru-4',
        'ortak',
      });
      expect(await rounds.recentQuestionIds(profileId, rounds: 0), isEmpty);
      expect(await rounds.recentQuestionIds(profileId + 1), isEmpty);
    });

    test('finishedTimes yeniden eskiye; since sonrası', () async {
      expect(await rounds.finishedTimes(profileId), [
        for (final n in [4, 3, 2, 1]) DateTime.utc(2026, 1, n),
      ]);
      expect(
        await rounds.finishedTimes(profileId, since: DateTime.utc(2026, 1, 2)),
        [DateTime.utc(2026, 1, 4), DateTime.utc(2026, 1, 3)],
      );
      expect(await rounds.finishedTimes(profileId + 1), isEmpty);
    });
  });
}
