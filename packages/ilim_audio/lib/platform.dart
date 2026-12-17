/// Gerçek eklenti bağdaştırıcıları (flutter_soloud, audio_session,
/// flutter_tts, HapticFeedback). YALNIZ uygulama (`bootstrap.dart`) import
/// eder; `ilim_features` ve saf kısım (`ilim_audio.dart`) eklentiye dokunmaz.
///
/// Kurulum sırası (bootstrap): `FlutterTtsPort` ve `SoloudSoundEngine`
/// oluşturulur; `PolicyAudioSessionManager(policy: ..., backend:
/// PluginAudioSessionBackend(...))` ile ses oturumu kurulur; servisin
/// `preload()`'ı eklentiler başladıktan sonra merkezi yapılandırmayı yapar.
library;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

import 'src/audio_session.dart';

export 'src/platform/android_noisy_channel.dart';
export 'src/platform/flutter_tts_port.dart';
export 'src/platform/platform_haptic_service.dart';
export 'src/platform/plugin_audio_session_backend.dart';
export 'src/platform/soloud_sound_engine.dart';

/// Çalışılan platformu bulur (`dart:io` gerekmez).
AudioPlatform currentAudioPlatform() {
  if (kIsWeb) return AudioPlatform.other;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => AudioPlatform.android,
    TargetPlatform.iOS => AudioPlatform.ios,
    _ => AudioPlatform.other,
  };
}
