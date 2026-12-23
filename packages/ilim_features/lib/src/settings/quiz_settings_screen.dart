/// Yarışma ayarları: konular, zorluk, soru sayısı, süre, eksi puan, hatırla.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import '../session/settings_providers.dart';
import '../session/sound_providers.dart';

/// Ayarlar ekranı.
///
/// Olağan kipte "Kaydet" oturum ayarını değiştirir ve hatırla tablosuna
/// göre depoya yazar. [thisRoundOnly] kipinde ("Bu tur için") yalnızca
/// sıradaki turun ayarı değişir; kayıtlı ayarlar ve hatırla tercihi aynen
/// kalır (hatırla anahtarı gösterilmez).
class QuizSettingsScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const QuizSettingsScreen({this.thisRoundOnly = false, super.key});

  /// "Bu tur için" kipi.
  final bool thisRoundOnly;

  @override
  ConsumerState<QuizSettingsScreen> createState() => _QuizSettingsScreenState();
}

class _QuizSettingsScreenState extends ConsumerState<QuizSettingsScreen> {
  ProfileSettings? _draft;
  String? _group;
  bool _searching = false;
  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _update(ProfileSettings Function(ProfileSettings) change) =>
      setState(() => _draft = change(_draft!));

  void _toggleTopic(String id, bool on) => _update((d) {
    final ids = {...d.topics.ids};
    on ? ids.add(id) : ids.remove(id);
    return d.copyWith(
      topics: ids.isEmpty ? TopicSelection.mixed : SelectedTopics(ids),
    );
  });

  Future<void> _save(AgeRules rules) async {
    final draft = _draft!;
    if (widget.thisRoundOnly) {
      ref
          .read(roundOverrideProvider.notifier)
          .set(SettingsPolicy.enforce(draft, rules));
    } else {
      // Yazılamazsa bildirilir; ekran taslakla birlikte açık kalır.
      var saved = false;
      await runGuarded(context, () async {
        await ref.read(sessionSettingsProvider.notifier).save(draft);
        saved = true;
      });
      if (!saved || !mounted) return;
      ref.read(roundOverrideProvider.notifier).clear();
    }
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final rules = ref.watch(ageRulesProvider);
    final session = ref.watch(sessionSettingsProvider).value;
    final catalog = ref.watch(topicCatalogProvider).value;
    if (_draft == null && session != null) {
      _draft = widget.thisRoundOnly
          ? ref.read(roundOverrideProvider) ?? session
          : session;
    }
    final draft = _draft;
    final gutter = pageGutter(context);
    if (rules == null || draft == null) {
      return const IlimPage(body: SizedBox.shrink());
    }

    final palette = iy.palette;
    final title = widget.thisRoundOnly
        ? l10n.settingsThisRoundTitle
        : (palette == IyPalette.oyun
              ? l10n.settingsTitleOyun
              : l10n.settingsTitle);

    return IlimPage(
      body: PageScroll(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.l, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.l,
          children: [
            IlimPageHeader(
              title: title,
              back: const IlimBackButton(),
              trailing: IlimTextLink(
                key: settingsResetKey,
                label: l10n.settingsReset,
                onPressed: () => setState(
                  () => _draft = ref
                      .read(sessionSettingsProvider.notifier)
                      .defaults()
                      .copyWith(remember: draft.remember),
                ),
              ),
            ),
            if (widget.thisRoundOnly)
              PageText(
                isFormal(context)
                    ? l10n.settingsThisRoundNoteFormal
                    : l10n.settingsThisRoundNote,
                style: iy.type.label,
              ),
            IySurface(
              padding: EdgeInsets.all(iy.spacing.l),
              child: _TopicsSection(
                selection: draft.topics,
                catalog: catalog,
                level: rules.contentLevel,
                group: _group,
                searching: _searching,
                query: _query,
                onGroup: (id) => setState(() => _group = id),
                onSearch: () => setState(() {
                  _searching = !_searching;
                  if (!_searching) _query.clear();
                }),
                onMixed: () =>
                    _update((d) => d.copyWith(topics: TopicSelection.mixed)),
                onToggle: _toggleTopic,
              ),
            ),
            IySurface(
              padding: EdgeInsets.all(iy.spacing.l),
              child: _OptionsSection(
                draft: draft,
                rules: rules,
                showRemember: !widget.thisRoundOnly,
                screenReader: ref.watch(screenReaderActiveProvider),
                onChanged: (next) => setState(() => _draft = next),
              ),
            ),
          ],
        ),
      ),
      bottom: Padding(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.s, gutter, gutter),
        child: IyButton(
          key: settingsSaveKey,
          label: widget.thisRoundOnly
              ? l10n.settingsApplyThisRound
              : l10n.settingsSave,
          onPressed: () => _save(rules),
        ),
      ),
    );
  }
}

/// Ekran okuyucu açıkken görünen bilgi satırının anahtarı (testler).
const Key settingsScreenReaderNoteKey = ValueKey('ayarlar-ekran-okuyucu');

/// Kaydet düğmesinin anahtarı (testler).
const Key settingsSaveKey = ValueKey('ayarlar-kaydet');

/// Sıfırla bağlantısının anahtarı (testler).
const Key settingsResetKey = ValueKey('ayarlar-sifirla');

/// Karışık düğmesinin anahtarı (testler).
const Key settingsMixedKey = ValueKey('ayarlar-karisik');

/// Konu çipinin anahtarı (testler).
Key settingsTopicKey(String id) => ValueKey('ayarlar-konu-$id');

class _TopicsSection extends StatelessWidget {
  const _TopicsSection({
    required this.selection,
    required this.catalog,
    required this.level,
    required this.group,
    required this.searching,
    required this.query,
    required this.onGroup,
    required this.onSearch,
    required this.onMixed,
    required this.onToggle,
  });

  final TopicSelection selection;
  final TopicCatalog? catalog;
  final AgeLevel level;
  final String? group;
  final bool searching;
  final TextEditingController query;
  final ValueChanged<String> onGroup;
  final VoidCallback onSearch;
  final VoidCallback onMixed;
  final void Function(String id, bool on) onToggle;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final palette = iy.palette;
    final catalog = this.catalog;
    final mixed = selection is MixedTopics;

    // Seviyeye uygun konular; uygun konusu olmayan grup gösterilmez.
    final available = [
      for (final topic in catalog?.topics ?? const <Topic>[])
        if (topic.isAvailableFor(level)) topic,
    ];
    final groups = [
      for (final g in catalog?.groups ?? const <TopicGroup>[])
        if (available.any((t) => t.groupId == g.id)) g,
    ];
    final current = groups.any((g) => g.id == group)
        ? group
        : groups.firstOrNull?.id;
    final needle = normalizeForSearch(query.text);
    final shown = searching && needle.isNotEmpty
        ? [
            for (final t in available)
              if (normalizeForSearch(t.name).contains(needle)) t,
          ]
        : [
            for (final t in available)
              if (t.groupId == current) t,
          ];

    final heading = palette == IyPalette.oyun
        ? l10n.settingsTopics
        : trUpper(l10n.settingsTopics);
    final summary = mixed
        ? l10n.settingsMixedSummary
        : l10n.settingsSelectedSummary(
            [
              for (final id in selection.ids)
                // Ham kimlik gösterilmez.
                if (catalog != null) ?topicName(catalog, id),
            ].join(', '),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        // Büyük harfli başlık ekran okuyucuya asıl metinle verilir.
        Semantics(
          header: true,
          label: l10n.settingsTopics,
          excludeSemantics: true,
          child: Text(
            heading,
            style: palette == IyPalette.oyun
                ? iy.type.question.copyWith(
                    color: c.text,
                    fontSize: IyDetail.settingsHeadingSizeOyun,
                  )
                : iy.type.caption.copyWith(
                    color: c.textMuted,
                    letterSpacing: IyDetail.settingsHeadingTracking,
                  ),
          ),
        ),
        Row(
          spacing: iy.spacing.s,
          children: [
            Expanded(
              child: IyChip(
                key: settingsMixedKey,
                label: palette == IyPalette.oyun
                    ? l10n.topicsMixed
                    : l10n.settingsMixedAll,
                selected: mixed,
                leading: IyGlyphIcon(IyGlyph.shuffle, size: 18, color: c.text),
                onChanged: (_) => onMixed(),
              ),
            ),
            IlimIconButton(
              glyph: IyGlyph.search,
              label: l10n.settingsSearch,
              selected: searching,
              onPressed: onSearch,
            ),
          ],
        ),
        if (searching)
          IyTextField(
            label: l10n.settingsSearch,
            hint: l10n.settingsSearchHint,
            controller: query,
            autofocus: true,
            textInputAction: TextInputAction.search,
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final g in groups)
                  _GroupTab(
                    label: g.name,
                    selectedCount: available
                        .where(
                          (t) =>
                              t.groupId == g.id && selection.ids.contains(t.id),
                        )
                        .length,
                    selected: g.id == current,
                    onTap: () => onGroup(g.id),
                  ),
              ],
            ),
          ),
        if (shown.isEmpty && searching)
          Text(
            l10n.settingsSearchEmpty,
            style: iy.type.label.copyWith(color: c.textMuted),
          )
        else
          Wrap(
            spacing: iy.spacing.s,
            runSpacing: iy.spacing.s,
            children: [
              for (final t in shown)
                IyChip(
                  key: settingsTopicKey(t.id),
                  label: t.name,
                  selected: selection.ids.contains(t.id),
                  // Cam tuvali: seçili konu çipinde onay işareti (16 dp).
                  leading: palette.isCam && selection.ids.contains(t.id)
                      ? IyGlyphIcon(
                          IyGlyph.check,
                          size: IyDetail.chipCheckSizeCam,
                          color: c.text,
                          strokeWidth: IyDetail.chipCheckStrokeCam,
                        )
                      : null,
                  onChanged: (on) => onToggle(t.id, on),
                ),
            ],
          ),
        Semantics(
          liveRegion: true,
          child: Text(
            summary,
            style: iy.type.label.copyWith(
              color: palette == IyPalette.modern ? c.accentStrong : c.text,
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupTab extends StatelessWidget {
  const _GroupTab({
    required this.label,
    required this.selectedCount,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int selectedCount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final oyun = iy.palette == IyPalette.oyun;
    final text = selectedCount > 0 ? '$label · $selectedCount' : label;
    return IyPressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel: selectedCount > 0
          ? l10n.settingsTopicGroupCount(label, selectedCount)
          : label,
      builder: (context, state) => Padding(
        padding: EdgeInsets.only(right: iy.spacing.xs),
        child: DecoratedBox(
          decoration: oyun
              ? BoxDecoration(
                  color: selected ? c.text : Colors.transparent,
                  borderRadius: BorderRadius.circular(iy.radii.tile),
                )
              : BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? c.accent : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: iy.spacing.m,
              vertical: iy.spacing.s,
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                text,
                style: iy.type.label.copyWith(
                  color: oyun && selected
                      ? c.surface
                      : (selected ? c.text : c.textMuted),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionsSection extends StatelessWidget {
  const _OptionsSection({
    required this.draft,
    required this.rules,
    required this.showRemember,
    required this.screenReader,
    required this.onChanged,
  });

  final ProfileSettings draft;
  final AgeRules rules;
  final bool showRemember;

  /// Ekran okuyucu açık mı: cevap süresi ve sıralama bilgisi gösterilir. Cevap
  /// modu bundan etkilenmez (sessizce değişmez, yönlendirme yapılmaz).
  final bool screenReader;
  final ValueChanged<ProfileSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final divider = Divider(height: 1, thickness: 1, color: c.border);

    // Oyun: Kolay yeşil, Orta sarı, Zor pembe, Karışık mor (tuval).
    ({Color face, Color edge})? face(Difficulty d) => switch ((c.oyun, d)) {
      (final o?, Difficulty.easy) => (face: o.green, edge: o.greenShadow),
      (final o?, Difficulty.medium) => (face: o.yellow, edge: o.yellowShadow),
      (final o?, Difficulty.hard) => (face: o.pink, edge: o.pinkShadow),
      (final o?, Difficulty.mixed) => (face: o.purple, edge: o.purpleShadow),
      _ => null,
    };

    Widget row(Widget label, Widget control) => Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: iy.spacing.m,
      runSpacing: iy.spacing.s,
      children: [label, control],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        row(
          IlimRowLabel(title: l10n.settingsDifficulty),
          Text(
            l10n.settingsDifficultyNote,
            style: iy.type.caption.copyWith(color: c.textMuted),
          ),
        ),
        // Segment grubunun ekran okuyucu adı: "Zorluk".
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: l10n.settingsDifficulty,
          child: IySegmented<Difficulty>(
            segments: [
              for (final d in Difficulty.values)
                IySegment(
                  value: d,
                  label: difficultyLabel(l10n, d),
                  face: face(d),
                ),
            ],
            selected: draft.difficulty,
            expand: true,
            onChanged: (d) => onChanged(draft.copyWith(difficulty: d)),
          ),
        ),
        divider,
        row(
          IlimRowLabel(title: l10n.settingsCount, note: l10n.settingsCountNote),
          IyStepper(
            decreaseLabel: l10n.settingsCountDecrease,
            increaseLabel: l10n.settingsCountIncrease,
            value: draft.count,
            min: ProfileSettings.minCount,
            max: ProfileSettings.maxCount,
            step: ProfileSettings.countStep,
            onChanged: (v) => onChanged(draft.copyWith(count: v)),
          ),
        ),
        divider,
        row(
          IlimRowLabel(
            title: l10n.settingsTime,
            note: draft.mode == QuizMode.untimed
                ? l10n.settingsUntimedNote
                : null,
          ),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.settingsTime,
            child: IySegmented<QuizMode>(
              segments: [
                for (final m in QuizMode.values)
                  IySegment(value: m, label: modeLabel(l10n, m)),
              ],
              selected: draft.mode,
              onChanged: (m) => onChanged(draft.copyWith(mode: m)),
            ),
          ),
        ),
        if (screenReader)
          Row(
            key: settingsScreenReaderNoteKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: iy.spacing.s,
            children: [
              IyGlyphIcon(IyGlyph.info, size: 18, color: c.text),
              Expanded(
                child: Text(
                  isFormal(context)
                      ? l10n.settingsScreenReaderNoteFormal
                      : l10n.settingsScreenReaderNote,
                  style: iy.type.caption.copyWith(color: c.text),
                ),
              ),
            ],
          ),
        if (rules.readingPhase)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: iy.spacing.s,
            children: [
              IyGlyphIcon(IyGlyph.info, size: 18, color: c.text),
              Expanded(
                child: Text(
                  l10n.settingsReadingNote,
                  style: iy.type.caption.copyWith(color: c.text),
                ),
              ),
            ],
          ),
        if (rules.penaltyVisible) ...[
          divider,
          _SwitchRow(
            title: l10n.settingsPenalty,
            note: l10n.settingsPenaltyNote,
            value: draft.penalty,
            onChanged: (v) => onChanged(draft.copyWith(penalty: v)),
          ),
        ],
        if (showRemember) ...[
          divider,
          _SwitchRow(
            key: settingsRememberKey,
            title: l10n.settingsRemember,
            value: draft.remember,
            onChanged: (v) => onChanged(draft.copyWith(remember: v)),
          ),
        ],
      ],
    );
  }
}

/// Hatırla satırının anahtarı (testler).
const Key settingsRememberKey = ValueKey('ayarlar-hatirla');

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.note,
    super.key,
  });

  final String title;
  final String? note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return Row(
      spacing: iy.spacing.m,
      children: [
        Expanded(
          child: IlimRowLabel(title: title, note: note),
        ),
        IySwitch(value: value, onChanged: onChanged, semanticLabel: title),
      ],
    );
  }
}
