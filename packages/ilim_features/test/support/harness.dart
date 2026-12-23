/// Ekranları gerçek yönlendirici ve sahte depolarla kuran test düzeneği.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// Golden ve düzen testlerinin sabit anı (akşam: Modern selamı).
final DateTime testNow = DateTime(2026, 12, 15, 19);

/// Testlerde kurulu sayılan paketin sürümü (tur kaydında `pack_version`).
const String testPackVersion = '9.9.9';

/// Kurulu sahte paket bildirimi.
final ContentPackState testPackState = ContentPackState.ready(
  ContentPackManifest(
    packVersion: testPackVersion,
    schemaVersion: contentSchemaVersion,
    questionCount: 100,
    sha256: '0' * 64,
    createdAt: DateTime.utc(2026),
    dev: false,
  ),
);

/// Palet için tema.
ThemeData themeForPalette(IyPalette palette) => switch (palette) {
  IyPalette.oyun => buildIyTheme(AppTheme.oyun),
  IyPalette.camNight => buildIyTheme(AppTheme.cam),
  IyPalette.camDay => buildIyTheme(
    AppTheme.cam,
    camBrightness: Brightness.light,
  ),
  IyPalette.modern => buildIyTheme(AppTheme.modern),
};

/// Paletin varsayılan yaş grubundan bir yaş: Oyun 10, Cam 19, Modern 38.
int ageForPalette(IyPalette palette) => switch (palette) {
  IyPalette.oyun => 10,
  IyPalette.camNight || IyPalette.camDay => 19,
  IyPalette.modern => 38,
};

/// Kurulmuş düzenek.
final class Harness {
  Harness._(this.container, this.router, this.profiles, this.deviceSettings);

  /// Sağlayıcı kabı.
  final ProviderContainer container;

  /// Yönlendirici.
  final GoRouter router;

  /// Profil deposu.
  final FakeProfiles profiles;

  /// Cihaz ayarları deposu.
  final FakeDeviceSettings deviceSettings;

  /// En üstteki sayfanın konumu (push ile açılanlar dahil).
  String get location =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;
}

/// Ekranı kurar. [profile] verilirse uygulama o profille açılır; yoksa
/// profil oluşturma açılır.
Future<Harness> pumpApp(
  WidgetTester tester, {
  IyPalette palette = IyPalette.camNight,
  double textScale = 1,
  Size size = const Size(390, 844),
  Profile? profile,
  String? initialLocation,
  FakeProfiles? profiles,
  FakeRounds? rounds,
  RoundRepository? roundRepository,
  RoundStatsRepository? roundStats,
  BadgeRepository? badgeRepository,
  FakeBadges? badges,
  FakeQuestions? questions,
  TopicCatalog? catalog,
  FakeDeviceSettings? deviceSettings,
  List<Override> overrides = const [],
  bool reduceMotion = true,
  bool reduceTransparency = false,
  bool highContrast = false,
  bool accessibleNavigation = false,
  bool appTheme = false,
  bool settleFirst = true,
  ContentPackState? contentPackState,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = profiles ?? FakeProfiles(profiles: [?profile]);
  final device = deviceSettings ?? FakeDeviceSettings();
  final fakeRounds = rounds ?? FakeRounds();
  final container = ProviderContainer(
    overrides: [
      profileRepositoryProvider.overrideWithValue(repo),
      // [roundRepository] verilirse (ör. kaydı bekleten depo) o kullanılır.
      roundRepositoryProvider.overrideWithValue(roundRepository ?? fakeRounds),
      roundStatsRepositoryProvider.overrideWithValue(roundStats ?? fakeRounds),
      mistakeRepositoryProvider.overrideWithValue(FakeMistakes(fakeRounds)),
      badgeRepositoryProvider.overrideWithValue(
        badgeRepository ?? badges ?? FakeBadges(),
      ),
      questionRepositoryProvider.overrideWithValue(
        questions ?? FakeQuestions(),
      ),
      contentRepositoryProvider.overrideWithValue(
        FakeContent(catalog ?? sampleCatalog()),
      ),
      deviceSettingsRepositoryProvider.overrideWithValue(device),
      // Tur kaydı paket sürümünü yazar (A4); sahte paket bildirimi.
      contentPackStateProvider.overrideWithValue(
        contentPackState ?? testPackState,
      ),
      initialProfileProvider.overrideWithValue(profile),
      clockProvider.overrideWithValue(() => testNow),
      // Platformun "şeffaflığı azalt" ayarı (yüksek kontrast değildir).
      platformReduceTransparencyProvider.overrideWithValue(reduceTransparency),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  // Cam gece/gündüz "Cihaza uy" iken paletten gelir.
  container
      .read(platformBrightnessProvider.notifier)
      .update(palette == IyPalette.camDay ? Brightness.light : Brightness.dark);
  final routerProvider = Provider<GoRouter>((ref) {
    final router = buildProfileAwareRouter(
      ref: ref,
      modules: const [],
      initialLocation: initialLocation ?? homePath,
    );
    ref.onDispose(router.dispose);
    return router;
  });
  final router = container.read(routerProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          // [appTheme]: tema uygulamadaki gibi profilden ve görünüm
          // tercihinden; yoksa sabit paletten.
          theme: appTheme
              ? ref.watch(themeDataProvider)
              : themeForPalette(palette),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // Platform ayarları: metin ölçeği, hareketi azalt ve yüksek
          // kontrast (ayrı bir palet; şeffaflığı azaltmaz). Kök, uygulamadaki
          // gibi profilin görünüm tercihleriyle birleştirir.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
              highContrast: highContrast,
              accessibleNavigation: accessibleNavigation,
            ),
            child: IlimAppearanceRoot(child: child!),
          ),
        ),
      ),
    ),
  );
  if (settleFirst) {
    await settle(tester);
  } else {
    // Döngüsel animasyon (Cam zemini) varken pumpAndSettle bitmez: yalnız
    // ilk çerçeveler çizilir.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  return Harness._(container, router, repo, device);
}

/// Sahte depoların gelecekleri ve geçişler bitene kadar ilerletir
/// (hareketi azalt açıkken döngüsel animasyon yoktur).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

/// Metin ölçekleri: golden için 1.0 ve 1.6.
const goldenTextScales = <double>[1.0, 1.6];

/// [location] ekranını dört palette (ya da [palettes]) ve iki metin
/// ölçeğinde çizip `goldens/<name>/<palet>_<ölçek>.png` ile karşılaştırır.
/// Profil yaşı paletin varsayılan yaşıdır; [settings] verilirse profilin
/// kayıtlı ayarıdır. [reduceTransparency] ve [reduceMotion] platform
/// ayarıdır; [appearance] profilin görünüm tercihidir; [quality] cihazın
/// görsel kalite tercihidir (varsayılan Otomatik: öğrenilmiş kademe yokken
/// Dengeli). [sound] profilin ses tercihidir; [highContrast] platformun
/// yüksek kontrastı, [screenReader] platformun ekran okuyucu durumudur.
/// Güncellemek için: `flutter test --update-goldens --tags golden`.
void screenGoldens(
  String name, {
  required String location,
  bool withProfile = true,
  List<Profile> otherProfiles = const [],
  ProfileSettings? settings,
  FakeQuestions? Function()? questions,
  List<Override> Function()? overrides,
  FakeRounds Function()? rounds,
  FakeBadges Function()? badges,
  Size size = const Size(390, 844),
  Future<void> Function(WidgetTester tester)? beforeCapture,
  List<IyPalette> palettes = IyPalette.values,
  bool reduceTransparency = false,
  bool reduceMotion = true,
  AppearancePrefs appearance = const AppearancePrefs(),
  VisualQualityPreference quality = VisualQualityPreference.auto,
  SoundPrefs sound = const SoundPrefs(),
  bool highContrast = false,
  bool screenReader = false,
  ContentPackState? contentPackState,
}) {
  for (final palette in palettes) {
    for (final scale in goldenTextScales) {
      final scaleName = scale.toStringAsFixed(1);
      testWidgets('$name · ${palette.name} · ×$scaleName', tags: ['golden'], (
        tester,
      ) async {
        final main = sampleProfile(age: ageForPalette(palette))
            .copyWith(appearance: appearance, sound: sound);
        final profiles = withProfile
            ? FakeProfiles(profiles: [main, ...otherProfiles])
            : null;
        if (settings != null) profiles?.settings[main.id] = settings;
        await pumpApp(
          deviceSettings: FakeDeviceSettings()..preference = quality,
          tester,
          palette: palette,
          textScale: scale,
          profile: withProfile ? main : null,
          profiles: profiles,
          questions: questions?.call(),
          rounds: rounds?.call(),
          badges: badges?.call(),
          size: size,
          overrides: overrides?.call() ?? const [],
          initialLocation: location,
          contentPackState: contentPackState,
          reduceTransparency: reduceTransparency,
          reduceMotion: reduceMotion,
          highContrast: highContrast,
          accessibleNavigation: screenReader,
        );
        if (beforeCapture != null) await beforeCapture(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$name/${palette.name}_$scaleName.png'),
        );
      });
    }
  }
}

/// Gerçek ebeveyn kapısı: tohumlu rastgelelik ve elle ilerletilen
/// monotonik süre.
List<Override> gateOverrides({int seed = 1, Duration Function()? elapsed}) => [
  parentGateProvider.overrideWithValue(const DialogParentGate()),
  parentGateRandomProvider.overrideWithValue(Random(seed)),
  monotonicElapsedProvider.overrideWithValue(elapsed ?? () => Duration.zero),
];

/// Elle ilerletilen monotonik süre.
final class ManualElapsed {
  /// Şu anki değer.
  Duration now = Duration.zero;

  /// Okur.
  Duration call() => now;
}
