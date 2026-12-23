import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Avatar oluşturucunun kapalı durumları ve seçim halkası dört palette
/// okunur.
void main() {
  for (final palette in IyPalette.values) {
    testWidgets('${palette.name}: kapalı düğmeler ve seçim halkası', (
      tester,
    ) async {
      late IyTheme iy;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildIyThemeForPalette(palette),
          home: Builder(
            builder: (context) {
              iy = IyTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      final look = IyComposerLook.of(iy);
      final c = iy.colors;

      // Kapalı "Geri al": Oyun'da kendi zemininde, ötekilerde sayfa ve
      // yapışkan başlık zemininde.
      final grounds = palette == IyPalette.oyun
          ? [look.actionOffFill]
          : [c.bgTop, c.bgMid, look.stickyFill];
      for (final ground in grounds) {
        expect(
          contrastRatio(look.actionOffText, ground),
          greaterThanOrEqualTo(kBodyContrast),
          reason: 'actionOffText',
        );
      }

      // Kapalı birincil düğme: dolgu alt çubuğun üstünde.
      final bar = overlayColor(look.barFill, c.bgBottom);
      expect(
        contrastRatio(
          look.primaryOffInk,
          overlayColor(look.primaryOffFill, bar),
        ),
        greaterThanOrEqualTo(kBodyContrast),
        reason: 'primaryOffInk',
      );

      // Seçim halkası: opak dolgu; kenar ve işaret en az 3:1.
      expect(look.radioOffFill.a, 1);
      expect(
        contrastRatio(look.radioBorder, look.radioOffFill),
        greaterThanOrEqualTo(kLargeContrast),
        reason: 'radioBorder',
      );
      expect(
        contrastRatio(look.radioGlyph, look.radioFill),
        greaterThanOrEqualTo(kLargeContrast),
        reason: 'radioGlyph',
      );
    });
  }
}
