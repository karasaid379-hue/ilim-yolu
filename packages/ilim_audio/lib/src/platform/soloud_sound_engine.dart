/// flutter_soloud ile [SoundEngine] uygulaması.
///
/// Yalnız `loadAsset` (paketin kendi asset'leri) kullanılır; ağdan yükleme
/// API'leri KULLANILMAZ ve flutter_soloud'un `src/` dosyaları içe aktarılmaz
/// (ADR 0018; `test/dependency_rules_test.dart` denetler).
library;

import 'dart:async';

import 'package:flutter_soloud/flutter_soloud.dart' as soloud;

import '../sound_engine.dart';

final class _SoloudSound implements SoundHandle {
  _SoloudSound(this.key, this.source);

  @override
  final String key;

  final soloud.AudioSource source;
}

final class _SoloudVoice implements VoiceHandle {
  _SoloudVoice(this.handle);

  final soloud.SoundHandle handle;
}

/// flutter_soloud tabanlı ses motoru.
///
/// Efektler belleğe açılır (düşük gecikme); arka plan döngüleri diskten
/// akıtılır (uzun dosyanın tamamı belleğe çözülmesin). Akıtılan döngünün
/// dikişsizliği cihazda dinlenir (bkz. `assets/sounds/OKU-BENI.md`).
final class SoloudSoundEngine implements SoundEngine {
  /// Motor. [engine] testlerde başka bir örnek vermek içindir.
  SoloudSoundEngine({soloud.SoLoud? engine})
    : _engine = engine ?? soloud.SoLoud.instance;

  final soloud.SoLoud _engine;
  final List<soloud.AudioSource> _sources = [];
  bool _initialized = false;

  @override
  Future<bool> init() async {
    try {
      await _engine.init();
      _initialized = true;
    } on Object {
      _initialized = false;
    }
    return _initialized;
  }

  @override
  Future<SoundHandle?> loadAsset(String key, {bool streaming = false}) async {
    if (!_initialized) return null;
    try {
      final source = await _engine.loadAsset(
        key,
        mode: streaming ? soloud.LoadMode.disk : soloud.LoadMode.memory,
      );
      _sources.add(source);
      return _SoloudSound(key, source);
    } on Object {
      // Dosya yok ya da çözülemedi: çağıran tek uyarı yazar.
      return null;
    }
  }

  @override
  VoiceHandle? play(SoundHandle sound, {required double volume}) {
    if (!_initialized || sound is! _SoloudSound) return null;
    return _SoloudVoice(_engine.play(sound.source, volume: volume));
  }

  @override
  VoiceHandle? playLoop(
    SoundHandle sound, {
    required double volume,
    Duration fadeIn = Duration.zero,
  }) {
    if (!_initialized || sound is! _SoloudSound) return null;
    return _SoloudVoice(
      _engine.play(sound.source, volume: volume, looping: true, fadeIn: fadeIn),
    );
  }

  @override
  void setVolume(
    VoiceHandle voice,
    double volume, {
    Duration fade = Duration.zero,
  }) {
    if (!_initialized || voice is! _SoloudVoice) return;
    if (fade > Duration.zero) {
      _engine.fadeVolume(voice.handle, volume, fade);
    } else {
      _engine.setVolume(voice.handle, volume);
    }
  }

  @override
  void fadeOut(VoiceHandle voice, Duration duration) {
    if (!_initialized || voice is! _SoloudVoice) return;
    unawaited(
      _engine.stop(voice.handle, fadeOut: duration).catchError((Object _) {}),
    );
  }

  @override
  void stop(VoiceHandle voice) {
    if (!_initialized || voice is! _SoloudVoice) return;
    unawaited(_engine.stop(voice.handle).catchError((Object _) {}));
  }

  @override
  Future<void> dispose() async {
    if (!_initialized) return;
    _initialized = false;
    try {
      for (final source in _sources) {
        await _engine.disposeSource(source);
      }
      _sources.clear();
      _engine.deinit();
    } on Object {
      // Kapanışta hata önemsizdir.
    }
  }
}
