/// "Bu cihaz" sıralamaları: puan ve "En hızlı".
///
/// Konu filtresi konu grubu kümesi düzeyindedir (boş küme = Tümü); alt konu → grup eşlemesi dışarıdan
/// ([TopicGroupOf]) verilir.
library;

import 'package:collection/collection.dart' show SetEquality;
import 'package:meta/meta.dart';

import '../content/levels.dart';
import '../user/models.dart';
import 'istanbul_week.dart';
import 'median.dart';
import 'round_rules.dart';
import 'score_breakdown.dart';

/// Alt konu kimliğinden konu grubu kimliği; bilinmiyorsa `null`.
typedef TopicGroupOf = String? Function(String topicId);

/// Sıralama dönemi.
enum BoardPeriod {
  /// Bu İstanbul haftası.
  week,

  /// Tüm zamanlar.
  allTime,
}

/// Zorluk filtresi.
enum DifficultyFilter {
  /// Tümü (varsayılan).
  all,

  /// Kolay sorular (hangi ayarlı turda olursa olsun).
  easy,

  /// Orta sorular.
  medium,

  /// Zor sorular.
  hard,

  /// Zorluk ayarı Karışık olan turların bütün soruları.
  mixed;

  /// Soru bazlı filtrelerin aradığı zorluk; [all] ve [mixed] için `null`.
  Difficulty? get questionDifficulty => switch (this) {
    all || mixed => null,
    easy => Difficulty.easy,
    medium => Difficulty.medium,
    hard => Difficulty.hard,
  };
}

/// Sıralama filtresi.
@immutable
final class BoardFilter {
  /// Filtre; varsayılan tüm zamanlar, bütün konular ve zorluklar.
  const BoardFilter({
    this.period = BoardPeriod.allTime,
    this.groupIds = const {},
    this.difficulty = DifficultyFilter.all,
  });

  /// Dönem.
  final BoardPeriod period;

  /// Seçili konu grupları; boş küme bütün konular (Tümü). Birden fazla grupta
  /// seçili gruplardan herhangi birine ait cevaplar sayılır.
  final Set<String> groupIds;

  /// Zorluk.
  final DifficultyFilter difficulty;

  /// Cevap ayıklanıyor mu (konu ya da soru bazlı zorluk).
  bool get filtersAnswers =>
      groupIds.isNotEmpty || difficulty.questionDifficulty != null;

  /// Turun tamamına bakan koşullar: dönem ve Karışık ayarı. [now] haftayı
  /// belirler.
  bool matchesRound(FinishedRound round, {required DateTime now}) =>
      (period == BoardPeriod.allTime ||
          IstanbulWeek.of(now).contains(round.finishedAt)) &&
      (difficulty != DifficultyFilter.mixed ||
          round.difficulty == Difficulty.mixed);

  /// Cevap bazlı koşullar. Konusu ya da zorluğu kayıtlı olmayan eski cevap,
  /// o alanı süzen filtreye uymaz.
  bool matchesAnswer(RoundAnswerRecord answer, TopicGroupOf groupOf) {
    if (groupIds.isNotEmpty) {
      final topic = answer.topicId;
      final group = topic == null ? null : groupOf(topic);
      if (group == null || !groupIds.contains(group)) return false;
    }
    final wanted = difficulty.questionDifficulty;
    return wanted == null || answer.difficulty == wanted;
  }

  @override
  bool operator ==(Object other) =>
      other is BoardFilter &&
      other.period == period &&
      const SetEquality<String>().equals(other.groupIds, groupIds) &&
      other.difficulty == difficulty;

  @override
  int get hashCode =>
      Object.hash(period, Object.hashAllUnordered(groupIds), difficulty);

  @override
  String toString() =>
      'BoardFilter(${period.name}, '
      '${groupIds.isEmpty ? '*' : (groupIds.toList()..sort()).join('+')}, '
      '${difficulty.name})';
}

/// Profilin genel puanı: sayılan turların toplamı. SQL toplulaştırmasının
/// referans tanımıdır.
int profileScore(Iterable<FinishedRound> rounds, {required int profileId}) =>
    rounds
        .where(
          (round) =>
              round.profileId == profileId &&
              RoundRules.countsTowardScore(round),
        )
        .fold(0, (sum, round) => sum + round.totalScore);

/// Puan tablosunun satırı.
@immutable
final class ScoreEntry {
  /// Bir satır.
  const ScoreEntry({
    required this.profileId,
    required this.score,
    required this.rank,
  });

  /// Profil.
  final int profileId;

  /// Puan.
  final int score;

  /// Sıra (1'den); eşit puan aynı sırayı paylaşır (1, 1, 3).
  final int rank;

  @override
  bool operator ==(Object other) =>
      other is ScoreEntry &&
      other.profileId == profileId &&
      other.score == score &&
      other.rank == rank;

  @override
  int get hashCode => Object.hash(profileId, score, rank);

  @override
  String toString() => 'ScoreEntry($rank. profil $profileId: $score)';
}

/// Puan tablosu.
abstract final class ScoreBoard {
  /// Profil başına puanlar: sayılan turlar, [filter]'a uyan cevaplar.
  ///
  /// Filtreye uyan cevabı (filtresizde sayılan turu) olmayan profil tabloda
  /// yoktur; puanı 0 olan vardır.
  static Map<int, int> totals(
    Iterable<FinishedRound> rounds, {
    required BoardFilter filter,
    required DateTime now,
    required TopicGroupOf groupOf,
  }) {
    final totals = <int, int>{};
    for (final round in rounds) {
      if (!RoundRules.countsTowardScore(round) ||
          !filter.matchesRound(round, now: now)) {
        continue;
      }
      var score = round.totalScore;
      if (filter.filtersAnswers) {
        final matching = [
          for (final answer in round.answers)
            if (filter.matchesAnswer(answer, groupOf)) answer,
        ];
        if (matching.isEmpty) continue;
        score = filteredRoundScore(matching);
      }
      totals.update(
        round.profileId,
        (sum) => sum + score,
        ifAbsent: () => score,
      );
    }
    return totals;
  }

  /// Hazır toplamları sıralar; eşit puanlılar profil kimliğine göre dizilir.
  static List<ScoreEntry> rankTotals(Map<int, int> totals) {
    final sorted = totals.entries.toList()
      ..sort((a, b) {
        final byScore = b.value.compareTo(a.value);
        return byScore != 0 ? byScore : a.key.compareTo(b.key);
      });
    final entries = <ScoreEntry>[];
    for (final (index, total) in sorted.indexed) {
      final tied = index > 0 && entries.last.score == total.value;
      entries.add(
        ScoreEntry(
          profileId: total.key,
          score: total.value,
          rank: tied ? entries.last.rank : index + 1,
        ),
      );
    }
    return entries;
  }

  /// [totals] + [rankTotals].
  static List<ScoreEntry> rank(
    Iterable<FinishedRound> rounds, {
    required BoardFilter filter,
    required DateTime now,
    required TopicGroupOf groupOf,
  }) => rankTotals(totals(rounds, filter: filter, now: now, groupOf: groupOf));
}

/// "En hızlı" tablosunun satırı: bir turun filtreye uyan doğru cevapları.
@immutable
final class FastestEntry {
  /// Bir satır.
  const FastestEntry({
    required this.profileId,
    required this.runId,
    required this.correctCount,
    required this.medianMs,
    required this.finishedAt,
    this.rank = 0,
  });

  /// Profil.
  final int profileId;

  /// Tur.
  final String runId;

  /// Filtreye uyan doğru cevap sayısı; ortanca bu kadar cevaptan hesaplanır.
  final int correctCount;

  /// Bu cevapların ortanca süresi (ms).
  final int medianMs;

  /// Turun bitişi.
  final DateTime finishedAt;

  /// Sıra (1'den); henüz sıralanmadıysa 0.
  final int rank;

  FastestEntry _ranked(int rank) => FastestEntry(
    profileId: profileId,
    runId: runId,
    correctCount: correctCount,
    medianMs: medianMs,
    finishedAt: finishedAt,
    rank: rank,
  );

  @override
  bool operator ==(Object other) =>
      other is FastestEntry &&
      other.profileId == profileId &&
      other.runId == runId &&
      other.correctCount == correctCount &&
      other.medianMs == medianMs &&
      other.finishedAt == finishedAt &&
      other.rank == rank;

  @override
  int get hashCode =>
      Object.hash(profileId, runId, correctCount, medianMs, finishedAt, rank);

  @override
  String toString() =>
      'FastestEntry($rank. profil $profileId: $correctCount doğru, '
      '$medianMs ms)';
}

/// "En hızlı" tablosu.
///
/// Uygunluk turun tamamına bakar ([RoundRules.qualifiesForFastest]); ölçüler
/// filtreye uyan doğru cevaplardan gelir. Bu cevaplar
/// [RoundRules.fastestMinFilteredCorrect]'ten azsa tur o filtrede tablo
/// dışıdır.
///
/// Sıralama sözleşmesi ([compare]):
/// 1. filtreye uyan doğru cevap sayısı çok olan,
/// 2. bu cevapların ortanca süresi düşük olan,
/// 3. daha eski `finishedAt`,
/// 4. `runId` artan.
///
/// Profil başına en iyi tur aynı karşılaştırıcıyla seçilir.
abstract final class FastestBoard {
  /// Sözleşmedeki karşılaştırıcı; önde olan küçüktür.
  static int compare(FastestEntry a, FastestEntry b) {
    var order = b.correctCount.compareTo(a.correctCount);
    if (order == 0) order = a.medianMs.compareTo(b.medianMs);
    if (order == 0) order = a.finishedAt.compareTo(b.finishedAt);
    if (order == 0) order = a.runId.compareTo(b.runId);
    return order;
  }

  /// [round]'un [filter] altındaki satırı; tablo dışıysa `null`.
  static FastestEntry? entryFor(
    FinishedRound round, {
    required BoardFilter filter,
    required DateTime now,
    required TopicGroupOf groupOf,
  }) {
    if (!RoundRules.qualifiesForFastest(round) ||
        !filter.matchesRound(round, now: now)) {
      return null;
    }
    final times = [
      for (final answer in round.answers)
        if (answer.correct && filter.matchesAnswer(answer, groupOf))
          answer.answerMs,
    ];
    if (times.length < RoundRules.fastestMinFilteredCorrect) return null;
    return FastestEntry(
      profileId: round.profileId,
      runId: round.runId,
      correctCount: times.length,
      medianMs: medianMs(times)!,
      finishedAt: round.finishedAt,
    );
  }

  /// Profil başına en iyi turla sıralı tablo.
  static List<FastestEntry> rank(
    Iterable<FinishedRound> rounds, {
    required BoardFilter filter,
    required DateTime now,
    required TopicGroupOf groupOf,
  }) {
    final best = <int, FastestEntry>{};
    for (final round in rounds) {
      final entry = entryFor(round, filter: filter, now: now, groupOf: groupOf);
      if (entry == null) continue;
      final current = best[entry.profileId];
      if (current == null || compare(entry, current) < 0) {
        best[entry.profileId] = entry;
      }
    }
    final sorted = best.values.toList()..sort(compare);
    return [
      for (final (index, entry) in sorted.indexed) entry._ranked(index + 1),
    ];
  }
}
