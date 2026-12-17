/// Ses motoru portu. Gerçek uygulama `package:ilim_audio/platform.dart`
/// altındaki `SoloudSoundEngine`'dir; birim testler sahtesini kullanır.
library;

/// Önceden yüklenmiş bir ses (asset). Motor ona opak bir değer verir.
abstract interface class SoundHandle {
  /// Yüklendiği asset anahtarı.
  String get key;
}

/// Çalmakta olan bir ses örneği (bir sesin tek çalınışı).
abstract interface class VoiceHandle {}

/// Düşük gecikmeli ses motoru.
///
/// Çalma yöntemleri eşzamanlıdır: ses zaten belleğe yüklüdür ve dokunuşla
/// birlikte çalmalıdır. Yalnız asset anahtarlarından yükleme yapılır; ağdan
/// yükleme yoktur (Dal 1).
abstract interface class SoundEngine {
  /// Motoru açar. Cihazda ses çıkışı açılamazsa `false` döner (servis sessiz
  /// çalışır); hata fırlatmaz.
  Future<bool> init();

  /// [key] asset'ini belleğe yükler. Dosya yok ya da çözülemiyorsa `null`
  /// döner. [streaming] doğruysa uzun dosya (arka plan döngüsü) bütünüyle
  /// belleğe açılmak yerine akıtılır.
  Future<SoundHandle?> loadAsset(String key, {bool streaming = false});

  /// [sound]'u bir kez çalar; [volume] 0.0–1.0 çizgisel kazançtır.
  VoiceHandle? play(SoundHandle sound, {required double volume});

  /// [sound]'u döngüde çalar. [fadeIn] boyunca sessizlikten [volume]'a çıkar.
  VoiceHandle? playLoop(
    SoundHandle sound, {
    required double volume,
    Duration fadeIn = Duration.zero,
  });

  /// [voice]'un düzeyini [fade] süresince [volume]'a getirir (sıfırsa anında).
  void setVolume(
    VoiceHandle voice,
    double volume, {
    Duration fade = Duration.zero,
  });

  /// [voice]'u [duration] içinde sessizliğe indirip durdurur.
  void fadeOut(VoiceHandle voice, Duration duration);

  /// [voice]'u hemen durdurur.
  void stop(VoiceHandle voice);

  /// Motoru kapatır ve belleği bırakır.
  Future<void> dispose();
}
