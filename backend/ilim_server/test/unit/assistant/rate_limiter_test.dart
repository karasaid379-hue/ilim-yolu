import 'package:ilim_server/src/assistant/limits/client_ip.dart';
import 'package:ilim_server/src/assistant/limits/rate_limiter.dart';
import 'package:ilim_server/src/assistant/util/hmac_keyer.dart';
import 'package:test/test.dart';

/// B5 görev 12: hız sınırı (ADR 0024 §4). Sahte saatle.
void main() {
  late DateTime now;
  late RateLimiter limiter;

  setUp(() {
    now = DateTime.utc(2026, 12, 19, 12);
    limiter = RateLimiter(
      keyer: HmacKeyer.withSecret(List<int>.filled(32, 7)),
      clock: () => now,
    );
  });

  RateDecision hit(String install, [String ip = '203.0.113.1']) =>
      limiter.acquire(installId: install, ip: ip);

  Matcher limited(RateScope scope, RateWindow window) => isA<RateLimited>()
      .having((d) => d.scope, 'scope', scope)
      .having((d) => d.window, 'window', window);

  test('kurulum: dakikada 6, yedincisi sınırda', () {
    for (var i = 0; i < 6; i++) {
      expect(hit('k1'), isA<RateAllowed>());
    }
    expect(hit('k1'), limited(RateScope.install, RateWindow.minute));
    expect(hit('k2'), isA<RateAllowed>(), reason: 'başka kurulum etkilenmez');
  });

  test('dakika penceresi kayar: 60 sn sonra yeniden izin', () {
    for (var i = 0; i < 6; i++) {
      hit('k1');
    }
    now = now.add(const Duration(seconds: 59));
    expect(hit('k1'), isA<RateLimited>());
    now = now.add(const Duration(seconds: 1));
    expect(hit('k1'), isA<RateAllowed>());
  });

  test('kurulum: günde 60', () {
    for (var i = 0; i < 60; i++) {
      expect(hit('k1'), isA<RateAllowed>(), reason: '$i');
      now = now.add(const Duration(seconds: 11));
    }
    expect(hit('k1'), limited(RateScope.install, RateWindow.day));
  });

  test('gün sınırı UTC 00.00', () {
    now = DateTime.utc(2026, 12, 19, 13);
    for (var i = 0; i < 60; i++) {
      hit('k1');
      now = now.add(const Duration(seconds: 11));
    }
    now = DateTime.utc(2026, 12, 19, 23, 59, 59);
    expect(hit('k1'), limited(RateScope.install, RateWindow.day));
    now = DateTime.utc(2026, 12, 20);
    expect(hit('k1'), isA<RateAllowed>());
  });

  test('IP: dakikada 30, kurulum değiştirmek aşmaz', () {
    for (var i = 0; i < 30; i++) {
      expect(hit('k$i'), isA<RateAllowed>());
    }
    expect(hit('yeni'), limited(RateScope.ip, RateWindow.minute));
    expect(hit('yeni', '198.51.100.9'), isA<RateAllowed>());
  });

  test('IP: günde 600', () {
    for (var i = 0; i < 600; i++) {
      expect(hit('k$i'), isA<RateAllowed>(), reason: '$i');
      now = now.add(const Duration(seconds: 3));
    }
    expect(hit('son'), limited(RateScope.ip, RateWindow.day));
  });

  test('reddedilen istek sayaçları artırmaz', () {
    // IP dolu iken kurulum sayacı ilerlememeli.
    for (var i = 0; i < 30; i++) {
      hit('k$i');
    }
    for (var i = 0; i < 10; i++) {
      expect(hit('kurban'), isA<RateLimited>());
    }
    // Başka IP'den aynı kurulum hâlâ 6 hakka sahip.
    for (var i = 0; i < 6; i++) {
      expect(hit('kurban', '198.51.100.9'), isA<RateAllowed>());
    }
  });

  test('aynı değer kurulum ve IP alanında ayrı sayılır', () {
    for (var i = 0; i < 6; i++) {
      hit('ayni', 'ayni');
    }
    expect(hit('ayni', 'ayni'), limited(RateScope.install, RateWindow.minute));
  });

  test('boşta kalan anahtarlar en çok anahtar sınırında silinir', () {
    final small = RateLimiter(
      keyer: HmacKeyer.withSecret(List<int>.filled(32, 1)),
      clock: () => now,
      maxKeys: 10,
    );
    for (var i = 0; i < 5; i++) {
      small.acquire(installId: 'k$i', ip: 'ip$i');
    }
    expect(small.keyCount, 10);
    now = now.add(const Duration(days: 1));
    small.acquire(installId: 'x', ip: 'y');
    expect(small.keyCount, 2);
  });

  group('bellek sınırı kesin (kod incelemesi Ö6)', () {
    late RateLimiter small;
    setUp(
      () => small = RateLimiter(
        keyer: HmacKeyer.withSecret(List<int>.filled(32, 2)),
        clock: () => now,
        maxKeys: 4,
      ),
    );

    test('dolunca ve boşta sayaç yokken yeni anahtar rateLimited; eski '
        'sayaçlar atılmaz (sınır sıfırlanmaz)', () {
      expect(
        small.acquire(installId: 'a', ip: '203.0.113.1'),
        isA<RateAllowed>(),
      );
      expect(
        small.acquire(installId: 'b', ip: '203.0.113.2'),
        isA<RateAllowed>(),
      );
      expect(small.keyCount, 4);
      expect(
        small.acquire(installId: 'c', ip: '203.0.113.3'),
        limited(RateScope.install, RateWindow.capacity),
      );
      expect(small.keyCount, 4);
      // Aynı gün içinde saatler geçse de sayaçlar boşta sayılmaz.
      now = now.add(const Duration(hours: 11));
      expect(
        small.acquire(installId: 'c', ip: '203.0.113.3'),
        limited(RateScope.install, RateWindow.capacity),
      );
      // Var olan anahtar çalışmaya devam eder.
      expect(
        small.acquire(installId: 'a', ip: '203.0.113.1'),
        isA<RateAllowed>(),
      );
    });

    test('yeni günde en eski boşta sayaçlar atılır, yer açılır', () {
      small
        ..acquire(installId: 'a', ip: '203.0.113.1')
        ..acquire(installId: 'b', ip: '203.0.113.2');
      now = DateTime.utc(2026, 12, 20, 0, 0, 30);
      // Gün değişti ama son dokunuştan 60 sn geçmedi: atılmaz.
      final early = RateLimiter(
        keyer: HmacKeyer.withSecret(List<int>.filled(32, 3)),
        clock: () => now,
        maxKeys: 2,
      );
      now = DateTime.utc(2026, 12, 19, 23, 59, 50);
      early.acquire(installId: 'x', ip: '203.0.113.9');
      now = DateTime.utc(2026, 12, 20, 0, 0, 10);
      expect(
        early.acquire(installId: 'y', ip: '203.0.113.8'),
        limited(RateScope.install, RateWindow.capacity),
      );
      now = DateTime.utc(2026, 12, 20, 0, 1);
      expect(
        small.acquire(installId: 'c', ip: '203.0.113.3'),
        isA<RateAllowed>(),
      );
      expect(small.keyCount, lessThanOrEqualTo(4));
    });

    test('dokunulan sayaç sona taşınır: en eski dokunulan önce atılır', () {
      small
        ..acquire(installId: 'a', ip: '203.0.113.1')
        ..acquire(installId: 'b', ip: '203.0.113.2');
      now = now.add(const Duration(days: 1));
      // a yeniden dokunuldu (bugün): boşta değil.
      small.acquire(installId: 'a', ip: '203.0.113.1');
      now = now.add(const Duration(minutes: 2));
      // Yer: b ve IP'si atılır; a ve IP'si kalır.
      expect(
        small.acquire(installId: 'c', ip: '203.0.113.3'),
        isA<RateAllowed>(),
      );
      expect(small.keyCount, 4);
      expect(
        small.acquire(installId: 'd', ip: '203.0.113.4'),
        limited(RateScope.install, RateWindow.capacity),
      );
    });
  });

  group('IPv6 /64', () {
    test('aynı /64 önekindeki adresler tek anahtardır', () {
      for (var i = 0; i < 30; i++) {
        expect(
          hit('k$i', '2001:db8:1:2::${i.toRadixString(16)}'),
          isA<RateAllowed>(),
        );
      }
      expect(
        hit('son', '2001:db8:1:2:ffff:ffff:ffff:ffff'),
        limited(RateScope.ip, RateWindow.minute),
      );
      // Başka /64 öneki ayrı sayılır.
      expect(hit('baska', '2001:db8:1:3::1'), isA<RateAllowed>());
    });

    test('ipRateKey: IPv4, IPv6 öneki, IPv4 eşlemeli IPv6', () {
      expect(ipRateKey('203.0.113.7'), '203.0.113.7');
      expect(ipRateKey('2001:db8:1:2::5'), '2001:db8:1:2::/64');
      expect(ipRateKey('2001:0DB8:0001:0002:aaaa::1'), '2001:db8:1:2::/64');
      expect(ipRateKey('::ffff:203.0.113.7'), '203.0.113.7');
      expect(ipRateKey('::ffff:cb00:7107'), '203.0.113.7');
      expect(ipRateKey('ayni'), 'ayni');
    });

    test('IPv4 eşlemeli IPv6 ile IPv4 aynı sayaçtır', () {
      for (var i = 0; i < 30; i++) {
        hit('m$i', i.isEven ? '203.0.113.50' : '::ffff:203.0.113.50');
      }
      expect(
        hit('m-son', '203.0.113.50'),
        limited(RateScope.ip, RateWindow.minute),
      );
    });
  });

  group('istemci IP', () {
    test('güvenilir vekil yoksa X-Forwarded-For yok sayılır', () {
      final resolver = ClientIpResolver(const []);
      expect(
        resolver.resolve(
          remoteAddress: '203.0.113.5',
          forwardedFor: ['1.1.1.1'],
        ),
        '203.0.113.5',
      );
    });

    test('vekil güvenilir değilse başlık yok sayılır', () {
      final resolver = ClientIpResolver(['10.0.0.1']);
      expect(
        resolver.resolve(
          remoteAddress: '203.0.113.5',
          forwardedFor: ['1.1.1.1'],
        ),
        '203.0.113.5',
      );
    });

    test('güvenilir vekilde sağdan ilk güvenilmeyen adres', () {
      final resolver = ClientIpResolver(['10.0.0.1', '10.0.0.2']);
      expect(
        resolver.resolve(
          remoteAddress: '10.0.0.1',
          forwardedFor: ['6.6.6.6, 198.51.100.7, 10.0.0.2'],
        ),
        '198.51.100.7',
        reason: 'istemcinin uydurduğu soldaki değer alınmaz',
      );
    });

    test('kapı ve IPv6 eşlemesi soyulur', () {
      final resolver = ClientIpResolver(const []);
      expect(resolver.resolve(remoteAddress: '203.0.113.5:443'), '203.0.113.5');
      expect(
        resolver.resolve(remoteAddress: '[2001:db8::1]:443'),
        '2001:db8::1',
      );
      expect(
        resolver.resolve(remoteAddress: '::ffff:203.0.113.5'),
        '203.0.113.5',
      );
      expect(resolver.resolve(remoteAddress: '2001:db8::1'), '2001:db8::1');
    });
  });
}
