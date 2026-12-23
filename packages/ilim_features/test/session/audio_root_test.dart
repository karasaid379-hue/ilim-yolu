import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

/// Ses kökü: profil ses tercihlerini ses servisine uygular, yaşam döngüsünü
/// iletir ve ekran okuyucu durumunu sağlayıcıya yazar.
void main() {
  Future<({Harness app, RecordingAudioService audio})> open(
    WidgetTester tester, {
    SoundPrefs sound = const SoundPrefs(),
    bool accessibleNavigation = false,
  }) async {
    final audio = RecordingAudioService();
    final app = await pumpApp(
      tester,
      profile: sampleProfile().copyWith(sound: sound),
      accessibleNavigation: accessibleNavigation,
      overrides: [audioServiceProvider.overrideWithValue(audio)],
    );
    return (app: app, audio: audio);
  }

  testWidgets('açılışta profilin ses tercihleri servise uygulanır', (
    tester,
  ) async {
    const sound = SoundPrefs(
      muted: true,
      sfxVolume: 30,
      background: BackgroundSound.nature,
    );
    final (:app, :audio) = await open(tester, sound: sound);
    expect(audio.prefs, sound);
    expect(app.container.read(soundPrefsProvider), sound);
  });

  testWidgets('tercih değişince servise yeniden uygulanır; alt tercihler '
      'silinmez', (tester) async {
    final (:app, :audio) = await open(
      tester,
      sound: const SoundPrefs(sfxTap: true, sfxVolume: 55),
    );
    final before = audio.applyCount;

    await app.container.read(soundPrefsProvider.notifier).setMuted(muted: true);
    await tester.pump();
    expect(audio.applyCount, greaterThan(before));
    expect(audio.prefs!.muted, isTrue);
    expect(audio.prefs!.sfxTap, isTrue);
    expect(audio.prefs!.sfxVolume, 55);

    await app.container
        .read(soundPrefsProvider.notifier)
        .setMuted(muted: false);
    await tester.pump();
    expect(audio.prefs, const SoundPrefs(sfxTap: true, sfxVolume: 55));
  });

  testWidgets('profil değişince yeni profilin tercihleri uygulanır', (
    tester,
  ) async {
    final (:app, :audio) = await open(tester);
    await app.container
        .read(activeProfileProvider.notifier)
        .save(
          sampleProfile().copyWith(
            sound: const SoundPrefs(background: BackgroundSound.softTone),
          ),
        );
    await tester.pump();
    expect(audio.prefs!.background, BackgroundSound.softTone);
  });

  testWidgets('uygulama yaşam döngüsü ses servisine iletilir', (tester) async {
    final (:app, :audio) = await open(tester);
    expect(app, isNotNull);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(audio.lifecycleStates, [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
  });

  testWidgets('MediaQuery.accessibleNavigation sağlayıcıya yazılır', (
    tester,
  ) async {
    final off = await open(tester);
    expect(off.app.container.read(screenReaderActiveProvider), isFalse);

    final on = await open(tester, accessibleNavigation: true);
    await tester.pump();
    expect(on.app.container.read(screenReaderActiveProvider), isTrue);
  });

  testWidgets('arka plan sesi açılışta başlar ve uygulamaya dönüşte yeniden '
      'başlatılır', (tester) async {
    final (:app, :audio) = await open(tester);
    expect(app, isNotNull);
    expect(audio.backgroundRunning, isTrue);
    expect(audio.lastScreenReader, isFalse);

    audio.stopBackground(); // servis arka planda kendisi susturdu
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(audio.backgroundRunning, isTrue);
  });

  testWidgets('arka plan seçimi değişince yeniden başlatılır', (tester) async {
    final (:app, :audio) = await open(tester);
    audio.stopBackground(); // kulaklık çıkarıldı
    await app.container
        .read(activeProfileProvider.notifier)
        .save(
          sampleProfile().copyWith(
            sound: const SoundPrefs(background: BackgroundSound.nature),
          ),
        );
    await tester.pump();
    expect(audio.backgroundRunning, isTrue);
  });

  testWidgets('ekran okuyucu açıkken servise bildirilir', (tester) async {
    final (:app, :audio) = await open(tester, accessibleNavigation: true);
    expect(app, isNotNull);
    expect(audio.lastScreenReader, isTrue);
  });

  testWidgets('menüdeki düğmeye dokunmak tık olayı çalar', (tester) async {
    final (:app, :audio) = await open(tester);
    audio.clear();
    await tester.tap(find.byKey(homeSettingsKey));
    await settle(tester);
    expect(app.location, settingsPath);
    expect(audio.events, [SoundEvent.buttonTap]);
  });
}
