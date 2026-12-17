/// [AudioService]'in gerçek uygulaması: ses motoru ve ses oturumu portlarının
/// üzerinde çalışır. İkinci bir ses servisi yoktur.
///
/// Davranış (docs/07-ses-tasarimi.md):
/// - Sesler `preload` ile bir kez yüklenir; her dokunuşta dosya okunmaz.
///   Eksik dosya için dosya başına BİR uyarı yazılır, uygulama çökmez. Motor
///   açılamazsa servis sessiz çalışır.
/// - Efekt ve arka plan düzeyleri BAĞIMSIZDIR: `10^(dB/20) × yüzde`.
///   Rastgele perde ya da düzey oynaması yoktur.
/// - Aynı efekt 80 ms'den kısa aralıkla tekrar çalmaz. Geri bildirim (doğru,
///   yanlış, süre doldu) tek kanaldan çalar: yenisi öncekini keser.
/// - Arka plan sesi yalnız `startBackground` ile (tur ekranında) çalar;
///   `inactive` kısar, `hidden`/`paused` durdurur; kesinti ve kulaklık
///   çıkarılması durdurur. Hiçbiri kendiliğinden devam etmez: tur sürerken
///   denetleyici `startBackground`'u yeniden çağırır.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show AppLifecycleState;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:ilim_core/ilim_core.dart';

import 'audio_service.dart';
import 'audio_session.dart';
import 'sound_assets.dart';
import 'sound_category.dart';
import 'sound_engine.dart';
import 'sound_event.dart';

/// Gerçek ses servisi.
final class EngineAudioService implements AudioService {
  /// Servis. [clock] monotonik bir süre kaynağıdır (cihaz saati değil);
  /// [warn] uyarı yazıcısıdır (varsayılan `debugPrint`).
  EngineAudioService({
    required this._engine,
    required this._session,
    this._assets = const SoundAssets(),
    this._prefs = const SoundPrefs(),
    Duration Function()? clock,
    void Function(String message)? warn,
  }) : _clock = clock ?? _monotonicClock(),
       _warn = warn ?? debugPrint;

  /// Aynı efektin tekrar çalması için en kısa aralık.
  static const Duration minRepeatInterval = Duration(milliseconds: 80);

  /// Metin okuma sürerken arka plan çarpanı (yaklaşık −12 dB).
  static const double duckFactor = 0.25;

  /// Uygulama `inactive` iken arka plan çarpanı.
  static const double dimFactor = 0.3;

  /// Arka plan başlarken yumuşak giriş.
  static const Duration backgroundFadeIn = Duration(milliseconds: 800);

  /// Kısma ve düzey değişimi geçişi.
  static const Duration levelFade = Duration(milliseconds: 250);

  /// Susturma, kesinti ve yaşam döngüsü kaynaklı durmada kısılma süresi.
  static const Duration interruptFade = Duration(milliseconds: 400);

  final SoundEngine _engine;
  final AudioSessionManager _session;
  final SoundAssets _assets;
  final Duration Function() _clock;
  final void Function(String message) _warn;

  SoundPrefs _prefs;
  Future<void>? _preloaded;
  bool _ready = false;
  bool _disposed = false;

  final Map<SoundEvent, SoundHandle> _effects = {};
  final Map<SoundEvent, SoundHandle> _alternatives = {};
  final Map<BackgroundMode, SoundHandle> _loops = {};
  final Map<BackgroundMode, Future<void>> _loopLoads = {};
  final Set<String> _warned = {};
  final Map<SoundEvent, Duration> _lastPlayed = {};

  VoiceHandle? _feedbackVoice;
  VoiceHandle? _loopVoice;
  BackgroundMode? _loopMode;

  bool _backgroundRequested = false;
  bool _screenReader = false;
  bool _suspended = false;
  bool _ducked = false;
  bool _dimmed = false;

  StreamSubscription<SessionInterruption>? _interruptionSub;
  StreamSubscription<void>? _noisySub;

  static Duration Function() _monotonicClock() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  /// dB değerinin çizgisel kazancı.
  static double linearGain(num db) => math.pow(10, db / 20).toDouble();

  /// [event] için motora verilen düzey: olayın göreli düzeyi × efekt düzeyi.
  double effectVolume(SoundEvent event) =>
      linearGain(event.gainDb) * SoundRules.volumeFraction(_prefs.sfxVolume);

  /// Arka plan döngüsünün motora verilen düzeyi: kipin göreli düzeyi × arka
  /// plan düzeyi × (kısma ve `inactive` çarpanları). Efekt düzeyinden
  /// BAĞIMSIZDIR.
  double backgroundVolume(BackgroundMode mode) {
    final db = mode.gainDb;
    if (db == null) return 0;
    var volume =
        linearGain(db) * SoundRules.volumeFraction(_prefs.backgroundVolume);
    if (_ducked) volume *= duckFactor;
    if (_dimmed) volume *= dimFactor;
    return volume;
  }

  @override
  Future<void> preload() => _preloaded ??= _preload();

  Future<void> _preload() async {
    if (_disposed) return;
    var opened = false;
    try {
      opened = await _engine.init();
    } on Object {
      opened = false;
    }
    if (_disposed) return;
    if (!opened) {
      _warnOnce(
        'engine',
        'ilim_audio: ses motoru açılamadı, sessiz çalışılıyor',
      );
    }
    // Bütün eklentiler başladıktan sonra merkezi oturum yapılandırılır; motor
    // açılamasa da metin okuma bu oturumdan yararlanır.
    await _configureSession();
    if (_disposed || !opened) return;
    _ready = true;
    await Future.wait([
      for (final event in SoundEvent.values) _loadEffect(event),
      for (final event in _assets.alternativeEvents) _loadAlternative(event),
    ]);
    final mode = _prefs.background.mode;
    if (mode != BackgroundMode.off) await _ensureLoop(mode);
    _syncBackground();
  }

  Future<void> _configureSession() async {
    try {
      await _session.configure();
    } on Object {
      _warnOnce('session', 'ilim_audio: ses oturumu yapılandırılamadı');
    }
    if (_disposed) return;
    _interruptionSub ??= _session.interruptions.listen((event) {
      if (event == SessionInterruption.began) _suspend();
    });
    _noisySub ??= _session.becomingNoisy.listen((_) => _suspend());
  }

  Future<void> _loadEffect(SoundEvent event) async {
    final sound = await _load(_assets.effectKey(event));
    if (sound != null) _effects[event] = sound;
  }

  Future<void> _loadAlternative(SoundEvent event) async {
    final key = _assets.alternativeKey(event);
    if (key == null) return;
    final sound = await _load(key);
    if (sound != null) _alternatives[event] = sound;
  }

  Future<SoundHandle?> _load(String key, {bool streaming = false}) async {
    try {
      final sound = await _engine.loadAsset(key, streaming: streaming);
      if (sound != null) return sound;
    } on Object {
      // Aşağıda tek uyarıya çevrilir.
    }
    _warnOnce(key, 'ilim_audio: ses dosyası yüklenemedi: ${_fileName(key)}');
    return null;
  }

  /// [mode] döngüsünü bir kez yükler. Aday uzantılar sırayla denenir; hiçbiri
  /// yoksa dosya başına tek uyarı yazılır.
  Future<void> _ensureLoop(BackgroundMode mode) =>
      _loopLoads[mode] ??= _loadLoop(mode);

  Future<void> _loadLoop(BackgroundMode mode) async {
    final keys = _assets.loopKeys(mode);
    for (final key in keys) {
      try {
        final sound = await _engine.loadAsset(key, streaming: true);
        if (sound != null) {
          _loops[mode] = sound;
          return;
        }
      } on Object {
        // Sıradaki uzantı denenir.
      }
    }
    if (keys.isNotEmpty) {
      _warnOnce(
        'loop:${mode.name}',
        'ilim_audio: arka plan sesi yüklenemedi: '
            '${SoundAssets.stemOfKey(keys.first)}',
      );
    }
  }

  @override
  void play(SoundEvent event) {
    if (!_ready || _disposed) return;
    if (!SoundRules.effectAudible(_prefs, event.category)) return;
    final sound = _soundFor(event);
    if (sound == null) return;
    final now = _clock();
    final last = _lastPlayed[event];
    if (last != null && now - last < minRepeatInterval) return;
    _lastPlayed[event] = now;
    if (event.isFeedback) _cutFeedback();
    final voice = _guard<VoiceHandle?>(
      () => _engine.play(sound, volume: effectVolume(event)),
    );
    if (event.isFeedback) _feedbackVoice = voice;
  }

  SoundHandle? _soundFor(SoundEvent event) {
    if (_prefs.instrumentFree) {
      final alternative = _alternatives[event];
      if (alternative != null) return alternative;
    }
    return _effects[event];
  }

  void _cutFeedback() {
    final voice = _feedbackVoice;
    _feedbackVoice = null;
    if (voice != null) _guard(() => _engine.stop(voice));
  }

  @override
  void apply(SoundPrefs prefs) {
    if (_disposed) return;
    _prefs = prefs;
    if (prefs.muted) _cutFeedback();
    final mode = prefs.background.mode;
    if (mode != BackgroundMode.off && _ready) {
      // Yeni kipin döngüsü yüklenince eşitlenir; yüklüyse hemen.
      unawaited(_ensureLoop(mode).then((_) => _syncBackground()));
    }
    _syncBackground();
  }

  @override
  Future<void> setBackground(BackgroundMode mode) async =>
      apply(_prefs.copyWith(background: mode.sound));

  @override
  void startBackground({bool screenReader = false}) {
    if (_disposed) return;
    _backgroundRequested = true;
    _screenReader = screenReader;
    _suspended = false;
    final mode = _prefs.background.mode;
    if (mode != BackgroundMode.off && _ready) {
      unawaited(_ensureLoop(mode).then((_) => _syncBackground()));
    }
    _syncBackground();
  }

  @override
  void stopBackground({Duration fade = const Duration(milliseconds: 800)}) {
    _backgroundRequested = false;
    _stopLoop(fade);
  }

  @override
  void duck(bool on) {
    if (_ducked == on) return;
    _ducked = on;
    _syncBackground();
  }

  @override
  void onLifecycle(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
        _dimmed = true;
        _syncBackground();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _dimmed = true;
        _suspend();
      case AppLifecycleState.resumed:
        // Yalnız kısılmış ses eski düzeyine döner; durmuş ses kendiliğinden
        // BAŞLAMAZ (denetleyici tur sürerken startBackground'u çağırır).
        _dimmed = false;
        _syncBackground();
    }
  }

  /// Kesinti, kulaklık çıkarılması ya da arka plana gitme: arka plan sesi ve
  /// süren geri bildirim durur; yeniden `startBackground` gelene kadar susar.
  void _suspend() {
    if (_disposed) return;
    _suspended = true;
    _cutFeedback();
    _syncBackground();
  }

  /// Arka plan döngüsünü tercihlere ve duruma göre eşitler.
  void _syncBackground() {
    if (!_ready || _disposed) return;
    final audible =
        _backgroundRequested &&
        !_suspended &&
        SoundRules.backgroundAudible(_prefs, screenReader: _screenReader);
    if (!audible) {
      _stopLoop(interruptFade);
      return;
    }
    final mode = _prefs.background.mode;
    final sound = _loops[mode];
    if (sound == null) {
      // Henüz yüklenmedi (yüklenince yeniden eşitlenir) ya da dosya yok.
      if (_loopMode != null) _stopLoop(interruptFade);
      return;
    }
    final volume = backgroundVolume(mode);
    final playing = _loopVoice;
    if (playing != null && _loopMode == mode) {
      _guard(() => _engine.setVolume(playing, volume, fade: levelFade));
      return;
    }
    _stopLoop(interruptFade);
    _loopVoice = _guard<VoiceHandle?>(
      () => _engine.playLoop(sound, volume: volume, fadeIn: backgroundFadeIn),
    );
    _loopMode = _loopVoice == null ? null : mode;
  }

  void _stopLoop(Duration fade) {
    final voice = _loopVoice;
    _loopVoice = null;
    _loopMode = null;
    if (voice == null) return;
    _guard(
      () => fade > Duration.zero
          ? _engine.fadeOut(voice, fade)
          : _engine.stop(voice),
    );
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _interruptionSub?.cancel();
    await _noisySub?.cancel();
    _interruptionSub = null;
    _noisySub = null;
    try {
      await _preloaded;
    } on Object {
      // Yükleme hatası zaten uyarıya çevrildi.
    }
    _stopLoop(Duration.zero);
    _cutFeedback();
    try {
      await _engine.dispose();
    } on Object {
      // Kapanışta hata önemsizdir.
    }
  }

  T? _guard<T>(T Function() body) {
    try {
      return body();
    } on Object catch (error) {
      _warnOnce(
        'guard:${error.runtimeType}',
        'ilim_audio: ses hatası: '
            '${error.runtimeType}',
      );
      return null;
    }
  }

  void _warnOnce(String id, String message) {
    if (_warned.add(id)) _warn(message);
  }

  static String _fileName(String key) => key.split('/').last;
}
