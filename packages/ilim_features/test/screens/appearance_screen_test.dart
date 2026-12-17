import 'dart:ui' show SemanticsAction, SemanticsFlag;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

/// Profil > Görünüm: tema (profil) ve görsel kalite (cihaz); kalıcılık (K15).
void main() {
  Future<Harness> open(
    WidgetTester tester, {
    FakeProfiles? profiles,
    FakeDeviceSettings? deviceSettings,
    Profile? profile,
    bool reduceMotion = true,
    bool reduceTransparency = false,
    double textScale = 1,
    IyPalette palette = IyPalette.camNight,
    bool appTheme = false,
  }) => pumpApp(
    tester,
    profile: profile ?? sampleProfile(),
    profiles: profiles,
    deviceSettings: deviceSettings,
    initialLocation: appearancePath,
    reduceMotion: reduceMotion,
    reduceTransparency: reduceTransparency,
    textScale: textScale,
    palette: palette,
    appTheme: appTheme,
  );

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pump();
    await tester.tap(find.byKey(key));
    await tester.pump();
    await tester.pump();
  }

  bool selected(WidgetTester tester, Key key) =>
      tester.widget<IyPressable>(find.byKey(key)).selected ?? false;

  IyVisual visual(WidgetTester tester) =>
      IyVisualSettings.of(tester.element(find.byType(AppearanceScreen)));

  BuildContext screen(WidgetTester tester) =>
      tester.element(find.byType(AppearanceScreen));

  double textScale(WidgetTester tester) =>
      MediaQuery.textScalerOf(screen(tester)).scale(1);

  double previewScale(WidgetTester tester) => MediaQuery.textScalerOf(
    tester.element(find.byKey(appearanceTextPreviewKey)),
  ).scale(1);

  double sliderValue(WidgetTester tester) =>
      tester.widget<IySlider>(find.byKey(appearanceTextScaleKey)).value;

  Finder switchOf(Key key) =>
      find.descendant(of: find.byKey(key), matching: find.byType(IySwitch));

  Future<void> toggle(WidgetTester tester, Key key) async {
    await tester.ensureVisible(switchOf(key));
    await tester.pump();
    await tester.tap(switchOf(key));
    await tester.pump();
    await tester.pump();
  }

  // Hareketi azalt kapalıyken zemin döngüsü olmasın diye Pil dostu.
  FakeDeviceSettings still() =>
      FakeDeviceSettings()..preference = VisualQualityPreference.batterySaver;

  testWidgets('segmentli tema ve kalite; yalnızca seçilinin açıklaması', (
    tester,
  ) async {
    await open(tester);
    // "Otomatik" hem temada hem kalitede vardır.
    expect(find.text('Otomatik'), findsNWidgets(2));
    for (final text in [
      'Şu an: Cam',
      'Oyun',
      'Cam',
      'Modern',
      'Yüksek',
      'Dengeli',
      'Pil dostu',
      'Bu cihazın performansına göre seçilir. Şu an: Dengeli.',
      'Yalnızca bu profil için.',
      'Bu cihazdaki bütün profiller için.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // Seçili olmayanların açıklaması gösterilmez.
    for (final text in [
      'Renkli, oyunlu görünüm.',
      'En iyi görüntü; güçlü cihazlar içindir. Takılma olursa Otomatik’i seç.',
      'Cam temasında bulanıklık yok, yarı saydam cam; hareketli zemin.',
      'Bulanıklık yok, sabit zemin; döngüsel hareketler durur.',
    ]) {
      expect(find.text(text), findsNothing, reason: text);
    }
    expect(selected(tester, appearanceThemeKey(ThemeChoice.auto)), isTrue);
    expect(selected(tester, appearanceThemeKey(ThemeChoice.oyun)), isFalse);
    // Kayıt yoksa Otomatik seçilidir ve ilk seçenektir.
    expect(
      selected(tester, appearanceQualityKey(VisualQualityPreference.auto)),
      isTrue,
    );
    expect(
      tester
          .getTopLeft(
            find.byKey(appearanceQualityKey(VisualQualityPreference.auto)),
          )
          .dx,
      lessThan(
        tester
            .getTopLeft(
              find.byKey(appearanceQualityKey(VisualQualityPreference.high)),
            )
            .dx,
      ),
    );
    // 390 × 844, ×1.0: segmentler tek sırada.
    for (final key in [
      appearanceThemeSegmentsKey,
      appearanceCamSegmentsKey,
      appearanceQualitySegmentsKey,
    ]) {
      expect(
        find.descendant(of: find.byKey(key), matching: find.byType(Wrap)),
        findsNothing,
        reason: '$key',
      );
    }
  });

  testWidgets('seçim değişince açıklama da değişir', (tester) async {
    final device = FakeDeviceSettings()
      ..preference = VisualQualityPreference.batterySaver;
    await open(tester, deviceSettings: device);
    await tapKey(tester, appearanceQualityKey(VisualQualityPreference.high));
    expect(
      find.text(
        'En iyi görüntü; güçlü cihazlar içindir. Takılma olursa Otomatik’i seç.',
      ),
      findsOneWidget,
    );
    await tapKey(tester, appearanceQualityKey(VisualQualityPreference.auto));
    expect(
      find.text('Bu cihazın performansına göre seçilir. Şu an: Dengeli.'),
      findsOneWidget,
    );
    await tapKey(tester, appearanceQualityKey(VisualQualityPreference.high));
    await tapKey(tester, appearanceThemeKey(ThemeChoice.oyun));
    await settle(tester);
    expect(find.text('Renkli, oyunlu görünüm.'), findsOneWidget);
    expect(find.textContaining('Şu an:'), findsNothing);
  });

  testWidgets('390 × 844, ×1.0: bütün ayarlar en çok 1,5 ekranda', (
    tester,
  ) async {
    await open(tester);
    final content = tester.getSize(
      find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Column),
          )
          .first,
    );
    expect(content.height, lessThanOrEqualTo(844 * 1.5));
  });

  // Teşhis (kullanıcı bildirimi: "Yüksek ile Dengeli neredeyse aynı"):
  // kalite köke ulaşır. Kullanıcı kararı 2026-12-15 (Yüksek = azami kalite):
  // bütçe yoktur, her üst düzey cam yüzey gerçek bulanıklık alır; iç içe
  // cam ikinci bulanıklık çizmez. Dengeli'de hiç bulanıklık yoktur.
  group('kalite teşhisi', () {
    Finder blurs() => find.descendant(
      of: find.byType(AppearanceScreen),
      matching: find.byType(BackdropFilter),
    );

    /// Gerçek bulanıklıkların sahibi olan yüzeyler. Bulanıklık başka bir
    /// bulanıklığın ya da yüzeyin içinde olamaz (iç içe cam bulanmaz);
    /// [IySurface] dışındaki camlar (başlat küresi, şık…) sahipsiz sayılır.
    List<IySurface> blurOwners(WidgetTester tester) {
      // Bulanıklık camın arka katmanıdır (içeriğin kardeşi); sahibi en yakın
      // cam bileşenidir (IyGlassPane ya da IyBackdropBlur).
      Element? glassOf(Element filter) {
        Element? owner;
        filter.visitAncestorElements((a) {
          if (a.widget is! IyGlassPane && a.widget is! IyBackdropBlur) {
            return true;
          }
          owner = a;
          return false;
        });
        return owner;
      }

      final filters = find.byType(BackdropFilter).evaluate().toList();
      final glasses = {for (final f in filters) ?glassOf(f)};
      return [
        for (final element in filters)
          ...() {
            final surfaces = <IySurface>[];
            final own = glassOf(element);
            var insideBlurred = 0;
            element.visitAncestorElements((ancestor) {
              final widget = ancestor.widget;
              if (widget is IySurface) surfaces.add(widget);
              if (ancestor != own && glasses.contains(ancestor)) {
                insideBlurred++;
              }
              return true;
            });
            expect(
              insideBlurred,
              0,
              reason: 'bulanıklık içinde bulanıklık yok',
            );
            expect(
              surfaces.length,
              lessThanOrEqualTo(1),
              reason: 'iç içe cam bulanmaz',
            );
            return surfaces;
          }(),
      ];
    }

    /// Ekrandaki üst düzey cam yüzeyler (başka bir yüzeyin içinde olmayan).
    List<IySurface> topLevel(WidgetTester tester) => [
      for (final element in find.byType(IySurface).evaluate())
        if (find
            .ancestor(
              of: find.byWidget(element.widget),
              matching: find.byType(IySurface),
            )
            .evaluate()
            .isEmpty)
          element.widget as IySurface,
    ];

    /// Her üst düzey yüzey tam bir gerçek bulanıklığın sahibidir.
    void expectEveryTopLevelBlurred(WidgetTester tester) {
      final owners = blurOwners(tester);
      final tops = topLevel(tester);
      expect(tops.length, greaterThan(2), reason: 'eski bütçe 2 idi');
      expect(owners.toSet(), tops.toSet());
    }

    IySurface cardOf(WidgetTester tester, Key key) => tester.widget<IySurface>(
      find.ancestor(of: find.byKey(key), matching: find.byType(IySurface)).last,
    );

    testWidgets('Cam · Yüksek · Görünüm: Tema ve Cam görünümü kartları', (
      tester,
    ) async {
      final device = FakeDeviceSettings()
        ..preference = VisualQualityPreference.high;
      await open(tester, deviceSettings: device);
      expect(visual(tester).quality, VisualQuality.high);
      expect(visual(tester).glassMode, GlassMode.real);
      expectEveryTopLevelBlurred(tester);
      final owners = blurOwners(tester);
      for (final key in [
        appearanceThemeSegmentsKey,
        appearanceCamSegmentsKey,
        appearanceQualitySegmentsKey,
        appearanceReduceMotionKey,
        appearanceTextScaleKey,
      ]) {
        expect(owners, contains(cardOf(tester, key)), reason: '$key');
      }
    });

    for (final (name, location, screen) in [
      ('ana ekran', homePath, HomeScreen),
      ('Yarışma ayarları', settingsPath, QuizSettingsScreen),
    ]) {
      testWidgets('Cam · Yüksek · $name: her üst düzey cam', (tester) async {
        final device = FakeDeviceSettings()
          ..preference = VisualQualityPreference.high;
        await pumpApp(
          tester,
          profile: sampleProfile(),
          deviceSettings: device,
          initialLocation: location,
          palette: IyPalette.camNight,
        );
        expect(find.byType(screen), findsOneWidget);
        expectEveryTopLevelBlurred(tester);
      });
    }

    testWidgets('Cam · Dengeli ve Pil dostu: bulanıklık yok', (tester) async {
      final device = FakeDeviceSettings();
      await open(tester, deviceSettings: device);
      expect(visual(tester).glassMode, GlassMode.imitation);
      expect(blurs(), findsNothing);
      await tapKey(
        tester,
        appearanceQualityKey(VisualQualityPreference.batterySaver),
      );
      expect(blurs(), findsNothing);
      // Yüksek'e geçince bulanıklık hemen gelir.
      await tapKey(tester, appearanceQualityKey(VisualQualityPreference.high));
      expectEveryTopLevelBlurred(tester);
    });

    testWidgets('Oyun ve Modern: kalite camı etkilemez (cam yok)', (
      tester,
    ) async {
      for (final palette in [IyPalette.oyun, IyPalette.modern]) {
        final device = FakeDeviceSettings()
          ..preference = VisualQualityPreference.high;
        await open(tester, deviceSettings: device, palette: palette);
        expect(blurs(), findsNothing, reason: palette.name);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  testWidgets(
    'tema seçimi profile yazılır ve uygulamanın temasını değiştirir',
    (tester) async {
      final app = await open(tester);
      expect(app.container.read(appThemeProvider), AppTheme.cam);

      await tapKey(tester, appearanceThemeKey(ThemeChoice.modern));
      expect((await app.profiles.byId(1))!.themeChoice, ThemeChoice.modern);
      expect(app.container.read(appThemeProvider), AppTheme.modern);
      expect(selected(tester, appearanceThemeKey(ThemeChoice.modern)), isTrue);

      await tapKey(tester, appearanceThemeKey(ThemeChoice.oyun));
      expect(app.container.read(appThemeProvider), AppTheme.oyun);

      await tapKey(tester, appearanceThemeKey(ThemeChoice.auto));
      expect((await app.profiles.byId(1))!.themeChoice, ThemeChoice.auto);
      expect(app.container.read(appThemeProvider), AppTheme.cam);
    },
  );

  testWidgets('tema profil başınadır: başka profil etkilenmez', (tester) async {
    final other = sampleProfile(id: 2, age: 38, name: 'Nar');
    final profiles = FakeProfiles(profiles: [sampleProfile(), other]);
    final app = await open(tester, profiles: profiles);
    await tapKey(tester, appearanceThemeKey(ThemeChoice.oyun));

    expect((await profiles.byId(2))!.themeChoice, ThemeChoice.auto);
    await app.container
        .read(activeProfileProvider.notifier)
        .select(
          2,
          gate: const ParentGatePassed.forTesting(
            ParentGateAction.switchProfile,
          ),
        );
    await tester.pump();
    expect(app.container.read(appThemeProvider), AppTheme.modern);
  });

  testWidgets('üç kalite düzeyinin görsel ayara etkisi', (tester) async {
    // Hareketi azalt kapalı: zemin döngüleri yalnızca kaliteye bağlı. Pil
    // dostuyla açılır ki kurulum beklemesi döngüye takılmasın.
    final device = FakeDeviceSettings()
      ..preference = VisualQualityPreference.batterySaver;
    final app = await open(tester, reduceMotion: false, deviceSettings: device);
    expect(visual(tester).animateBackground, isFalse);

    await tapKey(tester, appearanceQualityKey(VisualQualityPreference.high));
    expect(app.deviceSettings.preference, VisualQualityPreference.high);
    expect(visual(tester).quality, VisualQuality.high);
    expect(visual(tester).glassMode, GlassMode.real);
    expect(visual(tester).animateBackground, isTrue);

    await tapKey(
      tester,
      appearanceQualityKey(VisualQualityPreference.balanced),
    );
    expect(visual(tester).glassMode, GlassMode.imitation);
    expect(visual(tester).animateBackground, isTrue);

    await tapKey(
      tester,
      appearanceQualityKey(VisualQualityPreference.batterySaver),
    );
    expect(app.deviceSettings.preference, VisualQualityPreference.batterySaver);
    expect(visual(tester).glassMode, GlassMode.imitation);
    expect(visual(tester).animateBackground, isFalse);
    expect(
      selected(
        tester,
        appearanceQualityKey(VisualQualityPreference.batterySaver),
      ),
      isTrue,
    );
    // Pil dostu: döngüsel animasyon kalmaz.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('Görünüm yeniden açılışta korunur (K15)', (tester) async {
    final profiles = FakeProfiles(profiles: [sampleProfile()]);
    final device = FakeDeviceSettings();
    await open(tester, profiles: profiles, deviceSettings: device);
    await tapKey(tester, appearanceThemeKey(ThemeChoice.modern));
    await tapKey(
      tester,
      appearanceQualityKey(VisualQualityPreference.batterySaver),
    );

    // Yeni kök: aynı depolar, kayıtlı profil.
    await tester.pumpWidget(const SizedBox());
    final app = await open(
      tester,
      profiles: profiles,
      deviceSettings: device,
      profile: await profiles.lastUsed(),
    );

    expect(app.container.read(appThemeProvider), AppTheme.modern);
    expect(selected(tester, appearanceThemeKey(ThemeChoice.modern)), isTrue);
    expect(
      selected(
        tester,
        appearanceQualityKey(VisualQualityPreference.batterySaver),
      ),
      isTrue,
    );
    expect(visual(tester).quality, VisualQuality.batterySaver);
  });

  group('Cam görünümü', () {
    testWidgets('yalnızca etkin tema Cam iken görünür', (tester) async {
      final app = await open(tester);
      expect(find.byKey(appearanceCamKey(CamAppearance.system)), findsOne);
      expect(find.text('Şu an: Gece'), findsOneWidget);
      expect(selected(tester, appearanceCamKey(CamAppearance.system)), isTrue);

      await tapKey(tester, appearanceThemeKey(ThemeChoice.modern));
      expect(app.container.read(appThemeProvider), AppTheme.modern);
      expect(find.byKey(appearanceCamKey(CamAppearance.system)), findsNothing);
    });

    testWidgets('Gece / Gündüz / Cihaza uy paleti değiştirir; tercih '
        'kaydedilir', (tester) async {
      final app = await open(tester, appTheme: true);
      IyPalette palette() => IyTheme.of(screen(tester)).palette;
      expect(palette(), IyPalette.camNight);

      await tapKey(tester, appearanceCamKey(CamAppearance.day));
      // Tema değişimi MaterialApp'te kısa bir geçişle olur.
      await settle(tester);
      expect(palette(), IyPalette.camDay);
      expect(visual(tester).camBrightness, Brightness.light);
      expect(
        (await app.profiles.byId(1))!.appearance.camAppearance,
        CamAppearance.day,
      );

      // "Şu an" notu yalnızca Cihaza uy seçiliyken.
      expect(find.text('Şu an: Gece'), findsNothing);
      expect(find.text('Şu an: Gündüz'), findsNothing);

      await tapKey(tester, appearanceCamKey(CamAppearance.night));
      await settle(tester);
      expect(palette(), IyPalette.camNight);
      expect(visual(tester).camBrightness, Brightness.dark);

      // Cihaza uy: platform gündüze geçince Cam da geçer.
      await tapKey(tester, appearanceCamKey(CamAppearance.system));
      app.container
          .read(platformBrightnessProvider.notifier)
          .update(Brightness.light);
      await settle(tester);
      expect(palette(), IyPalette.camDay);
      expect(find.text('Şu an: Gündüz'), findsOneWidget);
    });
  });

  group('yazı boyutu', () {
    Finder slider() => find.byKey(appearanceTextScaleKey);

    Future<Rect> sliderRect(WidgetTester tester) async {
      await tester.ensureVisible(slider());
      await tester.pump();
      return tester.getRect(slider());
    }

    testWidgets('kaydırıcı, değer, not ve önizleme', (tester) async {
      await open(tester);
      for (final text in [
        'Yazı boyutu',
        '%100',
        'Cihazının yazı boyutu daha büyükse o kullanılır.',
        'Örnek metin',
        'Yarışman bu boyutta görünür.',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      final control = tester.widget<IySlider>(slider());
      expect(control.min, 1.0);
      expect(control.max, 2.0);
      expect(control.step, 0.1);
      expect(control.value, 1.0);
      expect(textScale(tester), 1.0);
    });

    testWidgets('sürüklerken önizleme anında değişir; kayıt yalnızca '
        'sürükleme bitince', (tester) async {
      final app = await open(tester);
      final before = app.profiles.updates.length;
      final rect = await sliderRect(tester);
      final gesture = await tester.startGesture(rect.centerLeft);
      final seen = <double>{};
      for (var i = 1; i <= 6; i++) {
        await gesture.moveTo(rect.centerLeft + Offset(rect.width * i / 10, 0));
        await tester.pump();
        final value = sliderValue(tester);
        seen.add(value);
        expect(previewScale(tester), closeTo(value, 1e-9));
        expect(
          find.text('%${(value * 100).round()}'),
          findsOneWidget,
          reason: '$value',
        );
        // Kök ve depo sürükleme sürerken değişmez.
        expect(textScale(tester), 1.0);
        expect(app.profiles.updates.length, before);
      }
      expect(seen.length, greaterThan(2), reason: 'adım adım değişir');
      final dropped = sliderValue(tester);
      expect(dropped, greaterThan(1.0));

      await gesture.up();
      await tester.pump();
      await tester.pump();
      expect(app.profiles.updates.length, before + 1);
      expect(
        (await app.profiles.byId(1))!.appearance.textScale,
        closeTo(dropped, 1e-9),
      );
      expect(textScale(tester), closeTo(dropped, 1e-9));
      expect(previewScale(tester), closeTo(dropped, 1e-9));
      expect(sliderValue(tester), closeTo(dropped, 1e-9));
    });

    testWidgets('değerler 0,1 adımdadır ve 2.0 ile sınırlıdır', (tester) async {
      final app = await open(tester);
      final rect = await sliderRect(tester);
      await tester.dragFrom(rect.centerLeft, Offset(rect.width * 2, 0));
      await tester.pump();
      await tester.pump();
      expect((await app.profiles.byId(1))!.appearance.textScale, 2.0);
      expect(textScale(tester), 2.0);
      expect(find.text('%200'), findsOneWidget);

      final again = await sliderRect(tester);
      await tester.tapAt(again.center);
      await tester.pump();
      await tester.pump();
      final value = (await app.profiles.byId(1))!.appearance.textScale;
      expect((value * 10).roundToDouble() / 10, value);
      expect(value, inInclusiveRange(1.0, 2.0));
    });

    testWidgets('ekran okuyucu: değer yüzde okunur, artır/azalt kaydeder', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await open(tester);
      await sliderRect(tester);
      final node = find.semantics.byFlag(SemanticsFlag.isSlider);
      expect(
        tester.getSemantics(slider()),
        matchesSemantics(
          isSlider: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          label: 'Yazı boyutu',
          value: 'yüzde 100',
          increasedValue: 'yüzde 110',
          // En küçük değerde azaltma eylemi yoktur.
          hasIncreaseAction: true,
        ),
      );
      tester.semantics.performAction(node, SemanticsAction.increase);
      await tester.pump();
      await tester.pump();
      expect((await app.profiles.byId(1))!.appearance.textScale, 1.1);
      expect(textScale(tester), closeTo(1.1, 1e-9));
      tester.semantics.performAction(node, SemanticsAction.increase);
      await tester.pump();
      await tester.pump();
      tester.semantics.performAction(node, SemanticsAction.decrease);
      await tester.pump();
      await tester.pump();
      expect((await app.profiles.byId(1))!.appearance.textScale, 1.1);
      semantics.dispose();
    });

    for (final (platform, preferred, expected) in [
      (1.5, 1.0, 1.5),
      (1.5, 1.3, 1.5),
      (1.5, 1.6, 1.6),
      (1.2, 2.0, 2.0),
      (2.5, 1.0, 2.0),
      (1.0, 1.7, 1.7),
    ]) {
      testWidgets('cihaz ×$platform + seçim ×$preferred → ×$expected', (
        tester,
      ) async {
        await open(
          tester,
          textScale: platform,
          profile: sampleProfile().copyWith(
            appearance: AppearancePrefs(textScale: preferred),
          ),
        );
        expect(textScale(tester), closeTo(expected, 1e-9));
        expect(previewScale(tester), closeTo(expected, 1e-9));
        expect(sliderValue(tester), preferred);
        final percent = (expected * 100).round();
        final deviceNote = 'Cihaz ayarı daha büyük: %$percent kullanılıyor.';
        expect(
          find.text(deviceNote),
          platform > preferred ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('cihaz büyükken sürükleme önizlemeyi cihazın altına '
        'indirmez', (tester) async {
      await open(tester, textScale: 1.5);
      final rect = await sliderRect(tester);
      final gesture = await tester.startGesture(rect.centerLeft);
      await gesture.moveTo(rect.centerLeft + Offset(rect.width * 0.1, 0));
      await tester.pump();
      expect(sliderValue(tester), lessThan(1.5));
      expect(previewScale(tester), closeTo(1.5, 1e-9));
      await gesture.up();
      await tester.pump();
    });
  });

  group('hareketi azalt', () {
    testWidgets('cihazda kapalıyken uygulamadan açılır ve kapanır', (
      tester,
    ) async {
      final app = await open(
        tester,
        reduceMotion: false,
        deviceSettings: still(),
      );
      IySwitch control() =>
          tester.widget<IySwitch>(switchOf(appearanceReduceMotionKey));
      expect(control().value, isFalse);
      expect(control().onChanged, isNotNull);
      expect(find.text('Cihaz ayarı açık'), findsNothing);
      expect(visual(tester).reduceMotion, isFalse);
      expect(MediaQuery.disableAnimationsOf(screen(tester)), isFalse);

      await toggle(tester, appearanceReduceMotionKey);
      expect(control().value, isTrue);
      expect(visual(tester).reduceMotion, isTrue);
      expect(MediaQuery.disableAnimationsOf(screen(tester)), isTrue);
      expect((await app.profiles.byId(1))!.appearance.reduceMotion, isTrue);

      await toggle(tester, appearanceReduceMotionKey);
      expect(visual(tester).reduceMotion, isFalse);
      expect((await app.profiles.byId(1))!.appearance.reduceMotion, isFalse);
    });

    testWidgets('hareketi azalt açıkken yüksek kalitede de zemin döngüsü yok', (
      tester,
    ) async {
      final device = FakeDeviceSettings()
        ..preference = VisualQualityPreference.high;
      await open(
        tester,
        reduceMotion: false,
        deviceSettings: device,
        profile: sampleProfile().copyWith(
          appearance: const AppearancePrefs(reduceMotion: true),
        ),
      );
      expect(visual(tester).animateBackground, isFalse);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('cihazda açıksa açık kalır, kapatılamaz; neden okunur', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await open(tester);
      IySwitch control() =>
          tester.widget<IySwitch>(switchOf(appearanceReduceMotionKey));
      expect(control().value, isTrue);
      expect(control().onChanged, isNull);
      expect(find.text('Cihaz ayarı açık'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Hareketi azalt. Cihaz ayarı açık olduğu için burada '
          'kapatılamaz.',
        ),
        findsOneWidget,
      );

      await toggle(tester, appearanceReduceMotionKey);
      expect(control().value, isTrue);
      expect(visual(tester).reduceMotion, isTrue);
      expect((await app.profiles.byId(1))!.appearance.reduceMotion, isFalse);
      semantics.dispose();
    });
  });

  group('şeffaflığı azalt', () {
    testWidgets('uygulamadan açılınca cam yüzeyler opak olur', (tester) async {
      final app = await open(tester);
      IySwitch control() =>
          tester.widget<IySwitch>(switchOf(appearanceReduceTransparencyKey));
      expect(control().value, isFalse);
      expect(visual(tester).glassMode, GlassMode.imitation);

      await toggle(tester, appearanceReduceTransparencyKey);
      expect(control().value, isTrue);
      expect(visual(tester).reduceTransparency, isTrue);
      expect(visual(tester).glassMode, GlassMode.opaque);
      expect(
        (await app.profiles.byId(1))!.appearance.reduceTransparency,
        isTrue,
      );

      await toggle(tester, appearanceReduceTransparencyKey);
      expect(visual(tester).glassMode, GlassMode.imitation);
    });

    testWidgets('cihazda şeffaflığı azalt açıksa kapatılamaz', (tester) async {
      final app = await open(tester, reduceTransparency: true);
      IySwitch control() =>
          tester.widget<IySwitch>(switchOf(appearanceReduceTransparencyKey));
      expect(control().value, isTrue);
      expect(control().onChanged, isNull);
      expect(visual(tester).glassMode, GlassMode.opaque);
      await toggle(tester, appearanceReduceTransparencyKey);
      expect(visual(tester).glassMode, GlassMode.opaque);
      expect(
        (await app.profiles.byId(1))!.appearance.reduceTransparency,
        isFalse,
      );
    });
  });

  group('yüksek kontrast', () {
    IySwitch control(WidgetTester tester) =>
        tester.widget<IySwitch>(switchOf(appearanceHighContrastKey));

    bool themeHighContrast(WidgetTester tester) =>
        IyTheme.of(screen(tester)).highContrast;

    testWidgets('satır, açıklama ve varsayılan: kapalı, kilitsiz', (
      tester,
    ) async {
      await open(tester);
      await tester.ensureVisible(find.byKey(appearanceHighContrastKey));
      await tester.pump();
      expect(find.text('Yüksek kontrast'), findsOneWidget);
      expect(
        find.text(
          'Belirgin kenarlar, koyu renkler; süs desenleri kapanır. '
          'Şeffaflığı azaltmadan bağımsız çalışır.',
        ),
        findsOneWidget,
      );
      expect(control(tester).value, isFalse);
      expect(control(tester).onChanged, isNotNull);
      expect(find.text('Cihaz ayarı açık'), findsOneWidget, reason: 'hareket');
      expect(themeHighContrast(tester), isFalse);
    });

    testWidgets('uygulamadan açılır ve kapanır; profile yazılır', (
      tester,
    ) async {
      final app = await open(tester);
      await toggle(tester, appearanceHighContrastKey);
      expect(control(tester).value, isTrue);
      expect(visual(tester).highContrast, isTrue);
      expect(themeHighContrast(tester), isTrue);
      expect((await app.profiles.byId(1))!.appearance.highContrast, isTrue);

      await toggle(tester, appearanceHighContrastKey);
      expect(control(tester).value, isFalse);
      expect(themeHighContrast(tester), isFalse);
      expect((await app.profiles.byId(1))!.appearance.highContrast, isFalse);
    });

    testWidgets('şeffaflığı azaltmaktan ayrıdır: ikisi birbirini açmaz', (
      tester,
    ) async {
      final app = await open(tester);
      await toggle(tester, appearanceHighContrastKey);
      var prefs = (await app.profiles.byId(1))!.appearance;
      expect(prefs.highContrast, isTrue);
      expect(prefs.reduceTransparency, isFalse);
      expect(visual(tester).reduceTransparency, isFalse);
      expect(visual(tester).glassMode, isNot(GlassMode.opaque));
      expect(
        tester
            .widget<IySwitch>(switchOf(appearanceReduceTransparencyKey))
            .value,
        isFalse,
      );

      await toggle(tester, appearanceHighContrastKey);
      await toggle(tester, appearanceReduceTransparencyKey);
      prefs = (await app.profiles.byId(1))!.appearance;
      expect(prefs.reduceTransparency, isTrue);
      expect(prefs.highContrast, isFalse);
      expect(visual(tester).highContrast, isFalse);
      expect(themeHighContrast(tester), isFalse);
    });

    testWidgets('cihazda açıksa açık kalır, kapatılamaz; neden okunur', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await pumpApp(
        tester,
        profile: sampleProfile(),
        initialLocation: appearancePath,
        highContrast: true,
        reduceMotion: false,
        deviceSettings: still(),
      );
      await tester.ensureVisible(find.byKey(appearanceHighContrastKey));
      await tester.pump();
      expect(control(tester).value, isTrue);
      expect(control(tester).onChanged, isNull);
      expect(find.text('Cihaz ayarı açık'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Yüksek kontrast. Cihaz ayarı açık olduğu için burada '
          'kapatılamaz.',
        ),
        findsOneWidget,
      );
      expect(themeHighContrast(tester), isTrue);
      // Şeffaflığı azalt cihazda kapalı: kilitli değil, kapalı.
      expect(
        tester
            .widget<IySwitch>(switchOf(appearanceReduceTransparencyKey))
            .value,
        isFalse,
      );

      await toggle(tester, appearanceHighContrastKey);
      expect(control(tester).value, isTrue);
      expect(themeHighContrast(tester), isTrue);
      expect((await app.profiles.byId(1))!.appearance.highContrast, isFalse);
      semantics.dispose();
    });

    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: açılınca aynı paletin yüksek kontrastı', (
        tester,
      ) async {
        await open(
          tester,
          palette: palette,
          profile: sampleProfile(age: ageForPalette(palette)),
        );
        await toggle(tester, appearanceHighContrastKey);
        expect(IyTheme.of(screen(tester)).palette, palette);
        expect(themeHighContrast(tester), isTrue);
      });
    }

    testWidgets('profil başınadır ve yeniden açılışta korunur', (tester) async {
      final other = sampleProfile(id: 2, age: 25, name: 'Nar');
      final profiles = FakeProfiles(profiles: [sampleProfile(), other]);
      await open(tester, profiles: profiles);
      await toggle(tester, appearanceHighContrastKey);
      expect((await profiles.byId(2))!.appearance.highContrast, isFalse);

      await tester.pumpWidget(const SizedBox());
      await open(tester, profiles: profiles, profile: await profiles.byId(1));
      expect(control(tester).value, isTrue);
      expect(themeHighContrast(tester), isTrue);
    });
  });

  testWidgets('görünüm tercihleri profil başınadır ve yeniden açılışta '
      'korunur', (tester) async {
    final other = sampleProfile(id: 2, age: 25, name: 'Nar');
    final profiles = FakeProfiles(profiles: [sampleProfile(), other]);
    await open(
      tester,
      profiles: profiles,
      reduceMotion: false,
      deviceSettings: still(),
    );
    // Kaydırıcıyı ×1.6'ya getir (altı artırma adımı, ekran okuyucuyla).
    final semantics = tester.ensureSemantics();
    await tester.ensureVisible(find.byKey(appearanceTextScaleKey));
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      tester.semantics.performAction(
        find.semantics.byFlag(SemanticsFlag.isSlider),
        SemanticsAction.increase,
      );
      await tester.pump();
      await tester.pump();
    }
    semantics.dispose();
    await tapKey(tester, appearanceCamKey(CamAppearance.day));
    await toggle(tester, appearanceReduceMotionKey);
    await toggle(tester, appearanceReduceTransparencyKey);
    const expected = AppearancePrefs(
      camAppearance: CamAppearance.day,
      textScale: 1.6,
      reduceMotion: true,
      reduceTransparency: true,
    );
    expect((await profiles.byId(1))!.appearance, expected);
    expect((await profiles.byId(2))!.appearance, const AppearancePrefs());

    // Yeni kök: aynı depo, kayıtlı profil.
    await tester.pumpWidget(const SizedBox());
    final app = await open(
      tester,
      profiles: profiles,
      reduceMotion: false,
      deviceSettings: still(),
      profile: await profiles.byId(1),
    );
    expect(textScale(tester), 1.6);
    expect(visual(tester).reduceMotion, isTrue);
    expect(visual(tester).glassMode, GlassMode.opaque);
    expect(visual(tester).camBrightness, Brightness.light);
    expect(sliderValue(tester), 1.6);

    // Öteki profile geçince onun (varsayılan) tercihleri uygulanır.
    await app.container
        .read(activeProfileProvider.notifier)
        .select(
          2,
          gate: const ParentGatePassed.forTesting(
            ParentGateAction.switchProfile,
          ),
        );
    await tester.pump();
    await tester.pump();
    expect(textScale(tester), 1.0);
    expect(visual(tester).reduceMotion, isFalse);
    expect(visual(tester).glassMode, GlassMode.imitation);
  });

  testWidgets('profil silinince görünüm tercihleri de silinir', (tester) async {
    final profiles = FakeProfiles(
      profiles: [
        sampleProfile().copyWith(
          appearance: const AppearancePrefs(textScale: 2),
        ),
        sampleProfile(id: 2, name: 'Nar'),
      ],
    );
    final app = await open(
      tester,
      profiles: profiles,
      profile: await profiles.byId(1),
    );
    expect(textScale(tester), 2.0);
    await app.container.read(activeProfileProvider.notifier).delete(1);
    await tester.pump();
    await tester.pump();
    expect(await profiles.byId(1), isNull);
    expect(
      app.container.read(appearancePrefsProvider),
      const AppearancePrefs(),
    );
  });
}
