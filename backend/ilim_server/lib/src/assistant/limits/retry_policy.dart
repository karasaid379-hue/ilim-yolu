/// Süre bütçesi ve yeniden deneme kuralı (B5 görev 13; ADR 0024 §4, §5).
///
/// - Deneme başına süre sınırı 2,5 sn; sunucu toplam bütçesi 3,5 sn.
/// - Yalnız geçici hatalarda (500, 503, bağlantı sıfırlanması, bozuk JSON)
///   ve en çok bir kez yeniden denenir. `429` yeniden denenmez: günlük kota
///   kilitlenir, öteki 429 devreyi 60 sn açar (kısa soğuma).
/// - İlk deneme bittiğinde kalan bütçe ≥ 2,0 sn ise ikinci deneme yapılır;
///   süre sınırı min(2,5 sn, kalan − 0,2 sn).
/// Süreler monotonik saatle ölçülür.
library;

import '../util/clock.dart';

/// Sağlayıcı çağrısının başarısızlık türü.
enum ProviderFailureKind {
  /// `429`, dakikalık ya da ayırt edilemeyen hız sınırı: yeniden
  /// denenmez, devre kesici 60 sn açılır (kısa soğuma).
  rateLimited,

  /// `503`.
  unavailable,

  /// `500` (sağlayıcı iç hatası; geçici sayılır).
  internalError,

  /// Bağlantı sıfırlandı.
  connectionReset,

  /// Yanıt bozuk JSON (çıktı kapısı `notJson`).
  malformedJson,

  /// Deneme süre sınırı doldu.
  timeout,

  /// `429` dışındaki 4xx.
  clientError,

  /// `402`.
  paymentRequired,

  /// `504`.
  gatewayTimeout,

  /// `500` ve `503` dışındaki 5xx.
  serverError,

  /// Güvenlik reddi.
  safetyBlocked,

  /// `MAX_TOKENS`.
  maxTokens,

  /// Günlük kota (`429`, günlük).
  dailyQuota,

  /// Proje harcama sınırı aşıldı.
  spendCap,
}

/// Bir isteğin sunucu süre bütçesi.
final class TimeBudget {
  /// Bütçeyi şimdi başlatır.
  TimeBudget({this.total = RetryPolicy.serverBudget, this.clock = monotonicNow})
    : _start = clock();

  /// Toplam bütçe.
  final Duration total;

  /// Monotonik saat.
  final MonotonicClock clock;

  final Duration _start;

  /// Geçen süre.
  Duration get elapsed => clock() - _start;

  /// Kalan süre (negatif olmaz).
  Duration get remaining {
    final left = total - elapsed;
    return left.isNegative ? Duration.zero : left;
  }
}

/// Yeniden deneme kuralı.
abstract final class RetryPolicy {
  /// Deneme başına süre sınırı.
  static const Duration attemptTimeout = Duration(milliseconds: 2500);

  /// Sunucu toplam süre bütçesi.
  static const Duration serverBudget = Duration(milliseconds: 3500);

  /// İkinci deneme için gereken en az kalan süre.
  static const Duration minRemainingForRetry = Duration(milliseconds: 2000);

  /// İkinci denemenin bütçe sonundan bıraktığı pay.
  static const Duration retryMargin = Duration(milliseconds: 200);

  /// En çok yeniden deneme.
  static const int maxRetries = 1;

  /// Yeniden denenebilen türler.
  static const Set<ProviderFailureKind> retryable = {
    ProviderFailureKind.unavailable,
    ProviderFailureKind.internalError,
    ProviderFailureKind.connectionReset,
    ProviderFailureKind.malformedJson,
  };

  /// İlk denemenin süre sınırı.
  static Duration firstAttemptTimeout(TimeBudget budget) =>
      _min(attemptTimeout, budget.remaining);

  /// [failure] sonrası ikinci denemenin süre sınırı; yeniden deneme
  /// yapılmayacaksa null. [retriesDone] şimdiye dek yapılan yeniden
  /// deneme sayısıdır.
  static Duration? retryTimeout({
    required ProviderFailureKind failure,
    required Duration remaining,
    int retriesDone = 0,
  }) {
    if (retriesDone >= maxRetries) return null;
    if (!retryable.contains(failure)) return null;
    if (remaining < minRemainingForRetry) return null;
    return _min(attemptTimeout, remaining - retryMargin);
  }

  static Duration _min(Duration a, Duration b) => a < b ? a : b;
}
