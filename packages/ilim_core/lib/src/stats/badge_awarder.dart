/// Kayıttan sonraki artımlı rozet değerlendirmesi.
library;

import '../user/models.dart';
import '../user/repositories.dart';
import 'badges.dart';
import 'leaderboards.dart';
import 'mistakes.dart';
import 'round_rules.dart';

/// Yeni kaydedilen turdan sonra henüz kazanılmamış rozetleri depo
/// sayaçlarıyla değerlendirir; bütün geçmişi yüklemez.
///
/// Sonuç, aynı geçmişin [BadgeRules.firstEarned] ile baştan oynatılmasıyla
/// aynıdır. Geri tarama bekliyorsa ([BadgeRepository.historyComplete] yanlış)
/// hiçbir şey verilmez: rozetleri geri tarama, kazandıran turun tarihiyle
/// verir. Bir çağrı hata alırsa çağıran
/// [BadgeRepository.markHistoryIncomplete] ile geri taramayı ister.
final class BadgeAwarder {
  /// Bir değerlendirici.
  const BadgeAwarder({required this._stats, required this._badges});

  final RoundStatsRepository _stats;
  final BadgeRepository _badges;

  /// [round] kaydedildikten sonra çağrılır; bu turla kazanılanları yazar ve
  /// döndürür. Aynı turla yeniden çağrılınca bir şey yazmaz.
  Future<List<EarnedBadge>> awardAfter(
    FinishedRound round, {
    required TopicGroupOf groupOf,
  }) async {
    if (!await _badges.historyComplete()) return const [];
    final profileId = round.profileId;
    final owned = <BadgeKey>{
      for (final badge in await _badges.earned(profileId))
        (badge.id, badge.detail),
    };
    final keys = <BadgeKey>[];
    bool missing(BadgeId id, [String detail = '']) =>
        !owned.contains((id, detail));
    void add(BadgeId id, [String detail = '']) {
      if (missing(id, detail)) keys.add((id, detail));
    }

    if (RoundRules.isRegular(round)) {
      add(BadgeId.firstStep);
      if (round.bestStreak >= BadgeRules.streakMasterStreak) {
        add(BadgeId.streakMaster);
      }
      if (round.bestStreak >= BadgeRules.streakChampionStreak) {
        add(BadgeId.streakChampion);
      }
      // Yalnız bu turun dokunduğu gruplar değişmiş olabilir.
      final groups = <String>{};
      for (final answer in round.answers) {
        final topic = answer.topicId;
        final group = topic == null ? null : groupOf(topic);
        if (group != null && missing(BadgeId.topicMaster, group)) {
          groups.add(group);
        }
      }
      if (groups.isNotEmpty) {
        final sums = <String, TopicStat>{};
        final stats = await _stats.topicStats(profileId);
        for (final MapEntry(key: topic, value: stat) in stats.entries) {
          final group = groupOf(topic);
          if (group == null) continue;
          final sum = sums[group] ?? TopicStat.empty;
          sums[group] = TopicStat(
            answered: sum.answered + stat.answered,
            correct: sum.correct + stat.correct,
          );
        }
        for (final group in groups) {
          if (BadgeRules.masters(sums[group] ?? TopicStat.empty)) {
            add(BadgeId.topicMaster, group);
          }
        }
      }
    }
    if (RoundRules.isStandardUntimed(round) &&
        missing(BadgeId.patientReader) &&
        await _stats.standardUntimedCount(profileId) >=
            BadgeRules.patientReaderRounds) {
      add(BadgeId.patientReader);
    }
    if (missing(BadgeId.sevenDays) &&
        BadgeRules.hasConsecutiveDays(await _stats.localDays(profileId))) {
      add(BadgeId.sevenDays);
    }
    final awards = <EarnedBadge>[
      for (final (id, detail) in keys)
        (
          profileId: profileId,
          id: id,
          detail: detail,
          runId: round.runId,
          earnedAt: round.finishedAt,
        ),
    ];
    await _badges.award(awards, evaluatedRunId: round.runId);
    return awards;
  }
}
