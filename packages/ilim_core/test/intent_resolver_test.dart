import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/alias_catalog.dart';
import 'support/fake_review.dart';

/// Sayıyı ölçüte göre veren sahte banka; çağrıları kaydeder.
final class _FakeQuestions implements QuestionRepository {
  _FakeQuestions(this.countFor);

  final int Function(QuestionCriteria criteria) countFor;
  final List<QuestionCriteria> calls = [];

  @override
  Future<int> count(QuestionCriteria criteria) async {
    calls.add(criteria);
    return countFor(criteria);
  }

  @override
  Future<List<Question>> pick(QuestionCriteria criteria) =>
      throw UnimplementedError();

  @override
  Future<List<Question>> byIds(List<String> ids) => throw UnimplementedError();

  @override
  Future<List<Question>> search(String query, {int limit = 20}) =>
      throw UnimplementedError();
}

Parsed _parsed({
  QuizIntentKind kind = QuizIntentKind.createRound,
  TopicSelection? topics,
  int? count,
  Difficulty? difficulty,
  QuizMode? time,
  int? requested,
}) => Parsed(
  intent: QuizIntent(
    kind: kind,
    topics: topics,
    questionCount: count,
    difficulty: difficulty,
    timeMode: time,
  ),
  source: IntentSource.rules,
  requestedCount: requested,
);

void main() {
  final catalog = aliasCatalog();
  final adult = AgeRules.forAge(35);
  final child = AgeRules.forAge(8); // filiz, eksi puan yok

  test(
    'planlayıcı yoksa tekrar niyeti ReviewEmpty; banka sorgulanmaz',
    () async {
      final questions = _FakeQuestions((_) => 100);
      final result = await IntentResolver(questions).resolve(
        _parsed(kind: QuizIntentKind.reviewMistakes),
        saved: ProfileSettings(),
        rules: adult,
        catalog: catalog,
      );
      expect(result, const ReviewEmpty());
      expect(questions.calls, isEmpty);
    },
  );

  group('yanlış tekrarı', () {
    final bank = ReviewBank([
      reviewQuestion('y1'),
      reviewQuestion('y2', topicId: 'ilmihal.oruc'),
      for (var i = 0; i < 20; i++) reviewQuestion('d$i'),
    ]);

    Future<IntentResolution> resolve(
      FakeMistakes mistakes, {
      TopicSelection? topics,
      int? count,
      AgeRules? rules,
    }) =>
        IntentResolver(
          _FakeQuestions((_) => 100),
          review: ReviewPlanner(bank, mistakes, const FixedClock()),
        ).resolve(
          _parsed(
            kind: QuizIntentKind.reviewMistakes,
            topics: topics,
            count: count,
          ),
          saved: ProfileSettings(
            topics: SelectedTopics(['ilmihal.oruc']),
            difficulty: Difficulty.hard,
            count: 20,
            mode: QuizMode.relaxed,
          ),
          rules: rules ?? adult,
          catalog: catalog,
          profileId: 3,
        );

    test('yanlış varsa tekrar planı; kayıtlı konu daraltmaz', () async {
      final plan = await resolve(
        FakeMistakes(unresolved: ['y1', 'y2'], weak: ['ilmihal.namaz']),
      ) as RoundPlan;
      expect(plan.config.source, RoundSource.review);
      expect(plan.config.topics, TopicSelection.mixed);
      expect(plan.config.difficulty, Difficulty.mixed);
      expect(plan.config.timeMode, QuizMode.relaxed);
      expect(plan.config.questionCount, 20);
      expect(plan.notices, [
        FromSavedSetting({SettingField.questionCount, SettingField.timeMode}),
      ]);
    });

    test('yetersiz soru: gerçek sayı ve not', () async {
      final plan = await resolve(
        FakeMistakes(unresolved: ['y1', 'y2']),
        count: 10,
      ) as RoundPlan;
      expect(plan.config.questionCount, 2);
      expect(plan.config.hasFewQuestions, isTrue);
      expect(
        plan.notices,
        contains(const FewQuestions(requested: 10, available: 2)),
      );
    });

    test('niyetteki konu sınırlar', () async {
      final plan = await resolve(
        FakeMistakes(unresolved: ['y1', 'y2']),
        topics: SelectedTopics(['ilmihal.oruc']),
      ) as RoundPlan;
      expect(plan.config.topics, SelectedTopics(['ilmihal.oruc']));
      expect(plan.config.questionCount, 1);
    });

    test('hiç yanlış yoksa ReviewEmpty', () async {
      final result = await resolve(FakeMistakes(weak: ['ilmihal.namaz']));
      expect(result, const ReviewEmpty());
      expect(result.hashCode, const ReviewEmpty().hashCode);
    });
  });

  test('null alanlar kayıtlı ayardan gelir ve bildirilir', () async {
    final saved = ProfileSettings(
      topics: SelectedTopics(['ilmihal.oruc']),
      difficulty: Difficulty.hard,
      count: 30,
      mode: QuizMode.relaxed,
      penalty: true,
    );
    final result = await IntentResolver(
      _FakeQuestions((_) => 100),
    ).resolve(_parsed(count: 20), saved: saved, rules: adult, catalog: catalog);
    final plan = result as RoundPlan;
    expect(plan.config.topics, SelectedTopics(['ilmihal.oruc']));
    expect(plan.config.difficulty, Difficulty.hard);
    expect(plan.config.requestedCount, 20);
    expect(plan.config.timeMode, QuizMode.relaxed);
    expect(plan.config.penalty, isTrue);
    expect(plan.config.level, AgeLevel.yetiskin);
    expect(plan.config.agePreset, AgePreset.thirteenAndUp);
    expect(plan.notices, [
      FromSavedSetting({
        SettingField.topics,
        SettingField.difficulty,
        SettingField.timeMode,
      }),
    ]);
  });

  test('bütün alanlar doluysa kayıtlı ayar notu yok', () async {
    final result = await IntentResolver(_FakeQuestions((_) => 100)).resolve(
      _parsed(
        topics: TopicSelection.mixed,
        count: 15,
        difficulty: Difficulty.easy,
        time: QuizMode.untimed,
      ),
      saved: ProfileSettings(),
      rules: adult,
      catalog: catalog,
    );
    final plan = result as RoundPlan;
    expect(plan.notices, isEmpty);
    expect(plan.config.topics, TopicSelection.mixed);
  });

  test(
    'ayrıştırıcının yuvarladığı sayı CountAdjusted ile bildirilir',
    () async {
      final result = await IntentResolver(_FakeQuestions((_) => 100)).resolve(
        _parsed(
          topics: TopicSelection.mixed,
          count: 10,
          difficulty: Difficulty.easy,
          time: QuizMode.classic,
          requested: 12,
        ),
        saved: ProfileSettings(),
        rules: adult,
        catalog: catalog,
      );
      expect((result as RoundPlan).notices, [
        const CountAdjusted(requested: 12, adjusted: 10),
      ]);
    },
  );

  test('bankada az soru: 20 istendi, 12 var', () async {
    final result = await IntentResolver(_FakeQuestions((_) => 12))
        .resolveSettings(
          ProfileSettings(count: 20),
          rules: adult,
          catalog: catalog,
        );
    final plan = result as RoundPlan;
    expect(plan.config.questionCount, 12);
    expect(plan.config.requestedCount, 20);
    expect(plan.notices, [const FewQuestions(requested: 20, available: 12)]);
  });

  test('bankada hiç soru yoksa NoQuestions', () async {
    final result = await IntentResolver(_FakeQuestions((_) => 0))
        .resolveSettings(ProfileSettings(), rules: adult, catalog: catalog);
    expect(result, isA<NoQuestions>());
    expect((result as NoQuestions).notices, isEmpty);
  });

  test('seviye süzgeci: filiz için Risale-i Nur → hayatı önerilir', () async {
    final questions = _FakeQuestions((_) => 100);
    final result = await IntentResolver(questions).resolveSettings(
      ProfileSettings(
        topics: SelectedTopics(['risale.sozler', 'ilmihal.namaz']),
      ),
      rules: child,
      catalog: catalog,
    );
    final plan = result as RoundPlan;
    expect(plan.config.topics, SelectedTopics(['ilmihal.namaz']));
    expect(plan.config.level, AgeLevel.filiz);
    expect(plan.notices, [
      LevelFiltered(
        removedTopicIds: ['risale.sozler'],
        suggestedTopicIds: ['risale.hayat'],
      ),
    ]);
    expect(questions.calls.single.topicIds, {'ilmihal.namaz'});
    expect(questions.calls.single.level, AgeLevel.filiz);
  });

  test('seviye süzgecinden konu kalmazsa NoQuestions + öneri', () async {
    final questions = _FakeQuestions((_) => 100);
    final result = await IntentResolver(questions).resolveSettings(
      ProfileSettings(topics: SelectedTopics(['risale.sozler'])),
      rules: child,
      catalog: catalog,
    );
    expect(result, isA<NoQuestions>());
    expect((result as NoQuestions).notices, [
      LevelFiltered(
        removedTopicIds: ['risale.sozler'],
        suggestedTopicIds: ['risale.hayat'],
      ),
    ]);
    expect(questions.calls, isEmpty);
  });

  test('grup seçimi seviyeye uygun alt konulara açılır', () async {
    final questions = _FakeQuestions((_) => 100);
    final result = await IntentResolver(questions).resolveSettings(
      ProfileSettings(topics: SelectedTopics(['risale'])),
      rules: child,
      catalog: catalog,
    );
    final plan = result as RoundPlan;
    expect(plan.config.topics, SelectedTopics(['risale.hayat']));
    expect(plan.notices, [
      LevelFiltered(removedTopicIds: ['risale.sozler']),
    ]);
  });

  test('kataloğda olmayan kimlikler düşer; kalan yoksa NoQuestions', () async {
    final result = await IntentResolver(_FakeQuestions((_) => 100))
        .resolveSettings(
          ProfileSettings(topics: SelectedTopics(['kalkan.konu'])),
          rules: adult,
          catalog: catalog,
        );
    expect(result, isA<NoQuestions>());
  });

  test('karışık konu ölçüte boş konu kümesi olarak gider', () async {
    final questions = _FakeQuestions((_) => 100);
    await IntentResolver(questions).resolveSettings(
      ProfileSettings(difficulty: Difficulty.mixed, count: 25),
      rules: adult,
      catalog: catalog,
    );
    final criteria = questions.calls.single;
    expect(criteria.topicIds, isEmpty);
    expect(criteria.difficulty, Difficulty.mixed);
    expect(criteria.count, 25);
  });

  test('13 yaş altında kayıtlı eksi puan turda kapalı', () async {
    final result = await IntentResolver(_FakeQuestions((_) => 100))
        .resolveSettings(
          ProfileSettings(penalty: true),
          rules: child,
          catalog: catalog,
        );
    expect((result as RoundPlan).config.penalty, isFalse);
    expect(result.config.agePreset, AgePreset.upToTen);
  });

  test('1–3 yaş fidan içeriği kullanır', () async {
    final questions = _FakeQuestions((_) => 100);
    await IntentResolver(questions).resolveSettings(
      ProfileSettings(),
      rules: AgeRules.forAge(2),
      catalog: catalog,
    );
    expect(questions.calls.single.level, AgeLevel.fidan);
  });

  test('notların eşitliği ve metni', () {
    expect(
      FromSavedSetting({SettingField.topics}),
      FromSavedSetting({SettingField.topics}),
    );
    expect(
      FromSavedSetting({SettingField.topics}).hashCode,
      FromSavedSetting({SettingField.topics}).hashCode,
    );
    expect(
      const FewQuestions(requested: 20, available: 12).toString(),
      'FewQuestions(20, 12)',
    );
    expect(
      const CountAdjusted(requested: 12, adjusted: 10).toString(),
      'CountAdjusted(12 → 10)',
    );
    expect(
      LevelFiltered(removedTopicIds: ['a'], suggestedTopicIds: ['b']).hashCode,
      LevelFiltered(removedTopicIds: ['a'], suggestedTopicIds: ['b']).hashCode,
    );
    expect(const ReviewEmpty().toString(), 'ReviewEmpty');
  });
}
