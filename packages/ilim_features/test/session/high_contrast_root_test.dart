import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

/// Yüksek kontrast: platform (`MediaQuery.highContrast`) VEYA profil tercihi
/// açıkken kök, aynı paletin yüksek kontrast temasını kurar. "Şeffaflığı
/// azalt"tan ayrıdır: platformun yüksek kontrastı camı opak yapmaz.
void main() {
  Future<BuildContext> open(
    WidgetTester tester, {
    bool platformHighContrast = false,
    bool platformReduceTransparency = false,
    AppearancePrefs appearance = const AppearancePrefs(),
    IyPalette palette = IyPalette.camNight,
  }) async {
    await pumpApp(
      tester,
      profile: sampleProfile(age: ageForPalette(palette))
          .copyWith(appearance: appearance),
      initialLocation: appearancePath,
      palette: palette,
      highContrast: platformHighContrast,
      reduceTransparency: platformReduceTransparency,
    );
    return tester.element(find.byType(AppearanceScreen));
  }

  for (final palette in IyPalette.values) {
    group(palette.name, () {
      testWidgets('varsayılan: normal palet', (tester) async {
        final context = await open(tester, palette: palette);
        expect(IyVisualSettings.of(context).highContrast, isFalse);
        expect(IyTheme.of(context).highContrast, isFalse);
        expect(IyTheme.of(context).palette, palette);
      });

      testWidgets('platform yüksek kontrastı yüksek kontrast paletini açar, '
          'şeffaflığı azaltmaz', (tester) async {
        final context = await open(
          tester,
          palette: palette,
          platformHighContrast: true,
        );
        final visual = IyVisualSettings.of(context);
        expect(visual.highContrast, isTrue);
        expect(visual.reduceTransparency, isFalse);
        expect(visual.glassMode, isNot(GlassMode.opaque));
        expect(IyTheme.of(context).highContrast, isTrue);
        expect(IyTheme.of(context).palette, palette);
      });

      testWidgets('profil tercihi platform kapalıyken de açar', (tester) async {
        final context = await open(
          tester,
          palette: palette,
          appearance: const AppearancePrefs(highContrast: true),
        );
        expect(IyVisualSettings.of(context).highContrast, isTrue);
        expect(IyVisualSettings.of(context).reduceTransparency, isFalse);
        expect(IyTheme.of(context).highContrast, isTrue);
        expect(IyTheme.of(context).palette, palette);
      });

      testWidgets('platformun şeffaflığı azaltması yüksek kontrastı '
          'açmaz', (tester) async {
        final context = await open(
          tester,
          palette: palette,
          platformReduceTransparency: true,
        );
        final visual = IyVisualSettings.of(context);
        expect(visual.reduceTransparency, isTrue);
        expect(visual.highContrast, isFalse);
        expect(IyTheme.of(context).highContrast, isFalse);
      });
    });
  }
}
