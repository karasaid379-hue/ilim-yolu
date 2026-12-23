/// Tam ekran avatar oluşturucu (B6-C3): "Elle oluştur".
///
/// Kaydetmez: "Bu avatarı kullan" yalnız bir [AvatarSpec] döndürür; kayıt
/// profil formundaki Kaydet ile olur. Vazgeç ve geri tuşu hiçbir şeyi
/// değiştirmez; yapılmış değişiklik varsa önce onay sorulur.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/semantics.dart' show FocusSemanticEvent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/controls.dart';
import '../../common/ilim_dialog.dart';
import '../../common/ilim_page.dart';
import '../../common/labels.dart';
import 'avatar_labels.dart';
import 'composer_controller.dart';
import 'composer_figure_step.dart';
import 'composer_sections.dart';
import 'composer_suggest_panel.dart';
import 'composer_widgets.dart';

/// "Geri" düğmesi.
const Key composerBackKey = ValueKey('kurucu-geri');

/// "Vazgeç".
const Key composerCancelKey = ValueKey('kurucu-vazgec');

/// "Bu avatarı kullan".
const Key composerUseKey = ValueKey('kurucu-kullan');

/// Kişi adımının "Devam et" düğmesi.
const Key composerContinueKey = ValueKey('kurucu-devam');

/// "Kişiyi değiştir".
const Key composerFigureKey = ValueKey('kurucu-kisi');

/// "Rastgele".
const Key composerRandomKey = ValueKey('kurucu-rastgele');

/// "Geri al".
const Key composerUndoKey = ValueKey('kurucu-geri-al');

/// Canlı önizleme.
const Key composerPreviewKey = ValueKey('kurucu-onizleme');

/// Oluşturucunun kaydırma alanı.
const Key composerScrollKey = PageStorageKey<String>('kurucu-kaydirma');

/// Oluşturucuyu açar. "Bu avatarı kullan" denirse sonucu döndürür
/// ([AvatarComposer.result]); vazgeçilirse ya da formdaki seçim değişmeyecekse
/// `null`.
Future<AvatarSpec?> showAvatarComposer(
  BuildContext context, {
  AvatarSpec? start,
  AvatarCatalog? catalog,
  bool startSelected = true,
}) => Navigator.of(context, rootNavigator: true).push<AvatarSpec>(
  MaterialPageRoute<AvatarSpec>(
    builder: (context) => AvatarComposerScreen(
      start: start,
      catalog: catalog,
      startSelected: startSelected,
    ),
  ),
);

/// Avatar oluşturucu ekranı.
class AvatarComposerScreen extends ConsumerStatefulWidget {
  /// Ekran. [start] formdaki son birleşik avatardır.
  const AvatarComposerScreen({
    this.start,
    this.catalog,
    this.startSelected = true,
    super.key,
  });

  /// Düzenlenen avatar.
  final AvatarSpec? start;

  /// [start] formda seçili mi.
  final bool startSelected;

  /// Katalog (testler); verilmezse güncel katalog.
  final AvatarCatalog? catalog;

  @override
  ConsumerState<AvatarComposerScreen> createState() =>
      _AvatarComposerScreenState();
}

class _AvatarComposerScreenState extends ConsumerState<AvatarComposerScreen> {
  late final ComposerArgs _args = ComposerArgs(
    start: widget.start,
    catalog: widget.catalog,
    startSelected: widget.startSelected,
  );
  final Set<AvatarSlot> _expanded = {};
  final GlobalKey _sectionsKey = GlobalKey();
  final ScrollController _scroll = ScrollController();
  final GlobalKey _headingKey = GlobalKey();
  final GlobalKey _figureNoticeKey = GlobalKey();
  final GlobalKey _accessoryNoticeKey = GlobalKey();
  bool _asking = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  AvatarComposer get _composer =>
      ref.read(avatarComposerProvider(_args).notifier);

  /// Geri tuşu, geri düğmesi ve Vazgeç.
  Future<void> _leave() async {
    final state = ref.read(avatarComposerProvider(_args));
    if (state.changingFigure) {
      _composer.cancelFigureStep();
      return;
    }
    if (!_composer.isDirty) {
      Navigator.of(context).pop();
      return;
    }
    if (_asking) return;
    _asking = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => const _DiscardDialog(),
    );
    _asking = false;
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  void _use() => Navigator.of(context).pop(_composer.result());

  void _toggleExpanded(AvatarSlot slot) => setState(() {
    if (!_expanded.remove(slot)) _expanded.add(slot);
  });

  void _showSections() {
    final target = _sectionsKey.currentContext;
    if (target != null) unawaited(Scrollable.ensureVisible(target));
  }

  String _figureStepTitle(ComposerState state) {
    final l10n = AppLocalizations.of(context);
    final formal = isFormal(context);
    if (state.changingFigure) {
      return formal
          ? l10n.avatarFigureChangeTitleFormal
          : l10n.avatarFigureChange;
    }
    return formal ? l10n.avatarFigureTitleFormal : l10n.avatarFigureTitle;
  }

  /// Ekran okuyucu için adım ve uyarı değişimleri.
  void _onChange(ComposerState? previous, ComposerState next) {
    if (previous == null) return;
    final stepChanged = previous.onFigureStep != next.onFigureStep;
    final notice = identical(previous.notice, next.notice) ? null : next.notice;
    if (!stepChanged && notice == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (stepChanged) {
        announce(
          context,
          next.onFigureStep ? _figureStepTitle(next) : _title(context),
        );
        _headingKey.currentContext?.findRenderObject()?.sendSemanticsEvent(
          const FocusSemanticEvent(),
        );
      }
      if (notice != null) {
        _show(
          notice is FigureChangedNotice
              ? _figureNoticeKey
              : _accessoryNoticeKey,
          notice,
        );
      }
    });
  }

  /// Uyarı kutusunu görünür alana kaydırır ve metnini duyurur.
  void _show(GlobalKey key, ComposerNotice notice) {
    final box = key.currentContext;
    if (box == null) return;
    final text = _noticeText(notice);
    announce(context, text);
    final target = box.findRenderObject();
    if (target == null || !_scroll.hasClients) return;
    final viewport = RenderAbstractViewport.of(target);
    final position = _scroll.position;
    // Yapışkan başlığın altı ve ekranın altı.
    final top = viewport.getOffsetToReveal(target, 0).offset;
    final bottom = viewport.getOffsetToReveal(target, 1).offset;
    final double to;
    if (position.pixels > top) {
      to = top;
    } else if (position.pixels < bottom) {
      to = math.min(bottom, top);
    } else {
      return;
    }
    final offset = to.clamp(position.minScrollExtent, position.maxScrollExtent);
    if (IyVisualSettings.of(context).reduceMotion) {
      position.jumpTo(offset);
    } else {
      unawaited(
        position.animateTo(
          offset,
          duration: IyComposerSizes.crossFade,
          curve: Curves.easeOut,
        ),
      );
    }
  }

  String _noticeText(ComposerNotice notice) {
    final l10n = AppLocalizations.of(context);
    final formal = isFormal(context);
    return switch (notice) {
      FigureChangedNotice() =>
        '${l10n.avatarFigureChanged(partLabel(l10n, notice.figureId))}. '
            '${_figureChangedBody(notice)}',
      HandConflictNotice(:final currentId) =>
        '${l10n.avatarHandConflictTitle} '
            '${formal ? l10n.avatarHandConflictBodyFormal(partLabel(l10n, currentId)) : l10n.avatarHandConflictBody(partLabel(l10n, currentId))}',
      AccessoryLimitNotice() =>
        formal ? l10n.avatarAccessoryLimitFormal : l10n.avatarAccessoryLimit,
    };
  }

  String _figureChangedBody(FigureChangedNotice notice) {
    final l10n = AppLocalizations.of(context);
    final formal = isFormal(context);
    if (notice.slots.isEmpty) {
      return formal
          ? l10n.avatarFigureChangedNoneFormal
          : l10n.avatarFigureChangedNone;
    }
    final list = avatarSectionList(l10n, notice.slots);
    return formal
        ? l10n.avatarFigureChangedBodyFormal(list)
        : l10n.avatarFigureChangedBody(list);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(avatarComposerProvider(_args), _onChange);
    // Durum dinlendiği sürece denetleyici yaşar.
    final state = ref.watch(avatarComposerProvider(_args));
    final l10n = AppLocalizations.of(context);

    return PopScope<AvatarSpec>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: IlimPage(
        body: state.onFigureStep ? _figureStep(state) : _builder(state),
        bottom: state.onFigureStep
            ? _BottomBar(
                hint: state.pickedFigure != null
                    ? null
                    : (isFormal(context)
                          ? l10n.avatarFigureRequiredFormal
                          : l10n.avatarFigureRequired),
                primaryKey: composerContinueKey,
                primaryLabel: l10n.avatarFigureContinue,
                onPrimary: state.pickedFigure == null
                    ? null
                    : _composer.confirmFigure,
                onCancel: _leave,
              )
            : _BottomBar(
                primaryKey: composerUseKey,
                primaryLabel: l10n.avatarComposerUse,
                onPrimary: _use,
                onCancel: _leave,
              ),
      ),
    );
  }

  TextStyle _titleStyle(BuildContext context) {
    final iy = IyTheme.of(context);
    return composerHeadingStyle(
      iy,
      iy.type.title,
      color: iy.colors.onBackground,
      size: IyComposerLook.of(iy).titleSize,
    );
  }

  String _title(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return isFormal(context)
        ? l10n.avatarComposerTitleFormal
        : l10n.avatarComposerTitle;
  }

  Widget _backButton(BuildContext context) => IlimIconButton(
    key: composerBackKey,
    glyph: IyGlyph.back,
    label: AppLocalizations.of(context).avatarComposerBack,
    onPressed: _leave,
  );

  Widget _titleRow(BuildContext context) => Row(
    spacing: IyTheme.of(context).spacing.m,
    children: [
      _backButton(context),
      Expanded(
        child: Semantics(
          // Adım değişince ekran okuyucu odağı buraya gelir; kişi adımında
          // odak o adımın başlığındadır.
          key: ref.read(avatarComposerProvider(_args)).onFigureStep
              ? null
              : _headingKey,
          header: true,
          child: PageText(_title(context), style: _titleStyle(context)),
        ),
      ),
    ],
  );

  Widget _tabs(BuildContext context, ComposerState state) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.avatarComposerKindLabel,
      child: IySegmented<AvatarKind>(
        style: switch (iy.palette) {
          IyPalette.oyun => IySegmentedStyle.dark,
          IyPalette.modern => IySegmentedStyle.underline,
          _ => IySegmentedStyle.standard,
        },
        expand: true,
        segments: [
          IySegment(
            value: AvatarKind.character,
            label: l10n.avatarTabCharacter,
          ),
          IySegment(value: AvatarKind.emblem, label: l10n.avatarTabEmblem),
        ],
        selected: state.kind,
        onChanged: _composer.setKind,
      ),
    );
  }

  Widget _figureStep(ComposerState state) {
    final iy = IyTheme.of(context);
    final gutter = IyComposerLook.of(iy).gutter;
    return SingleChildScrollView(
      key: const PageStorageKey<String>('kurucu-kisi-adimi'),
      padding: EdgeInsets.fromLTRB(gutter, iy.spacing.l, gutter, iy.spacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: iy.spacing.m,
        children: [
          _titleRow(context),
          if (!state.changingFigure) _tabs(context, state),
          ComposerFigureStep(
            state: state,
            composer: _composer,
            headingKey: _headingKey,
          ),
        ],
      ),
    );
  }

  Widget _builder(ComposerState state) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = IyComposerLook.of(iy);
    final modern = iy.palette == IyPalette.modern;
    final big = isBigText(context);
    final gutter = look.gutter;
    // Modern'de bölümler kartsızdır: şeritler ekran kenarına kadar uzanır.
    final outer = modern ? 0.0 : gutter;
    final inner = modern ? gutter : IyComposerSizes.cardPad;
    final composer = _composer;
    final sections = ComposerSections(
      context: context,
      state: state,
      composer: composer,
      catalog: _args.catalog,
      expanded: _expanded,
      onToggleExpanded: _toggleExpanded,
      pad: inner,
      noticeKey: _accessoryNoticeKey,
    ).build();

    return CustomScrollView(
      key: composerScrollKey,
      controller: _scroll,
      scrollCacheExtent: const ScrollCacheExtent.pixels(
        IyComposerSizes.cacheExtent,
      ),
      slivers: [
        if (big || isNarrow(context))
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                iy.spacing.l,
                gutter,
                iy.spacing.m,
              ),
              child: _bigHeader(state),
            ),
          )
        else
          _stickyHeader(state),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          sliver: SliverList.list(
            children: [
              _tabs(context, state),
              SizedBox(height: iy.spacing.m),
              if (state.notice case final FigureChangedNotice notice) ...[
                KeyedSubtree(
                  key: _figureNoticeKey,
                  child: ComposerBox(
                    key: const ValueKey('kisi-degisti'),
                    glyph: IyGlyph.info,
                    announced: true,
                    title: l10n.avatarFigureChanged(
                      partLabel(l10n, notice.figureId),
                    ),
                    body: _figureChangedBody(notice),
                  ),
                ),
                SizedBox(height: iy.spacing.m),
              ],
              if (composer.showRetiredNote) ...[
                _retiredNote(context),
                SizedBox(height: iy.spacing.m),
              ],
              ComposerSuggestPanel(
                state: state,
                composer: composer,
                onSelfBuild: _showSections,
              ),
              SizedBox(height: iy.spacing.l),
            ],
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(outer, 0, outer, iy.spacing.l),
          sliver: DecoratedSliver(
            decoration: look.sheet,
            sliver: SliverPadding(
              padding: EdgeInsets.symmetric(vertical: iy.spacing.m),
              sliver: SliverList.list(
                children: [
                  SizedBox(key: _sectionsKey),
                  ...sections,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _retiredNote(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final swaps = _composer.retiredSwaps();
    String names(Iterable<String> ids) =>
        [for (final id in ids) avatarPartName(l10n, id)].join(', ');
    final offered = names([for (final s in swaps) ?s.to]);
    final removed = names([
      for (final s in swaps)
        if (s.to == null) s.from,
    ]);
    return ComposerBox(
      key: const ValueKey('kaldirilmis'),
      glyph: IyGlyph.info,
      title: l10n.avatarRetiredTitle,
      body: [
        if (offered.isNotEmpty) l10n.avatarRetiredSuggest(offered),
        if (removed.isNotEmpty) l10n.avatarRetiredRemove(removed),
        if (isFormal(context))
          l10n.avatarRetiredBodyFormal
        else
          l10n.avatarRetiredBody,
      ].join(' '),
      actions: [
        IyButton(
          key: const ValueKey('kaldirilmis-degistir'),
          label: l10n.avatarRetiredReplace,
          variant: IyButtonVariant.secondary,
          size: IyButtonSize.compact,
          expand: false,
          onPressed: _composer.replaceRetired,
        ),
        IyButton(
          key: const ValueKey('kaldirilmis-kalsin'),
          label: l10n.avatarRetiredKeep,
          variant: IyButtonVariant.secondary,
          size: IyButtonSize.compact,
          expand: false,
          onPressed: _composer.keepRetired,
        ),
      ],
    );
  }

  /// Büyük önizleme; her değişiklikte kısa bir geçiş (hareketi azaltta yok).
  Widget _preview(ComposerState state, {required double size}) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = IyComposerLook.of(iy);
    final spec = state.active!;
    final reduce = IyVisualSettings.of(context).reduceMotion;
    final (border, width, shadows) = switch (iy.palette) {
      IyPalette.oyun => (iy.colors.surface, 5.0, look.tileShadow),
      IyPalette.camNight ||
      IyPalette.camDay => (look.selectedBorder, 2.0, look.selectedShadow),
      IyPalette.modern => (iy.colors.border, 1.0, const <BoxShadow>[]),
    };
    return Semantics(
      key: composerPreviewKey,
      container: true,
      image: true,
      label: l10n.avatarComposerPreviewSemantics(avatarSummary(l10n, spec)),
      child: RepaintBoundary(
        child: AnimatedSwitcher(
          duration: reduce ? Duration.zero : IyComposerSizes.crossFade,
          child: IyAvatar(
            key: ValueKey(spec),
            source: ComposedAvatar(spec),
            size: size,
            borderColor: border,
            borderWidth: width,
            shadows: shadows,
          ),
        ),
      ),
    );
  }

  List<ComposerAction> _actions(ComposerState state, {bool stacked = false}) {
    final l10n = AppLocalizations.of(context);
    return [
      if (state.kind == AvatarKind.character)
        ComposerAction(
          key: composerFigureKey,
          glyph: IyGlyph.personSwap,
          label: stacked
              ? l10n.avatarFigureChangeShort
              : l10n.avatarFigureChange,
          semanticLabel: l10n.avatarFigureChange,
          stacked: stacked,
          onPressed: _composer.openFigureStep,
        ),
      ComposerAction(
        key: composerRandomKey,
        glyph: IyGlyph.dice,
        label: l10n.avatarRandom,
        stacked: stacked,
        onPressed: () {
          _composer.random();
          announce(context, l10n.avatarRandomDone);
        },
      ),
      ComposerAction(
        key: composerUndoKey,
        glyph: IyGlyph.undo,
        label: l10n.avatarUndo,
        stacked: stacked,
        onPressed: state.undo == null
            ? null
            : () {
                _composer.undo();
                announce(context, l10n.avatarUndoDone);
              },
      ),
    ];
  }

  Widget _bigHeader(ComposerState state) {
    final iy = IyTheme.of(context);
    final actions = _actions(state);
    final pair = actions.sublist(actions.length - 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        _titleRow(context),
        Center(child: _preview(state, size: IyComposerSizes.previewLarge)),
        if (actions.length > 2) actions.first,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: iy.spacing.s,
            children: [for (final action in pair) Expanded(child: action)],
          ),
        ),
      ],
    );
  }

  /// Başlık ve büyük önizleme; kaydırınca 84'lük küçük başlığa dönüşür.
  Widget _stickyHeader(ComposerState state) {
    final iy = IyTheme.of(context);
    final look = IyComposerLook.of(iy);
    final l10n = AppLocalizations.of(context);
    final gutter = look.gutter;
    final screen = MediaQuery.sizeOf(context).width;
    final spacing = iy.spacing;

    final titleHeight = math.max(
      IyComposerSizes.titleRowMin,
      measureText(
        context,
        _title(context),
        _titleStyle(context),
        screen - 2 * gutter - spacing.minTarget - spacing.m,
      ),
    );
    const previewBox =
        IyComposerSizes.previewLarge + 2 * IyComposerSizes.previewHalo;
    // Eylem düğmelerinin yüksekliği etiketin kaç satır tuttuğuna bağlıdır.
    final labelWidth = math.max(
      spacing.minTarget,
      screen - 2 * gutter - previewBox - spacing.l - 2 * spacing.m - 26,
    );
    final actionStyle = iy.type.label.copyWith(
      fontSize: IyComposerSizes.valueSize,
      fontWeight: FontWeight.w800,
      height: IyComposerSizes.labelHeight,
    );
    // Oyun'da düğmenin 3B kenarı yerleşimde yer kaplar.
    final depth = iy.palette == IyPalette.oyun ? iy.shadows.depthButton : 0.0;
    var actionsHeight = 0.0;
    final labels = [
      if (state.kind == AvatarKind.character) l10n.avatarFigureChange,
      l10n.avatarRandom,
      l10n.avatarUndo,
    ];
    for (final label in labels) {
      actionsHeight +=
          depth +
          math.max(
            spacing.minTarget,
            measureText(context, label, actionStyle, labelWidth) +
                2 * spacing.s,
          );
    }
    actionsHeight += (labels.length - 1) * spacing.m;
    final blockHeight = math.max(previewBox, actionsHeight);
    final height =
        spacing.l + titleHeight + spacing.m + blockHeight + spacing.m;

    final full = Padding(
      padding: EdgeInsets.fromLTRB(gutter, spacing.l, gutter, spacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.m,
        children: [
          SizedBox(height: titleHeight, child: _titleRow(context)),
          SizedBox(
            height: blockHeight,
            child: Row(
              spacing: spacing.l,
              children: [
                SizedBox.square(
                  dimension: previewBox,
                  child: Center(
                    child: _preview(state, size: IyComposerSizes.previewLarge),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: spacing.m,
                    children: _actions(state),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final compact = DecoratedBox(
      decoration: BoxDecoration(
        color: look.stickyFill,
        border: Border(bottom: look.stickyEdge),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: Row(
          spacing: spacing.m,
          children: [
            _backButton(context),
            _preview(state, size: IyComposerSizes.previewSticky),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: spacing.s,
                children: [
                  for (final action in _actions(state, stacked: true))
                    Flexible(child: action),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return SliverPersistentHeader(
      pinned: true,
      delegate: _HeaderDelegate(height: height, full: full, compact: compact),
    );
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  _HeaderDelegate({
    required this.height,
    required this.full,
    required this.compact,
  });

  final double height;
  final Widget full;
  final Widget compact;

  @override
  double get minExtent => IyComposerSizes.stickyHeight;

  @override
  double get maxExtent => math.max(height, minExtent);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final travel = maxExtent - minExtent;
    if (shrinkOffset > travel * IyComposerSizes.stickySwitch) {
      return SizedBox.expand(child: compact);
    }
    // Geçişte hiçbir şey kırpılmaz: büyük başlık kalan yüksekliğe sığacak
    // biçimde küçülür.
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: constraints.maxWidth,
          height: maxExtent,
          child: full,
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_HeaderDelegate oldDelegate) => true;
}

/// Alt çubuk: Vazgeç ve birincil eylem.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.primaryKey,
    required this.primaryLabel,
    required this.onPrimary,
    required this.onCancel,
    this.hint,
  });

  final Key primaryKey;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final VoidCallback onCancel;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = IyComposerLook.of(iy);
    final hint = this.hint;
    final primary = IyButton(
      key: primaryKey,
      label: primaryLabel,
      offLook: IyButtonOffLook(
        fill: look.primaryOffFill,
        ink: look.primaryOffInk,
        edge: look.primaryOffEdge,
        dashed: look.primaryOffDashed,
      ),
      size: IyButtonSize.medium,
      keepCase: true,
      labelSize: iy.palette == IyPalette.oyun
          ? IyComposerSizes.barLabelSizeOyun
          : null,
      semanticHint: hint,
      onPressed: onPrimary,
    );
    final cancel = IyButton(
      key: composerCancelKey,
      label: l10n.avatarComposerCancel,
      variant: IyButtonVariant.secondary,
      onPressed: onCancel,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: look.barFill,
        border: Border(top: look.barEdge),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          look.gutter,
          iy.spacing.m,
          look.gutter,
          iy.spacing.m,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.s,
          children: [
            if (hint != null)
              ExcludeSemantics(
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: iy.type.caption.copyWith(
                    color: look.onBar,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (isBigText(context)) ...[
              primary,
              // Cam'ın gölgesi alttaki düğmeye binmesin.
              Padding(
                padding: EdgeInsets.only(top: iy.spacing.xxs),
                child: cancel,
              ),
            ] else
              Row(
                spacing: iy.spacing.m,
                children: [
                  Expanded(
                    flex: IyComposerSizes.barSecondaryFlex,
                    child: cancel,
                  ),
                  Expanded(
                    flex: IyComposerSizes.barPrimaryFlex,
                    child: primary,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Kaydetmeden çıkış onayı: birincil düğme düzenlemeye döner.
class _DiscardDialog extends StatelessWidget {
  const _DiscardDialog();

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return IlimDialog(
      title: l10n.avatarDiscardTitle,
      children: [
        Text(
          isFormal(context)
              ? l10n.avatarDiscardBodyFormal
              : l10n.avatarDiscardBody,
          style: iy.type.body.copyWith(color: iy.colors.text),
        ),
        IyButton(
          key: const ValueKey('cikis-don'),
          label: l10n.avatarDiscardKeep,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        IyButton(
          key: const ValueKey('cikis-at'),
          label: l10n.avatarDiscardConfirm,
          variant: IyButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
