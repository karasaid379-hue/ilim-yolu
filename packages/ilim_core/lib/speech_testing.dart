/// Testler için sahte konuşma tanıyıcı. Üretim kodu bu kütüphaneyi içe
/// aktarmaz.
library;

import 'dart:async';

import 'src/assistant/speech.dart';

/// Elle yönetilen sahte tanıyıcı: yetenekler, izin ve "duyulacak" metin
/// testte verilir.
final class FakeSpeechRecognizer implements SpeechRecognizer {
  /// Tanıyıcı.
  FakeSpeechRecognizer({
    SpeechCapabilities? capabilities,
    this.permissionState = SpeechPermission.granted,
    this.permissionAnswer = SpeechPermission.granted,
    this.heard = '',
  }) : capabilitiesValue =
           capabilities ??
           SpeechCapabilities(
             available: true,
             onDevice: true,
             locales: const [speechLocaleTr],
           );

  /// Bildirilecek yetenekler.
  SpeechCapabilities capabilitiesValue;

  /// İznin şu anki durumu.
  SpeechPermission permissionState;

  /// İzin istenince verilecek cevap.
  SpeechPermission permissionAnswer;

  /// Dinlenince "duyulan" metin.
  String heard;

  /// `listen` çağrıları (dil, süre).
  final List<(String, Duration)> listenCalls = [];

  /// `stop` çağrı sayısı.
  int stopCalls = 0;

  Completer<String>? _pending;

  /// `true` ise `listen`, [finish] ya da [stop] çağrılana kadar bekler.
  bool holdListening = false;

  @override
  String get id => 'fake';

  @override
  Future<SpeechCapabilities> capabilities() async => capabilitiesValue;

  @override
  Future<SpeechPermission> permission() async => permissionState;

  @override
  Future<SpeechPermission> requestPermission() async =>
      permissionState = permissionAnswer;

  @override
  Future<String> listen({
    required String locale,
    Duration maxDuration = SpeechRecognizer.maxListenDuration,
  }) {
    listenCalls.add((locale, maxDuration));
    if (!holdListening) return Future.value(heard);
    return (_pending = Completer<String>()).future;
  }

  /// Bekleyen dinlemeyi [heard] ile bitirir.
  void finish() {
    _pending?.complete(heard);
    _pending = null;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    finish();
  }
}
