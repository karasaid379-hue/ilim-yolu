import 'package:ilim_core/ilim_core.dart';

/// Elle ilerletilen monotonik saat (`MonotonicElapsed`).
///
/// Gerçek bekleme yoktur; zaman yalnızca [advance] ve [setTo] ile ilerler.
/// Saat geri gitmez (monotonik): geri gitmeyi deneyen test hatalıdır.
final class FakeMonotonic {
  FakeMonotonic([Duration start = Duration.zero]) : _now = start;

  Duration _now;

  /// Şimdiki monotonik süre.
  Duration get now => _now;

  /// Motora verilen saat işlevi.
  MonotonicElapsed get elapsed =>
      () => _now;

  /// Saati [delta] kadar ilerletir.
  void advance(Duration delta) {
    if (delta.isNegative) {
      throw ArgumentError.value(delta, 'delta', 'monotonik saat geri gitmez');
    }
    _now += delta;
  }

  /// Saati [ms] milisaniye ilerletir.
  void advanceMs(int ms) => advance(Duration(milliseconds: ms));

  /// Saati [time] anına getirir (şimdiden geride olamaz).
  void setTo(Duration time) {
    if (time < _now) {
      throw ArgumentError.value(
        time,
        'time',
        'monotonik saat geri gitmez (şimdi: $_now)',
      );
    }
    _now = time;
  }
}
