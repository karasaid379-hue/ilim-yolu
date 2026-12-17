import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('her tema yedi uzantıyı taşır', () {
    for (final theme in AppTheme.values) {
      final data = buildIyTheme(theme);
      expect(data.extension<IyColors>(), isNotNull);
      expect(data.extension<IySpacing>(), isNotNull);
      expect(data.extension<IyRadii>(), isNotNull);
      expect(data.extension<IyType>(), isNotNull);
      expect(data.extension<IyShadows>(), isNotNull);
      expect(data.extension<IyGlass>(), isNotNull);
      expect(data.extension<IyMotion>(), isNotNull);
    }
  });

  test('palet seçimi', () {
    expect(paletteFor(AppTheme.oyun), IyPalette.oyun);
    expect(paletteFor(AppTheme.modern), IyPalette.modern);
    expect(paletteFor(AppTheme.cam), IyPalette.camNight);
    expect(
      paletteFor(AppTheme.cam, camBrightness: Brightness.light),
      IyPalette.camDay,
    );
    // Cam dışında parlaklık yok sayılır.
    expect(
      paletteFor(AppTheme.oyun, camBrightness: Brightness.light),
      IyPalette.oyun,
    );
  });

  test('Brightness paletle uyumlu', () {
    expect(buildIyTheme(AppTheme.cam).brightness, Brightness.dark);
    expect(
      buildIyTheme(AppTheme.cam, camBrightness: Brightness.light).brightness,
      Brightness.light,
    );
    expect(buildIyTheme(AppTheme.modern).brightness, Brightness.light);
  });

  testWidgets('IyTheme.of bağlamdan okur', (tester) async {
    late IyTheme t;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildIyTheme(AppTheme.oyun),
        home: Builder(
          builder: (context) {
            t = IyTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(t.palette, IyPalette.oyun);
    expect(t.colors.oyun, isNotNull);
    expect(t.colors.cam, isNull);
    expect(t.spacing.minTarget, 48);
  });

  test('copyWith ve lerp', () {
    final a = IyColors.forPalette(IyPalette.oyun);
    final b = IyColors.forPalette(IyPalette.modern);
    expect(
      a.copyWith(text: const Color(0xFF123456)).text,
      const Color(0xFF123456),
    );
    expect(a.lerp(b, 0).bgTop, a.bgTop);
    expect(a.lerp(b, 1).bgTop, b.bgTop);
    expect(a.lerp(b, 0.5).bgTop, Color.lerp(a.bgTop, b.bgTop, 0.5));
    expect(a.lerp(null, 0.5), a);
    final cam = IyColors.forPalette(IyPalette.camNight);
    final day = IyColors.forPalette(IyPalette.camDay);
    expect(cam.lerp(day, 0.5).cam, isNotNull);

    final ta = IyType.forPalette(IyPalette.oyun);
    final tb = IyType.forPalette(IyPalette.modern);
    expect(ta.lerp(tb, 1).bodyFamily, 'Manrope');
    expect(ta.lerp(tb, 0.5).body.fontSize, 15);

    const sp = IySpacing();
    expect(sp.lerp(sp.copyWith(l: 32), 0.5).l, 24);
    final ra = IyRadii.forPalette(IyPalette.oyun);
    expect(ra.lerp(IyRadii.forPalette(IyPalette.modern), 1).card, 20);
    final ga = IyGlass.forPalette(IyPalette.camNight);
    expect(
      ga.lerp(IyGlass.forPalette(IyPalette.camDay), 1).surface.fillTop,
      IyGlass.forPalette(IyPalette.camDay).surface.fillTop,
    );
    final sa = IyShadows.forPalette(IyPalette.camNight);
    expect(
      sa.lerp(IyShadows.forPalette(IyPalette.modern), 1).card,
      hasLength(1),
    );
    const m = IyMotion();
    expect(m.lerp(m.copyWith(pop: Duration.zero), 1).pop, Duration.zero);
  });

  test('yazı tipleri ilim_ui paketine bağlı', () {
    for (final p in IyPalette.values) {
      final type = IyType.forPalette(p);
      expect(type.display.fontFamily, 'packages/ilim_ui/${type.displayFamily}');
      expect(type.body.fontFamily, 'packages/ilim_ui/${type.bodyFamily}');
      expect(type.arabic.fontFamily, 'packages/ilim_ui/Amiri');
    }
  });

  test('dokunma hedefi ve şık yüksekliği tokenları', () {
    const sp = IySpacing();
    expect(sp.minTarget, greaterThanOrEqualTo(48));
    expect(sp.answerMinHeight, greaterThanOrEqualTo(56));
  });
}
