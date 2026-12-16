/// Ses ve titreşim servis arayüzleri.
///
/// Gerçek ses motoru ve titreşim uygulaması A6'da gelir; Dal 1 üretiminde o
/// zamana kadar [SilentAudioService] ve [SilentHapticService] kullanılır.
library;

import 'sound_event.dart';

/// Arayüz sesleri servisi.
abstract interface class AudioService {
  /// Sesleri belleğe yükler.
  Future<void> preload();

  /// [event] sesini çalar. Beklenmez; ses yüklenmemişse ya da servis
  /// kapatılmışsa sessizce geçilir.
  void play(SoundEvent event);

  /// Arka plan sesini [mode] yapar.
  Future<void> setBackground(BackgroundMode mode);

  /// Kaynakları bırakır.
  Future<void> dispose();
}

/// Ses çalmayan servis (varsayılan).
final class SilentAudioService implements AudioService {
  /// Servis.
  const SilentAudioService();

  @override
  Future<void> preload() async {}

  @override
  void play(SoundEvent event) {}

  @override
  Future<void> setBackground(BackgroundMode mode) async {}

  @override
  Future<void> dispose() async {}
}

/// Titreşim servisi.
abstract interface class HapticService {
  /// [kind] titreşimini verir; [HapticKind.none] hiçbir şey yapmaz.
  void trigger(HapticKind kind);
}

/// Titreşmeyen servis (varsayılan).
final class SilentHapticService implements HapticService {
  /// Servis.
  const SilentHapticService();

  @override
  void trigger(HapticKind kind) {}
}
