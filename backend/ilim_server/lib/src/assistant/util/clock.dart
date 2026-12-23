/// Duvar saati soyutlaması (testte sahte saat verilir).
///
/// Günlük sınırlar ve TTL'ler duvar saatine (UTC) bağlıdır; süre bütçesi
/// ölçümleri ise monotonik `Stopwatch` ile yapılır (`retry_policy.dart`).
library;

/// Şimdiki anı veren fonksiyon.
typedef Clock = DateTime Function();

/// Gerçek saat (UTC).
DateTime systemClock() => DateTime.now().toUtc();

/// [moment] anının UTC günü (gece yarısı). Bütün günlük sayaçlarımız
/// UTC 00.00'da sıfırlanır (ADR 0024 §4).
DateTime utcDay(DateTime moment) {
  final utc = moment.toUtc();
  return DateTime.utc(utc.year, utc.month, utc.day);
}

/// Monotonik süre kaynağı (süre bütçesi ve devre kesici). Cihaz ya da
/// sunucu saatinin ileri geri alınmasından etkilenmez.
typedef MonotonicClock = Duration Function();

final Stopwatch _processWatch = Stopwatch()..start();

/// Süreç başından beri geçen monotonik süre.
Duration monotonicNow() => _processWatch.elapsed;
