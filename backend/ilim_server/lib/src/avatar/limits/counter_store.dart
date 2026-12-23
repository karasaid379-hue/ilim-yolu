/// Avatarın günlük işletim sayaçları (plan §8.5).
///
/// Sayaçlar içerik taşımaz; UTC gününde sıfırlanır. Rezervasyon **çağrıdan
/// önce** ve atomik yapılır; sağlayıcı çağrılmadan çıkılırsa bırakılır. B6'da
/// bellektedir; uzak kipte bellek içi sayaçla özellik açılamaz (dağıtık
/// atomik sayaç gerçek trafik şartıdır).
library;

import '../../assistant/util/clock.dart';

/// Günlük sayaç türü.
enum AvatarCounter {
  /// Sağlayıcı çağrısı denemesi.
  providerCalls,

  /// Giriş + çıkış token.
  tokens,
}

/// Alınmış bir rezervasyon. [release] ya da [settle] yalnız bir kez etkilidir;
/// gün döndüyse ikisi de sayaca dokunmaz.
abstract interface class CounterReservation {
  /// Ayrılan miktar.
  int get amount;

  /// Sağlayıcı çağrılmadı: ayrılan miktar geri verilir.
  Future<void> release();

  /// Gerçek kullanım [actual] ile düzeltilir.
  Future<void> settle(int actual);
}

/// Sayaç deposu.
abstract interface class CounterStore {
  /// Bütün sunucu örneklerinin paylaştığı atomik depo mu.
  bool get isShared;

  /// Bugünün sayacı [amount] eklenince [limit]'i aşmıyorsa ayırır; yoksa
  /// `null`.
  Future<CounterReservation?> tryReserve(
    AvatarCounter counter,
    int amount, {
    required int limit,
  });

  /// Bugün kullanılan miktar.
  Future<int> usedToday(AvatarCounter counter);
}

/// Bellek içi, tek süreçlik sayaç. Denetim ve artırım arasında `await`
/// olmadığından tek izolatta atomiktir.
final class InMemoryCounterStore implements CounterStore {
  /// Bir depo oluşturur.
  InMemoryCounterStore({this.clock = systemClock});

  /// Duvar saati (UTC).
  final Clock clock;

  DateTime _day = DateTime.utc(1970);
  final Map<AvatarCounter, int> _used = {};

  @override
  bool get isShared => false;

  DateTime _roll() {
    final today = utcDay(clock());
    if (today != _day) {
      _day = today;
      _used.clear();
    }
    return today;
  }

  @override
  Future<CounterReservation?> tryReserve(
    AvatarCounter counter,
    int amount, {
    required int limit,
  }) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    final day = _roll();
    final used = _used[counter] ?? 0;
    if (used + amount > limit) return null;
    _used[counter] = used + amount;
    return _Reservation(this, counter, day, amount);
  }

  @override
  Future<int> usedToday(AvatarCounter counter) async {
    _roll();
    return _used[counter] ?? 0;
  }

  void _adjust(AvatarCounter counter, DateTime day, int delta) {
    if (_roll() != day) return;
    final next = (_used[counter] ?? 0) + delta;
    _used[counter] = next < 0 ? 0 : next;
  }
}

final class _Reservation implements CounterReservation {
  _Reservation(this._store, this._counter, this._day, this.amount);

  final InMemoryCounterStore _store;
  final AvatarCounter _counter;
  final DateTime _day;
  bool _done = false;

  @override
  final int amount;

  @override
  Future<void> release() => settle(0);

  @override
  Future<void> settle(int actual) async {
    if (_done) return;
    _done = true;
    _store._adjust(_counter, _day, actual - amount);
  }
}
