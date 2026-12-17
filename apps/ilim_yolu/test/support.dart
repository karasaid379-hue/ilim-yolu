import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_yolu/app_router.dart';
import 'package:ilim_yolu/audio_services.dart';
import 'package:ilim_yolu/bootstrap.dart';

/// Test sonunda kapanan bellek içi veri ortamı.
OfflineDataEnvironment memoryEnvironment({
  ContentPackState contentPackState = const ContentPackState.unavailable(
    ContentPackProblem.missing,
  ),
}) {
  final environment = OfflineDataEnvironment.inMemory(
    contentPackState: contentPackState,
  );
  addTearDown(environment.close);
  return environment;
}

/// [environment] ile çalışan [OfflineDataFactory].
OfflineDataFactory factoryFor(OfflineDataEnvironment environment) =>
    () async => environment;

/// Kukla paket bildirimi.
ContentPackManifest dummyManifest({required bool dev}) => ContentPackManifest(
  packVersion: '9.9.9',
  schemaVersion: contentSchemaVersion,
  questionCount: 0,
  sha256: '0' * 64,
  createdAt: DateTime.utc(2026),
  dev: dev,
);

/// Platformda "hareketi azalt" açık: döngüsel animasyonlar (Cam zemini,
/// Başlat düğmesi) durur, `pumpAndSettle` biter.
void reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// [buildIlimRouter] ile kurulan yönlendirici ve sağlayıcı kabı. [profile]
/// verilirse uygulama o profille açılır.
({GoRouter router, ProviderContainer container}) routerFor({
  List<UiFeatureModule> modules = const [],
  bool enableGallery = true,
  bool openGallery = false,
  Profile? profile,
}) {
  final container = ProviderContainer(
    overrides: [initialProfileProvider.overrideWithValue(profile)],
  );
  addTearDown(container.dispose);
  final provider = Provider<GoRouter>((ref) {
    final router = buildIlimRouter(
      ref: ref,
      modules: modules,
      enableGallery: enableGallery,
      openGallery: openGallery,
    );
    ref.onDispose(router.dispose);
    return router;
  });
  return (router: container.read(provider), container: container);
}

/// Sessiz ses kurulumu: gerçek ses motoru ve metin okuma hiç kurulmaz.
AppAudio silentAudio(SoundPrefs initialPrefs) => const AppAudio.silent();

/// Kaydeden sahte ses kurulumu: çalınan sesler, titreşimler ve okunan
/// metinler incelenebilir. Gerçek eklentilere dokunmaz.
final class FakeAudioKit {
  /// Kurulum. [readAloud] verilmezse Türkçe sesi olan sahte okuyucu gelir;
  /// gerçek `FlutterTtsQuestionReadAloud`'u sahte portla vermek de olur.
  FakeAudioKit({QuestionReadAloud? readAloud})
    : readAloud = readAloud ?? FakeQuestionReadAloud();

  /// Çalınan sesler.
  final RecordingAudioService audio = RecordingAudioService();

  /// Verilen titreşimler.
  final RecordingHapticService haptic = RecordingHapticService();

  /// Soru okuyucu.
  final QuestionReadAloud readAloud;

  /// [readAloud] sahte okuyucuysa kayıtları (okunan metinler, bitirme).
  FakeQuestionReadAloud get fake => readAloud as FakeQuestionReadAloud;

  /// `bootstrap(audio: kit.factory)`; açılıştaki tercihleri [initialPrefs]'e
  /// yazar.
  AppAudioFactory get factory => (prefs) {
    initialPrefs = prefs;
    return AppAudio(audio: audio, haptic: haptic, readAloud: readAloud);
  };

  /// Fabrikaya verilen açılış tercihleri (fabrika çağrılmadıysa `null`).
  SoundPrefs? initialPrefs;
}
