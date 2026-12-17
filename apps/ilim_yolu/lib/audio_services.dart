/// Uygulamanın ses, titreşim ve sesli okuma servislerinin kurulumu.
///
/// Gerçek eklenti bağdaştırıcıları (`package:ilim_audio/platform.dart`) yalnız
/// burada içe aktarılır; `ilim_features` ve testler eklentiye dokunmaz. Giriş
/// noktaları ve testler [AppAudioFactory] ile başka bir kurulum verebilir.
///
/// Dal 1: ağ ve analitik yoktur. Ses motoru yalnız uygulamayla gelen asset'leri
/// yükler; metin okuma cihaz üstündedir (uçak modunda da çalışır). Bu dosya
/// Dal 2'ye ait hiçbir şeyi içe aktarmaz.
library;

import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_audio/platform.dart';
import 'package:ilim_core/ilim_core.dart';

/// Uygulamanın üç ses hizmeti.
final class AppAudio {
  /// Servisler.
  const AppAudio({
    required this.audio,
    required this.haptic,
    required this.readAloud,
  });

  /// Hiçbir şey çalmayan, titreşmeyen ve okumayan kurulum: motor ya da kurulum
  /// hatasında ve testlerde kullanılır.
  const AppAudio.silent()
    : audio = const SilentAudioService(),
      haptic = const SilentHapticService(),
      readAloud = const NoQuestionReadAloud();

  /// Efekt ve arka plan sesi.
  final AudioService audio;

  /// Titreşim.
  final HapticService haptic;

  /// Soruyu sesli okuyucu.
  final QuestionReadAloud readAloud;
}

/// Ses kurulumunu yapan işlev. [initialPrefs] açılıştaki profilin ses
/// tercihleridir (profil yoksa varsayılanlar); sonraki değişiklikleri ses kökü
/// (`IlimAudioRoot`) servise uygular.
typedef AppAudioFactory = AppAudio Function(SoundPrefs initialPrefs);

/// Cihazdaki gerçek kurulum.
///
/// Sıra önemlidir (ilim_audio `platform.dart`):
/// 1. platform bulunur; 2. tek bir metin okuma eklentisi örneği; 3. ses
/// motoru; 4. merkezi ses oturumu; 5. ses servisi (oturumu `preload`
/// eklentiler başladıktan SONRA yapılandırır); 6. soru okuyucu aynı oturumu
/// paylaşır; 7. titreşim.
///
/// Titreşim tercihi servise bağlanmaz: `RoundController` her titreşimden önce
/// profilin `haptics` tercihine bakar. Servis hep açık kalır, böylece ayar
/// sonradan açılınca titreşim gerçekten verilir.
///
/// Bu işlev yalnız nesneleri kurar; asset yükleme ve oturum yapılandırması
/// `AudioService.preload`'dadır (bootstrap'ı bekletmeden arka planda çağırır).
AppAudio createDeviceAudio(SoundPrefs initialPrefs) {
  final platform = currentAudioPlatform();
  final tts = FlutterTtsPort(platform: platform);
  final engine = SoloudSoundEngine();
  final session = PolicyAudioSessionManager(
    policy: AudioSessionPolicy.forPlatform(platform),
    backend: PluginAudioSessionBackend(platform: platform),
  );
  final audio = EngineAudioService(
    engine: engine,
    session: session,
    prefs: initialPrefs,
  );
  final readAloud = FlutterTtsQuestionReadAloud(tts: tts, session: session);
  return AppAudio(
    audio: audio,
    haptic: PlatformHapticService(),
    readAloud: readAloud,
  );
}
