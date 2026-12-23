import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'stats_support.dart';

/// Depoların çalıştırdığı SELECT'leri toplar.
final class _Recorder extends QueryInterceptor {
  final List<(String, List<Object?>)> selects = [];

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    selects.add((statement, List.of(args)));
    return executor.runSelect(statement, args);
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 16, 12);
  late _Recorder recorder;
  late UserDatabase database;
  late DriftRoundRepository rounds;
  late DriftMistakeRepository mistakes;
  late int first;
  late int second;

  setUp(() async {
    recorder = _Recorder();
    database = UserDatabase(NativeDatabase.memory().interceptWith(recorder));
    addTearDown(database.close);
    rounds = DriftRoundRepository(database);
    mistakes = DriftMistakeRepository(database);
    final profiles = DriftProfileRepository(database);
    first = (await profiles.create(name: 'Kukla', age: 30, avatarId: 'a')).id;
    second = (await profiles.create(name: 'Örnek', age: 9, avatarId: 'a')).id;
  });

  Future<void> save(Iterable<FinishedRound> history) async {
    for (final round in history) {
      await rounds.saveFinished(round);
    }
  }

  group('kayıt', () {
    test(
      'konu, zorluk, cevap zamanı, bayraklar ve yerel gün yazılır',
      () async {
        // İstanbul'da gece yarısını geçmiş an: yerel gün ertesi gündür.
        final local = DriftRoundRepository(
          database,
          toLocal: (t) => t.add(const Duration(hours: 3)),
        );
        final finished = DateTime.utc(2026, 12, 15, 21, 30);
        final round = tur(
          'bir',
          profileId: first,
          finishedAt: finished,
          answers: [
            for (var i = 0; i < 10; i++)
              cevap(i, 's$i', difficulty: Difficulty.hard),
          ],
        );

        await local.saveFinished(round);

        final row =
            (await database.customSelect('SELECT * FROM rounds').getSingle())
                .data;
        expect(row['counts_toward_score'], 1);
        expect(row['speed_eligible'], 1);
        expect(row['local_day'], '2026-12-16');
        final answers = await database
            .customSelect('SELECT * FROM round_answers ORDER BY idx')
            .get();
        expect(answers.first.data['topic_id'], 'kukla.ilk');
        expect(answers.first.data['difficulty'], 'hard');
        expect(
          answers.first.data['answered_at'],
          finished.microsecondsSinceEpoch,
        );
        expect(await local.byRunId('bir'), round);

        // Saat dilimi değişse de kayıtlı gün aynı kalır.
        final moved = DriftRoundRepository(
          database,
          toLocal: (t) => t.subtract(const Duration(hours: 10)),
        );
        expect(await moved.localDays(first), [LocalDay.parse('2026-12-16')]);
      },
    );

    test('bayraklar RoundRules ile aynı; giden kutusuna konu girmez', () async {
      final history = randomHistory(7, profileIds: [first, second], now: now);
      await save(history);

      final rows = await database
          .customSelect(
            'SELECT run_id, counts_toward_score AS c, speed_eligible AS s '
            'FROM rounds',
          )
          .get();
      final flags = {
        for (final row in rows)
          row.read<String>('run_id'): (
            row.read<int>('c') == 1,
            row.read<int>('s') == 1,
          ),
      };
      expect(flags, {
        for (final round in history)
          round.runId: (
            RoundRules.countsTowardScore(round),
            RoundRules.qualifiesForFastest(round),
          ),
      });
      final entry = (await DriftOutboxReader(database).pending()).first;
      expect(entry.payloadJson, isNot(contains('kukla.ilk')));
    });
  });

  group('sayfalama', () {
    test('200 turda eşit zaman damgalarıyla atlama ve tekrar yok', () async {
      // Her dört turun bitiş anı eşit; sayfa sınırı eşit grubun ortasına
      // denk gelir.
      final history = [
        for (var n = 0; n < 200; n++)
          tur(
            'tur-${n.toString().padLeft(3, '0')}',
            profileId: first,
            finishedAt: now.add(Duration(minutes: n ~/ 4)),
            answers: [cevap(0, 's$n')],
          ),
      ];
      await save([
        ...history,
        tur('yabanci', profileId: second, finishedAt: now),
      ]);

      final seen = <String>[];
      final sizes = <int>[];
      RoundCursor? cursor;
      while (true) {
        final page = await rounds.page(first, before: cursor);
        if (page.isEmpty) break;
        sizes.add(page.length);
        expect(page.every((round) => round.answers.isEmpty), isTrue);
        seen.addAll(page.map((round) => round.runId));
        cursor = (finishedAt: page.last.finishedAt, runId: page.last.runId);
      }

      expect(sizes, [30, 30, 30, 30, 30, 30, 20]);
      expect(seen, history.reversed.map((round) => round.runId));
      expect(await rounds.page(second + 1), isEmpty);
      await expectLater(rounds.page(first, limit: -1), throwsRangeError);
    });
  });

  group('SQL = saf ilim_core', () {
    for (final seed in [1, 2, 3]) {
      test('puan toplamları, bütün filtreler (tohum $seed)', () async {
        final history = randomHistory(
          seed,
          profileIds: [first, second],
          now: now,
        );
        await save(history);
        final unfiltered = await rounds.scoreTotals();
        for (final id in [first, second]) {
          expect(unfiltered[id] ?? 0, profileScore(history, profileId: id));
        }
        for (final period in BoardPeriod.values) {
          for (final groups in const <Set<String>>[
            {},
            {'kukla'},
            {'ornek'},
            {'yok'},
            {'kukla', 'ornek'},
            {'kukla', 'yok'},
          ]) {
            for (final difficulty in DifficultyFilter.values) {
              final filter = BoardFilter(
                period: period,
                groupIds: groups,
                difficulty: difficulty,
              );
              final week = period == BoardPeriod.week
                  ? IstanbulWeek.of(now)
                  : null;
              final sql = await rounds.scoreTotals(
                topicIds: groups.isEmpty
                    ? null
                    : {
                        for (final entry in topicGroups.entries)
                          if (groups.contains(entry.value)) entry.key,
                      },
                difficulty: difficulty,
                since: week?.start,
                until: week?.end,
              );
              expect(
                sql,
                ScoreBoard.totals(
                  history,
                  filter: filter,
                  now: now,
                  groupOf: groupOf,
                ),
                reason: '$filter',
              );
            }
          }
        }
      });

      test('konu sayımı, zayıf konu ve yanlışlar (tohum $seed)', () async {
        final history = randomHistory(
          seed,
          profileIds: [first, second],
          now: now,
        );
        await save(history);
        final since = now.subtract(const Duration(days: 12));
        for (final id in [first, second]) {
          expect(
            await rounds.topicStats(id),
            MistakeRules.topicStats(history, profileId: id),
          );
          expect(
            await rounds.topicStats(id, since: since),
            MistakeRules.topicStats(history, profileId: id, since: since),
          );
          expect(
            await mistakes.weakTopicIds(id, now: now),
            MistakeRules.weakTopics(history, profileId: id, now: now),
          );
          final unresolved = MistakeRules.unresolved(history, profileId: id);
          expect(unresolved, isNotEmpty);
          expect(await mistakes.unresolvedQuestionIds(id), unresolved);
        }
      });

      test('En hızlı: SQL seçimi aynı tabloyu verir, bütün filtreler '
          '(tohum $seed)', () async {
        final history = randomHistory(
          seed,
          profileIds: [first, second],
          now: now,
        );
        await save(history);
        expect(await rounds.fastestRounds(), isNotEmpty);
        for (final period in BoardPeriod.values) {
          for (final groups in const <Set<String>>[
            {},
            {'kukla'},
            {'ornek'},
            {'yok'},
            {'kukla', 'ornek'},
          ]) {
            for (final difficulty in DifficultyFilter.values) {
              final filter = BoardFilter(
                period: period,
                groupIds: groups,
                difficulty: difficulty,
              );
              final week = period == BoardPeriod.week
                  ? IstanbulWeek.of(now)
                  : null;
              final best = await rounds.fastestRounds(
                topicIds: groups.isEmpty
                    ? null
                    : {
                        for (final entry in topicGroups.entries)
                          if (groups.contains(entry.value)) entry.key,
                      },
                difficulty: difficulty,
                since: week?.start,
                until: week?.end,
              );
              final expected = FastestBoard.rank(
                history,
                filter: filter,
                now: now,
                groupOf: groupOf,
              );
              expect(
                FastestBoard.rank(
                  best,
                  filter: filter,
                  now: now,
                  groupOf: groupOf,
                ),
                expected,
                reason: '$filter',
              );
              // Yalnız tablodaki turlar okunur (profil başına bir).
              expect(best, hasLength(expected.length), reason: '$filter');
            }
          }
        }
      });
    }
  });

  group('cevap sırası', () {
    test('eşit answered_at: run_id, sonra idx belirler', () async {
      await save([
        // Yazım sırası run_id sırasının tersi.
        tur(
          'b',
          profileId: first,
          finishedAt: now,
          answers: [cevap(0, 'x', correct: false), cevap(1, 'y')],
        ),
        tur(
          'a',
          profileId: first,
          finishedAt: now,
          answers: [
            cevap(0, 'x'),
            cevap(1, 'y', correct: false),
            // Aynı turda aynı soru: idx belirler.
            cevap(2, 'z'),
            cevap(3, 'z', correct: false),
          ],
        ),
      ]);

      // x: son cevap b'de yanlış; y: son cevap b'de doğru; z: idx 3 yanlış.
      expect(await mistakes.unresolvedQuestionIds(first), ['x', 'z']);
      // İlk cevaplar: x doğru, y yanlış, z doğru.
      expect(await rounds.topicStats(first), {
        'kukla.ilk': const TopicStat(answered: 3, correct: 2),
      });
    });

    test('iki profil aynı soruyu cevaplar: karışmaz', () async {
      await save([
        tur(
          'onun',
          profileId: second,
          finishedAt: now.subtract(const Duration(days: 1)),
          answers: [cevap(0, 'ortak', correct: false)],
        ),
        tur(
          'benim',
          profileId: first,
          finishedAt: now,
          answers: [cevap(0, 'ortak')],
        ),
      ]);

      expect(await mistakes.unresolvedQuestionIds(first), isEmpty);
      expect(await mistakes.unresolvedQuestionIds(second), ['ortak']);
      expect(await rounds.topicStats(first), {
        'kukla.ilk': const TopicStat(answered: 1, correct: 1),
      });
      expect(await rounds.topicStats(second), {
        'kukla.ilk': const TopicStat(answered: 1, correct: 0),
      });
    });
  });

  group('indeksler', () {
    /// [run]'ın çalıştırdığı SELECT'lerin sorgu planı.
    Future<String> planOf(Future<Object?> Function() run) async {
      recorder.selects.clear();
      await run();
      final lines = <String>[];
      for (final (statement, args) in List.of(recorder.selects)) {
        final rows = await database
            .customSelect(
              'EXPLAIN QUERY PLAN $statement',
              variables: [for (final arg in args) Variable<Object>(arg)],
            )
            .get();
        lines.addAll(rows.map((row) => row.read<String>('detail')));
      }
      return lines.join('\n');
    }

    setUp(() => save(randomHistory(5, profileIds: [first, second], now: now)));

    test(
      'geçmiş sayfası rounds_profile_history; ayrıca sıralama yok',
      () async {
        for (final before in <RoundCursor?>[
          null,
          (finishedAt: now, runId: 'tur-050'),
        ]) {
          final plan = await planOf(() => rounds.page(first, before: before));
          expect(plan, contains('rounds_profile_history'));
          expect(plan, isNot(contains('TEMP B-TREE')));
        }
      },
    );

    test('puan toplamları rounds_profile_score', () async {
      expect(
        await planOf(
          () => rounds.scoreTotals(
            since: now.subtract(const Duration(days: 7)),
            until: now,
          ),
        ),
        contains('rounds_profile_score'),
      );
      expect(
        await planOf(rounds.scoreTotals),
        contains('rounds_profile_score'),
      );
    });

    test('haftalık hız adayları rounds_finished', () async {
      expect(
        await planOf(
          () => rounds.fastestRounds(
            since: now.subtract(const Duration(days: 7)),
            until: now,
          ),
        ),
        contains('rounds_finished'),
      );
    });

    test('ilk cevap ve yanlış sorguları profilin turlarından; cevap başına '
        'alt sorgu yok', () async {
      for (final plan in [
        await planOf(() => rounds.topicStats(first)),
        await planOf(() => mistakes.unresolvedQuestionIds(first)),
      ]) {
        expect(plan, contains('rounds_profile_history (profile_id=?)'));
        expect(plan, isNot(contains('CORRELATED')));
      }
    });
  });
}
