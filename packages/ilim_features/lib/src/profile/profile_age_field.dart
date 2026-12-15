/// Profil oluşturma ve düzenlemedeki yaş alanı.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/labels.dart';

/// Yaş alanı: sayı klavyesi (1–99); yazıldıkça yaş bandı ve yaşa göre tema
/// gösterilir, 1–3 yaşta "Bir büyükle birlikte kullanılır" notu çıkar.
class ProfileAgeField extends StatelessWidget {
  /// Alan.
  const ProfileAgeField({
    required this.controller,
    required this.age,
    this.fieldKey,
    super.key,
  });

  /// Yaş metni.
  final TextEditingController controller;

  /// Geçerli yaş; geçersiz ya da boşsa `null`.
  final int? age;

  /// Metin alanının anahtarı (testler).
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final formal = isFormal(context);
    final age = this.age;
    final rules = age == null ? null : AgeRules.forAge(age);
    final typed = controller.text.isNotEmpty;

    final String bandText;
    if (rules != null) {
      final band = bandLabel(l10n, rules.band);
      bandText = formal
          ? l10n.profileBandByAgeFormal(band)
          : l10n.profileBandByAge(band);
    } else if (typed) {
      bandText = l10n.profileAgeRange;
    } else {
      bandText = formal ? l10n.profileAgeHintFormal : l10n.profileAgeHint;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.s,
      children: [
        Wrap(
          spacing: iy.spacing.l,
          runSpacing: iy.spacing.s,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: IyDetail.ageFieldWidth,
              child: IyTextField.numeric(
                key: fieldKey,
                label: formal
                    ? l10n.profileAgeLabelFormal
                    : l10n.profileAgeLabel,
                controller: controller,
                textInputAction: TextInputAction.done,
              ),
            ),
            // Bant ve tema bilgisi yaş yazıldıkça değişir; ekran okuyucu da
            // değişikliği duyurur.
            Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: iy.spacing.xs,
                children: [
                  Semantics(
                    label: spokenText(l10n, bandText),
                    excludeSemantics: true,
                    child: Text(
                      bandText,
                      style: iy.type.caption.copyWith(
                        color: iy.colors.textMuted,
                      ),
                    ),
                  ),
                  _ThemePill(
                    text: rules == null
                        ? l10n.profileThemeUnknown
                        : l10n.profileThemeChip(themeLabel(l10n, rules.theme)),
                    known: rules != null,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (rules?.showsGuidedNote ?? false)
          _Note(text: l10n.profileGuidedNote, glyph: IyGlyph.info),
      ],
    );
  }
}

class _ThemePill extends StatelessWidget {
  const _ThemePill({required this.text, required this.known});

  final String text;
  final bool known;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: known
            ? c.accent.withValues(alpha: IyDetail.ageBandTintAlpha)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: known ? c.accent : c.border),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.m,
          vertical: iy.spacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: iy.spacing.xs,
          children: [
            if (known) IyGlyphIcon(IyGlyph.check, size: 14, color: c.text),
            Flexible(
              child: Text(text, style: iy.type.label.copyWith(color: c.text)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, required this.glyph});

  final String text;
  final IyGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: iy.spacing.s,
      children: [
        IyGlyphIcon(glyph, size: 18, color: iy.colors.text),
        Expanded(
          child: Text(
            text,
            style: iy.type.label.copyWith(color: iy.colors.text),
          ),
        ),
      ],
    );
  }
}
