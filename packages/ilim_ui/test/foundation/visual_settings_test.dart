import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/scene.dart';

void main() {
  group('IyVisual.resolve tablosu', () {
    // kalite, uygulama: hareket, şeffaflık; platform: animasyon, yüksek
    // karşıtlık → beklenen: hareket, şeffaflık, cam modu.
    final rows =
        <
          ({
            VisualQuality q,
            bool appMotion,
            bool appTransp,
            bool platAnim,
            bool platContrast,
            bool motion,
            bool transp,
            GlassMode mode,
          })
        >[
          (
            q: VisualQuality.high,
            appMotion: false,
            appTransp: false,
            platAnim: false,
            platContrast: false,
            motion: false,
            transp: false,
            mode: GlassMode.real,
          ),
          (
            q: VisualQuality.balanced,
            appMotion: false,
            appTransp: false,
            platAnim: false,
            platContrast: false,
            motion: false,
            transp: false,
            mode: GlassMode.imitation,
          ),
          (
            q: VisualQuality.batterySaver,
            appMotion: false,
            appTransp: false,
            platAnim: false,
            platContrast: false,
            motion: false,
            transp: false,
            mode: GlassMode.imitation,
          ),
          // Hareketi azalt cam modunu değiştirmez.
          (
            q: VisualQuality.high,
            appMotion: true,
            appTransp: false,
            platAnim: false,
            platContrast: false,
            motion: true,
            transp: false,
            mode: GlassMode.real,
          ),
          (
            q: VisualQuality.high,
            appMotion: false,
            appTransp: false,
            platAnim: true,
            platContrast: false,
            motion: true,
            transp: false,
            mode: GlassMode.real,
          ),
          // Şeffaflığı azalt: uygulama ayarı ya da yüksek karşıtlık → opak.
          (
            q: VisualQuality.high,
            appMotion: false,
            appTransp: true,
            platAnim: false,
            platContrast: false,
            motion: false,
            transp: true,
            mode: GlassMode.opaque,
          ),
          (
            q: VisualQuality.high,
            appMotion: false,
            appTransp: false,
            platAnim: false,
            platContrast: true,
            motion: false,
            transp: true,
            mode: GlassMode.opaque,
          ),
          (
            q: VisualQuality.balanced,
            appMotion: false,
            appTransp: true,
            platAnim: false,
            platContrast: false,
            motion: false,
            transp: true,
            mode: GlassMode.opaque,
          ),
          (
            q: VisualQuality.batterySaver,
            appMotion: false,
            appTransp: false,
            platAnim: false,
            platContrast: true,
            motion: false,
            transp: true,
            mode: GlassMode.opaque,
          ),
          (
            q: VisualQuality.batterySaver,
            appMotion: true,
            appTransp: true,
            platAnim: true,
            platContrast: true,
            motion: true,
            transp: true,
            mode: GlassMode.opaque,
          ),
        ];
    for (final r in rows) {
      test(
        '${r.q.name} · uygulama(hareket ${r.appMotion}, şeffaflık ${r.appTransp})'
        ' · platform(animasyon ${r.platAnim}, karşıtlık ${r.platContrast})',
        () {
          final v = IyVisual.resolve(
            quality: r.q,
            appReduceMotion: r.appMotion,
            appReduceTransparency: r.appTransp,
            platformDisableAnimations: r.platAnim,
            platformHighContrast: r.platContrast,
          );
          expect(v.reduceMotion, r.motion);
          expect(v.reduceTransparency, r.transp);
          expect(v.glassMode, r.mode);
        },
      );
    }

    test('zemin animasyonu: hareketi azalt ve pil dostu kapatır', () {
      IyVisual v(VisualQuality q, {bool motion = false}) => IyVisual.resolve(
        quality: q,
        appReduceMotion: motion,
        appReduceTransparency: false,
        platformDisableAnimations: false,
        platformHighContrast: false,
      );
      expect(v(VisualQuality.high).animateBackground, isTrue);
      expect(v(VisualQuality.balanced).animateBackground, isTrue);
      expect(v(VisualQuality.batterySaver).animateBackground, isFalse);
      expect(v(VisualQuality.high, motion: true).animateBackground, isFalse);
    });

    test('camBrightness çözülmüş değere taşınır', () {
      final v = IyVisual.resolve(
        quality: VisualQuality.high,
        appReduceMotion: false,
        appReduceTransparency: false,
        platformDisableAnimations: false,
        platformHighContrast: false,
        camBrightness: Brightness.light,
      );
      expect(v.camBrightness, Brightness.light);
    });
  });

  group('IyVisualSettings.of', () {
    late IyVisual seen;
    final probe = Builder(
      builder: (context) {
        seen = IyVisualSettings.of(context);
        return const SizedBox();
      },
    );

    testWidgets('ağaçta yokken varsayılan: Dengeli, gece', (tester) async {
      await tester.pumpWidget(MaterialApp(home: probe));
      expect(seen.quality, VisualQuality.balanced);
      expect(seen.camBrightness, Brightness.dark);
      expect(seen.glassMode, GlassMode.imitation);
      expect(seen.reduceMotion, isFalse);
    });

    testWidgets('platformun hareketi azalt bayrağı okunur', (tester) async {
      await pumpIy(tester, probe, disableAnimations: true);
      expect(seen.reduceMotion, isTrue);
    });

    testWidgets('platformun yüksek karşıtlık bayrağı şeffaflığı azaltır', (
      tester,
    ) async {
      await pumpIy(
        tester,
        probe,
        highContrast: true,
        quality: VisualQuality.high,
      );
      expect(seen.reduceTransparency, isTrue);
      expect(seen.glassMode, GlassMode.opaque);
    });

    testWidgets('uygulama ayarı değişince alt ağaç yeniden kurulur', (
      tester,
    ) async {
      Widget app(bool reduce) => MaterialApp(
        home: IyVisualSettings(reduceMotion: reduce, child: probe),
      );
      await tester.pumpWidget(app(false));
      expect(seen.reduceMotion, isFalse);
      await tester.pumpWidget(app(true));
      expect(seen.reduceMotion, isTrue);
    });
  });
}
