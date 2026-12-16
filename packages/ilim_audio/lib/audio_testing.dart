/// Testler için kayıt eden ses ve titreşim servisleri. Üretim kodu bu
/// kütüphaneyi içe aktarmaz.
library;

import 'src/audio_service.dart';
import 'src/sound_event.dart';

/// Çalınan olayları sırayla kaydeden ses servisi.
final class RecordingAudioService implements AudioService {
  final List<SoundEvent> _events = [];

  /// Çalınan olaylar (salt okunur).
  List<SoundEvent> get events => List.unmodifiable(_events);

  /// `preload` çağrı sayısı.
  int preloadCount = 0;

  /// Son arka plan kipi.
  BackgroundMode background = BackgroundMode.off;

  /// `dispose` çağrıldı mı.
  bool isDisposed = false;

  /// Kaydı sıfırlar.
  void clear() => _events.clear();

  @override
  Future<void> preload() async => preloadCount++;

  @override
  void play(SoundEvent event) => _events.add(event);

  @override
  Future<void> setBackground(BackgroundMode mode) async => background = mode;

  @override
  Future<void> dispose() async => isDisposed = true;
}

/// Verilen titreşimleri sırayla kaydeden servis; [HapticKind.none]
/// kaydedilmez.
final class RecordingHapticService implements HapticService {
  final List<HapticKind> _played = [];

  /// Verilen titreşimler (salt okunur).
  List<HapticKind> get played => List.unmodifiable(_played);

  /// Kaydı sıfırlar.
  void clear() => _played.clear();

  @override
  void trigger(HapticKind kind) {
    if (kind != HapticKind.none) _played.add(kind);
  }
}
