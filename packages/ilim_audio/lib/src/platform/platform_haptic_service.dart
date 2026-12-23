/// Flutter'ın yerleşik `HapticFeedback` sınıfıyla titreşim servisi.
library;

import 'package:flutter/services.dart';
import 'package:ilim_core/ilim_core.dart';

import '../audio_service.dart';
import '../sound_event.dart';

/// Profilin titreşim ayarına uyan titreşim servisi. İzin gerektirmez.
final class PlatformHapticService implements HapticService {
  /// Servis.
  PlatformHapticService({this.enabled = true});

  /// Titreşim açık mı (profil ayarı).
  bool enabled;

  /// Profil tercihlerini uygular (`haptics`).
  void apply(SoundPrefs prefs) => enabled = prefs.haptics;

  @override
  void trigger(HapticKind kind) {
    if (!enabled) return;
    switch (kind) {
      case HapticKind.none:
        return;
      case HapticKind.light:
        _run(HapticFeedback.lightImpact);
      case HapticKind.medium:
        _run(HapticFeedback.mediumImpact);
    }
  }

  void _run(Future<void> Function() impact) {
    // Titreşim hatası uygulamayı etkilemez.
    impact().catchError((Object _) {});
  }
}
