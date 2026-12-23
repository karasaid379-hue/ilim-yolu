/// Geçmiş: genel ve haftalık puan, rozetler girişi, güne göre yarışmalar
/// (sayfalı) ve konu başarısı.
library;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../profile/profile_screen.dart' show avatarSourceOf;
import '../routing/paths.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import '../stats/stats_providers.dart';

/// Rozetler satırının anahtarı (testler).
const Key historyBadgesKey = ValueKey('gecmis-rozetler');

/// "Daha fazla göster" düğmesinin anahtarı (testler).
const Key historyMoreKey = ValueKey('gecmis-daha');

/// Rozetler girişinde gösterilen en çok madalya.
const int _shownMedals = 5;

/// Geçmiş ekranı.
class HistoryScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  /// Kurulmuş günler. "Daha fazla" ile yalnızca yeni ve değişen günler
  /// kurulur; öncekiler aynı bileşen olduğu için Flutter onları atlar.
  Map<DateTime, _Day> _days = const {};

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final history = ref.watch(roundHistoryProvider).value;
    final catalog = ref.watch(topicCatalogProvider).value;
    final topics = ref.watch(topicSuccessProvider).value ?? const [];

    final days = <DateTime, List<HistoryItem>>{};
    for (final item in history?.items ?? const <HistoryItem>[]) {
      final time = item.round.finishedAt.toLocal();
      (days[DateTime(time.year, time.month, time.day)] ??= []).add(item);
    }

    _days = {
      for (final MapEntry(key: day, value: items) in days.entries)
        day: switch (_days[day]) {
          final old?
              when identical(old.catalog, catalog) &&
                  listEquals(old.items, items) =>
            old,
          _ => _Day(day: day, items: items, catalog: catalog),
        },
    };

    Widget heading(String text) => Semantics(
      header: true,
      child: Text(text, style: iy.type.title.copyWith(color: c.text)),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.xs,
      children: [
        const _BadgesLink(),
        SizedBox(height: iy.spacing.xs),
        heading(l10n.historyRoundsTitle),
        if (history != null && history.items.isEmpty)
          Text(l10n.historyEmpty, style: iy.type.body.copyWith(color: c.text)),
        ..._days.values,
        if (history?.hasMore ?? false)
          IyButton(
            key: historyMoreKey,
            label: l10n.historyLoadMore,
            variant: IyButtonVariant.text,
            onPressed: () => ref.read(roundHistoryProvider.notifier).loadMore(),
          ),
        SizedBox(height: iy.spacing.s),
        heading(l10n.historyTopicsTitle),
        IyTwoColumns(
          children: [
            for (final topic in topics)
              MergeSemantics(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: iy.spacing.s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.group.name,
                        style: iy.type.label.copyWith(color: c.text),
                      ),
                      Text(
                        topic.stat.answered == 0
                            ? l10n.historyTopicEmpty
                            : l10n.historyTopicStat(
                                topic.stat.answered,
                                topic.stat.correct,
                              ),
                        style: iy.type.caption.copyWith(color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );

    return IlimPage(
      veil: true,
      body: IyPinnedActions(
        header: IyScreenTitle(
          title: l10n.historyTitle,
          leading: const IlimBackButton(),
        ),
        children: [
          const _Totals(),
          // Oyun'da liste beyaz karttadır; öteki temalarda zemindedir.
          if (iy.palette == IyPalette.oyun)
            IySurface(padding: EdgeInsets.all(iy.spacing.l), child: content)
          else
            content,
        ],
      ),
    );
  }
}

/// Bir günün turları.
class _Day extends StatelessWidget {
  const _Day({required this.day, required this.items, required this.catalog});

  final DateTime day;
  final List<HistoryItem> items;
  final TopicCatalog? catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IyHistoryDay(
      date: (
        full: l10n.historyDate(day),
        day: l10n.historyDayNumber(day),
        month: l10n.historyMonth(day),
        year: l10n.historyYear(day),
      ),
      rows: [
        for (final item in items)
          _row(
            context,
            l10n,
            item,
            roundSetupSummary(l10n, item.round, catalog),
          ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    HistoryItem item,
    String setup,
  ) {
    final round = item.round;
    final result = l10n.resultCorrectOfTotal(
      round.questionCount,
      round.correctCount,
    );
    final score = l10n.scoreValue(round.totalScore);
    final tag = item.countsTowardScore ? null : l10n.historyNotRanked;
    return IyHistoryRow(
      setup: setup,
      result: result,
      score: score,
      unit: l10n.historyScoreUnit,
      tag: tag,
      semanticLabel: [
        spokenText(l10n, setup),
        result,
        '$score ${l10n.historyScoreUnit}',
        ?tag,
      ].join(', '),
      onPressed: () => context.push(sonucLocation(round.runId)),
    );
  }
}

class _Totals extends ConsumerWidget {
  const _Totals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final score = ref.watch(profileScoreProvider).value;
    final profile = ref.watch(activeProfileProvider);
    final c = iy.colors;
    final palette = iy.palette;
    final large =
        MediaQuery.textScalerOf(context).scale(1) >
        IyDetail.pinnedActionsMaxScale;
    // Genel puan vurgulu: koyu zeminde açık, açık zeminde koyu aksan.
    final accent = switch (palette) {
      IyPalette.camNight => c.accent,
      _ => c.accentStrong,
    };
    Widget value(String label, int? points, TextStyle style) => MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: iy.type.caption.copyWith(
              color: c.textMuted,
              fontWeight: FontWeight.w800,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              points == null ? '' : l10n.scoreValue(points),
              style: style.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
    final general = value(
      l10n.historyGeneralScore,
      score?.total,
      iy.type.display.copyWith(
        color: palette == IyPalette.oyun ? c.text : accent,
      ),
    );
    final week = value(
      l10n.historyWeekScore,
      score?.week,
      iy.type.title.copyWith(color: c.text),
    );
    return IySurface(
      kind: palette == IyPalette.oyun
          ? IySurfaceKind.card
          : IySurfaceKind.selected,
      padding: EdgeInsets.all(iy.spacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.s,
        children: [
          Row(
            spacing: iy.spacing.l,
            children: [
              if (palette == IyPalette.oyun && profile != null)
                IyAvatar(
                  source: avatarSourceOf(profile),
                  size: 2 * iy.spacing.minTarget,
                ),
              Expanded(flex: 3, child: general),
              if (!large) ...[
                SizedBox(
                  height: 2 * iy.spacing.minTarget - iy.spacing.m,
                  child: VerticalDivider(
                    width: 2,
                    thickness: 2,
                    color: c.border,
                  ),
                ),
                Expanded(flex: 2, child: week),
              ],
            ],
          ),
          if (large) ...[
            Divider(height: 2, thickness: 2, color: c.border),
            week,
          ],
        ],
      ),
    );
  }
}

/// Rozet koleksiyonuna giden satır: kazanılan madalyalar ve sayı.
class _BadgesLink extends ConsumerWidget {
  const _BadgesLink();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final badges = ref.watch(badgeCollectionProvider).value ?? const [];
    final earned = [
      for (final badge in badges)
        if (badge.earned) badge,
    ];
    final count = l10n.badgesEarnedCount(badges.length, '${earned.length}');
    final large =
        MediaQuery.textScalerOf(context).scale(1) >
        IyDetail.pinnedActionsMaxScale;
    final medals = earned.isEmpty
        ? null
        : Wrap(
            spacing: iy.spacing.xxs,
            children: [
              for (final badge in earned.take(_shownMedals))
                IyMedal(
                  icon: badgeMedal(badge.id, group: badge.group?.id ?? ''),
                  size: IyDetail.historyMedalSize,
                ),
            ],
          );
    return IyPressable(
      key: historyBadgesKey,
      onPressed: () => context.push(badgesPath),
      semanticLabel: '${l10n.badgesTitle}. $count',
      focusRadius: BorderRadius.circular(iy.radii.tile),
      builder: (context, state) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
        child: IySurface(
          kind: iy.palette.isCam ? IySurfaceKind.soft : IySurfaceKind.card,
          radius: BorderRadius.circular(iy.radii.tile),
          padding: EdgeInsets.symmetric(
            horizontal: iy.spacing.m,
            vertical: iy.spacing.s,
          ),
          child: Row(
            spacing: iy.spacing.s,
            children: [
              // Büyük metinde madalyalar yazının üstüne geçer.
              if (!large) ?medals,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: iy.spacing.xxs,
                  children: [
                    if (large) ?medals,
                    Text(
                      l10n.badgesTitle,
                      style: iy.type.label.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      count,
                      style: iy.type.caption.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              IyGlyphIcon(
                IyGlyph.chevronRight,
                size: IyDetail.profileSmallGlyphSize,
                color: c.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
