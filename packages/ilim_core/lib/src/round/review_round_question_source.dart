/// Yanlış tekrarının soru kaynağı ve kaynağa göre yönlendirme.
library;

import '../content/levels.dart';
import '../content/question.dart';
import '../content/question_selection.dart';
import '../content/repositories.dart';
import '../content/topic_selection.dart';
import '../stats/mistakes.dart';
import '../time/clock.dart';
import '../user/models.dart';
import '../user/repositories.dart';
import 'round_config.dart';
import 'round_question_source.dart';

/// Depolardan [ReviewPlan] kurar. Rehberin saydığı ile turda sorulan aynı
/// yoldan gelir.
final class ReviewPlanner {
  /// Bir planlayıcı.
  const ReviewPlanner(this._questions, this._mistakes, this._clock);

  final QuestionRepository _questions;
  final MistakeRepository _mistakes;
  final Clock _clock;

  /// Pakette olan ve [level] seviyesine uyan çözülmemiş yanlışlar, en
  /// yeniden eskiye. [topics] seçiliyse yalnız o konulardakiler; [only] boş
  /// değilse yalnız o sorular.
  Future<List<Question>> mistakes({
    required int profileId,
    required AgeLevel level,
    TopicSelection topics = TopicSelection.mixed,
    Set<String> only = const {},
  }) async {
    final ids = [
      for (final id in await _mistakes.unresolvedQuestionIds(profileId))
        if (only.isEmpty || only.contains(id)) id,
    ];
    return [
      for (final question in await _questions.byIds(ids))
        if (question.levels.contains(level) &&
            (topics.ids.isEmpty || topics.ids.contains(question.topicId)))
          question,
    ];
  }

  /// [profileId]'nin [level] seviyesindeki tekrar planı.
  ///
  /// Pakette olmayan ve seviyeye uymayan yanlışlar atlanır. [topics] alt
  /// konulara açılmış olmalıdır; seçiliyse yanlışlar da dolgu da o konularda
  /// kalır. Dolgu zayıf konulardandır ve zorluk süzülmez. [only] boş değilse
  /// yalnız o soruların yanlışları sorulur, dolgu yapılmaz.
  Future<ReviewPlan> plan({
    required int profileId,
    required AgeLevel level,
    required TopicSelection topics,
    required int count,
    Set<String> only = const {},
  }) async {
    bool inScope(String topicId) =>
        topics.ids.isEmpty || topics.ids.contains(topicId);

    final wrong = await mistakes(
      profileId: profileId,
      level: level,
      topics: topics,
      only: only,
    );
    var fill = const <Question>[];
    if (only.isEmpty && wrong.isNotEmpty && wrong.length < count) {
      final weak = [
        for (final topicId in await _mistakes.weakTopicIds(
          profileId,
          now: _clock.now(),
        ))
          if (inScope(topicId)) topicId,
      ];
      // Boş konu kümesi "Karışık" demek olurdu; zayıf konu yoksa dolgu yok.
      if (weak.isNotEmpty) {
        // Yanlışların hepsi seçildiği için `count` kadar aday, içlerinden
        // yanlışlar ayıklansa da eksik kısmı karşılar.
        fill = await _questions.pick(
          QuestionCriteria.forRound(
            level: level,
            topics: SelectedTopics(weak),
            difficulty: Difficulty.mixed,
            count: count,
          ),
        );
      }
    }
    return ReviewPlan.build(mistakes: wrong, fill: fill, count: count);
  }
}

/// Yanlış tekrarı turunun kaynağı.
final class ReviewRoundQuestionSource implements RoundQuestionSource {
  /// Bir kaynak.
  const ReviewRoundQuestionSource(this._planner);

  final ReviewPlanner _planner;

  @override
  Future<List<Question>> load(
    RoundConfig config, {
    required int profileId,
  }) async {
    if (config.source != RoundSource.review) {
      throw UnsupportedRoundSourceException(config.source);
    }
    final plan = await _planner.plan(
      profileId: profileId,
      level: config.level,
      topics: config.topics,
      count: config.questionCount,
      only: config.onlyQuestionIds,
    );
    return plan.questions;
  }
}

/// [RoundConfig.source]'a göre doğru kaynağa yönlendirir.
final class RoutingRoundQuestionSource implements RoundQuestionSource {
  /// [review] verilmezse tekrar turu [UnsupportedRoundSourceException] atar.
  const RoutingRoundQuestionSource({required this._standard, this._review});

  final RoundQuestionSource _standard;
  final RoundQuestionSource? _review;

  @override
  Future<List<Question>> load(
    RoundConfig config, {
    required int profileId,
  }) async {
    final source = switch (config.source) {
      RoundSource.standard => _standard,
      RoundSource.review => _review,
    };
    if (source == null) throw UnsupportedRoundSourceException(config.source);
    return source.load(config, profileId: profileId);
  }
}
