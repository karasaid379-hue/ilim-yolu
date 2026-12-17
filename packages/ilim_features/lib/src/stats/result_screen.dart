/// Tur sonucu (`/sonuc/:runId`): puan dökümü, istatistikler, genel puan, yeni
/// rozet, hadis künyeleri ve sonraki adımlar.
///
/// Geçmişten açılan eski turda genel puana ekleme akışı ve açılış animasyonu
/// yoktur; turda kazanılan rozet "Bu turda kazanıldı" diye yazılır.
///
/// Ekran hesap yapmaz: bütün sayılar [roundResultProvider]'dan gelir. Yerleşim
/// `ilim_ui`'daki [IyResultLayout]'tadır; burada yalnız veri bağlanır.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../routing/paths.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import 'stats_providers.dart';

/// Başlıkta yazılacak ad: uzunsa kısaltılır, böylece başlık taşmaz.
String shortDisplayName(String name, {int max = 14}) {
  final trimmed = name.trim();
  final runes = trimmed.runes.toList();
  if (runes.length <= max) return trimmed;
  return '${String.fromCharCodes(runes.take(max - 1)).trimRight()}…';
}

/// Tur sonucu ekranı.
class ResultScreen extends ConsumerWidget {
  /// Ekran. [runId] sonucu gösterilecek turun kimliğidir.
  const ResultScreen({
    required this.runId,
    this.justFinished = false,
    super.key,
  });

  /// Turun kimliği.
  final String runId;

  /// Tur az önce mi bitti (yarışma ekranından gelindi).
  final bool justFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(roundResultProvider(runId));
    // Geri: önceki sayfa yoksa (tur ekranından gelindi) ana ekran.
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(homePath);
      },
      child: switch (result) {
        AsyncValue(:final value?) => IlimPage(
          veil: true,
          body: _Result(runId: runId, view: value, justFinished: justFinished),
        ),
        AsyncValue(isLoading: true) => const IlimPage(
          veil: true,
          body: SizedBox.shrink(),
        ),
        _ => const ResultUnavailablePage(),
      },
    );
  }
}

/// Kaydı olmayan (ya da başka profile ait) tur.
class ResultUnavailablePage extends StatelessWidget {
  /// Sayfa.
  const ResultUnavailablePage({super.key});

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return IlimPage(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(pageGutter(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.l,
          children: [
            IySurface(
              padding: EdgeInsets.all(iy.spacing.l),
              child: IyNotice(
                glyph: IyGlyph.clockSimple,
                text: l10n.resultUnavailable,
              ),
            ),
            IyButton(
              label: l10n.roundBackHome,
              onPressed: () => context.go(homePath),
            ),
          ],
        ),
      ),
    );
  }
}

class _Result extends ConsumerWidget {
  const _Result({
    required this.runId,
    required this.view,
    required this.justFinished,
  });

  final String runId;
  final RoundResultView view;
  final bool justFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final formal = isFormal(context);
    final catalog = ref.watch(topicCatalogProvider).value;
    final answers = ref.watch(roundAnswersProvider(runId)).value;
    final replay = ref.watch(replayConfigProvider(runId)).value;
    final name = shortDisplayName(
      ref.watch(activeProfileProvider.select((p) => p?.name)) ?? '',
    );
    final round = view.round;
    final stats = view.stats;
    final average = stats.averageMs;
    final mistakes = stats.wrong + stats.late > 0;

    String seconds(int ms) => l10n.boardMedianSeconds(ms / 1000);
    String groupName(String id) => catalog?.groupById(id)?.name ?? id;

    final hadith = <String>[
      for (final item in answers ?? const <ReviewItem>[])
        if (item.question?.hadith case final ref?)
          l10n.hadithShortRef(
            ref.collection,
            ref.number,
            hadithGradeLabel(l10n, ref.grade),
          ),
    ];

    String signed(int value) => value < 0 ? '−${-value}' : '$value';
    final scoreRows = <IyScoreRow>[
      for (final (i, time) in stats.answerTimes.indexed)
        () {
          final score = stats.answerScores[i];
          final result = switch (time.result) {
            AnswerResult.correct => l10n.resultStatCorrect,
            AnswerResult.wrong => l10n.resultStatWrong,
            AnswerResult.timeout => l10n.resultStatLate,
          };
          final points = signed(score.points);
          final bonus = score.bonus > 0 ? '+${score.bonus}' : null;
          return IyScoreRow(
            number: i + 1,
            kind: switch (time.result) {
              AnswerResult.correct => IyResultGlyphKind.tick,
              AnswerResult.wrong => IyResultGlyphKind.cross,
              AnswerResult.timeout => IyResultGlyphKind.clock,
            },
            resultLabel: result,
            // Süre dolduysa cevap süresi anlamsızdır.
            timeLabel: time.result == AnswerResult.timeout
                ? null
                : seconds(time.ms),
            pointsLabel: points,
            bonusLabel: bonus,
            semanticLabel: bonus == null
                ? l10n.resultPointsRow(i + 1, result, points)
                : l10n.resultPointsRowBonus(i + 1, result, points, bonus),
          );
        }(),
    ];

    return IyResultLayout(
      title: switch ((formal, name.isEmpty)) {
        (true, true) => l10n.resultTitle,
        (true, false) => l10n.resultTitleNamedFormal(name),
        (false, true) => l10n.resultCheer,
        (false, false) => l10n.resultCheerNamed(trUpper(name)),
      },
      setup: roundSetupSummary(l10n, round, catalog),
      close: IlimIconButton(
        glyph: IyGlyph.close,
        label: l10n.roundBackHome,
        onPressed: () => context.go(homePath),
      ),
      breakdown: view.breakdown,
      capacity: round.barCapacity,
      animate: justFinished,
      headline: l10n.resultCorrectOfTotal(stats.questionCount, stats.correct),
      stats: IyStatStrip(
        stats: [
          IyStat(
            value: '${stats.correct}',
            label: l10n.resultStatCorrect,
            tone: IyStatTone.correct,
          ),
          IyStat(
            value: '${stats.wrong}',
            label: l10n.resultStatWrong,
            tone: IyStatTone.wrong,
          ),
          // Süresiz turda süre dolmaz.
          IyStat(
            value: '${stats.late}',
            label: l10n.resultStatLate,
            tone: IyStatTone.late,
          ),
          IyStat(
            value: '${stats.bestStreak}',
            label: l10n.resultStatStreak,
            tone: IyStatTone.streak,
          ),
          if (average != null)
            IyStat(
              value: seconds(average),
              label: l10n.resultStatAverage,
              tone: IyStatTone.time,
            ),
        ],
      ),
      ranking: !view.countsTowardScore
          ? IyNotice(glyph: IyGlyph.clockSimple, text: l10n.historyNotRanked)
          : justFinished
          ? IyGeneralScoreCard(
              added: round.totalScore,
              previousTotal: view.previousTotal,
              total: view.totalScore,
              previousWeek: view.previousWeek,
              week: view.weekScore,
              delay: IyResultSummary.revealDuration(IyTheme.of(context).motion),
            )
          : null,
      badges: [
        for (final badge in view.newBadges)
          IyBadgeLine(
            icon: badgeMedal(badge.id, group: badge.detail),
            kicker: justFinished ? l10n.resultNewBadge : l10n.resultRoundBadge,
            name: badgeName(l10n, badge.id, group: groupName(badge.detail)),
            description: badgeDescription(
              l10n,
              badge.id,
              formal: formal,
              group: groupName(badge.detail),
            ),
          ),
      ],
      hadith: hadith.isEmpty
          ? null
          : IyInfoLines(title: l10n.resultHadithTitle, lines: hadith),
      scoreList: scoreRows.isEmpty ? null : IyAnswerScoreList(rows: scoreRows),
      chart: IyAnswerTimeChart(
        bars: [
          for (final (i, time) in stats.answerTimes.indexed)
            IyTimeBar(
              fraction: time.ms / stats.timeScaleMs,
              kind: switch (time.result) {
                AnswerResult.correct => IyResultGlyphKind.tick,
                AnswerResult.wrong => IyResultGlyphKind.cross,
                AnswerResult.timeout => IyResultGlyphKind.clock,
              },
              valueLabel: l10n.resultTimeValue(time.ms / 1000),
              semanticLabel: switch (time.result) {
                AnswerResult.correct => l10n.resultTimeCorrect(
                  i + 1,
                  seconds(time.ms),
                ),
                AnswerResult.wrong => l10n.resultTimeWrong(
                  i + 1,
                  seconds(time.ms),
                ),
                AnswerResult.timeout => l10n.resultTimeLate(i + 1),
              },
            ),
        ],
      ),
      actions: IyResultActions(
        primaryLabel: replay == null ? null : l10n.roundPlayAgain,
        onPrimary: replay == null
            ? null
            : () {
                ref.read(pendingRoundProvider.notifier).start(replay);
                context.go(roundPath);
              },
        reviewLabel: mistakes ? l10n.resultReviewMistakes : null,
        onReview: () =>
            context.go(reviewLocation(runId, justFinished: justFinished)),
        noReviewNote: mistakes
            ? null
            : formal
            ? l10n.reviewNoMistakesFormal
            : l10n.reviewNoMistakes,
        leaderboardLabel: l10n.resultSeeLeaderboard,
        onLeaderboard: () => context.push(leaderboardPath),
      ),
    );
  }
}
