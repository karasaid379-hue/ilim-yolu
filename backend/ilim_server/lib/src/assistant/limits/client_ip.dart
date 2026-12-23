/// İstemci IP adresinin belirlenmesi (B5 görev 12; ADR 0024 §4).
///
/// `X-Forwarded-For` yalnız bağlantının uzak adresi yapılandırmadaki
/// güvenilir vekillerden biriyse okunur. Zincir sağdan sola yürünür ve
/// güvenilir olmayan ilk adres alınır (istemci soldaki değerleri
/// uydurabilir). Güvenilir vekil yoksa her zaman uzak adres kullanılır.
///
/// Hız sınırı anahtarı [ipRateKey] ile üretilir: IPv6'da tek cihaz /64
/// önekinin tamamını kullanabildiği için önek sayılır; IPv4 eşlemeli IPv6
/// adresi IPv4'e indirgenir.
library;

import 'dart:io' show InternetAddress, InternetAddressType;

/// Hız sınırında kullanılan adres anahtarı (HMAC'lenmeden önce): IPv4
/// olduğu gibi, IPv6 /64 öneki (`xxxx:xxxx:xxxx:xxxx::/64`), IPv4 eşlemeli
/// IPv6 (`::ffff:a.b.c.d`) IPv4. Çözülemeyen değer olduğu gibi döner.
String ipRateKey(String address) {
  final parsed = InternetAddress.tryParse(address.trim());
  if (parsed == null) return address;
  if (parsed.type == InternetAddressType.IPv4) return parsed.address;
  final raw = parsed.rawAddress;
  if (raw.length != 16) return parsed.address;
  final mapped =
      raw.take(10).every((b) => b == 0) && raw[10] == 0xff && raw[11] == 0xff;
  if (mapped) return raw.sublist(12).join('.');
  final groups = [
    for (var i = 0; i < 8; i += 2)
      ((raw[i] << 8) | raw[i + 1]).toRadixString(16),
  ];
  return '${groups.join(':')}::/64';
}

/// IP çözücü.
final class ClientIpResolver {
  /// [trustedProxies] `ASSISTANT_TRUSTED_PROXIES` değerleridir.
  ClientIpResolver(Iterable<String> trustedProxies)
    : _trusted = {for (final p in trustedProxies) _normalize(p)};

  final Set<String> _trusted;

  /// [remoteAddress] bağlantının uzak adresi, [forwardedFor]
  /// `X-Forwarded-For` başlık değerleri (yoksa boş).
  String resolve({
    required String remoteAddress,
    Iterable<String> forwardedFor = const [],
  }) {
    final remote = _normalize(remoteAddress);
    if (_trusted.isEmpty || !_trusted.contains(remote)) return remote;
    final chain = [
      for (final header in forwardedFor)
        for (final part in header.split(','))
          if (part.trim().isNotEmpty) _normalize(part),
    ];
    for (final hop in chain.reversed) {
      if (!_trusted.contains(hop)) return hop;
    }
    return chain.isEmpty ? remote : chain.first;
  }

  static String _normalize(String address) {
    var value = address.trim().toLowerCase();
    // "[::1]:8080" ve "1.2.3.4:5678" biçimlerinden kapıyı at.
    if (value.startsWith('[')) {
      final end = value.indexOf(']');
      if (end > 0) value = value.substring(1, end);
    } else if (value.contains('.') && ':'.allMatches(value).length == 1) {
      value = value.substring(0, value.lastIndexOf(':'));
    }
    if (value.startsWith('::ffff:') && value.contains('.')) {
      value = value.substring(7);
    }
    return value;
  }
}
