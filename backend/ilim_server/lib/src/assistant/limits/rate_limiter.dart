/// Kurulum ve IP hız sınırı (B5 görev 12; ADR 0024 §4).
///
/// Dakika penceresi kayan pencere (son 60 sn içindeki istek anları), gün
/// penceresi UTC günü sayacıdır. Anahtarlar süreç ömrü gizli anahtarıyla
/// HMAC'lenir; düz `installId` ve IP bellekte anahtar olarak durmaz, diske,
/// veritabanına ve loga yazılmaz. İki sınır birlikte denetlenir: biri
/// doluysa hiçbir sayaç artmaz.
///
/// **Bellek sınırı kesindir** (kod incelemesi Ö6): en çok [RateLimiter.maxKeys]
/// sayaç tutulur. Sayaçlar son dokunuş sırasıyla durur (`LinkedHashMap`;
/// dokunuşta sona taşınır, O(1)). Dolunca yalnız baştaki, yani en uzun
/// süredir dokunulmamış **boşta** sayaçlar atılır (son dokunuştan beri 60 sn
/// geçmiş ve UTC günü değişmiş: atmak hiçbir sınırı sıfırlamaz). Baştaki
/// sayaç boşta değilse hiçbiri boşta değildir; yeni anahtar o zaman
/// `rateLimited` sayılır (eski sayacı atmak sınırı sıfırlamaya yol açardı).
/// IP anahtarı [ipRateKey] ile üretilir (IPv6 /64 öneki).
library;

import 'dart:collection';

import '../util/clock.dart';
import '../util/hmac_keyer.dart';
import 'client_ip.dart';

/// Tek bir kapsamın sınırları.
final class RateLimit {
  /// Bir sınır oluşturur.
  const RateLimit({required this.perMinute, required this.perDay});

  /// Kayan 60 sn içinde en çok istek.
  final int perMinute;

  /// UTC günü içinde en çok istek.
  final int perDay;
}

/// Sınır kapsamı.
enum RateScope {
  /// Kurulum (`installId`).
  install,

  /// İstemci IP adresi.
  ip,
}

/// Sınır penceresi.
enum RateWindow {
  /// Dakika.
  minute,

  /// UTC günü.
  day,

  /// Bellek sınırı dolu ve boşta sayaç yok: yeni anahtar kabul edilmez.
  capacity,
}

/// Hız sınırı kararı.
sealed class RateDecision {
  const RateDecision();
}

/// İzin verildi; sayaçlar artırıldı.
final class RateAllowed extends RateDecision {
  /// Tekil değer.
  const RateAllowed();
}

/// Sınır doldu; hiçbir sayaç artmadı.
final class RateLimited extends RateDecision {
  /// Bir karar oluşturur.
  const RateLimited(this.scope, this.window);

  /// Hangi kapsam.
  final RateScope scope;

  /// Hangi pencere.
  final RateWindow window;

  @override
  String toString() => 'RateLimited(${scope.name}, ${window.name})';
}

final class _Counter {
  _Counter(this.lastTouch);

  final Queue<DateTime> recent = Queue<DateTime>();
  DateTime day = DateTime.utc(1970);
  int dayCount = 0;

  /// Son dokunuş anı.
  DateTime lastTouch;

  /// Atılabilir mi: son dokunuştan beri 60 sn geçti ve UTC günü değişti
  /// (dakika penceresi boş, gün sayacı bugüne ait değil).
  bool evictable(DateTime now) =>
      !lastTouch.isAfter(now.subtract(const Duration(minutes: 1))) &&
      utcDay(lastTouch) != utcDay(now);

  void prune(DateTime now) {
    final edge = now.subtract(const Duration(minutes: 1));
    while (recent.isNotEmpty && !recent.first.isAfter(edge)) {
      recent.removeFirst();
    }
    final today = utcDay(now);
    if (today != day) {
      day = today;
      dayCount = 0;
    }
  }
}

/// Bellekte, tek süreçlik hız sınırlayıcı.
final class RateLimiter {
  /// Bir sınırlayıcı oluşturur. Varsayılanlar ADR 0024 §4 değerleridir.
  RateLimiter({
    required this.keyer,
    this.clock = systemClock,
    this.installLimit = const RateLimit(perMinute: 6, perDay: 60),
    this.ipLimit = const RateLimit(perMinute: 30, perDay: 600),
    this.maxKeys = 200000,
  });

  /// Kurulum sınırı.
  final RateLimit installLimit;

  /// IP sınırı.
  final RateLimit ipLimit;

  /// Bellekte en çok anahtar (kesin üst sınır). Dolunca boşta sayaçlar
  /// atılır; boşta sayaç yoksa yeni anahtar `rateLimited` olur.
  final int maxKeys;

  /// Süreç ömrü gizli anahtarı.
  final HmacKeyer keyer;

  /// Duvar saati (UTC).
  final Clock clock;
  // Son dokunuş sırasıyla (baş: en eski). Dart'ın varsayılan Map'i
  // LinkedHashMap'tir; açıkça yazılır.
  final LinkedHashMap<String, _Counter> _counters =
      LinkedHashMap<String, _Counter>();

  /// Bellekteki anahtar sayısı (test ve gözlem).
  int get keyCount => _counters.length;

  /// Bir isteği denetler; izinliyse iki kapsamın sayacını da artırır.
  RateDecision acquire({required String installId, required String ip}) {
    final now = clock();
    final install = _counter(keyer.key('rl-install', installId), now);
    if (install == null) {
      return const RateLimited(RateScope.install, RateWindow.capacity);
    }
    final address = _counter(keyer.key('rl-ip', ipRateKey(ip)), now);
    if (address == null) {
      return const RateLimited(RateScope.ip, RateWindow.capacity);
    }

    final blocked =
        _check(RateScope.install, install, installLimit) ??
        _check(RateScope.ip, address, ipLimit);
    if (blocked != null) return blocked;

    for (final counter in [install, address]) {
      counter.recent.addLast(now);
      counter.dayCount++;
    }
    return const RateAllowed();
  }

  RateLimited? _check(RateScope scope, _Counter counter, RateLimit limit) {
    if (counter.dayCount >= limit.perDay) {
      return RateLimited(scope, RateWindow.day);
    }
    if (counter.recent.length >= limit.perMinute) {
      return RateLimited(scope, RateWindow.minute);
    }
    return null;
  }

  /// Anahtarın sayacı (dokunulur ve sona taşınır); bellek dolu ve boşta
  /// sayaç yoksa `null`.
  _Counter? _counter(String key, DateTime now) {
    var counter = _counters.remove(key);
    if (counter == null) {
      if (_counters.length >= maxKeys) _evictIdle(now);
      if (_counters.length >= maxKeys) return null;
      counter = _Counter(now);
    }
    counter.lastTouch = now;
    _counters[key] = counter;
    return counter..prune(now);
  }

  /// Baştan (en eski dokunuştan) boşta sayaçları atar; ilk boşta olmayanda
  /// durur. Amortize O(1): her sayaç en çok bir kez atılır.
  void _evictIdle(DateTime now) {
    while (_counters.isNotEmpty) {
      final oldest = _counters.entries.first;
      if (!oldest.value.evictable(now)) return;
      _counters.remove(oldest.key);
    }
  }
}
