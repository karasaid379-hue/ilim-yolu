/// Testler için tur yardımcıları (sahte soru okuyucu). Üretim kodu bu
/// kütüphaneyi içe aktarmaz.
library;

import 'dart:async';

import 'package:meta/meta.dart';

import 'src/round/question_read_aloud.dart';

/// Kaydedilen bir `speak` çağrısı.
@immutable
final class ReadAloudCall {
  /// Çağrı.
  const ReadAloudCall({
    required this.text,
    required this.locale,
    required this.maxDuration,
  });

  /// Okunan metin.
  final String text;

  /// Dil.
  final String locale;

  /// En uzun okuma süresi.
  final Duration maxDuration;

  @override
  String toString() => 'ReadAloudCall($text, $locale, $maxDuration)';
}

/// Elle yönetilen sahte soru okuyucu.
final class FakeQuestionReadAloud implements QuestionReadAloud {
  /// Okuyucu. [holdSpeaking] `true` ise `speak`, [finish] ya da [stop]
  /// çağrılana kadar bekler.
  FakeQuestionReadAloud({
    ReadAloudCapabilities? capabilities,
    this.holdSpeaking = false,
  }) : capabilitiesValue =
           capabilities ??
           ReadAloudCapabilities(
             available: true,
             onDevice: true,
             locales: const [readAloudLocaleTr],
           );

  /// Bildirilecek yetenekler.
  ReadAloudCapabilities capabilitiesValue;

  /// `speak` bitişi elle mi tetiklenir.
  bool holdSpeaking;

  /// `speak` çağrıları, sırayla.
  final List<ReadAloudCall> speakCalls = [];

  /// `stop` çağrı sayısı.
  int stopCalls = 0;

  Completer<ReadAloudResult>? _pending;

  /// `holdSpeaking` kapalıyken `speak`'in döndüğü sonuç.
  ReadAloudResult immediateResult = ReadAloudResult.completed;

  /// Şu an okuma sürüyor mu.
  bool get isSpeaking => _pending != null;

  @override
  String get id => 'fake';

  @override
  Future<ReadAloudCapabilities> capabilities() async => capabilitiesValue;

  @override
  Future<ReadAloudResult> speak(
    String text, {
    required String locale,
    Duration maxDuration = QuestionReadAloud.maxSpeakDuration,
  }) {
    speakCalls.add(
      ReadAloudCall(text: text, locale: locale, maxDuration: maxDuration),
    );
    if (!holdSpeaking) return Future.value(immediateResult);
    return (_pending = Completer<ReadAloudResult>()).future;
  }

  /// Süren okumayı [result] ile bitirir (varsayılan: doğal bitiş).
  void finish([ReadAloudResult result = ReadAloudResult.completed]) {
    _pending?.complete(result);
    _pending = null;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    finish(ReadAloudResult.cancelled);
  }
}
