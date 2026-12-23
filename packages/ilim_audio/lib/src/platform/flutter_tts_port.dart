/// flutter_tts ile [TtsPort] uygulaması.
///
/// iOS çağrıları (`setSharedInstance`, `setIosAudioCategory`) yalnız
/// `AudioSessionPolicy.applyToTts` içinden gelir. `awaitSpeakCompletion`
/// kullanılmaz (güvenilir değil); bitiş işleyicilerle bildirilir.
library;

import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../audio_session.dart';
import '../tts_port.dart';

/// flutter_tts sarmalı.
final class FlutterTtsPort implements TtsPort {
  /// Eklenti sarmalı. [tts] testlerde başka bir örnek vermek içindir.
  FlutterTtsPort({required this.platform, FlutterTts? tts})
    : _tts = tts ?? FlutterTts();

  @override
  final AudioPlatform platform;

  final FlutterTts _tts;

  @override
  void setHandlers({
    required void Function() onStart,
    required void Function() onComplete,
    required void Function() onCancel,
    required void Function(String message) onError,
  }) {
    _tts
      ..setStartHandler(onStart)
      ..setCompletionHandler(onComplete)
      ..setCancelHandler(onCancel)
      ..setErrorHandler((Object? message) => onError('$message'));
  }

  @override
  Future<bool> isLanguageInstalled(String locale) async {
    // Yalnız Android'de vardır; iOS'ta MissingPluginException olurdu.
    if (platform != AudioPlatform.android) return false;
    try {
      return await _tts.isLanguageInstalled(locale) == true;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> isLanguageAvailable(String locale) async {
    try {
      return await _tts.isLanguageAvailable(locale) == true;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<List<TtsVoice>> voices() async {
    final Object? raw;
    try {
      raw = await _tts.getVoices as Object?;
    } on MissingPluginException {
      return const [];
    }
    if (raw is! List<Object?>) return const [];
    return [for (final item in raw) ?TtsVoice.fromPlatform(item)];
  }

  @override
  Future<void> setLanguage(String locale) async {
    await _tts.setLanguage(locale);
  }

  @override
  Future<void> setVoice(TtsVoice voice) async {
    await _tts.setVoice(<String, String>{
      'name': voice.name,
      'locale': voice.locale,
    });
  }

  @override
  Future<void> setSharedInstance(bool shared) async {
    if (platform != AudioPlatform.ios) return;
    await _tts.setSharedInstance(shared);
  }

  @override
  Future<void> setIosAudioCategory(IosSessionCategory category) async {
    if (platform != AudioPlatform.ios) return;
    await _tts.setIosAudioCategory(switch (category) {
      IosSessionCategory.ambient => IosTextToSpeechAudioCategory.ambient,
    }, const <IosTextToSpeechAudioCategoryOptions>[]);
  }

  @override
  Future<void> speak(String text, {bool focus = false}) async {
    await _tts.speak(text, focus: focus);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }
}
