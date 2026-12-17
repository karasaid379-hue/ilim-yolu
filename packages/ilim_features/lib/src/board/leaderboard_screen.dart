/// Sıralama: Puan / En hızlı, Bu cihaz / Herkes, dönem, konu ve zorluk
/// filtreleri, kürsü, satırlar ve sabit "sen" satırı.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/ilim_page.dart';
import '../module/feature_modules_provider.dart';
import '../profile/profile_screen.dart' show avatarOf;
import '../session/round_providers.dart';
import '../stats/stats_providers.dart';

/// Konu filtresi düğmesinin anahtarı (testler).
const Key boardTopicKey = ValueKey('siralama-konu');

/// Zorluk filtresi düğmesinin anahtarı (testler).
const Key boardDifficultyKey = ValueKey('siralama-zorluk');

/// Sabit "sen" satırının anahtarı (testler).
const Key boardMeKey = ValueKey('siralama-sen');

enum _Tab { score, fastest }

/// Satırda yazılacaklar.
typedef _Line = ({
  int rank,
  String name,
  AvatarSource avatar,
  String value,
  String? detail,
  bool isMe,
});

/// Sıralama ekranı.
class LeaderboardScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  _Tab _tab = _Tab.score;
  bool _everyone = false;
  BoardFilter _filter = const BoardFilter(period: BoardPeriod.week);

  void _set({
    BoardPeriod? period,
    Set<String>? groups,
    DifficultyFilter? difficulty,
  }) => setState(
    () => _filter = BoardFilter(
      period: period ?? _filter.period,
      groupIds: groups ?? _filter.groupIds,
      difficulty: difficulty ?? _filter.difficulty,
    ),
  );

  String _difficultyName(AppLocalizations l10n, DifficultyFilter value) =>
      switch (value) {
        DifficultyFilter.all => l10n.boardFilterAll,
        DifficultyFilter.easy => l10n.difficultyEasy,
        DifficultyFilter.medium => l10n.difficultyMedium,
        DifficultyFilter.hard => l10n.difficultyHard,
        DifficultyFilter.mixed => l10n.difficultyMixed,
      };

  String _periodName(AppLocalizations l10n) =>
      _filter.period == BoardPeriod.week
      ? l10n.boardThisWeek
      : l10n.boardAllTime;

  Future<T?> _choose<T>(
    String title,
    List<({T value, String label})> options,
    T selected,
  ) => showDialog<T>(
    context: context,
    builder: (context) => IlimDialog(
      title: title,
      children: [
        for (final option in options)
          IlimChoiceRow(
            title: option.label,
            selected: option.value == selected,
            onPressed: () => Navigator.of(context).pop(option.value),
          ),
      ],
    ),
  );

  /// Çoklu konu seçimi: satırlar işaretlenir; Uygula seçileni, Temizle boş
  /// kümeyi (Tümü) döndürür. Kutuyu kapatmak seçimi değiştirmez.
  Future<Set<String>?> _chooseTopics(
    AppLocalizations l10n,
    List<TopicGroup> groups,
  ) => showDialog<Set<String>>(
    context: context,
    builder: (context) {
      final picked = {..._filter.groupIds};
      return StatefulBuilder(
        builder: (context, setLocal) => IlimDialog(
          title: l10n.boardTopicFilter,
          children: [
            for (final group in groups)
              IlimChoiceRow(
                title: group.name,
                selected: picked.contains(group.id),
                onPressed: () => setLocal(() {
                  if (!picked.remove(group.id)) picked.add(group.id);
                }),
              ),
            IyButton(
              label: l10n.boardTopicApply,
              size: IyButtonSize.medium,
              onPressed: () => Navigator.of(context).pop({...picked}),
            ),
            IyButton(
              label: l10n.boardTopicClear,
              variant: IyButtonVariant.text,
              onPressed: () => Navigator.of(context).pop(<String>{}),
            ),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final modern = iy.palette == IyPalette.modern;
    final large =
        MediaQuery.textScalerOf(context).scale(1) >
        IyDetail.pinnedActionsMaxScale;
    final narrow = large || MediaQuery.sizeOf(context).width < 360;
    final segment = switch (iy.palette) {
      IyPalette.oyun => IySegmentedStyle.dark,
      IyPalette.modern => IySegmentedStyle.scope,
      _ => IySegmentedStyle.compact,
    };
    final online = ref
        .watch(featureModulesProvider)
        .any((module) => module.leaderboardSources.isNotEmpty);

    final scope = IySegmented<bool>(
      expand: narrow,
      style: segment,
      segments: [
        IySegment(value: false, label: l10n.boardThisDevice),
        IySegment(value: true, label: l10n.boardEveryone),
      ],
      selected: _everyone,
      onChanged: (value) => setState(() => _everyone = value),
    );
    final tabs = IySegmented<_Tab>(
      expand: true,
      style: modern ? IySegmentedStyle.underline : IySegmentedStyle.standard,
      segments: [
        IySegment(value: _Tab.score, label: l10n.boardTabScore),
        IySegment(value: _Tab.fastest, label: l10n.boardTabFastest),
      ],
      selected: _tab,
      onChanged: (value) => setState(() => _tab = value),
    );

    _Line? me;
    final content = <Widget>[];
    if (_everyone) {
      content.add(_Notice(online ? l10n.boardEmpty : l10n.boardOnlineSoon));
    } else {
      final lines = _lines(l10n);
      if (lines != null) {
        me = lines.where((line) => line.isMe).firstOrNull;
        content.addAll(_table(context, l10n, lines));
      }
    }

    return IlimPage(
      veil: true,
      body: IyPinnedActions(
        header: IyScreenTitle(
          title: l10n.boardTitle,
          leading: const IlimBackButton(),
          trailing: narrow ? null : scope,
        ),
        actions: me == null
            ? null
            : KeyedSubtree(
                key: boardMeKey,
                // Puan tablosunda "sen" satırının altında dönem yazar.
                child: _row(
                  me,
                  detail: me.detail ?? _periodName(l10n),
                  isMe: true,
                  showDivider: false,
                ),
              ),
        children: [
          if (narrow) scope,
          tabs,
          if (!_everyone) _filters(context, l10n, segment, narrow),
          if (!_everyone && _tab == _Tab.fastest) ...[
            PageText(l10n.boardFastestOrder, style: iy.type.label),
            PageText(l10n.boardFastestNote, style: iy.type.caption),
          ],
          ...content,
          if (!_everyone) ...[
            PageText(
              l10n.boardMixedDifficultyNote,
              style: iy.type.caption,
              align: TextAlign.center,
            ),
            if (_filter.groupIds.isNotEmpty && _tab == _Tab.score)
              PageText(
                l10n.boardTopicSumNote,
                style: iy.type.caption,
                align: TextAlign.center,
              ),
          ],
        ],
      ),
    );
  }

  Widget _filters(
    BuildContext context,
    AppLocalizations l10n,
    IySegmentedStyle segment,
    bool narrow,
  ) {
    final iy = IyTheme.of(context);
    final catalog = ref.watch(topicCatalogProvider).value;
    final groups = catalog?.groups ?? const <TopicGroup>[];
    final picked = [
      for (final g in groups)
        if (_filter.groupIds.contains(g.id)) g,
    ];
    final topic = switch (picked.length) {
      0 => l10n.boardFilterAll,
      1 => picked.first.name,
      _ => l10n.boardTopicMore(picked.first.name, picked.length - 1),
    };
    final level = _difficultyName(l10n, _filter.difficulty);
    // Dönem, Konu ve Zorluk tek satırdadır; dar ekranda ya da büyük metinde
    // alt satırlara geçer.
    final oneRow =
        !narrow &&
        MediaQuery.textScalerOf(context).scale(1) <= 1 &&
        MediaQuery.sizeOf(context).width >= IyDetail.boardOneRowMinWidth;
    final period = IySegmented<BoardPeriod>(
      expand: !oneRow,
      dense: oneRow,
      style: segment,
      segments: [
        IySegment(value: BoardPeriod.week, label: l10n.boardThisWeek),
        IySegment(value: BoardPeriod.allTime, label: l10n.boardAllTime),
      ],
      selected: _filter.period,
      onChanged: (value) => _set(period: value),
    );
    final topicButton = IyFilterButton(
      key: boardTopicKey,
      dense: oneRow,
      label: l10n.boardTopicFilter,
      value: topic,
      semanticLabel: l10n.boardFilterLabel(l10n.boardTopicFilter, topic),
      onPressed: () async {
        final chosen = await _chooseTopics(l10n, groups);
        if (chosen == null || !mounted) return;
        _set(groups: chosen);
      },
    );
    final levelButton = IyFilterButton(
      key: boardDifficultyKey,
      dense: oneRow,
      hug: oneRow,
      label: l10n.boardDifficultyFilter,
      value: level,
      semanticLabel: l10n.boardFilterLabel(l10n.boardDifficultyFilter, level),
      onPressed: () async {
        final chosen = await _choose<DifficultyFilter>(
          l10n.boardDifficultyFilter,
          [
            for (final value in DifficultyFilter.values)
              (value: value, label: _difficultyName(l10n, value)),
          ],
          _filter.difficulty,
        );
        if (chosen == null || !mounted) return;
        _set(difficulty: chosen);
      },
    );
    if (oneRow) {
      return Row(
        spacing: iy.spacing.xs,
        children: [
          period,
          Expanded(child: topicButton),
          levelButton,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.s,
      children: [
        period,
        if (narrow) ...[
          topicButton,
          levelButton,
        ] else
          Row(
            spacing: iy.spacing.s,
            children: [
              Expanded(flex: 3, child: topicButton),
              Expanded(flex: 2, child: levelButton),
            ],
          ),
      ],
    );
  }

  /// Seçili tablonun satırları; yüklenirken `null`.
  List<_Line>? _lines(AppLocalizations l10n) {
    _Line line<E>(BoardRow<E> row, int rank, String value, String? detail) => (
      rank: rank,
      name: row.profile.name,
      avatar: BuiltInAvatar(avatarOf(row.profile)),
      value: value,
      detail: detail,
      isMe: row.isMe,
    );
    if (_tab == _Tab.score) {
      final board = ref.watch(scoreBoardProvider(_filter)).value;
      if (board == null) return null;
      return [
        for (final row in board.rows)
          line(row, row.entry.rank, l10n.scoreValue(row.entry.score), null),
      ];
    }
    final board = ref.watch(fastestBoardProvider(_filter)).value;
    if (board == null) return null;
    return [
      for (final row in board.rows)
        line(
          row,
          row.entry.rank,
          l10n.boardMedianSeconds(row.entry.medianMs / 1000),
          l10n.boardBasedOnCorrect(row.entry.correctCount),
        ),
    ];
  }

  Widget _row(
    _Line line, {
    required String? detail,
    required bool isMe,
    required bool showDivider,
  }) => IyLeaderRow(
    rank: line.rank,
    name: line.name,
    value: line.value,
    avatar: line.avatar,
    detail: detail,
    isMe: isMe,
    showDivider: showDivider,
  );

  List<Widget> _table(
    BuildContext context,
    AppLocalizations l10n,
    List<_Line> lines,
  ) {
    final iy = IyTheme.of(context);
    if (lines.isEmpty) return [_Notice(l10n.boardEmpty)];
    final podium = IyPodium.shownIn(iy.palette);
    final rest = podium ? lines.skip(3).toList() : lines;
    Widget rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, line) in rest.indexed)
          _row(
            line,
            detail: line.detail,
            isMe: false,
            showDivider: i < rest.length - 1,
          ),
      ],
    );
    if (iy.palette == IyPalette.oyun) {
      rows = IySurface(
        padding: EdgeInsets.symmetric(horizontal: iy.spacing.m),
        child: rows,
      );
    }
    final headers = [
      l10n.boardRankHeader,
      l10n.boardNameHeader,
      if (_tab == _Tab.score) l10n.boardTabScore else l10n.boardTimeHeader,
    ];
    return [
      if (podium)
        IyPodium(
          entries: [
            for (final line in lines.take(3))
              IyPodiumEntry(
                name: line.name,
                value: line.value,
                avatar: line.avatar,
                detail: line.detail,
              ),
          ],
        )
      else
        ExcludeSemantics(
          child: Row(
            spacing: iy.spacing.m,
            children: [
              for (final (i, label) in headers.indexed)
                Expanded(
                  flex: i == 1 ? 3 : 1,
                  child: Text(
                    trUpper(label),
                    textAlign: i == 2 ? TextAlign.end : TextAlign.start,
                    style: iy.type.caption.copyWith(
                      color: iy.colors.textMuted,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ),
      if (rest.isNotEmpty) rows,
    ];
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: iy.spacing.xxl),
      child: Column(
        spacing: iy.spacing.l,
        children: [
          IyMedal(
            icon: IyMedalIcon.firstStep,
            size: 2 * iy.spacing.minTarget,
            earned: false,
          ),
          PageText(text, style: iy.type.title, align: TextAlign.center),
        ],
      ),
    );
  }
}
