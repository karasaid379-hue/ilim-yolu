/// Tekrar testleri için sahte banka ve yanlış deposu. Dinî içerik yoktur.
library;

import 'package:ilim_core/ilim_core.dart';

/// Kukla soru.
Question reviewQuestion(
  String id, {
  String topicId = 'ilmihal.namaz',
  List<AgeLevel> levels = AgeLevel.values,
}) => Question(
  id: id,
  topicId: topicId,
  levels: levels,
  difficulty: Difficulty.easy,
  text: 'Kukla soru $id',
  choices: const ['Kukla A', 'Kukla B'],
  answerIndex: 0,
  explanation: 'Kukla açıklama.',
  status: QuestionStatus.approved,
  version: 1,
);

/// `byIds` ve `pick` veren banka; `pick` ölçüte uyanların ilk `count`'u.
final class ReviewBank implements QuestionRepository {
  ReviewBank(this.all);

  final List<Question> all;

  final List<QuestionCriteria> picks = [];

  @override
  Future<List<Question>> byIds(List<String> ids) async {
    final byId = {for (final q in all) q.id: q};
    return [for (final id in ids) ?byId[id]];
  }

  @override
  Future<List<Question>> pick(QuestionCriteria criteria) async {
    picks.add(criteria);
    return all
        .where(
          (q) =>
              q.levels.contains(criteria.level) &&
              (criteria.topicIds.isEmpty ||
                  criteria.topicIds.contains(q.topicId)),
        )
        .take(criteria.count)
        .toList();
  }

  @override
  Future<int> count(QuestionCriteria criteria) =>
      throw UnimplementedError('tekrar count çağırmaz');

  @override
  Future<List<Question>> search(String query, {int limit = 20}) =>
      throw UnimplementedError('tekrar search çağırmaz');
}

/// Hazır listeler veren yanlış deposu.
final class FakeMistakes implements MistakeRepository {
  FakeMistakes({this.unresolved = const [], this.weak = const []});

  final List<String> unresolved;
  final List<String> weak;

  /// İstenen profiller.
  final List<int> profiles = [];

  @override
  Future<List<String>> unresolvedQuestionIds(int profileId) async {
    profiles.add(profileId);
    return unresolved;
  }

  @override
  Future<List<String>> weakTopicIds(
    int profileId, {
    required DateTime now,
  }) async => weak;
}

/// Sabit saat.
final class FixedClock implements Clock {
  const FixedClock();

  @override
  DateTime now() => DateTime.utc(2026, 3, 10);
}
