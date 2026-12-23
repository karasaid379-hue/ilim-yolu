/// Sunucu geneli eşzamanlı sağlayıcı çağrısı sınırı (B5 görev 13;
/// ADR 0024 §4). Kuyruk yoktur: yer yoksa istek hemen `busy` olur ve
/// istemci kural sonucunu kullanır.
library;

/// Alınmış bir yer. [release] birden çok kez çağrılsa da bir kez sayılır.
final class ConcurrencyPermit {
  ConcurrencyPermit._(this._gate);

  final ConcurrencyGate _gate;
  bool _released = false;

  /// Yeri bırakır.
  void release() {
    if (_released) return;
    _released = true;
    _gate._inFlight--;
  }
}

/// Eşzamanlılık kapısı.
final class ConcurrencyGate {
  /// [limit] varsayılanı 8.
  ConcurrencyGate({this.limit = 8}) {
    if (limit < 1) throw ArgumentError.value(limit, 'limit');
  }

  /// En çok eşzamanlı çağrı.
  final int limit;

  int _inFlight = 0;

  /// Şu an süren çağrı sayısı.
  int get inFlight => _inFlight;

  /// Yer varsa alır; yoksa null (`busy`).
  ConcurrencyPermit? tryAcquire() {
    if (_inFlight >= limit) return null;
    _inFlight++;
    return ConcurrencyPermit._(this);
  }
}
