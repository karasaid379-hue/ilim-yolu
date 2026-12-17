import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/alias_catalog.dart';
import 'support/fake_review.dart';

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

/// Dört alt konu × üç zorluk × [perCell] soru; `risale.sozler` yalnız genç
/// ve üstü seviyede.
List<Question> _bank({int perCell = 5}) => [
  for (final topic in [
    'ilmihal.namaz',
    'ilmihal.oruc',
    'iman.melekler',
    'risale.sozler',
  ])
    for (final difficulty in Difficulty.concrete)
      for (var i = 0; i < perCell; i++)
        _question(
          '$topic.${difficulty.name}.$i',
          topic,
          difficulty,
          topic == 'risale.sozler'
              ? const [AgeLevel.genc, AgeLevel.yetiskin]
              : AgeLevel.values,
        ),
];

/// Seviye, zorluk ve konu süzgeciyle sayan, [QuestionSampler] ile seçen
/// bellek içi banka. Çağrıları kaydeder.
final class _Questions implements QuestionRepository {
  _Questions(this.all, {this.pickOverride});

  final List<Question> all;

  /// Verilirse `pick` bunu döndürür (paket değişti, daha az soru geldi).
  List<Question>? pickOverride;

  final List<QuestionCriteria> picks = [];
  final List<QuestionCriteria> counts = [];

  Iterable<Question> _matching(QuestionCriteria criteria) => all.where(
    (q) =>
        q.levels.contains(criteria.level) &&
        (criteria.topicIds.isEmpty || criteria.topicIds.contains(q.topicId)) &&
        (criteria.difficulty == Difficulty.mixed ||
            criteria.difficulty == q.difficulty),
  );

  @override
  Future<int> count(QuestionCriteria criteria) async {
    counts.add(criteria);
    return _matching(criteria).length;
  }

  @override
  Future<List<Question>> pick(QuestionCriteria criteria) async {
    picks.add(criteria);
    final override = pickOverride;
    if (override != null) return override;
    final candidates = [
      for (final q in _matching(criteria))
        QuestionCandidate(
          id: q.id,
          topicId: q.topicId,
          groupId: q.topicId.split('.').first,
          difficulty: q.difficulty,
        ),
    ];
    final ids = QuestionSampler(random: Random(1)).sample(candidates, criteria);
    final byId = {for (final q in all) q.id: q};
    return [for (final id in ids) byId[id]!];
  }

  @override
  Future<List<Question>> byIds(List<String> ids) =>
      throw UnimplementedError('kaynak byIds çağırmaz');

  @override
  Future<List<Question>> search(String query, {int limit = 20}) =>
      throw UnimplementedError('kaynak search çağırmaz');
}

/// Profil başına tur geçmişi (yeniden eskiye) veren tur deposu. Yalnız
/// `recentRoundQuestionIds` kullanılır; kaynak başka yöntem çağırmamalıdır.
final class _Rounds implements RoundRepository {
  _Rounds(this.perProfile);

  final Map<int, List<Set<String>>> perProfile;

  /// (profil, istenen tur sayısı) çağrıları.
  final List<(int, int)> calls = [];

  @override
  Future<List<Set<String>>> recentRoundQuestionIds(
    int profileId, {
    int rounds = 5,
  }) async {
    calls.add((profileId, rounds));
    return (perProfile[profileId] ?? const []).take(rounds).toList();
  }

  @override
  Future<void> saveFinished(FinishedRound round) =>
      throw UnimplementedError('kaynak kayıt yazmaz');

  @override
  Future<FinishedRound?> byRunId(String runId) =>
      throw UnimplementedError('kaynak byRunId çağırmaz');

  @override
  Future<List<FinishedRound>> history(int profileId, {int limit = 50}) =>
      throw UnimplementedError('kaynak history çağırmaz');

  @override
  Future<List<DateTime>> finishedTimes(int profileId, {DateTime? since}) =>
      throw UnimplementedError('kaynak finishedTimes çağırmaz');
}

RoundConfig _config({
  TopicSelection topics = TopicSelection.mixed,
  Difficulty difficulty = Difficulty.mixed,
  int requested = 10,
  int available = 10,
  AgeLevel level = AgeLevel.genc,
  RoundSource source = RoundSource.standard,
}) => RoundConfig(
  topics: topics,
  difficulty: difficulty,
  requestedCount: requested,
  availableCount: available,
  timeMode: QuizMode.classic,
  penalty: false,
  level: level,
  agePreset: AgePreset.elevenToTwelve,
  source: source,
);

void main() {
  final bank = _bank();

  group('StandardRoundQuestionSource', () {
    test('son 5 turu depodan alır ve ölçütü QuestionCriteria.forRound ile '
        'kurar', () async {
      // 7 tur var; yalnız en yeni 5'i (yeniden eskiye) ölçüte girer.
      final history = [
        for (var r = 0; r < 7; r++) {'ilmihal.namaz.easy.$r', 'tur-$r'},
      ];
      final rounds = _Rounds({7: history});
      final questions = _Questions(bank);
      final config = _config(
        topics: SelectedTopics(['ilmihal.namaz', 'ilmihal.oruc']),
        difficulty: Difficulty.medium,
      );

      await StandardRoundQuestionSource(
        questions,
        rounds,
      ).load(config, profileId: 7);

      expect(rounds.calls, [(7, 5)]);
      expect(
        questions.picks.single,
        QuestionCriteria.forRound(
          level: AgeLevel.genc,
          topics: SelectedTopics(['ilmihal.namaz', 'ilmihal.oruc']),
          difficulty: Difficulty.medium,
          count: config.questionCount,
          recentRounds: history.take(5).toList(),
        ),
      );
      expect(questions.picks.single.recentRounds, hasLength(5));
      expect(questions.picks.single.recentRounds.first, history.first);
    });

    test(
      'profil ayrımı: yalnızca verilen profilin geçmişi kullanılır',
      () async {
        final rounds = _Rounds({
          1: [
            {'ilmihal.namaz.easy.0'},
          ],
          2: [
            {'iman.melekler.hard.0'},
            {'iman.melekler.hard.1'},
          ],
        });
        final questions = _Questions(bank);
        final source = StandardRoundQuestionSource(questions, rounds);

        await source.load(_config(), profileId: 2);
        await source.load(_config(), profileId: 3);

        expect(rounds.calls.map((c) => c.$1), [2, 3]);
        expect(questions.picks[0].recentRounds, [
          {'iman.melekler.hard.0'},
          {'iman.melekler.hard.1'},
        ]);
        expect(questions.picks[1].recentRounds, isEmpty);
      },
    );

    test('Karışık konu boş kimlik kümesiyle seçilir', () async {
      final questions = _Questions(bank);
      await StandardRoundQuestionSource(
        questions,
        _Rounds({}),
      ).load(_config(level: AgeLevel.yetiskin), profileId: 1);

      expect(questions.picks.single.topicIds, isEmpty);
      expect(questions.picks.single.level, AgeLevel.yetiskin);
      expect(questions.picks.single.difficulty, Difficulty.mixed);
    });

    test('depodan gelen soruları aynı sırayla döndürür', () async {
      final questions = _Questions(bank);
      final loaded = await StandardRoundQuestionSource(
        questions,
        _Rounds({}),
      ).load(_config(), profileId: 1);

      final expected = await questions.pick(questions.picks.single);
      expect(loaded.map((q) => q.id), expected.map((q) => q.id));
      expect(loaded, hasLength(10));
      expect(loaded.map((q) => q.id).toSet(), hasLength(10));
    });

    test('paket değişti ve depo daha az soru döndürdü: liste gerçek sayıda, '
        'doldurma ya da hata yok', () async {
      final fewer = _Questions(bank, pickOverride: bank.take(7).toList());
      final loaded = await StandardRoundQuestionSource(
        fewer,
        _Rounds({}),
      ).load(_config(), profileId: 1);

      expect(loaded.map((q) => q.id), bank.take(7).map((q) => q.id));

      final none = _Questions(bank, pickOverride: const []);
      expect(
        await StandardRoundQuestionSource(
          none,
          _Rounds({}),
        ).load(_config(), profileId: 1),
        isEmpty,
      );
    });

    test(
      'tekrar kaynağı yanlışları verir; olağan depolara dokunulmaz',
      () async {
        final questions = _Questions(bank);
        final rounds = _Rounds({});
        final standard = StandardRoundQuestionSource(questions, rounds);
        final router = RoutingRoundQuestionSource(
          standard: standard,
          review: ReviewRoundQuestionSource(
            ReviewPlanner(
              ReviewBank([reviewQuestion('y1'), reviewQuestion('y2')]),
              FakeMistakes(unresolved: ['y2', 'y1']),
              const FixedClock(),
            ),
          ),
        );

        final loaded = await router.load(
          _config(source: RoundSource.review),
          profileId: 1,
        );

        expect(loaded.map((q) => q.id), ['y2', 'y1']);
        expect(questions.picks, isEmpty);
        expect(questions.counts, isEmpty);
        expect(rounds.calls, isEmpty);
      },
    );

    test('yanlışları tekrar kaynağı kayıtlı değilse tipli hata; depolara '
        'dokunulmaz', () async {
      final questions = _Questions(bank);
      final rounds = _Rounds({});
      final standard = StandardRoundQuestionSource(questions, rounds);

      for (final source in <RoundQuestionSource>[
        standard,
        RoutingRoundQuestionSource(standard: standard),
      ]) {
        await expectLater(
          source.load(_config(source: RoundSource.review), profileId: 1),
          throwsA(
            isA<UnsupportedRoundSourceException>().having(
              (e) => e.source,
              'source',
              RoundSource.review,
            ),
          ),
        );
      }
      expect(questions.picks, isEmpty);
      expect(questions.counts, isEmpty);
      expect(rounds.calls, isEmpty);
    });

    test('yönlendirici olağan turu olağan kaynağa verir', () async {
      final router = RoutingRoundQuestionSource(
        standard: StandardRoundQuestionSource(_Questions(bank), _Rounds({})),
      );
      expect(await router.load(_config(), profileId: 1), hasLength(10));
    });
  });

  group('IntentResolver ile aynı ölçüt (availableCount == yüklenen sayı)', () {
    final catalog = aliasCatalog();
    // (başlık, kayıtlı ayar, yaş, banka, son turlar)
    final cases =
        <
          (
            String,
            ProfileSettings,
            int,
            List<Question>,
            List<Set<String>> Function(List<Question>),
          )
        >[
          (
            'Karışık konu, orta zorluk',
            ProfileSettings(),
            35,
            bank,
            (_) => const [],
          ),
          (
            'seçili konular, karışık zorluk',
            ProfileSettings(
              topics: SelectedTopics(['ilmihal.namaz', 'iman.melekler']),
              difficulty: Difficulty.mixed,
              count: 20,
            ),
            35,
            bank,
            (_) => const [],
          ),
          (
            'grup seçimi, zor',
            ProfileSettings(
              topics: SelectedTopics(['ilmihal']),
              difficulty: Difficulty.hard,
            ),
            35,
            bank,
            (_) => const [],
          ),
          (
            'çocuk seviyesi: seviyeye uymayan konu çıkar',
            ProfileSettings(difficulty: Difficulty.mixed, count: 20),
            8,
            bank,
            (_) => const [],
          ),
          (
            'bankada az soru: 20 istendi',
            ProfileSettings(difficulty: Difficulty.mixed, count: 20),
            35,
            _bank(perCell: 1).take(14).toList(),
            (_) => const [],
          ),
          (
            'bütün sorular son 5 turda sorulmuş: sayı yine aynı',
            ProfileSettings(difficulty: Difficulty.mixed, count: 20),
            35,
            bank,
            (all) => [
              for (var r = 0; r < 5; r++)
                {for (final q in all.skip(r * 12).take(12)) q.id},
            ],
          ),
        ];

    for (final (title, settings, age, questionsOf, recentOf) in cases) {
      test(title, () async {
        final questions = _Questions(questionsOf);
        final rules = AgeRules.forAge(age);
        final plan = await IntentResolver(questions).resolveSettings(
          settings,
          rules: rules,
          catalog: catalog,
        ) as RoundPlan;
        final config = plan.config;
        final rounds = _Rounds({9: recentOf(questionsOf)});

        final loaded = await StandardRoundQuestionSource(
          questions,
          rounds,
        ).load(config, profileId: 9);

        // Çözümleyicinin saydığı soru sayısı, yüklenen soru sayısıdır.
        expect(loaded, hasLength(config.questionCount), reason: title);
        expect(loaded.map((q) => q.id).toSet(), hasLength(loaded.length));
        // İkisi de aynı seviye, zorluk ve konu süzgecini kullanır.
        final counted = questions.counts.single;
        final picked = questions.picks.single;
        expect(picked.level, counted.level);
        expect(picked.difficulty, counted.difficulty);
        expect(picked.topicIds, counted.topicIds);
        expect(await questions.count(picked), config.availableCount);
        for (final question in loaded) {
          expect(question.levels, contains(config.level));
          if (config.difficulty != Difficulty.mixed) {
            expect(question.difficulty, config.difficulty);
          }
          if (config.topics.ids.isNotEmpty) {
            expect(
              config.topics.expandWith(catalog),
              contains(question.topicId),
            );
          }
        }
      });
    }
  });
}
