/// Kişi seçimi adımı (B6-C3): "Avatarın kim olsun?".
///
/// Ön seçim yoktur ve profil yaşından ya da adından tür **tahmin edilmez**;
/// yalnız "Kişiyi değiştir" ekranında şimdiki kişi işaretlidir.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/labels.dart';
import 'avatar_labels.dart';
import 'composer_controller.dart';
import 'composer_widgets.dart';

/// Kişi kartlarının sırası.
const List<String> kComposerFigures = [
  'figure.kiz',
  'figure.erkek_cocuk',
  'figure.kadin',
  'figure.erkek',
];

/// Kişi seçimi içeriği (başlık ve alt çubuk ekranındadır).
class ComposerFigureStep extends StatelessWidget {
  /// Adım.
  const ComposerFigureStep({
    required this.state,
    required this.composer,
    this.headingKey,
    super.key,
  });

  /// Adım başlığının anahtarı (adım değişince ekran okuyucu odağı).
  final Key? headingKey;

  /// Oluşturucunun durumu.
  final ComposerState state;

  /// Denetleyici.
  final AvatarComposer composer;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = IyComposerLook.of(iy);
    final formal = isFormal(context);
    final changing = state.changingFigure;
    final title = changing
        ? (formal
              ? l10n.avatarFigureChangeTitleFormal
              : l10n.avatarFigureChange)
        : (formal ? l10n.avatarFigureTitleFormal : l10n.avatarFigureTitle);
    final hint = changing
        ? l10n.avatarFigureChangeHint
        : (formal ? l10n.avatarFigureHintFormal : l10n.avatarFigureHint);
    final bubble = iy.palette == IyPalette.oyun;
    final textColor = bubble ? iy.colors.text : iy.colors.onBackground;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.xxs,
      children: [
        Semantics(
          key: headingKey,
          header: true,
          child: Text(
            title,
            style: composerHeadingStyle(
              iy,
              iy.type.title,
              color: textColor,
              size: iy.palette == IyPalette.modern
                  ? IyComposerSizes.sectionTitleSizeModern
                  : IyComposerSizes.sectionTitleSize + 2,
            ),
          ),
        ),
        Text(hint, style: iy.type.caption.copyWith(color: textColor)),
      ],
    );

    final note = ComposerNote(
      text: formal ? l10n.avatarDeviceNoteFormal : l10n.avatarDeviceNote,
      // Cam'da soluk metin zeminin ışıklarında okunmaz.
      color: bubble
          ? iy.colors.onBackground
          : (iy.palette.isCam ? iy.colors.text : look.muted),
      glyph: IyGlyph.device,
      center: iy.palette != IyPalette.modern,
    );

    Widget card(String figure) => _FigureCard(
      figureId: figure,
      name: partLabel(l10n, figure),
      selected: state.pickedFigure == figure,
      onTap: () => composer.pickFigure(figure),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.m,
      children: [
        if (bubble)
          Row(
            spacing: iy.spacing.m,
            children: [
              const ExcludeSemantics(
                child: SizedBox.square(
                  dimension: IyComposerSizes.mascot,
                  child: FittedBox(child: IyNurMascot()),
                ),
              ),
              Expanded(
                child: IySurface(
                  child: Padding(
                    padding: EdgeInsets.all(iy.spacing.l),
                    child: heading,
                  ),
                ),
              ),
            ],
          )
        else
          CamZeminTextScrim(padding: EdgeInsets.zero, child: heading),
        for (var row = 0; row < 2; row++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: IyComposerSizes.figureGap,
              children: [
                Expanded(child: card(kComposerFigures[row * 2])),
                Expanded(child: card(kComposerFigures[row * 2 + 1])),
              ],
            ),
          ),
        if (iy.palette.isCam)
          // Cam zeminin üstünde okunur kalsın.
          CamZeminTextScrim(padding: EdgeInsets.zero, child: note)
        else
          note,
      ],
    );
  }
}

/// Kişi kartı: tek seçimli grubun düğmesi.
class _FigureCard extends StatelessWidget {
  const _FigureCard({
    required this.figureId,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String figureId;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final look = IyComposerLook.of(iy);
    final big = isBigText(context);
    final radius = BorderRadius.circular(look.figureRadius);
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(look.figureRadius - iy.spacing.xs),
      child: SizedBox(
        height: IyComposerSizes.figureImageHeight,
        child: RepaintBoundary(
          child: ComposerPartArt(
            spec: avatarStarterCharacter(figureId),
            crop: IyAvatarCrops.figureCard(figureId),
          ),
        ),
      ),
    );
    Widget radio(double size) => SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? look.radioFill : look.radioOffFill,
          border: Border.all(
            color: selected ? look.radioFill : look.radioBorder,
            width: 2,
          ),
        ),
        child: selected
            ? Center(
                child: IyGlyphIcon(
                  IyGlyph.check,
                  size: size * 0.6,
                  color: look.radioGlyph,
                  strokeWidth: 3,
                ),
              )
            : null,
      ),
    );
    final label = Text(
      name,
      textAlign: big ? TextAlign.center : TextAlign.start,
      style: iy.type.label.copyWith(
        color: iy.colors.text,
        fontSize: IyComposerSizes.figureNameSize,
        fontWeight: FontWeight.w800,
      ),
    );

    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: IyPressable(
          key: ValueKey(figureId),
          onPressed: onTap,
          selected: selected,
          // Tek seçimli grupta yalnız "işaretli" okunur.
          announceSelected: false,
          semanticLabel: name,
          focusRadius: radius,
          builder: (context, state) => DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? look.selectedBorder : look.tileBorder,
                width: selected
                    ? look.selectedBorderWidth
                    : look.tileBorderWidth,
              ),
            ),
            child: IySurface(
              radius: radius,
              child: Padding(
                padding: EdgeInsets.all(iy.spacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: iy.spacing.s,
                  children: [
                    if (big)
                      Stack(
                        children: [
                          image,
                          Positioned(
                            top: IyComposerSizes.radioInset,
                            left: IyComposerSizes.radioInset,
                            child: radio(IyComposerSizes.radioBig),
                          ),
                        ],
                      )
                    else
                      image,
                    Padding(
                      padding: EdgeInsets.only(bottom: iy.spacing.xs),
                      child: big
                          ? label
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: iy.spacing.s,
                              children: [
                                radio(IyComposerSizes.radio),
                                Flexible(child: label),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
