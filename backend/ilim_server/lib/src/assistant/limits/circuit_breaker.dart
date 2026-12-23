/// Sağlayıcı devre kesicisi (B5 görev 13; ADR 0024 §4).
///
/// Art arda [failureThreshold] sağlayıcı hatası devreyi [openFor] süresince
/// açar (`busy`). Süre dolunca yarı açık olur ve tek bir deneme isteğine
/// izin verir: başarılıysa kapanır, başarısızsa yeniden açılır. Yalnız
/// sağlayıcı hataları sayılır; geçersiz çıktı (model yanıt verdi) sayılmaz.
library;

import '../util/clock.dart';

/// Devre durumu.
enum CircuitState {
  /// Normal.
  closed,

  /// Açık: çağrı yapılmaz.
  open,

  /// Yarı açık: tek deneme sürüyor ya da bekleniyor.
  halfOpen,
}

/// Geçiş izni. Yarı açık durumda verilen izin **deneme jetonudur**
/// ([trial]); denemeyi yalnız bu jetonun sahibi sonuçlandırabilir ya da
/// bırakabilir. Başka isteklerin geç gelen sonuçları denemeyi bozmaz.
final class CircuitPass {
  const CircuitPass._(this.trial, this._epoch);

  /// Yarı açık deneme jetonu mu.
  final bool trial;

  final int _epoch;
}

/// Devre kesici.
final class CircuitBreaker {
  /// Bir devre kesici oluşturur.
  CircuitBreaker({
    this.failureThreshold = 5,
    this.openFor = const Duration(seconds: 60),
    this.clock = monotonicNow,
  });

  /// Açılma eşiği (art arda hata).
  final int failureThreshold;

  /// Açık kalma süresi.
  final Duration openFor;

  /// Monotonik saat.
  final MonotonicClock clock;

  int _consecutiveFailures = 0;
  Duration? _openedAt;
  bool _trialInFlight = false;
  int _trialEpoch = 0;

  /// Şimdiki durum.
  CircuitState get state {
    final openedAt = _openedAt;
    if (openedAt == null) return CircuitState.closed;
    if (clock() - openedAt < openFor) return CircuitState.open;
    return CircuitState.halfOpen;
  }

  /// Çağrı izni; yoksa `null` (`busy`). Yarı açıkta yalnız ilk istek deneme
  /// jetonu alır; o sonuçlanana ya da bırakılana dek ötekiler `null` alır.
  CircuitPass? tryPass() {
    switch (state) {
      case CircuitState.closed:
        return const CircuitPass._(false, -1);
      case CircuitState.open:
        return null;
      case CircuitState.halfOpen:
        if (_trialInFlight) return null;
        _trialInFlight = true;
        _trialEpoch++;
        return CircuitPass._(true, _trialEpoch);
    }
  }

  bool _ownsTrial(CircuitPass pass) =>
      pass.trial && _trialInFlight && pass._epoch == _trialEpoch;

  /// Sağlayıcı yanıt verdi (çıktı geçersiz olsa da). Deneme jetonu devreyi
  /// kapatır; kapalı devrede hata sayacını sıfırlar. Açık ya da yarı açık
  /// devrede jetonsuz (geç gelen) başarı durumu değiştirmez.
  void recordSuccess(CircuitPass pass) {
    if (_ownsTrial(pass)) {
      _trialInFlight = false;
      _openedAt = null;
      _consecutiveFailures = 0;
      return;
    }
    if (!pass.trial && state == CircuitState.closed) _consecutiveFailures = 0;
  }

  /// Sağlayıcı hatası. Deneme jetonu devreyi yeniden açar; kapalı devrede
  /// hata sayılır. Jetonsuz geç gelen hata açık devreyi ve süren denemeyi
  /// etkilemez.
  void recordFailure(CircuitPass pass) {
    if (_ownsTrial(pass)) {
      _trialInFlight = false;
      _openedAt = clock();
      return;
    }
    if (pass.trial || state != CircuitState.closed) return;
    _consecutiveFailures++;
    if (_consecutiveFailures >= failureThreshold) {
      _openedAt = clock();
      _consecutiveFailures = 0;
    }
  }

  /// Kısa soğuma: devre eşik beklenmeden hemen [openFor] süresince açılır
  /// (sağlayıcı dakikalık ya da ayırt edilemeyen `429` döndü). Süren deneme
  /// geçersiz olur. Süre dolunca her zamanki gibi yarı açık denemeye geçer.
  void trip(CircuitPass pass) {
    _trialInFlight = false;
    _consecutiveFailures = 0;
    _openedAt = clock();
  }

  /// Çağrı sonuçlanmadan bırakıldı (ör. bütçe reddi): deneme hakkı yalnız
  /// jeton sahibi bırakırsa geri verilir.
  void abandonTrial(CircuitPass pass) {
    if (_ownsTrial(pass)) _trialInFlight = false;
  }
}
