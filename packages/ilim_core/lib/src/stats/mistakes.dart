/// Yanlışlar, zayıf konular ve tekrar turunun soru listesi.
library;

import 'package:meta/meta.dart';

import '../content/question.dart';
import '../user/models.dart';
import 'answer_order.dart';
import 'round_rules.dart';

/// Soru başına bir cevabın sayıldığı konu sayımı.
@immutable
final class TopicStat {
  /// Bir sayım.
  const TopicStat({required this.answered, required this.correct});

  /// Boş sayım.
  static const TopicStat empty = TopicStat(answered: 0, correct: 0);

  /// Farklı soru sayısı.
  final int answered;

  /// Doğru sayısı.
  final int correct;

  /// Bir cevap eklenmiş kopya.
  TopicStat add({required bool correct}) => TopicStat(
    answered: answered + 1,
    correct: this.correct + (correct ? 1 : 0),
  );

  @override
  bool operator ==(Object other) =>
      other is TopicStat &&
      other.answered == answered &&
      other.correct == correct;

  @override
  int get hashCode => Object.hash(answered, correct);

  @override
  String toString() => 'TopicStat($correct/$answered)';
}

/// Yanlış ve zayıf konu kuralları. Depo SQL'i bunların eşdeğeridir.
abstract final class MistakeRules {
  /// Zayıf konu hesabının penceresi.
  static const Duration weakTopicWindow = Duration(days: 30);

  /// Bu yüzdenin altındaki alt konu zayıftır.
  static const int weakTopicPercent = 70;

  /// Çözülmemiş yanlışlar: son cevabı doğru olmayan sorular (süre dolması
  /// dahil), son cevabı en yeni olandan eskiye. Tekrar turları da sayılır.
  static List<String> unresolved(
    Iterable<FinishedRound> rounds, {
    required int profileId,
  }) {
    // Ekleme sırası son cevabın sırasıdır.
    final last = <String, bool>{};
    for (final round in chronologicalRounds(rounds, profileId: profileId)) {
      for (final answer in answersInOrder(round)) {
        last
          ..remove(answer.questionId)
          ..[answer.questionId] = answer.correct;
      }
    }
    return [
      for (final entry in last.entries.toList().reversed)
        if (!entry.value) entry.key,
    ];
  }

  /// Alt konu başına sayım: yalnız olağan turlar, soru başına ilk cevap.
  /// [since] verilirse yalnız o andan (dahil) sonraki turlar ve o penceredeki
  /// ilk cevap. Konusu kayıtlı olmayan cevap sayılmaz.
  static Map<String, TopicStat> topicStats(
    Iterable<FinishedRound> rounds, {
    required int profileId,
    DateTime? since,
  }) {
    final seen = <String>{};
    final stats = <String, TopicStat>{};
    for (final round in chronologicalRounds(rounds, profileId: profileId)) {
      if (!RoundRules.isRegular(round)) continue;
      if (since != null && round.finishedAt.isBefore(since)) continue;
      for (final answer in answersInOrder(round)) {
        if (!seen.add(answer.questionId)) continue;
        final topic = answer.topicId;
        if (topic == null) continue;
        stats[topic] = (stats[topic] ?? TopicStat.empty).add(
          correct: answer.correct,
        );
      }
    }
    return stats;
  }

  /// Sayım zayıf mı: başarı `%70`'in altında.
  static bool isWeak(TopicStat stat) =>
      stat.answered > 0 &&
      stat.correct * 100 < weakTopicPercent * stat.answered;

  /// Son 30 günün zayıf alt konuları, kimlik sırasıyla.
  static List<String> weakTopics(
    Iterable<FinishedRound> rounds, {
    required int profileId,
    required DateTime now,
  }) {
    final stats = topicStats(
      rounds,
      profileId: profileId,
      since: now.subtract(weakTopicWindow),
    );
    return [
      for (final entry in stats.entries)
        if (isWeak(entry.value)) entry.key,
    ]..sort();
  }
}

/// Tekrar turunun soruları.
@immutable
final class ReviewPlan {
  /// Planı kurar: önce [mistakes] (verilen sırayla), en az bir yanlış varsa
  /// eksik kısım [fill]'den. Aynı soru iki kez girmez; [fill]'de yanlış
  /// listesindeki soru atlanır. Yetmezse liste gerçek sayıda kalır (yapay
  /// dolgu yok). Hiç yanlış yoksa boştur.
  factory ReviewPlan.build({
    required Iterable<Question> mistakes,
    required Iterable<Question> fill,
    required int count,
  }) {
    RangeError.checkNotNegative(count, 'count');
    final seen = <String>{};
    final wrong = [
      for (final question in mistakes)
        if (seen.add(question.id)) question,
    ];
    final questions = wrong.take(count).toList();
    final mistakeCount = questions.length;
    if (mistakeCount > 0) {
      for (final question in fill) {
        if (questions.length >= count) break;
        if (seen.add(question.id)) questions.add(question);
      }
    }
    return ReviewPlan._(List.unmodifiable(questions), mistakeCount, count);
  }

  const ReviewPlan._(this.questions, this.mistakeCount, this.requested);

  /// Sorulacak sorular: yanlışlar önde.
  final List<Question> questions;

  /// Listedeki yanlış sayısı.
  final int mistakeCount;

  /// İstenen soru sayısı.
  final int requested;

  /// Zayıf konulardan gelen dolgu sayısı.
  int get fillCount => questions.length - mistakeCount;

  /// Tekrar edilecek yanlış yok.
  bool get isEmpty => questions.isEmpty;

  /// İstenenden az soru var.
  bool get isInsufficient => !isEmpty && questions.length < requested;
}
