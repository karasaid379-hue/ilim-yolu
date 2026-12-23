/// Sonuç, sıralama, geçmiş, rozet ve yanlış tekrarı verileri (A5).
///
/// Ekranlar hesap yapmaz: bütün sayılar depolardan gelir ve `ilim_core`
/// kurallarıyla (`stats/`) düzenlenir. Hepsi etkin profile bağlıdır; tur
/// kaydından sonra [invalidateRoundData] ile yenilenir.
library;

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart' show immutable;

import '../data/data_providers.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import '../session/settings_providers.dart';

/// Etkin profilin genel ve haftalık puanı.
typedef ProfileScore = ({int total, int week});

/// Genel puan (tüm zamanlar) ve bu İstanbul haftasının puanı; profil yoksa
/// ikisi de 0.
final profileScoreProvider = FutureProvider.autoDispose<ProfileScore>((
  ref,
) async {
  final id = ref.watch(activeProfileProvider.select((p) => p?.id));
  if (id == null) return (total: 0, week: 0);
  final stats = ref.watch(roundStatsRepositoryProvider);
  final week = IstanbulWeek.of(ref.watch(clockProvider)());
  final total = await stats.scoreTotals();
  final weekly = await stats.scoreTotals(since: week.start, until: week.end);
  return (total: total[id] ?? 0, week: weekly[id] ?? 0);
});

/// Sıralama satırı: tablo kaydı ve cihazdaki profil (ad, avatar).
@immutable
final class BoardRow<E> {
  /// Bir satır.
  const BoardRow({
    required this.entry,
    required this.profile,
    required this.isMe,
  });

  /// Tablo kaydı (`ScoreEntry` ya da `FastestEntry`; sıra numarası içinde).
  final E entry;

  /// Profil.
  final Profile profile;

  /// Etkin profilin satırı mı.
  final bool isMe;
}

/// "Bu cihaz" tablosu, sıra sırasıyla.
@immutable
final class Leaderboard<E> {
  /// Bir tablo.
  const Leaderboard(this.rows);

  /// Satırlar.
  final List<BoardRow<E>> rows;

  /// Etkin profilin satırı; tabloda yoksa `null`.
  BoardRow<E>? get me {
    for (final row in rows) {
      if (row.isMe) return row;
    }
    return null;
  }
}

Future<Leaderboard<E>> _leaderboard<E>(
  Ref ref,
  Future<List<E>> Function() entries,
  int Function(E entry) profileIdOf,
) async {
  final me = ref.watch(activeProfileProvider.select((p) => p?.id));
  final profiles = ref.watch(profileListProvider.future);
  final list = await entries();
  final byId = {for (final profile in await profiles) profile.id: profile};
  return Leaderboard(
    List.unmodifiable([
      for (final entry in list)
        if (byId[profileIdOf(entry)] case final profile?)
          BoardRow<E>(entry: entry, profile: profile, isMe: profile.id == me),
    ]),
  );
}

/// Dönemin sınırları; tüm zamanlarda ikisi de `null`.
({DateTime? since, DateTime? until}) _period(BoardPeriod period, DateTime now) {
  if (period == BoardPeriod.allTime) return (since: null, until: null);
  final week = IstanbulWeek.of(now);
  return (since: week.start, until: week.end);
}

/// Süzgeçteki konu gruplarının alt konuları; Tümü'nde `null`.
Set<String>? _topicIds(BoardFilter filter, TopicCatalog catalog) =>
    filter.groupIds.isEmpty
    ? null
    : {
        for (final group in filter.groupIds)
          for (final topic in catalog.topicsInGroup(group)) topic.id,
      };

/// Puan tablosu.
final scoreBoardProvider = FutureProvider.autoDispose
    .family<Leaderboard<ScoreEntry>, BoardFilter>((ref, filter) {
      final stats = ref.watch(roundStatsRepositoryProvider);
      // Tümü'nde katalog gerekmez: soru paketi okunamasa da tablo açılır.
      final catalog = filter.groupIds.isEmpty
          ? null
          : ref.watch(topicCatalogProvider.future);
      final range = _period(filter.period, ref.watch(clockProvider)());
      return _leaderboard(ref, () async {
        return ScoreBoard.rankTotals(
          await stats.scoreTotals(
            topicIds: catalog == null ? null : _topicIds(filter, await catalog),
            difficulty: filter.difficulty,
            since: range.since,
            until: range.until,
          ),
        );
      }, (entry) => entry.profileId);
    });

/// "En hızlı" tablosu.
final fastestBoardProvider = FutureProvider.autoDispose
    .family<Leaderboard<FastestEntry>, BoardFilter>((ref, filter) {
      final stats = ref.watch(roundStatsRepositoryProvider);
      final catalog = ref.watch(topicCatalogProvider.future);
      final now = ref.watch(clockProvider)();
      final range = _period(filter.period, now);
      return _leaderboard(ref, () async {
        final topics = await catalog;
        return FastestBoard.rank(
          await stats.fastestRounds(
            topicIds: _topicIds(filter, topics),
            difficulty: filter.difficulty,
            since: range.since,
            until: range.until,
          ),
          filter: filter,
          now: now,
          groupOf: (topicId) => topics.topicById(topicId)?.groupId,
        );
      }, (entry) => entry.profileId);
    });

/// Sonuç ekranının verisi.
@immutable
final class RoundResultView {
  /// Veri.
  const RoundResultView({
    required this.round,
    required this.breakdown,
    required this.newBadges,
    required this.countsTowardScore,
    required this.speedEligible,
    required this.previousTotal,
    required this.totalScore,
    required this.previousWeek,
    required this.weekScore,
    required this.stats,
  });

  /// Tur (cevaplarıyla).
  final FinishedRound round;

  /// Puan satırları; "Bar taştı!" için `overflowed`.
  final ScoreBreakdown breakdown;

  /// Bu turun kazandırdığı rozetler.
  final List<EarnedBadge> newBadges;

  /// Genel puana giriyor mu ("Genel puana ekleniyor" yalnız bunda).
  final bool countsTowardScore;

  /// "En hızlı" tablosuna aday mı.
  final bool speedEligible;

  /// Genel puanın bu tur hariç değeri.
  final int previousTotal;

  /// Genel puan (bu tur dahil).
  final int totalScore;

  /// Bu haftanın puanı, bu tur hariç.
  final int previousWeek;

  /// Bu haftanın puanı (tur bu haftadaysa o da dahil).
  final int weekScore;

  /// Tur istatistikleri.
  final ResultStats stats;
}

/// [runId] turunun sonucu; kayıt yoksa ya da başka profilinse `null`.
final roundResultProvider = FutureProvider.autoDispose
    .family<RoundResultView?, String>((ref, runId) async {
      final id = ref.watch(activeProfileProvider.select((p) => p?.id));
      final rounds = ref.watch(roundRepositoryProvider);
      final stats = ref.watch(roundStatsRepositoryProvider);
      final badges = ref.watch(badgeRepositoryProvider);
      final round = await rounds.byRunId(runId);
      if (round == null || round.profileId != id) return null;
      final total = (await stats.scoreTotals())[id] ?? 0;
      final week = IstanbulWeek.of(ref.watch(clockProvider)());
      final weekly =
          (await stats.scoreTotals(since: week.start, until: week.end))[id] ??
          0;
      final inWeek =
          !round.finishedAt.isBefore(week.start) &&
          round.finishedAt.isBefore(week.end);
      return RoundResultView(
        round: round,
        breakdown: ScoreBreakdown.of(round),
        newBadges: await badges.byRunId(runId),
        countsTowardScore: RoundRules.countsTowardScore(round),
        speedEligible: RoundRules.qualifiesForFastest(round),
        previousTotal: total - RoundRules.scoreContribution(round),
        totalScore: total,
        previousWeek:
            weekly - (inWeek ? RoundRules.scoreContribution(round) : 0),
        weekScore: weekly,
        stats: ResultStats.of(round),
      );
    });

/// Sonuç ekranının "Tekrar oyna" ayarı: [runId] turunun konu, zorluk, sayı,
/// süre kipi ve eksi puanıyla yeni bir tur. Tekrar turunda güncel yanlışlardan
/// kurulur; yanlış kalmadıysa (ya da seçimde soru yoksa) `null`.
final replayConfigProvider = FutureProvider.autoDispose
    .family<RoundConfig?, String>((ref, runId) async {
      final id = ref.watch(activeProfileProvider.select((p) => p?.id));
      final rules = ref.watch(ageRulesProvider);
      if (id == null || rules == null) return null;
      final rounds = ref.watch(roundRepositoryProvider);
      final resolver = ref.watch(intentResolverProvider);
      final catalog = await ref.watch(topicCatalogProvider.future);
      final saved = await ref.watch(sessionSettingsProvider.future);
      final round = await rounds.byRunId(runId);
      if (round == null || round.profileId != id) return null;
      // İstenen sayı ayar kuralına (10–50, 5 adım) yuvarlanır; az soruluk
      // turda kayıtlı sayı gerçek sayıdır.
      const step = ProfileSettings.countStep;
      final count = math.min(
        ProfileSettings.maxCount,
        math.max(
          ProfileSettings.minCount,
          (round.questionCount + step - 1) ~/ step * step,
        ),
      );
      final topics = round.topicIds.isEmpty
          ? TopicSelection.mixed
          : SelectedTopics(round.topicIds);
      final settings = saved.copyWith(
        topics: topics,
        difficulty: round.difficulty,
        count: count,
        mode: round.mode,
        penalty: round.penaltyEnabled,
      );
      final resolution = round.source == RoundSource.review
          ? await resolver.resolve(
              Parsed(
                intent: QuizIntent(
                  kind: QuizIntentKind.reviewMistakes,
                  topics: round.topicIds.isEmpty ? null : topics,
                  questionCount: count,
                  timeMode: round.mode,
                ),
                source: IntentSource.rules,
              ),
              saved: settings,
              rules: rules,
              catalog: catalog,
              profileId: id,
            )
          : await resolver.resolveSettings(
              SettingsPolicy.enforce(settings, rules),
              rules: rules,
              catalog: catalog,
            );
      return resolution is RoundPlan ? resolution.config : null;
    });

/// Biten tekrar turunda "Tekrar oyna" (tur sonu katmanı): aynı ayarla
/// sorulacak yanlış kaldı mı. `onlyRound`, turun yalnız belli bir turun
/// yanlışlarından kurulduğunu söyler.
final canPlayAgainProvider = FutureProvider.autoDispose
    .family<bool, ({String runId, bool onlyRound})>((ref, key) async {
      if (key.onlyRound) {
        return await ref.watch(runReviewProvider(key.runId).future) != null;
      }
      return (await ref.watch(reviewAvailabilityProvider.future)).hasMistakes;
    });

/// İncelemede bir cevap.
@immutable
final class ReviewItem {
  /// Bir satır.
  const ReviewItem({
    required this.answer,
    required this.question,
    required this.unresolved,
  });

  /// Turdaki cevap.
  final RoundAnswerRecord answer;

  /// Soru (metin, şıklar, açıklama, hadis künyesi); pakette yoksa `null`.
  final Question? question;

  /// Soru hâlâ çözülmemiş yanlışlarda mı.
  final bool unresolved;
}

/// [runId] turunun cevapları soru sırasıyla; tur yoksa ya da başka
/// profilinse boş.
final roundAnswersProvider = FutureProvider.autoDispose
    .family<List<ReviewItem>, String>((ref, runId) async {
      final id = ref.watch(activeProfileProvider.select((p) => p?.id));
      final rounds = ref.watch(roundRepositoryProvider);
      final mistakes = ref.watch(mistakeRepositoryProvider);
      final questions = ref.watch(questionRepositoryProvider);
      final round = await rounds.byRunId(runId);
      if (round == null || round.profileId != id) return const [];
      final byId = {
        for (final question in await questions.byIds([
          for (final answer in round.answers) answer.questionId,
        ]))
          question.id: question,
      };
      final unresolved = {
        ...await mistakes.unresolvedQuestionIds(round.profileId),
      };
      return List.unmodifiable([
        for (final answer in round.answers)
          ReviewItem(
            answer: answer,
            question: byId[answer.questionId],
            unresolved: unresolved.contains(answer.questionId),
          ),
      ]);
    });

/// "Bu soruları tekrar çöz" turunun ayarı: yalnız [runId] turunun çözülmemiş
/// yanlışları, dolgu yok. Sorulacak soru yoksa `null`.
final runReviewProvider = FutureProvider.autoDispose
    .family<RoundConfig?, String>((ref, runId) async {
      final id = ref.watch(activeProfileProvider.select((p) => p?.id));
      final rules = ref.watch(ageRulesProvider);
      if (id == null || rules == null) return null;
      final rounds = ref.watch(roundRepositoryProvider);
      final planner = ref.watch(reviewPlannerProvider);
      final settings = await ref.watch(sessionSettingsProvider.future);
      final round = await rounds.byRunId(runId);
      if (round == null || round.profileId != id) return null;
      final wrong = {
        for (final answer in round.answers)
          if (!answer.correct) answer.questionId,
      };
      // Boş küme "sınırlama yok" demek olurdu.
      if (wrong.isEmpty) return null;
      final open = await planner.mistakes(
        profileId: id,
        level: rules.contentLevel,
        only: wrong,
      );
      if (open.isEmpty) return null;
      // İstenen sayı ayar kuralına uyar (10–50, 5 adım); sorulan sayı gerçek
      // yanlış sayısıdır.
      const step = ProfileSettings.countStep;
      final requested = math.min(
        ProfileSettings.maxCount,
        math.max(
          ProfileSettings.minCount,
          (open.length + step - 1) ~/ step * step,
        ),
      );
      return RoundConfig(
        topics: TopicSelection.mixed,
        difficulty: Difficulty.mixed,
        requestedCount: requested,
        availableCount: open.length,
        timeMode: settings.mode,
        penalty: SettingsPolicy.enforce(settings, rules).penalty,
        level: rules.contentLevel,
        agePreset: rules.preset,
        source: RoundSource.review,
        onlyQuestionIds: {for (final question in open) question.id},
      );
    });

/// Yanlış tekrarının durumu.
@immutable
final class ReviewAvailability {
  /// Durum.
  const ReviewAvailability(this.mistakeCount);

  /// Seviyeye uyan çözülmemiş yanlış sayısı.
  final int mistakeCount;

  /// Tekrar edilecek yanlış var mı.
  bool get hasMistakes => mistakeCount > 0;
}

/// Etkin profilin yanlış tekrarı durumu.
final reviewAvailabilityProvider =
    FutureProvider.autoDispose<ReviewAvailability>((ref) async {
      final id = ref.watch(activeProfileProvider.select((p) => p?.id));
      final rules = ref.watch(ageRulesProvider);
      if (id == null || rules == null) return const ReviewAvailability(0);
      final open = await ref
          .watch(reviewPlannerProvider)
          .mistakes(profileId: id, level: rules.contentLevel);
      return ReviewAvailability(open.length);
    });

/// Geçmiş listesinin bir satırı.
@immutable
final class HistoryItem {
  /// Satır.
  const HistoryItem({required this.round, required this.countsTowardScore});

  /// Tur (cevapsız; ayrıntı `roundAnswersProvider`'dan).
  final FinishedRound round;

  /// Sıralamaya giriyor mu; girmiyorsa "Sıralamaya girmez".
  final bool countsTowardScore;
}

/// Geçmişin yüklenen kısmı, yeniden eskiye.
@immutable
final class HistoryState {
  /// Durum.
  const HistoryState({this.items = const [], this.hasMore = false});

  /// Satırlar.
  final List<HistoryItem> items;

  /// Daha eski tur olabilir mi.
  final bool hasMore;
}

/// Sayfalı geçmiş.
final roundHistoryProvider =
    AsyncNotifierProvider.autoDispose<RoundHistory, HistoryState>(
      RoundHistory.new,
    );

/// [roundHistoryProvider]'ın denetleyicisi.
class RoundHistory extends AsyncNotifier<HistoryState> {
  /// Sayfa boyu.
  static const int pageSize = 30;

  bool _loading = false;

  @override
  Future<HistoryState> build() async {
    _loading = false;
    final id = ref.watch(activeProfileProvider.select((p) => p?.id));
    final stats = ref.watch(roundStatsRepositoryProvider);
    if (id == null) return const HistoryState();
    return _next(await stats.page(id), const []);
  }

  /// Sonraki sayfayı ekler; yükleme sürerken ve son sayfadan sonra bir şey
  /// yapmaz.
  Future<void> loadMore() async {
    final current = state.value;
    final id = ref.read(activeProfileProvider)?.id;
    if (_loading || id == null || current == null || !current.hasMore) return;
    _loading = true;
    final last = current.items.last.round;
    try {
      final page = await ref
          .read(roundStatsRepositoryProvider)
          .page(id, before: (finishedAt: last.finishedAt, runId: last.runId));
      // Beklerken liste yenilendiyse eski sayfa eklenmez.
      if (!ref.mounted || !identical(state.value, current)) return;
      state = AsyncData(_next(page, current.items));
    } finally {
      _loading = false;
    }
  }

  HistoryState _next(List<FinishedRound> page, List<HistoryItem> before) =>
      HistoryState(
        items: List.unmodifiable([
          ...before,
          for (final round in page)
            HistoryItem(
              round: round,
              countsTowardScore: RoundRules.countsTowardScore(round),
            ),
        ]),
        hasMore: page.length == pageSize,
      );
}

/// Rozet koleksiyonunun bir satırı.
@immutable
final class BadgeItem {
  /// Satır.
  const BadgeItem({required this.id, this.group, this.earnedAt});

  /// Rozet.
  final BadgeId id;

  /// Konu Ustası'nın konu grubu; öteki rozetlerde `null`.
  final TopicGroup? group;

  /// Kazanılma anı (UTC); kilitliyse `null`.
  final DateTime? earnedAt;

  /// Kazanıldı mı.
  bool get earned => earnedAt != null;
}

/// Bütün rozetler ([BadgeId] sırasıyla; Konu Ustası her konu grubu için bir
/// satır), kazanılanlarda tarihiyle.
final badgeCollectionProvider = FutureProvider.autoDispose<List<BadgeItem>>((
  ref,
) async {
  final id = ref.watch(activeProfileProvider.select((p) => p?.id));
  if (id == null) return const [];
  final badges = ref.watch(badgeRepositoryProvider);
  final catalog = await ref.watch(topicCatalogProvider.future);
  final earned = {
    for (final badge in await badges.earned(id))
      (badge.id, badge.detail): badge.earnedAt,
  };
  return List.unmodifiable([
    for (final badge in BadgeId.values)
      if (badge == BadgeId.topicMaster)
        for (final group in catalog.groups)
          BadgeItem(
            id: badge,
            group: group,
            earnedAt: earned[(badge, group.id)],
          )
      else
        BadgeItem(id: badge, earnedAt: earned[(badge, '')]),
  ]);
});

/// Bir konu grubunun başarısı.
typedef TopicSuccess = ({TopicGroup group, TopicStat stat});

/// Etkin profilin konu grubu başına başarısı (soru başına ilk cevap), katalog
/// sırasıyla; cevabı olmayan grup boş sayımla yer alır.
final topicSuccessProvider = FutureProvider.autoDispose<List<TopicSuccess>>((
  ref,
) async {
  final id = ref.watch(activeProfileProvider.select((p) => p?.id));
  if (id == null) return const [];
  final stats = ref.watch(roundStatsRepositoryProvider);
  final catalog = await ref.watch(topicCatalogProvider.future);
  final byGroup = <String, TopicStat>{};
  for (final entry in (await stats.topicStats(id)).entries) {
    final group = catalog.topicById(entry.key)?.groupId;
    if (group == null) continue;
    final sum = byGroup[group] ?? TopicStat.empty;
    byGroup[group] = TopicStat(
      answered: sum.answered + entry.value.answered,
      correct: sum.correct + entry.value.correct,
    );
  }
  return List.unmodifiable([
    for (final group in catalog.groups)
      (group: group, stat: byGroup[group.id] ?? TopicStat.empty),
  ]);
});

/// Tur kaydından sonra kayda bağlı bütün verileri yeniler. Ekranın kendisi
/// kapanmış olabilir; bu yüzden kap üzerinden çağrılır.
void invalidateRoundData(ProviderContainer container) {
  container
    ..invalidate(dailyProgressProvider)
    ..invalidate(profileScoreProvider)
    ..invalidate(scoreBoardProvider)
    ..invalidate(fastestBoardProvider)
    ..invalidate(roundResultProvider)
    ..invalidate(roundAnswersProvider)
    ..invalidate(runReviewProvider)
    ..invalidate(replayConfigProvider)
    ..invalidate(canPlayAgainProvider)
    ..invalidate(reviewAvailabilityProvider)
    ..invalidate(roundHistoryProvider)
    ..invalidate(badgeCollectionProvider)
    ..invalidate(topicSuccessProvider);
}
