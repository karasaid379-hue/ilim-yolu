import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';

void main() {
  group('AudioSessionPolicy (saf değer nesnesi)', () {
    test('iOS: ambient kategori ve oturum etkinleştirme', () {
      final policy = AudioSessionPolicy.forPlatform(AudioPlatform.ios);
      expect(policy.iosCategory, IosSessionCategory.ambient);
      expect(policy.activateSession, isTrue);
      expect(policy.ttsSharedInstance, isTrue);
    });

    test('Android: ses odağı istenmez, kategori yok', () {
      final policy = AudioSessionPolicy.forPlatform(AudioPlatform.android);
      expect(policy.activateSession, isFalse);
      expect(policy.iosCategory, isNull);
      expect(policy.ttsSharedInstance, isFalse);
    });

    test('diğer platformlar: hiçbir şey yapılmaz', () {
      final policy = AudioSessionPolicy.forPlatform(AudioPlatform.other);
      expect(policy.activateSession, isFalse);
      expect(policy.iosCategory, isNull);
      expect(policy.ttsSharedInstance, isFalse);
    });
  });

  group('PolicyAudioSessionManager (sessiz anahtar politikası)', () {
    test(
      'iOS: kategori ambient ayarlanır, sonra setActive(true) çağrılır',
      () async {
        final backend = FakeAudioSessionBackend();
        final manager = PolicyAudioSessionManager(
          policy: AudioSessionPolicy.forPlatform(AudioPlatform.ios),
          backend: backend,
        );
        await manager.configure();
        expect(backend.calls, [
          'init',
          'setIosCategory:ambient',
          'setActive:true',
        ]);
        expect(backend.categories, [IosSessionCategory.ambient]);
        expect(backend.setActiveCalls, [true]);
      },
    );

    test(
      'Android: setActive ve kategori çağrılmaz (kalıcı odak istenmez)',
      () async {
        final backend = FakeAudioSessionBackend();
        final manager = PolicyAudioSessionManager(
          policy: AudioSessionPolicy.forPlatform(AudioPlatform.android),
          backend: backend,
        );
        await manager.configure();
        await manager.prepareForSpeech(FakeTtsPort());
        await manager.prepareForSpeech(FakeTtsPort());
        expect(backend.calls, ['init']);
        expect(backend.setActiveCalls, isEmpty);
        expect(backend.categories, isEmpty);
      },
    );

    test('diğer platformlarda oturuma dokunulmaz', () async {
      final backend = FakeAudioSessionBackend();
      final manager = PolicyAudioSessionManager(
        policy: AudioSessionPolicy.forPlatform(AudioPlatform.other),
        backend: backend,
      );
      await manager.configure();
      expect(backend.setActiveCalls, isEmpty);
      expect(backend.categories, isEmpty);
    });

    test('her okumadan önce oturum yeniden uygulanır (iOS)', () async {
      final backend = FakeAudioSessionBackend();
      final manager = PolicyAudioSessionManager(
        policy: AudioSessionPolicy.forPlatform(AudioPlatform.ios),
        backend: backend,
      );
      await manager.configure();
      backend.calls.clear();
      await manager.prepareForSpeech(FakeTtsPort(platform: AudioPlatform.ios));
      expect(backend.calls, ['setIosCategory:ambient', 'setActive:true']);
    });

    test('oturum hatası dışarı sızmaz', () async {
      final manager = PolicyAudioSessionManager(
        policy: AudioSessionPolicy.forPlatform(AudioPlatform.ios),
        backend: _ThrowingBackend(),
      );
      await manager.configure();
      await manager.prepareForSpeech(FakeTtsPort(platform: AudioPlatform.ios));
    });

    test('kesinti ve kulaklık olayları arka uçtan aktarılır', () async {
      final backend = FakeAudioSessionBackend();
      final manager = PolicyAudioSessionManager(
        policy: AudioSessionPolicy.forPlatform(AudioPlatform.android),
        backend: backend,
      );
      final interruptions = <SessionInterruption>[];
      var noisy = 0;
      manager.interruptions.listen(interruptions.add);
      manager.becomingNoisy.listen((_) => noisy++);
      backend.beginInterruption();
      backend.unplugHeadphones();
      expect(interruptions, [SessionInterruption.began]);
      expect(noisy, 1);
    });
  });

  group('flutter_tts iOS kategori çağrıları yalnız merkezi politikadan', () {
    test(
      'iOS: paylaşım ve kategori politikadan gelir; değer ambient',
      () async {
        final tts = FakeTtsPort(platform: AudioPlatform.ios);
        final policy = AudioSessionPolicy.forPlatform(AudioPlatform.ios);
        await policy.applyToTts(tts);
        expect(tts.sharedInstanceCalls, [true]);
        expect(tts.categoryCalls, [IosSessionCategory.ambient]);
      },
    );

    test('Android ve diğerleri: eklentinin iOS çağrıları yapılmaz', () async {
      for (final platform in [AudioPlatform.android, AudioPlatform.other]) {
        final tts = FakeTtsPort(platform: platform);
        await AudioSessionPolicy.forPlatform(platform).applyToTts(tts);
        expect(tts.touchedSession, isFalse, reason: platform.name);
      }
    });

    test('okuyucu eklentinin oturum ayarlarına kendisi dokunmaz', () async {
      final tts = FakeTtsPort(platform: AudioPlatform.ios);
      final session = FakeAudioSessionManager(platform: AudioPlatform.ios)
        ..applyPolicyToTts = false;
      final reader = FlutterTtsQuestionReadAloud(tts: tts, session: session);
      await reader.speak('Soru metni', locale: 'tr-TR');
      expect(tts.spoken, ['Soru metni']);
      expect(session.speechPrepareCount, 1);
      expect(
        tts.touchedSession,
        isFalse,
        reason: 'kategori yalnız AudioSessionManager politikasından gelir',
      );
      await reader.dispose();
    });

    test('okuyucu politikayı yöneticiden alır (iOS: ambient)', () async {
      final tts = FakeTtsPort(platform: AudioPlatform.ios);
      final session = FakeAudioSessionManager(platform: AudioPlatform.ios);
      final reader = FlutterTtsQuestionReadAloud(tts: tts, session: session);
      await reader.speak('Soru metni', locale: 'tr-TR');
      await reader.speak('Soru metni', locale: 'tr-TR');
      expect(tts.categoryCalls, [
        IosSessionCategory.ambient,
        IosSessionCategory.ambient,
      ], reason: 'her okumadan önce yeniden uygulanır');
      expect(tts.sharedInstanceCalls, [true, true]);
      await reader.dispose();
    });
  });
}

final class _ThrowingBackend extends FakeAudioSessionBackend {
  @override
  Future<void> setActive({required bool active}) async =>
      throw StateError('oturum açılamadı');
}
