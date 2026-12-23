import 'dart:ui' show AppLifecycleState;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';

void main() {
  group('SilentAudioService (varsayılan üretim servisi)', () {
    test('AudioService arayüzünü uygular ve const kurulabilir', () {
      const AudioService service = SilentAudioService();
      expect(service, isA<AudioService>());
    });

    test('hiçbir olayda hata atmaz', () async {
      const service = SilentAudioService();
      await service.preload();
      for (final event in SoundEvent.values) {
        expect(() => service.play(event), returnsNormally, reason: event.name);
      }
      for (final mode in BackgroundMode.values) {
        await service.setBackground(mode);
      }
      service
        ..apply(const SoundPrefs())
        ..startBackground()
        ..startBackground(screenReader: true)
        ..duck(true)
        ..duck(false)
        ..stopBackground();
      for (final state in AppLifecycleState.values) {
        service.onLifecycle(state);
      }
      await service.dispose();
    });

    test('dispose sonrasında ve preload\'sız çağrılar da hata atmaz', () async {
      const service = SilentAudioService();
      // preload çağrılmadan.
      service.play(SoundEvent.correct);
      await service.dispose();
      // dispose'tan sonra (ikinci dispose dahil).
      service.play(SoundEvent.wrong);
      await service.setBackground(BackgroundMode.nature);
      await service.dispose();
    });
  });

  group('RecordingAudioService (test sahtesi)', () {
    test('olayları çalındıkları sırayla ve tekrarlarıyla kaydeder', () {
      final audio = RecordingAudioService();
      audio
        ..play(SoundEvent.start)
        ..play(SoundEvent.countdownTick)
        ..play(SoundEvent.countdownTick)
        ..play(SoundEvent.countdownLast)
        ..play(SoundEvent.correct)
        ..play(SoundEvent.streakX2)
        ..play(SoundEvent.bonusDropLanded)
        ..play(SoundEvent.correct);
      expect(audio.events, [
        SoundEvent.start,
        SoundEvent.countdownTick,
        SoundEvent.countdownTick,
        SoundEvent.countdownLast,
        SoundEvent.correct,
        SoundEvent.streakX2,
        SoundEvent.bonusDropLanded,
        SoundEvent.correct,
      ]);
    });

    test('kaydedilen liste dışarıdan değiştirilemez', () {
      final audio = RecordingAudioService()..play(SoundEvent.correct);
      expect(() => audio.events.add(SoundEvent.wrong), throwsUnsupportedError);
      expect(audio.events, [SoundEvent.correct]);
    });

    test('clear kaydı sıfırlar; yeni olaylar baştan sayılır', () {
      final audio = RecordingAudioService()
        ..play(SoundEvent.wrong)
        ..clear();
      expect(audio.events, isEmpty);
      audio.play(SoundEvent.timeUp);
      expect(audio.events, [SoundEvent.timeUp]);
    });

    test(
      'preload ve dispose sayılır; arka plan kipi varsayılan olarak kapalı',
      () async {
        final audio = RecordingAudioService();
        expect(audio.background, BackgroundMode.off);
        expect(audio.preloadCount, 0);
        expect(audio.isDisposed, isFalse);
        await audio.preload();
        await audio.setBackground(BackgroundMode.softTone);
        expect(audio.preloadCount, 1);
        expect(audio.background, BackgroundMode.softTone);
        await audio.dispose();
        expect(audio.isDisposed, isTrue);
      },
    );

    test(
      'apply, arka plan, kısma ve yaşam döngüsü çağrıları kaydedilir',
      () async {
        final audio = RecordingAudioService();
        expect(audio.prefs, isNull);
        expect(audio.backgroundRunning, isFalse);
        audio
          ..apply(const SoundPrefs(muted: true))
          ..startBackground(screenReader: true)
          ..duck(true)
          ..onLifecycle(AppLifecycleState.paused)
          ..onLifecycle(AppLifecycleState.resumed);
        expect(audio.prefs, const SoundPrefs(muted: true));
        expect(audio.applyCount, 1);
        expect(audio.backgroundRunning, isTrue);
        expect(audio.backgroundStartCount, 1);
        expect(audio.lastScreenReader, isTrue);
        expect(audio.ducked, isTrue);
        expect(audio.lifecycleStates, [
          AppLifecycleState.paused,
          AppLifecycleState.resumed,
        ]);
        audio.stopBackground();
        expect(audio.backgroundRunning, isFalse);
      },
    );

    test('seri perde merdiveni tur olaylarında doğru ses + ışıltı sırasıyla '
        'kaydedilebilir', () {
      final audio = RecordingAudioService();
      for (var level = 2; level <= 6; level++) {
        audio
          ..play(SoundEvent.correct)
          ..play(SoundEvent.streak(level));
      }
      final pitches = audio.events
          .where((e) => e != SoundEvent.correct)
          .map((e) => e.pitchSteps)
          .toList();
      expect(pitches, [for (var i = 0; i < 5; i++) pitches.first + i]);
    });
  });

  group('HapticService', () {
    test('SilentHapticService hiçbir türde hata atmaz', () {
      const HapticService haptics = SilentHapticService();
      for (final kind in HapticKind.values) {
        expect(() => haptics.trigger(kind), returnsNormally, reason: kind.name);
      }
    });

    test('RecordingHapticService titreşimleri sırayla kaydeder', () {
      final haptics = RecordingHapticService()
        ..trigger(HapticKind.light)
        ..trigger(HapticKind.medium)
        ..trigger(HapticKind.light);
      expect(haptics.played, [
        HapticKind.light,
        HapticKind.medium,
        HapticKind.light,
      ]);
    });

    test('HapticKind.none titreşim sayılmaz ve kaydedilmez', () {
      final haptics = RecordingHapticService()
        ..trigger(HapticKind.none)
        ..trigger(HapticKind.light)
        ..trigger(HapticKind.none);
      expect(haptics.played, [HapticKind.light]);
    });

    test('clear kaydı sıfırlar', () {
      final haptics = RecordingHapticService()
        ..trigger(HapticKind.medium)
        ..clear();
      expect(haptics.played, isEmpty);
    });
  });

  group('Ses olayı → titreşim kancası', () {
    test('olayın haptic değeri titreşim servisine verilince tabloya uyan '
        'titreşim kaydolur', () {
      final haptics = RecordingHapticService();
      for (final event in [
        SoundEvent.correct, // hafif
        SoundEvent.wrong, // yok
        SoundEvent.streakX2, // yok
        SoundEvent.streakX3, // hafif
        SoundEvent.barFilled, // orta
        SoundEvent.timeUp, // yok
        SoundEvent.roundEnd, // orta
      ]) {
        haptics.trigger(event.haptic);
      }
      expect(haptics.played, [
        HapticKind.light,
        HapticKind.light,
        HapticKind.medium,
        HapticKind.medium,
      ]);
    });
  });
}
