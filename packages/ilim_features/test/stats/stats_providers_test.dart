/// A5 sağlayıcıları: sonuç, sıralama, geçmiş, rozet ve yanlış tekrarı.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';

import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart' show kuklaQuestions;

void main() {
  late FakeRounds rounds;
  late FakeBadges badges;

  setUp(() {
    rounds = FakeRounds();
    badges = FakeBadges();
  });

  ProviderContainer container({
    int questionCount = 10,
    ContentRepository? content,
  }) {
    final me = sampleProfile();
    final c = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(
          FakeProfiles(
            profiles: [
              me,
              sampleProfile(id: 2, name: 'Diger'),
            ],
          ),
        ),
        initialProfileProvider.overrideWithValue(me),
        roundRepositoryProvider.overrideWithValue(rounds),
        roundStatsRepositoryProvider.overrideWithValue(rounds),
        mistakeRepositoryProvider.overrideWithValue(FakeMistakes(rounds)),
        badgeRepositoryProvider.overrideWithValue(badges),
        questionRepositoryProvider.overrideWithValue(
          FakeQuestions.fromList(kuklaQuestions(questionCount)),
        ),
        contentRepositoryProvider.overrideWithValue(
          content ?? FakeContent(sampleCatalog()),
        ),
        deviceSettingsRepositoryProvider.overrideWithValue(
          FakeDeviceSettings(),
        ),
        clockProvider.overrideWithValue(() => testNow),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<T> read<T>(ProviderContainer c, FutureProvider<T> provider) async {
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    return c.read(provider.future);
  }

  List<RoundAnswerRecord> correct(int count, {int ms = 2000}) => [
    for (var i = 0; i < count; i++) kuklaAnswer(i, ms: ms),
  ];

  test('genel ve haftalık puan; sıralamaya girmeyen tur sayılmaz', () async {
    rounds.seed([
      kuklaRound('bu-hafta', answers: correct(10)),
      kuklaRound(
        'eski',
        answers: correct(5),
        finishedAt: DateTime.utc(2026, 11),
      ),
      kuklaRound('suresiz', answers: correct(10), mode: QuizMode.untimed),
      kuklaRound('tekrar', answers: correct(10), source: RoundSource.review),
      kuklaRound('baskasi', profileId: 2, answers: correct(10)),
    ]);
    final c = container();

    expect(await read(c, profileScoreProvider), (total: 1350, week: 900));

    final all = await read(c, scoreBoardProvider(const BoardFilter()));
    expect(
      [for (final row in all.rows) (row.profile.id, row.entry.score)],
      [(1, 1350), (2, 900)],
    );
    expect(all.me!.entry.rank, 1);

    final week = await read(
      c,
      scoreBoardProvider(const BoardFilter(period: BoardPeriod.week)),
    );
    // Eşit puan aynı sırayı paylaşır.
    expect([for (final row in week.rows) row.entry.rank], [1, 1]);

    final other = await read(
      c,
      scoreBoardProvider(const BoardFilter(groupIds: {'iman'})),
    );
    expect(other.rows, isEmpty);
    expect(other.me, isNull);
  });

  test('konu ağacı okunamasa da puan tablosu "Tümü"nde açılır', () async {
    rounds.seed([kuklaRound('tur', answers: correct(10))]);
    final c = container(content: _BrokenContent());

    final all = await read(c, scoreBoardProvider(const BoardFilter()));

    expect(all.me!.entry.score, 900);
  });

  test('"En hızlı": uygun turlar, ad ve sıra', () async {
    rounds.seed([
      kuklaRound('yavas', answers: correct(10, ms: 4000)),
      kuklaRound('hizli', profileId: 2, answers: correct(10, ms: 3000)),
      kuklaRound('az', answers: correct(5, ms: 100)),
    ]);
    final c = container();

    final board = await read(c, fastestBoardProvider(const BoardFilter()));

    expect(
      [for (final row in board.rows) (row.profile.name, row.entry.medianMs)],
      [('Diger', 3000), ('Kukla', 4000)],
    );
    expect(board.me!.entry.rank, 2);
  });

  test('sonuç: satırlar, önceki puan; başka profilin turu görünmez', () async {
    rounds.seed([
      kuklaRound('once', answers: correct(5)),
      kuklaRound('simdi', answers: correct(10)),
      kuklaRound('baskasi', profileId: 2, answers: correct(10)),
    ]);
    final c = container();

    final result = await read(c, roundResultProvider('simdi'));
    expect(result!.breakdown.total, 900);
    expect(result.breakdown.overflowed, isFalse);
    expect(result.previousTotal, 450);
    expect(result.totalScore, 1350);
    expect(result.countsTowardScore, isTrue);
    expect(result.speedEligible, isTrue);

    expect(await read(c, roundResultProvider('baskasi')), isNull);
    expect(await read(c, roundResultProvider('yok')), isNull);
    expect(await read(c, roundAnswersProvider('baskasi')), isEmpty);
    expect(await read(c, runReviewProvider('baskasi')), isNull);
  });

  test('inceleme ve mini tur: yalnız o turun çözülmemiş yanlışları', () async {
    rounds.seed([
      kuklaRound(
        'ilk',
        finishedAt: DateTime.utc(2026, 12, 13),
        answers: [
          kuklaAnswer(0, correct: false),
          kuklaAnswer(1, correct: false),
          kuklaAnswer(2),
          kuklaAnswer(3, question: 99, correct: false),
        ],
      ),
      // Soru 1 sonradan doğru; soru 5 başka turun yanlışı.
      kuklaRound(
        'sonra',
        answers: [kuklaAnswer(0, question: 1), kuklaAnswer(5, correct: false)],
      ),
    ]);
    final c = container();

    final items = await read(c, roundAnswersProvider('ilk'));
    expect(
      [for (final item in items) item.unresolved],
      [true, false, false, true],
    );
    expect(items.first.question!.id, 'kukla-0000');
    expect(items.last.question, isNull);

    final config = await read(c, runReviewProvider('ilk'));
    expect(config!.source, RoundSource.review);
    expect(config.onlyQuestionIds, {'kukla-0000'});
    expect(config.questionCount, 1);

    final availability = await read(c, reviewAvailabilityProvider);
    // Pakette olmayan yanlış sayılmaz.
    expect(availability.mistakeCount, 2);
    expect(availability.hasMistakes, isTrue);
  });

  test('yanlışsız turda mini tur yok', () async {
    rounds.seed([kuklaRound('temiz', answers: correct(10))]);
    final c = container();
    expect(await read(c, runReviewProvider('temiz')), isNull);
    expect((await read(c, reviewAvailabilityProvider)).hasMistakes, isFalse);
  });

  test('geçmiş 30\'ar sayfalanır: 200 tur, eşit anlarda atlama yok', () async {
    rounds.seed([
      for (var i = 0; i < 200; i++)
        kuklaRound(
          'tur-${i.toString().padLeft(3, '0')}',
          finishedAt: DateTime.utc(2026, 1, 1 + i ~/ 3),
          answers: correct(1),
          mode: i.isEven ? QuizMode.untimed : QuizMode.classic,
        ),
    ]);
    final c = container();
    final sub = c.listen(roundHistoryProvider, (_, _) {});
    addTearDown(sub.close);

    var state = await c.read(roundHistoryProvider.future);
    expect(state.items, hasLength(30));
    final history = c.read(roundHistoryProvider.notifier);
    while (state.hasMore) {
      await history.loadMore();
      state = c.read(roundHistoryProvider).value!;
    }

    expect(
      [for (final item in state.items) item.round.runId],
      [for (var i = 199; i >= 0; i--) 'tur-${i.toString().padLeft(3, '0')}'],
    );
    expect(state.items.first.countsTowardScore, isTrue);
    expect(state.items[1].countsTowardScore, isFalse);
    await history.loadMore();
    expect(c.read(roundHistoryProvider).value!.items, hasLength(200));
  });

  test('rozet listesi: Konu Ustası her grup için, tarih yalnız '
      'kazanılanda', () async {
    final at = DateTime.utc(2026, 12, 16);
    await badges.award([
      (
        profileId: 1,
        id: BadgeId.topicMaster,
        detail: 'iman',
        runId: 'r',
        earnedAt: at,
      ),
      (
        profileId: 2,
        id: BadgeId.firstStep,
        detail: '',
        runId: 's',
        earnedAt: at,
      ),
    ]);
    final c = container();

    final items = await read(c, badgeCollectionProvider);

    final groups = sampleCatalog().groups;
    expect(items, hasLength(BadgeId.values.length - 1 + groups.length));
    final earned = items.where((item) => item.earned).single;
    expect(earned.id, BadgeId.topicMaster);
    expect(earned.group!.name, 'İman');
    expect(earned.earnedAt, at);
  });
}

/// Soru paketi okunamıyor.
final class _BrokenContent implements ContentRepository {
  @override
  Future<TopicCatalog> topicCatalog() async =>
      throw StateError('kukla katalog hatası');
}
