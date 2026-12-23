import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_module.dart';
import 'support.dart';

void main() {
  testWidgets('ilk açılış Türkçe profil oluşturmayla açılır', (tester) async {
    reduceMotion(tester);
    await bootstrap(
      modules: const [],
      data: factoryFor(memoryEnvironment()),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProfileCreateScreen), findsOneWidget);
    expect(find.text('İlim Yolu'), findsOneWidget);
    final context = tester.element(find.byType(ProfileCreateScreen));
    expect(Localizations.localeOf(context), const Locale('tr'));
    expect(find.text('Geliştirme paketi'), findsNothing);
  });

  testWidgets('profil oluşturulur; yeniden açılışta son profil doğrudan '
      'ana ekranı açar (K2)', (tester) async {
    reduceMotion(tester);
    final environment = memoryEnvironment();
    await bootstrap(
      modules: const [],
      data: factoryFor(environment),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
    await tester.enterText(find.byKey(profileAgeFieldKey), '9');
    await tester.pump();
    await tester.tap(find.byKey(profileStartKey));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    // 9 yaş: Oyun teması.
    final home = tester.element(find.byType(HomeScreen));
    expect(IyTheme.of(home).palette, IyPalette.oyun);

    // Uygulama kapatılıp açılır: aynı veritabanı, yeni kök.
    await tester.pumpWidget(const SizedBox());
    await bootstrap(
      modules: const [],
      data: factoryFor(environment),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProfileCreateScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Kukla'), findsOneWidget);
  });

  testWidgets('bootstrap ile verilen modülün rotası açılır', (tester) async {
    reduceMotion(tester);
    final environment = memoryEnvironment();
    await environment.profiles.create(name: 'Kukla', age: 30, avatarId: 'dede');
    await bootstrap(
      modules: [FakeModule()],
      data: factoryFor(environment),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();

    GoRouter.of(tester.element(find.byType(HomeScreen))).go('/deneme');
    await tester.pumpAndSettle();

    expect(find.text('sahte-ekran'), findsOneWidget);
  });

  testWidgets('kök, profilin görünüm tercihlerini veritabanından uygular', (
    tester,
  ) async {
    reduceMotion(tester);
    final environment = memoryEnvironment();
    final profile = await environment.profiles.create(
      name: 'Kukla',
      age: 20,
      avatarId: 'dede',
    );
    await environment.profiles.update(
      profile.copyWith(
        appearance: const AppearancePrefs(
          camAppearance: CamAppearance.day,
          textScale: 1.6,
          reduceTransparency: true,
        ),
      ),
    );
    await bootstrap(
      modules: const [],
      data: factoryFor(environment),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();

    final home = tester.element(find.byType(HomeScreen));
    expect(MediaQuery.textScalerOf(home).scale(1), 1.6);
    expect(IyTheme.of(home).palette, IyPalette.camDay);
    final visual = IyVisualSettings.of(home);
    expect(visual.camBrightness, Brightness.light);
    expect(visual.glassMode, GlassMode.opaque);
  });

  testWidgets('kök, cihazın görsel kalite ayarını uygular', (tester) async {
    reduceMotion(tester);
    final environment = memoryEnvironment();
    await environment.deviceSettings.saveVisualQualityPreference(
      VisualQualityPreference.batterySaver,
    );
    await bootstrap(
      modules: const [],
      data: factoryFor(environment),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(ProfileCreateScreen));
    expect(IyVisualSettings.of(context).quality, VisualQuality.batterySaver);
    final container = ProviderScope.containerOf(context);
    expect(
      container.read(deviceSettingsRepositoryProvider),
      same(environment.deviceSettings),
    );
  });
}
