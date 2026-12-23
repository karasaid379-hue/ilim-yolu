/// audio_session ile [AudioSessionBackend] uygulaması.
///
/// Android'de oturum ETKİNLEŞTİRİLMEZ ve kategori ayarlanmaz: `setActive(true)`
/// Android'de kalıcı ses odağı ister ve başka uygulamanın müziğini keser. Bu
/// sınıf politikaya ek olarak kendisi de iOS dışında `setActive` yapmaz
/// (çift güvence). Android'de `interruptions` odak istenmediğinden güvenilir
/// değildir. `becomingNoisy` de: audio_session 0.2.4 Android alıcısını yalnız
/// ses odağı alınınca kaydeder, bu yüzden Android'de olay uygulamanın kendi
/// yerel alıcısından ([AndroidNoisyChannel]) gelir; iOS'ta audio_session
/// akışı kullanılır.
library;

import 'dart:async';

import 'package:audio_session/audio_session.dart';

import '../audio_session.dart';
import 'android_noisy_channel.dart';

/// audio_session sarmalı.
final class PluginAudioSessionBackend implements AudioSessionBackend {
  /// Arka uç. [platform] yalnız iOS'ta oturuma dokunulmasını sağlar.
  /// [androidNoisy] testlerde sahte kanal vermek içindir.
  PluginAudioSessionBackend({required this.platform, this._androidNoisy});

  /// Çalışılan platform.
  final AudioPlatform platform;

  final AndroidNoisyChannel? _androidNoisy;
  AndroidNoisyChannel? _noisyChannel;
  final StreamController<SessionInterruption> _interruptions =
      StreamController<SessionInterruption>.broadcast();
  final StreamController<void> _noisy = StreamController<void>.broadcast();
  final List<StreamSubscription<Object?>> _subscriptions = [];
  AudioSession? _session;

  @override
  Stream<SessionInterruption> get interruptions => _interruptions.stream;

  @override
  Stream<void> get becomingNoisy => _noisy.stream;

  @override
  Future<void> init() async {
    if (platform == AudioPlatform.other) return;
    if (platform == AudioPlatform.android && _noisyChannel == null) {
      // Yerel alıcı eklentiden bağımsızdır: eklenti kurulamasa da çalışır.
      final channel = _noisyChannel = _androidNoisy ?? AndroidNoisyChannel();
      _subscriptions.add(channel.events.listen((_) => _noisy.add(null)));
      await channel.start();
    }
    if (_session != null) return;
    final session = await AudioSession.instance;
    _session = session;
    _subscriptions.add(
      session.interruptionEventStream.listen((event) {
        _interruptions.add(
          event.begin ? SessionInterruption.began : SessionInterruption.ended,
        );
      }),
    );
    // Android'de audio_session bu olayı ses odağı olmadan vermez (yukarıya
    // bakın); yinelenmesin diye yalnız iOS'ta dinlenir.
    if (platform == AudioPlatform.ios) {
      _subscriptions.add(
        session.becomingNoisyEventStream.listen((_) => _noisy.add(null)),
      );
    }
  }

  @override
  Future<void> setIosCategory(IosSessionCategory category) async {
    if (platform != AudioPlatform.ios) return;
    final session = _session ?? await AudioSession.instance;
    await session.configure(
      AudioSessionConfiguration(
        avAudioSessionCategory: switch (category) {
          IosSessionCategory.ambient => AVAudioSessionCategory.ambient,
        },
      ),
    );
  }

  @override
  Future<void> setActive({required bool active}) async {
    if (platform != AudioPlatform.ios) return;
    final session = _session ?? await AudioSession.instance;
    await session.setActive(active);
  }

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _noisyChannel?.dispose();
    _noisyChannel = null;
    await _interruptions.close();
    await _noisy.close();
  }
}
