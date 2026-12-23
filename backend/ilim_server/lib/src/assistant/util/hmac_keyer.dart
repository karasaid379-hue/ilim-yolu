/// Süreç ömrü gizli anahtarıyla HMAC-SHA256 (ADR 0024 §4, §12).
///
/// `installId`, IP adresi ve önbellek metni düz hâliyle bellekte anahtar
/// olarak tutulmaz. Gizli anahtar süreç başında rastgele üretilir, hiçbir
/// yere yazılmaz; süreç bitince eşlemeler de anlamını yitirir.
library;

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Değerleri gizli bir anahtarla HMAC'leyen yardımcı.
final class HmacKeyer {
  /// Rastgele 32 baytlık gizli anahtarla oluşturur.
  factory HmacKeyer.random([Random? random]) {
    final source = random ?? Random.secure();
    return HmacKeyer._(List<int>.generate(32, (_) => source.nextInt(256)));
  }

  /// Testte sabit anahtar için.
  factory HmacKeyer.withSecret(List<int> secret) {
    if (secret.length < 16) {
      throw ArgumentError('gizli anahtar en az 16 bayt olmalı');
    }
    return HmacKeyer._(List<int>.unmodifiable(secret));
  }

  HmacKeyer._(List<int> secret) : _hmac = Hmac(sha256, secret);

  final Hmac _hmac;

  /// [domain] ile ayrılmış HMAC (küçük harfli onaltılık). Aynı değer farklı
  /// alanlarda (ör. kurulum ve IP) farklı anahtar üretir.
  String key(String domain, String value) =>
      _hmac.convert(utf8.encode('$domain\u0000$value')).toString();
}
