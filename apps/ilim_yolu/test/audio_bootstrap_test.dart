import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_yolu/audio_services.dart';
import 'package:ilim_yolu/bootstrap.dart';

import 'support.dart';

/// Ses kurulumunun uygulama düzeyindeki davranışı: fabrika, `preload`'ın
/// açılışı bekletmemesi, hatada sessiz çalışma, eksik dosya ve yaşam döngüsü.
/// Hiçbir testte gerçek ses motoru ya da metin okuma eklentisi başlatılmaz.
void main() {
  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(IlimYoluApp)));

  /// Yaşam döngüsü durumlarını geçerli sırayla gönderir.
  Future<void> sendLifecycle(
    WidgetTester tester,
    List<AppLifecycleState> states,
  ) async {
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
  }

  /// [debugPrint] çıktısını toplar.
  Future<List<String>> capture(Future<void> Function() body) async {
    final log = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add(message ?? '');
    try {
      await body();
    } finally {
      debugPrint = original;
    }
    return log;
  }

  testWidgets('fabrika servisleri sağlayıcılara bağlar, açılışta bir kez '
      'yükler ve profilin tercihlerini uygular', (tester) async {
    reduceMotion(tester);
    final environment = memoryEnvironment();
    final profile = await environment.profiles.create(
      name: 'Kukla',
      age: 30,
      avatarId: 'dede',
    );
    await environment.profiles.update(
      profile.copyWith(sound: const SoundPrefs(sfxVolume: 55, sfxTap: true)),
    );
    final kit = FakeAudioKit();

    await bootstrap(
      modules: const [],
      data: factoryFor(environment),
      audio: kit.factory,
    );
    await tester.pumpAndSettle();

    final container = containerOf(tester);
    expect(container.read(audioServiceProvider), same(kit.audio));
    expect(container.read(hapticServiceProvider), same(kit.haptic));
    expect(container.read(questionReadAloudProvider), same(kit.readAloud));
    expect(kit.audio.preloadCount, 1);
    // Fabrikaya açılıştaki profilin tercihleri verilir; ses kökü de aynısını
    // servise uygular (ikinci bir bağlama yok).
    expect(kit.initialPrefs?.sfxVolume, 55);
    expect(kit.audio.prefs?.sfxVolume, 55);
    expect(kit.audio.prefs?.sfxTap, isTrue);
    expect(kit.audio.applyCount, greaterThan(0));
  });

  testWidgets('profil yokken fabrikaya varsayılan tercihler verilir', (
    tester,
  ) async {
    reduceMotion(tester);
    final kit = FakeAudioKit();
    await bootstrap(
      modules: const [],
      data: factoryFor(memoryEnvironment()),
      audio: kit.factory,
    );
    await tester.pumpAndSettle();

    expect(kit.initialPrefs, const SoundPrefs());
  });

  testWidgets('preload bitmese bile uygulama açılır (açılışı bekletmez)', (
    tester,
  ) async {
    reduceMotion(tester);
    final never = Completer<void>();
    final audio = _SlowPreloadAudio(() => never.future);

    await bootstrap(
      modules: const [],
      data: factoryFor(memoryEnvironment()),
      audio: (_) => AppAudio(
        audio: audio,
        haptic: const SilentHapticService(),
        readAloud: const NoQuestionReadAloud(),
      ),
    );
    await tester.pumpAndSettle();

    expect(audio.preloadCalls, 1);
    expect(find.byType(ProfileCreateScreen), findsOneWidget);
    never.complete();
  });

  testWidgets(
    'preload hata verirse uygulama açılır; yalnız hata türü yazılır',
    (tester) async {
      reduceMotion(tester);
      final audio = _SlowPreloadAudio(
        () => Future<void>.error(StateError('C:/gizli/yol')),
      );

      final log = await capture(() async {
        await bootstrap(
          modules: const [],
          data: factoryFor(memoryEnvironment()),
          audio: (_) => AppAudio(
            audio: audio,
            haptic: const SilentHapticService(),
            readAloud: const NoQuestionReadAloud(),
          ),
        );
        await tester.pumpAndSettle();
      });

      expect(find.byType(ProfileCreateScreen), findsOneWidget);
      expect(log, ['Sesler yüklenemedi (StateError)']);
    },
  );

  testWidgets('fabrika hata verirse uygulama açılır ve sessiz çalışır', (
    tester,
  ) async {
    reduceMotion(tester);

    final log = await capture(() async {
      await bootstrap(
        modules: const [],
        data: factoryFor(memoryEnvironment()),
        audio: (_) => throw StateError('C:/gizli/yol'),
      );
      await tester.pumpAndSettle();
    });

    expect(find.byType(ProfileCreateScreen), findsOneWidget);
    expect(log, ['Ses kurulamadı, sessiz çalışılıyor (StateError)']);
    final container = containerOf(tester);
    expect(container.read(audioServiceProvider), isA<SilentAudioService>());
    expect(container.read(hapticServiceProvider), isA<SilentHapticService>());
    final reader = container.read(questionReadAloudProvider);
    expect(reader, isA<NoQuestionReadAloud>());
    expect(await reader.capabilities(), ReadAloudCapabilities.none);
  });

  testWidgets('veri açılamazsa ses kurulmaz', (tester) async {
    var created = 0;
    await capture(() async {
      await bootstrap(
        modules: const [],
        data: () async => throw StateError('gizli'),
        audio: (_) {
          created++;
          return const AppAudio.silent();
        },
      );
      await tester.pumpAndSettle();
    });

    expect(created, 0);
  });

  testWidgets('eksik ses dosyaları: dosya başına bir uyarı, çökme yok, '
      'çalma sessiz geçer', (tester) async {
    reduceMotion(tester);
    const assets = SoundAssets();
    final engine = FakeSoundEngine(
      missingKeys: {
        for (final event in SoundEvent.values) assets.effectKey(event),
      },
    );
    final warnings = <String>[];
    late EngineAudioService service;

    await bootstrap(
      modules: const [],
      data: factoryFor(memoryEnvironment()),
      audio: (prefs) {
        service = EngineAudioService(
          engine: engine,
          session: FakeAudioSessionManager(),
          prefs: prefs,
          warn: warnings.add,
        );
        return AppAudio(
          audio: service,
          haptic: const SilentHapticService(),
          readAloud: const NoQuestionReadAloud(),
        );
      },
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProfileCreateScreen), findsOneWidget);
    expect(engine.initCount, 1);
    final missing = warnings.where(
      (w) => w.contains('ses dosyası yüklenemedi'),
    );
    expect(missing, hasLength(SoundEvent.values.length));
    expect(missing.toSet(), hasLength(SoundEvent.values.length));
    // Yol ya da ayrıntı yok; yalnız dosya adı.
    expect(warnings.every((w) => !w.contains('packages/')), isTrue);
    // Hiçbir ses yüklenemediği için çalma sessiz geçer.
    SoundEvent.values.forEach(service.play);
    expect(engine.voices, isEmpty);
    // Aynı dosya için ikinci bir yükleme denemesi ya da uyarı yok.
    await service.preload();
    expect(
      warnings.where((w) => w.contains('ses dosyası')),
      hasLength(missing.length),
    );
  });

  testWidgets('ses motoru açılamazsa uygulama açılır, ses sessiz kalır', (
    tester,
  ) async {
    reduceMotion(tester);
    final engine = FakeSoundEngine(opens: false);
    final warnings = <String>[];

    await bootstrap(
      modules: const [],
      data: factoryFor(memoryEnvironment()),
      audio: (prefs) => AppAudio(
        audio: EngineAudioService(
          engine: engine,
          session: FakeAudioSessionManager(),
          prefs: prefs,
          warn: warnings.add,
        ),
        haptic: const SilentHapticService(),
        readAloud: const NoQuestionReadAloud(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProfileCreateScreen), findsOneWidget);
    expect(warnings, hasLength(1));
    expect(engine.totalLoads, 0);
  });

  testWidgets('yaşam döngüsü: paused ses servisine iletilir ve arka plan '
      'sesi durur', (tester) async {
    reduceMotion(tester);
    final environment = memoryEnvironment();
    await environment.profiles.create(name: 'Kukla', age: 30, avatarId: 'dede');
    final kit = FakeAudioKit();
    await bootstrap(
      modules: const [],
      data: factoryFor(environment),
      audio: kit.factory,
    );
    await tester.pumpAndSettle();

    await sendLifecycle(tester, [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    await sendLifecycle(tester, [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);

    expect(
      kit.audio.lifecycleStates,
      containsAllInOrder([
        AppLifecycleState.inactive,
        AppLifecycleState.paused,
        AppLifecycleState.resumed,
      ]),
    );
  });

  testWidgets('gerçek servis: paused arka plan sesini durdurur, uygulamaya '
      'dönüşte ses kökü yeniden başlatır', (tester) async {
    reduceMotion(tester);
    final engine = FakeSoundEngine();
    late EngineAudioService service;
    await bootstrap(
      modules: const [],
      data: factoryFor(memoryEnvironment()),
      audio: (prefs) {
        service = EngineAudioService(
          engine: engine,
          session: FakeAudioSessionManager(),
          prefs: prefs,
          warn: (_) {},
        );
        return AppAudio(
          audio: service,
          haptic: const SilentHapticService(),
          readAloud: const NoQuestionReadAloud(),
        );
      },
    );
    await tester.pumpAndSettle();
    // Bu testte arka plan döngüsü tercihleri (profil yok: kapalı) ses
    // kökünden gelir; doğa kipini servis kendisi bilsin.
    service.apply(const SoundPrefs(background: BackgroundSound.nature));
    await tester.pumpAndSettle();
    service.startBackground();
    await tester.pumpAndSettle();
    final loops = engine.voices.where((v) => v.looping).toList();
    expect(loops, hasLength(1));
    expect(loops.single.isActive, isTrue);

    await sendLifecycle(tester, [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    expect(loops.single.isActive, isFalse, reason: 'arka planda ses durur');

    await sendLifecycle(tester, [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pumpAndSettle();
    expect(
      engine.voices.where((v) => v.looping && v.isActive),
      hasLength(1),
      reason: 'arka plan uygulama genelinde: dönüşte yeniden başlar',
    );
  });
}

/// `preload`'ı verilen gelecekle sonlanan ses servisi.
final class _SlowPreloadAudio implements AudioService {
  _SlowPreloadAudio(this._preload);

  final Future<void> Function() _preload;
  int preloadCalls = 0;

  @override
  Future<void> preload() {
    preloadCalls++;
    return _preload();
  }

  @override
  void play(SoundEvent event) {}

  @override
  void apply(SoundPrefs prefs) {}

  @override
  Future<void> setBackground(BackgroundMode mode) async {}

  @override
  void startBackground({bool screenReader = false}) {}

  @override
  void stopBackground({Duration fade = const Duration(milliseconds: 800)}) {}

  @override
  void duck(bool on) {}

  @override
  void onLifecycle(AppLifecycleState state) {}

  @override
  Future<void> dispose() async {}
}
