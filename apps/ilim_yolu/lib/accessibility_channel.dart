/// iOS "şeffaflığı azalt" ayarını Dart'a taşıyan platform kanalı.
///
/// iOS tarafı `ios/Runner/AppDelegate.swift` içindedir
/// (`UIAccessibility.isReduceTransparencyEnabled` ve değişim bildirimi).
/// Android'de böyle bir ayar yoktur ve kanal kayıtlı değildir: çağrı
/// `MissingPluginException` verir ve değer `false` sayılır. Kanal hatası
/// uygulamayı etkilemez. Ağ yoktur; değer cihazdan çıkmaz.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_features/ilim_features.dart';

/// Kanalın adı.
const String accessibilityChannelName = 'ilim/accessibility';

/// Dart → iOS: şeffaflığı azalt şu an açık mı (`bool`).
const String reduceTransparencyMethod = 'reduceTransparency';

/// iOS → Dart: ayar değişti (`bool` bağımsız değişkeni).
const String reduceTransparencyChangedMethod = 'reduceTransparencyChanged';

/// Erişilebilirlik kanalı.
class AccessibilityChannel {
  /// Kanal. [channel] testlerde sahte kanal vermek içindir.
  AccessibilityChannel({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(accessibilityChannelName);

  final MethodChannel _channel;

  /// Platformda şeffaflığı azalt açık mı. Kanal yoksa (Android) ya da çağrı
  /// başarısızsa `false`.
  Future<bool> reduceTransparency() async {
    try {
      return await _channel.invokeMethod<bool>(reduceTransparencyMethod) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Ayar değişince [onChanged] çağrılır.
  void listen(void Function({required bool enabled}) onChanged) {
    _channel.setMethodCallHandler((call) async {
      if (call.method != reduceTransparencyChangedMethod) return null;
      final value = call.arguments;
      if (value is bool) onChanged(enabled: value);
      return null;
    });
  }

  /// Dinlemeyi bırakır.
  void stopListening() => _channel.setMethodCallHandler(null);
}

/// Erişilebilirlik kanalı; testler sahte kanalla değiştirir.
final accessibilityChannelProvider = Provider<AccessibilityChannel>(
  (ref) => AccessibilityChannel(),
);

/// Platformun "şeffaflığı azalt" değeri: açılışta bir kez sorulur, sonra
/// iOS'un değişim bildirimiyle güncellenir.
final platformReduceTransparencySourceProvider =
    NotifierProvider<PlatformReduceTransparencyNotifier, bool>(
      PlatformReduceTransparencyNotifier.new,
    );

/// [platformReduceTransparencySourceProvider]'ın denetleyicisi.
class PlatformReduceTransparencyNotifier extends Notifier<bool> {
  bool _changedByPlatform = false;

  @override
  bool build() {
    final channel = ref.watch(accessibilityChannelProvider);
    channel.listen(({required enabled}) {
      _changedByPlatform = true;
      _set(enabled);
    });
    ref.onDispose(channel.stopListening);
    unawaited(
      channel.reduceTransparency().then((value) {
        // Bildirim sorgudan önce geldiyse daha yeni olan odur.
        if (!_changedByPlatform) _set(value);
      }),
    );
    return false;
  }

  void _set(bool value) {
    if (!ref.mounted || state == value) return;
    state = value;
  }
}

/// [platformReduceTransparencyProvider]'ı kanala bağlar (uygulama katmanı).
final platformReduceTransparencyOverride = platformReduceTransparencyProvider
    .overrideWith((ref) => ref.watch(platformReduceTransparencySourceProvider));
