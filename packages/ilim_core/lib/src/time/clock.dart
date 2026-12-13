/// Duvar saati soyutlaması.
library;

/// Kayıt zaman damgaları için saat.
///
/// Puan ve süre ölçümünde kullanılmaz; orada `Stopwatch` kullanılır.
abstract interface class Clock {
  /// Şimdiki an (UTC).
  DateTime now();
}

/// Cihaz saati.
final class SystemClock implements Clock {
  /// Cihaz saatini okuyan bir saat.
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}
