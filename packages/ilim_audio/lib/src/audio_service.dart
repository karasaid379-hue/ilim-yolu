/// Ses ve titreşim servis arayüzleri.
///
/// Gerçek ses uygulaması [EngineAudioService]'tir (`engine_audio_service.dart`);
/// ses motoru açılamazsa ya da ses kapalı üretimlerde [SilentAudioService]
/// kullanılır. Servis seçimi `bootstrap.dart`'tadır.
library;

import 'dart:ui' show AppLifecycleState;

import 'package:ilim_core/ilim_core.dart';

import 'sound_event.dart';

/// Arayüz sesleri servisi.
abstract interface class AudioService {
  /// Sesleri belleğe bir kez yükler (ikinci çağrı bir şey yapmaz).
  Future<void> preload();

  /// [event] sesini çalar. Beklenmez; ses yüklenmemişse, kategori kapalıysa ya
  /// da servis kapatılmışsa sessizce geçilir.
  void play(SoundEvent event);

  /// Ses tercihlerini uygular (profil değişince ya da ayar güncellenince).
  /// Genel susturma, ana ve alt anahtarlar, düzeyler ve arka plan seçimi
  /// buradan gelir; tercihler silinmez.
  void apply(SoundPrefs prefs);

  /// Arka plan kipini [mode] yapar (`apply`'ın içindeki seçimin kısa yolu).
  /// Ses ancak [startBackground] ile başlatılmışsa çalar.
  Future<void> setBackground(BackgroundMode mode);

  /// Tur ekranında arka plan sesini başlatır (tercihler izin veriyorsa).
  /// Ekran okuyucu açıkken ([screenReader]) çalmaz. Kesinti, kulaklık
  /// çıkarılması ya da uygulamanın arka plana gitmesiyle durmuş sesi yeniden
  /// başlatmak için de bu çağrılır; ses kendiliğinden devam etmez.
  void startBackground({bool screenReader = false});

  /// Arka plan sesini [fade] içinde kısıp durdurur.
  void stopBackground({Duration fade = const Duration(milliseconds: 800)});

  /// Metin okuma sürerken arka plan sesini belirgin kısar ([on]) ya da
  /// normal düzeyine döndürür.
  void duck(bool on);

  /// Uygulama yaşam döngüsü: `inactive` sesi kısar, `hidden` ve `paused`
  /// durdurur; `resumed` durmuş sesi kendiliğinden BAŞLATMAZ.
  void onLifecycle(AppLifecycleState state);

  /// Kaynakları bırakır.
  Future<void> dispose();
}

/// Ses çalmayan servis (motor açılamazsa ya da ses yokken).
final class SilentAudioService implements AudioService {
  /// Servis.
  const SilentAudioService();

  @override
  Future<void> preload() async {}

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
