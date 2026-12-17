/// Android "kulaklık çıkarıldı" (`ACTION_AUDIO_BECOMING_NOISY`) kanalı.
///
/// `audio_session` 0.2.4, Android'de bu olayı yalnız ses odağı başarıyla
/// alındıysa (`requestAudioFocus` sonrası `registerNoisyReceiver`) iletir.
/// Bu uygulama Android'de ses odağı İSTEMEZ (müzikle karışma kararı, ADR
/// 0018), dolayısıyla eklenti akışı hiç olay vermez. Bu yüzden uygulama kendi
/// küçük yerel alıcısını kullanır: native taraf
/// `apps/ilim_yolu/android/.../AudioRouteChannel.kt` içindedir; izin
/// GEREKMEZ, ses odağı istenmez, veri cihazdan çıkmaz.
///
/// Protokol (kanal [androidAudioRouteChannelName]):
/// - Dart → native `watchBecomingNoisy`: alıcıyı kaydeder;
/// - Dart → native `unwatchBecomingNoisy`: alıcıyı kaldırır;
/// - native → Dart `becomingNoisy`: kulaklık çıkarıldı.
///
/// Kanal kayıtlı değilse (test, başka platform) `MissingPluginException`
/// yutulur ve akış hiç olay vermez; çökme yoktur.
library;

import 'dart:async';

import 'package:flutter/services.dart';

/// Kanalın adı.
const String androidAudioRouteChannelName = 'ilim/audio_route';

/// Dart → native: kulaklık çıkarma alıcısını kaydet.
const String watchBecomingNoisyMethod = 'watchBecomingNoisy';

/// Dart → native: alıcıyı kaldır.
const String unwatchBecomingNoisyMethod = 'unwatchBecomingNoisy';

/// native → Dart: kulaklık çıkarıldı.
const String becomingNoisyMethod = 'becomingNoisy';

/// Yerel kulaklık-çıkarıldı kaynağı.
final class AndroidNoisyChannel {
  /// Kaynak. [channel] testlerde sahte kanal vermek içindir.
  AndroidNoisyChannel({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(androidAudioRouteChannelName);

  final MethodChannel _channel;
  final StreamController<void> _events = StreamController<void>.broadcast();
  bool _watching = false;

  /// Kulaklık çıkarıldığında olay verir.
  Stream<void> get events => _events.stream;

  /// Dinlemeyi başlatır. Kanal yoksa ya da çağrı başarısızsa sessizce
  /// vazgeçer (akış boş kalır).
  Future<void> start() async {
    if (_watching) return;
    _watching = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == becomingNoisyMethod && !_events.isClosed) {
        _events.add(null);
      }
      return null;
    });
    try {
      await _channel.invokeMethod<void>(watchBecomingNoisyMethod);
    } on MissingPluginException {
      // Kanal kayıtlı değil: olay gelmez.
    } on PlatformException {
      // Alıcı kaydedilemedi: olay gelmez.
    }
  }

  /// Dinlemeyi bırakır ve akışı kapatır.
  Future<void> dispose() async {
    if (_watching) {
      _watching = false;
      _channel.setMethodCallHandler(null);
      try {
        await _channel.invokeMethod<void>(unwatchBecomingNoisyMethod);
      } on MissingPluginException {
        // Kanal kayıtlı değil.
      } on PlatformException {
        // Alıcı zaten yok.
      }
    }
    await _events.close();
  }
}
