import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_audio/platform.dart';
import 'package:ilim_core/ilim_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PlatformHapticService', () {
    final calls = <String>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              calls.add(call.arguments as String);
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    test(
      'hafif ve orta titreşimi platforma iletir; none hiçbir şey yapmaz',
      () async {
        final haptics = PlatformHapticService();
        haptics
          ..trigger(HapticKind.none)
          ..trigger(HapticKind.light)
          ..trigger(HapticKind.medium);
        await pumpEventQueue();
        expect(calls, [
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.mediumImpact',
        ]);
      },
    );

    test('profilin titreşim ayarı kapalıysa titreşmez', () async {
      final haptics = PlatformHapticService()
        ..apply(const SoundPrefs(haptics: false))
        ..trigger(HapticKind.light)
        ..trigger(HapticKind.medium);
      await pumpEventQueue();
      expect(calls, isEmpty);
      haptics
        ..apply(const SoundPrefs())
        ..trigger(HapticKind.light);
      await pumpEventQueue();
      expect(calls, ['HapticFeedbackType.lightImpact']);
    });

    test('susturma titreşimi kapatmaz (bağımsız ayarlar)', () async {
      PlatformHapticService()
        ..apply(const SoundPrefs(muted: true, sfxEnabled: false))
        ..trigger(HapticKind.light);
      await pumpEventQueue();
      expect(calls, hasLength(1));
    });
  });

  group('FlutterTtsPort (eklenti kanalı sahte)', () {
    const channel = MethodChannel('flutter_tts');
    final invoked = <String>[];

    setUp(() {
      invoked.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            invoked.add(call.method);
            return switch (call.method) {
              'getVoices' => <Object?>[
                <String, String>{
                  'name': 'tr-yerel',
                  'locale': 'tr-TR',
                  'network_required': '0',
                },
                <String, String>{
                  'name': 'tr-ag',
                  'locale': 'tr-TR',
                  'network_required': '1',
                },
                <String, String>{'locale': 'tr-TR'},
              ],
              'isLanguageInstalled' => true,
              'isLanguageAvailable' => true,
              _ => 1,
            };
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('getVoices çıktısı Map<String,String> olarak çözülür', () async {
      final port = FlutterTtsPort(platform: AudioPlatform.android);
      final voices = await port.voices();
      expect(voices.map((v) => v.name), ['tr-yerel', 'tr-ag']);
      expect(voices.map((v) => v.networkRequired), [false, true]);
    });

    test('isLanguageInstalled yalnız Android\'de çağrılır', () async {
      final ios = FlutterTtsPort(platform: AudioPlatform.ios);
      expect(await ios.isLanguageInstalled('tr-TR'), isFalse);
      expect(invoked, isNot(contains('isLanguageInstalled')));
      final android = FlutterTtsPort(platform: AudioPlatform.android);
      expect(await android.isLanguageInstalled('tr-TR'), isTrue);
      expect(invoked, contains('isLanguageInstalled'));
    });

    test('iOS oturum çağrıları iOS dışında eklentiye hiç gitmez', () async {
      final android = FlutterTtsPort(platform: AudioPlatform.android);
      await android.setSharedInstance(true);
      await android.setIosAudioCategory(IosSessionCategory.ambient);
      expect(invoked, isEmpty);
    });

    test(
      'başlama, tamamlanma, iptal ve hata olayları işleyicilere gider',
      () async {
        final port = FlutterTtsPort(platform: AudioPlatform.android);
        final events = <String>[];
        port.setHandlers(
          onStart: () => events.add('start'),
          onComplete: () => events.add('complete'),
          onCancel: () => events.add('cancel'),
          onError: (message) => events.add('error:$message'),
        );
        Future<void> fromPlatform(String method, [Object? arguments]) async {
          await TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .handlePlatformMessage(
                'flutter_tts',
                const StandardMethodCodec().encodeMethodCall(
                  MethodCall(method, arguments),
                ),
                (_) {},
              );
        }

        await fromPlatform('speak.onStart', true);
        await fromPlatform('speak.onComplete', true);
        await fromPlatform('speak.onCancel', true);
        await fromPlatform('speak.onError', 'motor');
        expect(events, ['start', 'complete', 'cancel', 'error:motor']);
      },
    );

    test('iOS: setSharedInstance ve kategori eklentiye gider', () async {
      final ios = FlutterTtsPort(platform: AudioPlatform.ios);
      await ios.setSharedInstance(true);
      expect(invoked, ['setSharedInstance']);
    });
  });

  group('Android kulaklık çıkarıldı kanalı (yerel alıcı)', () {
    const channel = MethodChannel(androidAudioRouteChannelName);
    final calls = <String>[];

    Future<void> fromPlatform(String method) async {
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            androidAudioRouteChannelName,
            const StandardMethodCodec().encodeMethodCall(MethodCall(method)),
            (_) {},
          );
    }

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    Future<void> init(PluginAudioSessionBackend backend) async {
      try {
        await backend.init();
      } on Object {
        // audio_session eklentisi test ortamında yok; yerel alıcı ondan
        // bağımsızdır ve zaten başlamıştır.
      }
    }

    test('Android: init alıcıyı kaydeder; olay becomingNoisy akışına gelir; '
        'dispose alıcıyı kaldırır', () async {
      final backend = PluginAudioSessionBackend(
        platform: AudioPlatform.android,
      );
      var noisy = 0;
      backend.becomingNoisy.listen((_) => noisy++);
      await init(backend);
      expect(calls, [watchBecomingNoisyMethod]);

      await fromPlatform(becomingNoisyMethod);
      await fromPlatform('baska');
      await pumpEventQueue();
      expect(noisy, 1);

      await backend.dispose();
      expect(calls, [watchBecomingNoisyMethod, unwatchBecomingNoisyMethod]);
    });

    test('iOS ve diğerleri: kanala hiç dokunulmaz', () async {
      for (final platform in [AudioPlatform.ios, AudioPlatform.other]) {
        final backend = PluginAudioSessionBackend(platform: platform);
        await init(backend);
        await backend.dispose();
      }
      expect(calls, isEmpty);
    });

    test('kanal kayıtlı değilse (MissingPluginException) boş akış, çökme '
        'yok', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      final backend = PluginAudioSessionBackend(
        platform: AudioPlatform.android,
      );
      var noisy = 0;
      backend.becomingNoisy.listen((_) => noisy++);
      await init(backend);
      await pumpEventQueue();
      expect(noisy, 0);
      await expectLater(backend.dispose(), completes);
    });

    test('kanal hatası (PlatformException) yutulur', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            throw PlatformException(code: 'hata');
          });
      final backend = PluginAudioSessionBackend(
        platform: AudioPlatform.android,
      );
      await init(backend);
      await expectLater(backend.dispose(), completes);
    });

    test('yerel olay -> oturum yöneticisi -> arka plan ve TTS durur, '
        'kendiliğinden devam etmez', () async {
      final manager = PolicyAudioSessionManager(
        policy: AudioSessionPolicy.forPlatform(AudioPlatform.android),
        backend: PluginAudioSessionBackend(platform: AudioPlatform.android),
      );
      var noisy = 0;
      manager.becomingNoisy.listen((_) => noisy++);

      final engine = FakeSoundEngine();
      final audio = EngineAudioService(
        engine: engine,
        session: manager,
        prefs: const SoundPrefs(background: BackgroundSound.softTone),
      );
      final tts = FakeTtsPort()
        ..availableVoices = const [
          TtsVoice(name: 'tr-yerel', locale: 'tr-TR', networkRequired: false),
        ]
        ..autoComplete = false;
      final reader = FlutterTtsQuestionReadAloud(tts: tts, session: manager);

      await audio.preload(); // oturumu yapılandırır: yerel alıcı kaydolur
      audio.startBackground();
      final loop = engine.voices.where((v) => v.looping).last;
      expect(loop.stopped, isFalse);
      final speech = reader.speak('Bir\nİki', locale: readAloudLocaleTr);
      await pumpEventQueue();
      expect(tts.spoken, ['Bir']);

      await fromPlatform(becomingNoisyMethod); // kulaklık çıktı
      await pumpEventQueue();
      expect(noisy, 1);
      expect(await speech, ReadAloudResult.cancelled);
      expect(loop.fadeOutDuration, isNotNull, reason: 'arka plan durur');
      expect(tts.spoken, ['Bir'], reason: 'okuma devam etmez');

      await pumpEventQueue();
      expect(tts.spoken, ['Bir']);
      await reader.dispose();
      await audio.dispose();
    });
  });

  group('platform tespiti', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('Android, iOS ve diğerleri', () {
      const expected = <TargetPlatform, AudioPlatform>{
        TargetPlatform.android: AudioPlatform.android,
        TargetPlatform.iOS: AudioPlatform.ios,
        TargetPlatform.windows: AudioPlatform.other,
        TargetPlatform.macOS: AudioPlatform.other,
        TargetPlatform.linux: AudioPlatform.other,
        TargetPlatform.fuchsia: AudioPlatform.other,
      };
      for (final entry in expected.entries) {
        debugDefaultTargetPlatformOverride = entry.key;
        expect(currentAudioPlatform(), entry.value, reason: entry.key.name);
      }
    });
  });
}
