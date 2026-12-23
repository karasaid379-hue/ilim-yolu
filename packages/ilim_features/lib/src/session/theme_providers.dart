/// Tema, görünüm tercihleri ve görsel kalite.
library;

import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_providers.dart';
import 'profile_providers.dart';

/// Platformun açık/koyu ayarı; Cam'ın gündüz ya da gece paletini seçer.
/// Kök bileşen platform değişince [PlatformBrightness.update] çağırır.
final platformBrightnessProvider =
    NotifierProvider<PlatformBrightness, Brightness>(PlatformBrightness.new);

/// Platform parlaklığını tutar.
class PlatformBrightness extends Notifier<Brightness> {
  @override
  Brightness build() => PlatformDispatcher.instance.platformBrightness;

  /// Yeni değer.
  void update(Brightness value) => state = value;
}

/// Profilin tema tercihi ve yaşından tema. Profil yoksa Cam.
final appThemeProvider = Provider<AppTheme>((ref) {
  final profile = ref.watch(
    activeProfileProvider.select(
      (p) => p == null ? null : (p.age, p.themeChoice),
    ),
  );
  if (profile == null) return AppTheme.cam;
  final (age, choice) = profile;
  return switch (choice) {
    ThemeChoice.auto => AgeRules.forAge(age).theme,
    ThemeChoice.oyun => AppTheme.oyun,
    ThemeChoice.cam => AppTheme.cam,
    ThemeChoice.modern => AppTheme.modern,
  };
});

/// Etkin profilin görünüm tercihleri; profil yoksa varsayılanlar.
final appearancePrefsProvider = Provider<AppearancePrefs>(
  (ref) =>
      ref.watch(activeProfileProvider.select((p) => p?.appearance)) ??
      const AppearancePrefs(),
);

/// Cam'ın gece ya da gündüz oluşu: profilin "Cam görünümü" tercihi;
/// "Cihaza uy" ise platform parlaklığı.
final camBrightnessProvider = Provider<Brightness>(
  (ref) => switch (ref.watch(
    appearancePrefsProvider.select((p) => p.camAppearance),
  )) {
    CamAppearance.system => ref.watch(platformBrightnessProvider),
    CamAppearance.night => Brightness.dark,
    CamAppearance.day => Brightness.light,
  },
);

/// Uygulamanın teması: profil (tema tercihi ya da yaşa göre) ve Cam için
/// gece/gündüz ([camBrightnessProvider]).
final themeDataProvider = Provider<ThemeData>(
  (ref) => buildIyTheme(
    ref.watch(appThemeProvider),
    camBrightness: ref.watch(camBrightnessProvider),
  ),
);

/// Bir paletin yüksek kontrast teması. Kök bileşen `MediaQuery` her
/// değiştiğinde (ör. klavye açılırken her karede) yeniden kurulur; tema
/// yalnızca palet değişince kurulur.
final highContrastThemeProvider = Provider.family<ThemeData, IyPalette>(
  (ref, palette) => buildIyThemeForPalette(palette, highContrast: true),
);

/// Etkin profilin görünüm tercihlerini kaydeder (profil başına, user.db).
Future<void> saveAppearance(WidgetRef ref, AppearancePrefs prefs) async {
  final profile = ref.read(activeProfileProvider);
  if (profile == null) return;
  await ref
      .read(activeProfileProvider.notifier)
      .save(profile.copyWith(appearance: prefs));
}

/// Kullanıcının görsel kalite tercihi (cihaz ayarı, `app_meta`); kayıt
/// yoksa Otomatik.
final visualQualityPreferenceProvider =
    AsyncNotifierProvider<
      VisualQualityPreferenceSetting,
      VisualQualityPreference
    >(VisualQualityPreferenceSetting.new);

/// Görsel kalite tercihini okur ve kaydeder.
class VisualQualityPreferenceSetting
    extends AsyncNotifier<VisualQualityPreference> {
  @override
  Future<VisualQualityPreference> build() =>
      ref.watch(deviceSettingsRepositoryProvider).visualQualityPreference();

  /// Tercihi kaydeder.
  Future<void> set(VisualQualityPreference value) async {
    await ref
        .read(deviceSettingsRepositoryProvider)
        .saveVisualQualityPreference(value);
    state = AsyncData(value);
  }
}

/// "Otomatik"in eşikleri; testler değiştirebilir.
final autoQualityPolicyProvider = Provider<AutoQualityPolicy>(
  (ref) => const AutoQualityPolicy(),
);

/// "Otomatik" seçiliyken kullanılan kademe: öğrenilmiş kademeden (yoksa
/// Dengeli'den) başlar, kare sürelerine göre değişir ([AutoQualityTracker]).
/// Değişen kademe `app_meta`'ya yazılır; sonraki açılış oradan başlar.
///
/// Bir kademeden inilince tavan da kalıcı yazılır ([AutoQualityCeiling]):
/// [AutoQualityPolicy.ceilingRetry] (7 gün) dolana kadar sonraki açılışlar
/// da inilen kademeye ve üstüne çıkmaz; kapanırken daha yüksek bir kademe
/// kaydedilmiş olsa da tavandan başlanır.
final autoVisualQualityProvider =
    AsyncNotifierProvider<AutoVisualQuality, VisualQuality>(
      AutoVisualQuality.new,
    );

/// "Otomatik"in kademesini tutar; ölçümü `AutoQualityMonitor` besler.
class AutoVisualQuality extends AsyncNotifier<VisualQuality> {
  AutoQualityTracker? _tracker;

  @override
  Future<VisualQuality> build() async {
    final policy = ref.watch(autoQualityPolicyProvider);
    final device = ref.watch(deviceSettingsRepositoryProvider);
    final learned = await device.autoVisualQuality();
    final stored = await device.autoQualityCeiling();
    final ceiling = policy.currentCeiling(stored, ref.read(clockProvider)());
    if (ceiling != null && ceiling != stored) {
      // Cihaz saati geri alınmış: tavanın süresi bugünden yeniden başlar.
      try {
        await device.saveAutoQualityCeiling(ceiling);
      } on Object catch (error) {
        debugPrint('Kalite tavanı kaydedilemedi (${error.runtimeType})');
      }
    }
    final tracker = AutoQualityTracker(
      start: learned ?? VisualQuality.balanced,
      ceiling: ceiling?.tier ?? VisualQuality.high,
      policy: policy,
    );
    _tracker = tracker;
    return tracker.current;
  }

  /// Ölçüm yeniden başlıyor (el ile seçimden Otomatik'e dönüş, Cam'a geçiş,
  /// şeffaflığı azaltın kapanması): ilk kareler yerleşme süresidir.
  void resume() => _tracker?.resume();

  /// Bir kareyi kendi anıyla ([elapsed], monotonik) ekler; kademe değişirse
  /// durumu günceller ve kaydeder, inildiyse tavanı da kaydeder.
  void addFrame(
    FrameSample sample, {
    required Duration elapsed,
    required double refreshRate,
  }) {
    final tracker = _tracker;
    if (tracker == null) return;
    final ceiling = tracker.ceiling;
    final changed = tracker.add(
      sample,
      elapsed: elapsed,
      refreshRate: refreshRate,
    );
    if (changed == null) return;
    state = AsyncData(changed);
    final lowered = tracker.ceiling != ceiling
        ? AutoQualityCeiling(
            tier: tracker.ceiling,
            since: ref.read(clockProvider)().toUtc(),
          )
        : null;
    unawaited(_save(changed, lowered));
  }

  Future<void> _save(VisualQuality quality, AutoQualityCeiling? ceiling) async {
    final device = ref.read(deviceSettingsRepositoryProvider);
    try {
      await device.saveAutoVisualQuality(quality);
      if (ceiling != null) await device.saveAutoQualityCeiling(ceiling);
    } on Object catch (error) {
      // Kayıt yazılamazsa kademe bu oturumda yine geçerlidir.
      debugPrint('Otomatik kalite kaydedilemedi (${error.runtimeType})');
    }
  }
}

/// "Otomatik"in ölçebileceği durum (Riverpod tarafı): tercih Otomatik,
/// kademe yüklendi ve tema Cam. Oyun ve Modern'de cam ve bulanıklık yoktur;
/// orada ölçülen kare süreleri Yüksek'in maliyetini göstermez, Yüksek
/// öğrenilmez. Şeffaflığı azalt (opak cam) `AutoQualityMonitor`'da ayrıca
/// denetlenir.
final autoQualityMeasurableProvider = Provider<bool>(
  (ref) =>
      ref.watch(visualQualityPreferenceProvider).value ==
          VisualQualityPreference.auto &&
      ref.watch(autoVisualQualityProvider).hasValue &&
      ref.watch(appThemeProvider) == AppTheme.cam,
);

/// Çizimde kullanılan kademe: el ile seçilen kademe ya da "Otomatik"in o
/// anki kademesi. Tercih okunana kadar Dengeli.
final visualQualityProvider = Provider<VisualQuality>((ref) {
  final preference = ref.watch(visualQualityPreferenceProvider).value;
  if (preference == null) return VisualQuality.balanced;
  return preference.fixed ??
      ref.watch(autoVisualQualityProvider).value ??
      VisualQuality.balanced;
});
