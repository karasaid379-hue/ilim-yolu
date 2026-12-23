/// "Bana öner" paneli: seçicilerle verilen tercihlerden cihazda, kural
/// tabanlı üç avatar (B6-C3). Ağ yoktur; serbest metin alınmaz.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'avatar_labels.dart';
import 'composer_controller.dart';
import 'composer_widgets.dart';

const Map<AvatarColor, String> _palettes = {
  AvatarColor.turquoise: 'pal.turkuaz',
  AvatarColor.navy: 'pal.lacivert',
  AvatarColor.green: 'pal.yesil',
  AvatarColor.burgundy: 'pal.bordo',
  AvatarColor.purple: 'pal.mor',
  AvatarColor.orange: 'pal.turuncu',
  AvatarColor.yellow: 'pal.sari',
  AvatarColor.gray: 'pal.gri',
};

String _hobbyName(AppLocalizations l10n, AvatarHobby hobby) => switch (hobby) {
  AvatarHobby.books => l10n.avatarHobbyBooks,
  AvatarHobby.garden => l10n.avatarHobbyGarden,
  AvatarHobby.sports => l10n.avatarHobbySports,
  AvatarHobby.music => l10n.avatarHobbyMusic,
  AvatarHobby.technology => l10n.avatarHobbyTechnology,
  AvatarHobby.art => l10n.avatarHobbyArt,
  AvatarHobby.cooking => l10n.avatarHobbyCooking,
  AvatarHobby.craft => l10n.avatarHobbyCraft,
  AvatarHobby.nature => l10n.avatarHobbyNature,
  AvatarHobby.animals => l10n.avatarHobbyAnimals,
};

String _styleName(AppLocalizations l10n, AvatarStyle style) => switch (style) {
  AvatarStyle.casual => l10n.avatarStyleCasual,
  AvatarStyle.formal => l10n.avatarStyleSmart,
  AvatarStyle.sporty => l10n.avatarStyleSporty,
  AvatarStyle.cozy => l10n.avatarStyleCozy,
  AvatarStyle.workwear => l10n.avatarStyleWorkwear,
};

/// Katlanabilir öneri paneli; varsayılan kapalı.
class ComposerSuggestPanel extends StatelessWidget {
  /// Panel.
  const ComposerSuggestPanel({
    required this.state,
    required this.composer,
    required this.onSelfBuild,
    super.key,
  });

  /// Oluşturucunun durumu.
  final ComposerState state;

  /// Denetleyici.
  final AvatarComposer composer;

  /// "Elle oluştur": bölümlere götürür.
  final VoidCallback onSelfBuild;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = IyComposerLook.of(iy);
    final c = iy.colors;
    final formal = iy.palette == IyPalette.modern;
    final open = state.panelOpen;
    final subtitle = formal
        ? l10n.avatarSuggestSubtitleFormal
        : l10n.avatarSuggestSubtitle;
    final radius = BorderRadius.circular(look.tileRadius);

    return IySurface(
      radius: radius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Semantics(
              expanded: open,
              child: IyPressable(
                key: const ValueKey('oner-baslik'),
                onPressed: composer.togglePanel,
                semanticLabel: '${l10n.avatarSuggestTitle}. $subtitle',
                semanticHint: open
                    ? l10n.avatarSuggestCollapseHint
                    : l10n.avatarSuggestExpandHint,
                focusRadius: radius,
                builder: (context, _) => Padding(
                  padding: EdgeInsets.all(iy.spacing.l),
                  child: Row(
                    spacing: iy.spacing.m,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.surfaceSoft,
                          borderRadius: BorderRadius.circular(
                            look.smallTileRadius,
                          ),
                        ),
                        child: SizedBox.square(
                          dimension: IyComposerSizes.panelIconBox,
                          child: Center(
                            child: IyGlyphIcon(
                              IyGlyph.sparkle,
                              size: 22,
                              color: look.actionIcon,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.avatarSuggestTitle,
                              style: iy.type.label.copyWith(
                                color: c.text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              subtitle,
                              style: iy.type.caption.copyWith(
                                color: look.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      RotatedBox(
                        quarterTurns: open ? 2 : 0,
                        child: IyGlyphIcon(
                          IyGlyph.chevronDown,
                          size: 22,
                          color: c.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: EdgeInsets.fromLTRB(
                iy.spacing.l,
                0,
                iy.spacing.l,
                iy.spacing.l,
              ),
              child: _Body(
                state: state,
                composer: composer,
                onSelfBuild: onSelfBuild,
              ),
            ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.state,
    required this.composer,
    required this.onSelfBuild,
  });

  final ComposerState state;
  final AvatarComposer composer;
  final VoidCallback onSelfBuild;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = IyComposerLook.of(iy);
    final c = iy.colors;
    final formal = iy.palette == IyPalette.modern;
    final character = state.kind == AvatarKind.character;
    final preferences = state.preferences;
    final suggestions = state.suggestions;

    Widget group(String title, List<Widget> chips) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.xs,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: iy.type.label.copyWith(
              color: c.text,
              fontSize: IyComposerSizes.valueSize,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (isBigText(context))
          Wrap(spacing: iy.spacing.s, runSpacing: iy.spacing.s, children: chips)
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: IyComposerSizes.labelGap),
            child: Row(spacing: iy.spacing.s, children: chips),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        group(
          iy.palette == IyPalette.oyun
              ? l10n.avatarSuggestHobbiesOyun
              : formal
              ? l10n.avatarSuggestHobbiesFormal
              : l10n.avatarSuggestHobbies,
          [
            for (final hobby in const [
              AvatarHobby.books,
              AvatarHobby.nature,
              AvatarHobby.sports,
              AvatarHobby.music,
              AvatarHobby.garden,
              AvatarHobby.art,
              AvatarHobby.technology,
              AvatarHobby.cooking,
              AvatarHobby.craft,
              AvatarHobby.animals,
            ])
              IyChip(
                key: ValueKey('ugras-${hobby.name}'),
                label: _hobbyName(l10n, hobby),
                selected: preferences.hobbies.contains(hobby),
                alwaysCheck: true,
                onChanged: (_) => composer.toggleHobby(hobby),
              ),
          ],
        ),
        group(
          formal ? l10n.avatarSuggestColorsFormal : l10n.avatarSuggestColors,
          [
            for (final color in AvatarColor.values)
              IyChip(
                key: ValueKey('renk-${color.name}'),
                label: avatarPartName(l10n, _palettes[color]!) ?? color.name,
                selected: preferences.colors.contains(color),
                alwaysCheck: true,
                leading: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: IyAvatarColors.palettes[_palettes[color]]!.primary,
                    border: Border.all(color: c.onBackground),
                  ),
                  child: const SizedBox.square(dimension: 14),
                ),
                onChanged: (_) => composer.toggleColor(color),
              ),
          ],
        ),
        if (character)
          group(l10n.avatarSuggestStyle, [
            for (final style in const [
              AvatarStyle.casual,
              AvatarStyle.cozy,
              AvatarStyle.sporty,
              AvatarStyle.formal,
              AvatarStyle.workwear,
            ])
              IyChip(
                key: ValueKey('tarz-${style.name}'),
                label: _styleName(l10n, style),
                selected: preferences.style == style,
                alwaysCheck: true,
                onChanged: (_) => composer.toggleStyle(style),
              ),
          ]),
        IyButton(
          key: const ValueKey('oner'),
          label: suggestions == null
              ? l10n.avatarSuggestAction
              : l10n.avatarSuggestAgain,
          variant: IyButtonVariant.secondary,
          size: IyButtonSize.compact,
          onCard: true,
          onPressed: () {
            final count = composer.suggest();
            announce(
              context,
              count > 0
                  ? l10n.avatarSuggestReady(count)
                  : (formal
                        ? l10n.avatarSuggestNoneFormal
                        : l10n.avatarSuggestNone),
            );
          },
        ),
        if (preferences.isEmpty)
          Text(
            formal
                ? l10n.avatarSuggestEmptyHintFormal
                : l10n.avatarSuggestEmptyHint,
            style: iy.type.caption.copyWith(color: look.muted),
          ),
        if (suggestions != null) ..._results(context, suggestions),
      ],
    );
  }

  List<Widget> _results(
    BuildContext context,
    List<AvatarSuggestion> suggestions,
  ) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = IyComposerLook.of(iy);
    final formal = iy.palette == IyPalette.modern;
    final muted = iy.type.caption.copyWith(color: look.muted);
    if (suggestions.isEmpty) {
      return [
        Text(
          formal ? l10n.avatarSuggestNoneFormal : l10n.avatarSuggestNone,
          style: muted,
        ),
      ];
    }
    final big = isBigText(context);
    final cards = [
      for (var i = 0; i < suggestions.length; i++)
        _Card(
          index: i,
          spec: composer.merged(suggestions[i].spec),
          source: switch (suggestions[i].source) {
            AvatarSuggestionSource.ruleBased when !state.preferences.isEmpty =>
              formal
                  ? l10n.avatarSourceRuleBasedFormal
                  : l10n.avatarSourceRuleBased,
            _ => l10n.avatarSourceLocalDefault,
          },
          onApply: () {
            composer.applySuggestion(suggestions[i]);
            announce(context, l10n.avatarSuggestApplied);
          },
        ),
    ];
    return [
      // Ekran okuyucuda kartlar "Öneriler" grubudur.
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.avatarSuggestResultTitle,
        child: big
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: iy.spacing.m,
                children: cards,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: IyComposerSizes.suggestionGap,
                children: [
                  for (var i = 0; i < 3; i++)
                    Expanded(
                      child: i < cards.length
                          ? cards[i]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
      ),
      if (suggestions.length < 3) ...[
        Text(
          formal
              ? l10n.avatarSuggestPartialFormal(suggestions.length)
              : l10n.avatarSuggestPartial(suggestions.length),
          style: muted,
        ),
        IyButton(
          label: l10n.avatarSuggestPartialAction,
          variant: IyButtonVariant.secondary,
          size: IyButtonSize.compact,
          onCard: true,
          onPressed: onSelfBuild,
        ),
      ],
      Text(
        state.kind == AvatarKind.character
            ? l10n.avatarSuggestUnchangedNote
            : l10n.avatarSuggestUnchangedNoteEmblem,
        style: muted,
      ),
      // Duyuru düğmede yapılır; satır canlı bölge değildir (çift okunmaz).
      if (state.applied)
        Text(
          l10n.avatarSuggestApplied,
          style: muted.copyWith(fontWeight: FontWeight.w800),
        ),
    ];
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.index,
    required this.spec,
    required this.source,
    required this.onApply,
  });

  final int index;
  final AvatarSpec spec;
  final String source;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = IyComposerLook.of(iy);
    final preview = Semantics(
      image: true,
      label:
          '${l10n.avatarSuggestCardLabel(index + 1)}. '
          '${avatarSummary(l10n, spec)}',
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(look.tileRadius),
          child: RepaintBoundary(child: ComposerPartArt(spec: spec)),
        ),
      ),
    );
    final caption = Text(
      source,
      textAlign: TextAlign.center,
      style: iy.type.caption.copyWith(
        color: look.muted,
        fontSize: IyComposerSizes.labelSize,
      ),
    );
    final apply = IyButton(
      key: ValueKey('oner-uygula-$index'),
      label: l10n.avatarSuggestApply,
      semanticLabel: l10n.avatarSuggestApplyLabel(index + 1),
      size: IyButtonSize.compact,
      keepCase: true,
      labelSize: iy.palette == IyPalette.oyun
          ? IyComposerSizes.applyLabelSizeOyun
          : null,
      onPressed: onApply,
    );
    if (isBigText(context)) {
      return Row(
        spacing: iy.spacing.m,
        children: [
          SizedBox(width: IyComposerSizes.cardPreview, child: preview),
          Expanded(
            child: Column(spacing: iy.spacing.xs, children: [caption, apply]),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.xs,
      children: [preview, caption, apply],
    );
  }
}
