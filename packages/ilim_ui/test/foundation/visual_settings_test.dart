import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/scene.dart';

void main() {
  group('IyVisual.resolve tablosu', () {
    // kalite, uygulama: hareket, şeffaflık, kontrast; platform: animasyon,
    // yüksek kontrast, şeffaflığı azalt → beklenen: hareket, şeffaflık,
    // yüksek kontrast, cam modu.
    //
    // Yüksek kontrast ile şeffaflığı azalt AYRI özelliklerdir: platformun
    // `highContrast` bayrağı şeffaflığı azaltmaz (eskiden vekil sayılıyordu).
    // Şeffaflığı yalnızca uygulama ayarı ya da platformun ayrı şeffaflık
    // bayrağı (iOS kanalı, A6) opak yapar.
    final rows =
        <
          ({
            VisualQuality q,
            bool appMotion,
            bool appTransp,
            bool appContrast,
            bool platAnim,
            bool platContrast,
            bool platTransp,
            bool motion,
            bool transp,
            bool contrast,
            GlassMode mode,
          })
        >[];
    void row(
      VisualQuality q, {
      bool appMotion = false,
      bool appTransp = false,
      bool appContrast = false,
      bool platAnim = false,
      bool platContrast = false,
      bool platTransp = false,
      required bool motion,
      required bool transp,
      required bool contrast,
      required GlassMode mode,
    }) => rows.add((
      q: q,
      appMotion: appMotion,
      appTransp: appTransp,
      appContrast: appContrast,
      platAnim: platAnim,
      platContrast: platContrast,
      platTransp: platTransp,
      motion: motion,
      transp: transp,
      contrast: contrast,
      mode: mode,
    ));
    // Hiçbir ayar yok.
    row(
      VisualQuality.high,
      motion: false,
      transp: false,
      contrast: false,
      mode: GlassMode.real,
    );
    row(
      VisualQuality.balanced,
      motion: false,
      transp: false,
      contrast: false,
      mode: GlassMode.imitation,
    );
    row(
      VisualQuality.batterySaver,
      motion: false,
      transp: false,
      contrast: false,
      mode: GlassMode.imitation,
    );
    // Hareketi azalt cam modunu değiştirmez.
    row(
      VisualQuality.high,
      appMotion: true,
      motion: true,
      transp: false,
      contrast: false,
      mode: GlassMode.real,
    );
    row(
      VisualQuality.high,
      platAnim: true,
      motion: true,
      transp: false,
      contrast: false,
      mode: GlassMode.real,
    );
    // Şeffaflığı azalt: uygulama ayarı ya da platformun ayrı bayrağı → opak.
    row(
      VisualQuality.high,
      appTransp: true,
      motion: false,
      transp: true,
      contrast: false,
      mode: GlassMode.opaque,
    );
    row(
      VisualQuality.high,
      platTransp: true,
      motion: false,
      transp: true,
      contrast: false,
      mode: GlassMode.opaque,
    );
    row(
      VisualQuality.balanced,
      appTransp: true,
      motion: false,
      transp: true,
      contrast: false,
      mode: GlassMode.opaque,
    );
    // Yüksek kontrast (platform ya da uygulama) şeffaflığı AZALTMAZ ve cam
    // modunu değiştirmez.
    row(
      VisualQuality.high,
      platContrast: true,
      motion: false,
      transp: false,
      contrast: true,
      mode: GlassMode.real,
    );
    row(
      VisualQuality.high,
      appContrast: true,
      motion: false,
      transp: false,
      contrast: true,
      mode: GlassMode.real,
    );
    row(
      VisualQuality.batterySaver,
      platContrast: true,
      motion: false,
      transp: false,
      contrast: true,
      mode: GlassMode.imitation,
    );
    // İkisi birden: birbirini etkilemez.
    row(
      VisualQuality.high,
      appContrast: true,
      appTransp: true,
      motion: false,
      transp: true,
      contrast: true,
      mode: GlassMode.opaque,
    );
    row(
      VisualQuality.batterySaver,
      appMotion: true,
      appTransp: true,
      platAnim: true,
      platContrast: true,
      motion: true,
      transp: true,
      contrast: true,
      mode: GlassMode.opaque,
    );
    for (final r in rows) {
      test(
        '${r.q.name} · uygulama(hareket ${r.appMotion}, şeffaflık '
        '${r.appTransp}, kontrast ${r.appContrast}) · platform(animasyon '
        '${r.platAnim}, kontrast ${r.platContrast}, şeffaflık ${r.platTransp})',
        () {
          final v = IyVisual.resolve(
            quality: r.q,
            appReduceMotion: r.appMotion,
            appReduceTransparency: r.appTransp,
            appHighContrast: r.appContrast,
            platformDisableAnimations: r.platAnim,
            platformHighContrast: r.platContrast,
            platformReduceTransparency: r.platTransp,
          );
          expect(v.reduceMotion, r.motion);
          expect(v.reduceTransparency, r.transp);
          expect(v.highContrast, r.contrast);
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
      expect(seen.highContrast, isFalse);
    });

    testWidgets('platformun hareketi azalt bayrağı okunur', (tester) async {
      await pumpIy(tester, probe, disableAnimations: true);
      expect(seen.reduceMotion, isTrue);
    });

    testWidgets('platformun yüksek kontrast bayrağı okunur ama şeffaflığı '
        'azaltmaz', (tester) async {
      await pumpIy(
        tester,
        probe,
        platformHighContrast: true,
        quality: VisualQuality.high,
      );
      expect(seen.highContrast, isTrue);
      expect(seen.reduceTransparency, isFalse);
      expect(seen.glassMode, GlassMode.real);
    });

    testWidgets('uygulamanın yüksek kontrast ayarı okunur', (tester) async {
      await pumpIy(tester, probe, highContrast: true);
      expect(seen.highContrast, isTrue);
      expect(seen.reduceTransparency, isFalse);
    });

    testWidgets('yüksek kontrast ayarı değişince alt ağaç yeniden kurulur', (
      tester,
    ) async {
      Widget app(bool on) => MaterialApp(
        home: IyVisualSettings(highContrast: on, child: probe),
      );
      await tester.pumpWidget(app(false));
      expect(seen.highContrast, isFalse);
      await tester.pumpWidget(app(true));
      expect(seen.highContrast, isTrue);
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
