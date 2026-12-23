/// [QuestionReadAloud]'un cihaz üstü metin okuma (flutter_tts) uygulaması.
///
/// Eklentiye yalnız [TtsPort] üzerinden dokunur; testler sahte port kullanır.
///
/// - Tamamlanma ve iptal `awaitSpeakCompletion` ile DEĞİL, işleyicilerle
///   (başladı / tamamlandı / iptal / hata) ve bir nesil sayacıyla izlenir.
/// - İptal olayı EŞZAMANSIZ gelir (Android onStop `handler.post` ile, iOS
///   didCancel kendi kuyruğundan): `stop()` döndükten sonra, hatta yeni okuma
///   başladıktan sonra gelebilir. Bu yüzden bir parça YALNIZ başlama olayı
///   (`onStart`) geldikten sonra "başladı" sayılır; başlamamış parça için
///   gelen tamamlandı/iptal olayları önceki okumaya aittir ve yok sayılır.
///   Hata olayı her durumda geçerlidir (motor hiç başlayamamış olabilir).
/// - `speak(focus: false)`: Android'de ses odağı istenmez.
/// - iOS oturum ve kategori ayarı bu sınıfta YAPILMAZ: her okumadan önce
///   [AudioSessionManager.prepareForSpeech] çağrılır ve eklentinin iOS
///   çağrıları yalnız oradaki politikadan türer.
/// - Hata dışarı sızmaz: `speak` normal tamamlanır ve nasıl bittiğini
///   [ReadAloudResult] ile bildirir (doğal bitiş / iptal / hata). [stop] kalan
///   parçaları iptal eder; `maxDuration` dolunca okuma durdurulur.
/// - Kesinti ve kulaklık çıkarılması okumayı durdurur; kendiliğinden devam
///   etmez.
library;

import 'dart:async';

import 'package:ilim_core/ilim_core.dart';

import 'audio_session.dart';
import 'tts_port.dart';
import 'tts_voice_selection.dart';

/// Cihaz üstü metin okuma ile soru okuyucu.
final class FlutterTtsQuestionReadAloud implements QuestionReadAloud {
  /// Okuyucu. [session] merkezi ses oturumu yöneticisidir.
  FlutterTtsQuestionReadAloud({required this._tts, required this._session}) {
    _tts.setHandlers(
      onStart: _onPartStarted,
      onComplete: () => _onPartEnded(ReadAloudResult.completed),
      onCancel: () => _onPartEnded(ReadAloudResult.cancelled),
      onError: (_) => _finishPart(ReadAloudResult.failed),
    );
    _subscriptions = [
      _session.interruptions.listen((event) {
        if (event == SessionInterruption.began) unawaited(stop());
      }),
      _session.becomingNoisy.listen((_) => unawaited(stop())),
    ];
  }

  final TtsPort _tts;
  final AudioSessionManager _session;
  late final List<StreamSubscription<void>> _subscriptions;

  int _generation = 0;
  Completer<ReadAloudResult>? _pending;

  /// Süren parça için başlama olayı geldi mi.
  bool _partStarted = false;
  ReadAloudCapabilities? _capabilities;
  TtsSelection _selection = const TtsSelection(TtsAvailability.unavailable);
  bool _prepared = false;

  @override
  String get id => 'flutter_tts';

  /// Son yetenek denetiminin sonucu. Yardım kartı hangi metni göstereceğini
  /// buradan seçer: Türkçe ses paketi yok mu ([TtsAvailability.languageMissing])
  /// yoksa yalnız ağ gerektiren ses mi ([TtsAvailability.onlineVoiceOnly]).
  TtsAvailability get availability => _selection.availability;

  @override
  Future<ReadAloudCapabilities> capabilities() async {
    final cached = _capabilities;
    if (cached != null) return cached;
    TtsSelection selection;
    try {
      selection = await _select();
    } on Object {
      selection = const TtsSelection(TtsAvailability.unavailable);
    }
    _selection = selection;
    final hasLanguage =
        selection.availability == TtsAvailability.ready ||
        selection.availability == TtsAvailability.onlineVoiceOnly;
    final capabilities = ReadAloudCapabilities(
      available: hasLanguage,
      onDevice: selection.onDevice,
      locales: hasLanguage ? const {readAloudLocaleTr} : const {},
    );
    // Yalnız çalışan durum saklanır: kullanıcı Türkçe ses paketini yükleyip
    // dönünce yeniden denetlenebilsin.
    if (selection.onDevice) {
      _capabilities = capabilities;
      _prepared = false;
    }
    return capabilities;
  }

  Future<TtsSelection> _select() async {
    switch (_tts.platform) {
      case AudioPlatform.android:
        final installed = await _tts.isLanguageInstalled(readAloudLocaleTr);
        final voices = installed ? await _tts.voices() : const <TtsVoice>[];
        return selectAndroidVoice(
          languageInstalled: installed,
          voices: voices,
          locale: readAloudLocaleTr,
        );
      case AudioPlatform.ios:
        // isLanguageInstalled yalnız Android'dedir (iOS'ta uygulanmamış).
        final available = await _tts.isLanguageAvailable(readAloudLocaleTr);
        return TtsSelection(
          available ? TtsAvailability.ready : TtsAvailability.languageMissing,
        );
      case AudioPlatform.other:
        return const TtsSelection(TtsAvailability.unavailable);
    }
  }

  Future<void> _prepare(String locale) async {
    if (_prepared) return;
    await _tts.setLanguage(locale);
    final voice = _selection.voice;
    if (voice != null) await _tts.setVoice(voice);
    _prepared = true;
  }

  @override
  Future<ReadAloudResult> speak(
    String text, {
    required String locale,
    Duration maxDuration = QuestionReadAloud.maxSpeakDuration,
  }) async {
    final parts = text
        .split('\n')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return ReadAloudResult.completed;
    final generation = await _beginSpeech();
    try {
      final caps = await capabilities();
      if (generation != _generation) return ReadAloudResult.cancelled;
      if (!const ReadAloudPolicy().enabled(caps) || !caps.supports(locale)) {
        return ReadAloudResult.failed;
      }
      await _prepare(locale);
      // iOS oturumu her okumadan önce yeniden uygulanır.
      await _session.prepareForSpeech(_tts);
      if (generation != _generation) return ReadAloudResult.cancelled;
      final timer = Timer(maxDuration, () {
        if (generation == _generation) unawaited(stop());
      });
      try {
        for (final part in parts) {
          if (generation != _generation) return ReadAloudResult.cancelled;
          final result = await _speakPart(part);
          if (result != ReadAloudResult.completed) {
            // Hata kendi başına bildirilir; iptal, durdurma ya da kesintidir.
            return result;
          }
        }
        return generation == _generation
            ? ReadAloudResult.completed
            : ReadAloudResult.cancelled;
      } finally {
        timer.cancel();
      }
    } on Object {
      // Hata dışarı sızmaz: sonuç `failed`; okuma evresi "Hazırım" ya da
      // süre ile biter.
      return ReadAloudResult.failed;
    }
  }

  /// Önceki okumayı iptal edip yeni okumanın nesil numarasını verir.
  Future<int> _beginSpeech() async {
    final wasSpeaking = _pending != null;
    final generation = ++_generation;
    _finishPart(ReadAloudResult.cancelled);
    if (wasSpeaking) {
      try {
        await _tts.stop();
      } on Object {
        // Durdurma hatası yeni okumayı engellemez.
      }
    }
    return generation;
  }

  /// Tek parçayı okur; sonucunu verir.
  Future<ReadAloudResult> _speakPart(String part) async {
    final completer = Completer<ReadAloudResult>();
    _pending = completer;
    _partStarted = false;
    try {
      await _tts.speak(part, focus: false);
    } on Object {
      if (identical(_pending, completer)) _finishPart(ReadAloudResult.failed);
    }
    return completer.future;
  }

  void _onPartStarted() {
    if (_pending != null) _partStarted = true;
  }

  /// Tamamlandı/iptal olayı: yalnız başlamış parça için geçerlidir. Başlamamış
  /// parça için gelen olay (önceki okumanın geç iptali) yok sayılır.
  void _onPartEnded(ReadAloudResult result) {
    if (_pending == null || !_partStarted) return;
    _finishPart(result);
  }

  void _finishPart(ReadAloudResult result) {
    final pending = _pending;
    _pending = null;
    _partStarted = false;
    if (pending != null && !pending.isCompleted) pending.complete(result);
  }

  @override
  Future<void> stop() async {
    _generation++;
    _finishPart(ReadAloudResult.cancelled);
    try {
      await _tts.stop();
    } on Object {
      // Durdurma hatası yutulur.
    }
  }

  /// Dinleyicileri bırakır ve okumayı durdurur.
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await stop();
  }
}
