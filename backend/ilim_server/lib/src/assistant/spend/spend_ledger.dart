/// Harcama ve ücretsiz kota sayacı (B5 görev 15; ADR 0024 §6).
///
/// - **Ücretli katman:** her sağlayıcı çağrısından önce en kötü duruma göre
///   rezervasyon yapılır. `harcanan + açık rezervasyonlar + yeni rezervasyon`
///   günlük tavanı aşacaksa çağrı yapılmaz (`budgetExhausted`). Tavan 0 ise
///   hiçbir çağrı yapılmaz. Yanıt gelince gerçek maliyetle düzeltilir;
///   yanıt gelmezse (zaman aşımı, ağ) rezervasyon tam tutar olarak kalır.
/// - **Ücretsiz katman:** USD tavanı uygulanmaz (gerçek harcama 0);
///   formülle varsayımsal USD yine tutulur. Sınır olarak günlük sağlayıcı
///   çağrısı ve giriş + çıkış token sayısı uygulanır
///   (`B5_FREE_DAILY_REQUEST_LIMIT`, `B5_FREE_DAILY_TOKEN_LIMIT`): çağrıdan
///   önce en kötü durum token tahmini rezerve edilir, yanıttan sonra gerçek
///   sayıyla düzeltilir. Sağlayıcının günlük kota hatası sağlayıcı çağrısını
///   bir sonraki Pasifik gece yarısına dek kapatır.
/// - **Filigran (çökmeye karşı):** [requireLease] açıksa (ücretsiz ve
///   ücretli katman) rezervasyon, kalıcı olarak yazılmış filigranın altında
///   kalmak zorundadır; kalmıyorsa `leaseNeeded` döner ve çağıran filigranı
///   ([leaseRequest], [applyLease]) yazdıktan sonra yeniden dener. Ayrıntı:
///   `spend_watermark.dart`.
/// - Sayaçlar UTC 00.00'da sıfırlanır. Dart tek iş parçacıklıdır; denetle ve
///   ekle aynı eşzamanlı blokta yapıldığından rezervasyon atomiktir.
library;

import '../util/clock.dart';
import 'pacific_time.dart';
import 'pricing.dart';
import 'spend_watermark.dart';

/// Sayaç katmanı.
enum LedgerTier {
  /// Ücretsiz geliştirme katmanı.
  free,

  /// Ücretli katman.
  paid,

  /// Maliyetsiz sağlayıcı (sahte); tavan uygulanmaz.
  none,
}

/// Rezervasyon reddi nedeni.
enum SpendDenial {
  /// Ücretli katmanda tavan 0.
  limitZero,

  /// Tavan aşılacak.
  limitReached,

  /// Ücretsiz katman günlük çağrı sınırı doldu.
  freeRequestLimit,

  /// Ücretsiz katman günlük token sınırı aşılacak.
  freeTokenLimit,

  /// Sağlayıcı günlük kotası kilidi.
  quotaLocked,

  /// Kalıcı filigran yetmiyor: önce filigran yazılmalı (geçici; çağıran
  /// filigranı yazıp yeniden dener).
  leaseNeeded,
}

/// Rezervasyon sonucu.
sealed class ReserveResult {
  const ReserveResult();
}

/// Rezervasyon yapıldı.
final class SpendReserved extends ReserveResult {
  const SpendReserved._(this.reservation);

  /// Rezervasyon (bir kez kapatılır).
  final SpendReservation reservation;
}

/// Rezervasyon reddedildi; sağlayıcı çağrılmaz.
final class SpendDenied extends ReserveResult {
  const SpendDenied._(this.reason);

  /// Neden.
  final SpendDenial reason;

  @override
  String toString() => 'SpendDenied(${reason.name})';
}

/// Açık rezervasyon.
final class SpendReservation {
  SpendReservation._(this.day, this.amountNanoUsd, this.tokens);

  /// Rezervasyonun yapıldığı UTC günü.
  final DateTime day;

  /// Rezerve tutar (nano-USD).
  final int amountNanoUsd;

  /// Rezerve token (giriş tahmini + en çok çıktı).
  final int tokens;

  bool _settled = false;

  /// Kapatıldı mı.
  bool get settled => _settled;
}

/// Bir UTC günü toplamları.
final class DailySpend {
  /// Boş toplam.
  DailySpend(this.day);

  /// UTC günü.
  final DateTime day;

  /// Sağlayıcı çağrısı (rezervasyon) sayısı.
  int providerCalls = 0;

  /// Girdi token toplamı (yanıt gelen çağrılar).
  int promptTokens = 0;

  /// Yanıt token toplamı.
  int candidatesTokens = 0;

  /// Düşünme token toplamı.
  int thoughtsTokens = 0;

  /// Sayılan giriş + çıkış token'ı (yanıtsız çağrıda tam rezervasyon).
  int usedTokens = 0;

  /// Açık rezervasyonların token toplamı.
  int openReservedTokens = 0;

  /// Beklenmeyen araç girdi token'ı gelen yanıt sayısı (uyarı sayacı).
  int toolUseWarnings = 0;

  /// Yapılan rezervasyonların toplamı (nano-USD).
  int reservedNanoUsd = 0;

  /// Açık (kapatılmamış) rezervasyonlar (nano-USD).
  int openReservedNanoUsd = 0;

  /// Bütçeden düşülen tutar (nano-USD): gerçek maliyet ya da yanıtsız
  /// çağrıda tam rezervasyon. Ücretsiz katmanda varsayımsaldır.
  int chargedNanoUsd = 0;

  /// Kalıcı olarak yazılmış filigran.
  SpendWatermark lease = SpendWatermark.zero;
}

/// Harcama defteri.
final class SpendLedger {
  /// Bir defter oluşturur. [limitNanoUsd] etkin günlük tavandır
  /// (`AssistantConfig.effectiveSpendLimitNanoUsd`). [restoredChargedNanoUsd]
  /// süreç yeniden başladığında bugünün kalıcı kayıttaki toplamıdır;
  /// [restoredProviderCalls] ve [restoredTokens] de öyle. [restoredLease]
  /// bugünün kalıcı filigranıdır; geri yüklenen değerler en az filigran
  /// kadar alınır (tutucu).
  SpendLedger({
    required this.tier,
    required this.limitNanoUsd,
    this.freeRequestLimit = 300,
    this.freeTokenLimit = 1000000,
    this.pricing = ModelPricing.geminiStandard,
    this.clock = systemClock,
    int restoredChargedNanoUsd = 0,
    int restoredProviderCalls = 0,
    int restoredTokens = 0,
    this.requireLease = false,
    SpendWatermark restoredLease = SpendWatermark.zero,
  }) {
    if (limitNanoUsd < 0 || freeRequestLimit < 0 || freeTokenLimit < 0) {
      throw ArgumentError('sınır eksi olamaz');
    }
    int atLeast(int a, int b) => a > b ? a : b;
    _today
      ..chargedNanoUsd = atLeast(restoredChargedNanoUsd, restoredLease.nanoUsd)
      ..providerCalls = atLeast(restoredProviderCalls, restoredLease.calls)
      ..usedTokens = atLeast(restoredTokens, restoredLease.tokens)
      ..lease = restoredLease;
  }

  /// Filigran blok bölümü: filigran her yazmada sınırın 1/20'si kadar
  /// ileri alınır (günde en çok ~20 yazma).
  static const int leaseBlocks = 20;

  /// Rezervasyon kalıcı filigranın altında kalmak zorunda mı.
  final bool requireLease;

  /// Katman.
  final LedgerTier tier;

  /// Günlük tavan (nano-USD); yalnız ücretli katmanda uygulanır.
  final int limitNanoUsd;

  /// Ücretsiz katman günlük sağlayıcı çağrısı sınırı.
  final int freeRequestLimit;

  /// Ücretsiz katman günlük giriş + çıkış token sınırı.
  final int freeTokenLimit;

  /// Fiyat.
  final ModelPricing pricing;

  /// Duvar saati (UTC).
  final Clock clock;

  late DailySpend _current = DailySpend(utcDay(clock()));
  DailySpend? _previous;
  DateTime? _quotaLockedUntil;

  DailySpend get _today {
    final day = utcDay(clock());
    if (day != _current.day) {
      _previous = _current;
      _current = DailySpend(day);
    }
    return _current;
  }

  /// Bugünün toplamları.
  DailySpend get today => _today;

  /// Sağlayıcı kotası kilidinin bitişi (yoksa null).
  DateTime? get quotaLockedUntil {
    final until = _quotaLockedUntil;
    if (until != null && !clock().isBefore(until)) _quotaLockedUntil = null;
    return _quotaLockedUntil;
  }

  /// Çağrıdan önce rezervasyon. [inputTokenEstimate] tutucu tahmindir
  /// (`conservativeInputTokenEstimate`); [maxOutputTokens] görevin istek
  /// sınırıdır (varsayılan Akıllı Rehber'inki).
  ReserveResult reserve({
    required int inputTokenEstimate,
    int maxOutputTokens = kMaxOutputTokens,
  }) {
    if (quotaLockedUntil != null) {
      return const SpendDenied._(SpendDenial.quotaLocked);
    }
    final amount = pricing.reservation(
      inputTokenEstimate: inputTokenEstimate,
      maxOutputTokens: maxOutputTokens,
    );
    final tokens = inputTokenEstimate + maxOutputTokens;
    final today = _today;
    if (tier == LedgerTier.free) {
      if (today.providerCalls >= freeRequestLimit) {
        return const SpendDenied._(SpendDenial.freeRequestLimit);
      }
      if (today.usedTokens + today.openReservedTokens + tokens >
          freeTokenLimit) {
        return const SpendDenied._(SpendDenial.freeTokenLimit);
      }
    }
    if (tier == LedgerTier.paid) {
      if (limitNanoUsd == 0) return const SpendDenied._(SpendDenial.limitZero);
      final committed = today.chargedNanoUsd + today.openReservedNanoUsd;
      if (committed + amount > limitNanoUsd) {
        return const SpendDenied._(SpendDenial.limitReached);
      }
    }
    if (requireLease && !_covered(today, amount, tokens)) {
      return const SpendDenied._(SpendDenial.leaseNeeded);
    }
    today
      ..providerCalls += 1
      ..reservedNanoUsd += amount
      ..openReservedNanoUsd += amount
      ..openReservedTokens += tokens;
    return SpendReserved._(SpendReservation._(today.day, amount, tokens));
  }

  /// Rezervasyonu kapatır. [usage] yoksa (yanıt gelmedi) tam tutar düşülür;
  /// varsa gerçek maliyet düşülür. İkinci kapatma yok sayılır (0 döner).
  /// Dönüş: bütçeden düşülen tutar (nano-USD).
  int settle(SpendReservation reservation, {TokenUsage? usage}) {
    if (reservation._settled) return 0;
    reservation._settled = true;
    final charged = usage == null
        ? reservation.amountNanoUsd
        : pricing.cost(usage);
    final record = _recordFor(reservation.day);
    if (record == null) return charged; // İki günden eski: sayaç sıfırlandı.
    record
      ..openReservedNanoUsd -= reservation.amountNanoUsd
      ..openReservedTokens -= reservation.tokens;
    if (usage == null) {
      record
        ..chargedNanoUsd += reservation.amountNanoUsd
        ..usedTokens += reservation.tokens;
      return charged;
    }
    record
      ..usedTokens += usage.totalInputTokens + usage.billedOutputTokens
      ..promptTokens += usage.promptTokens + usage.cachedInputTokens
      ..candidatesTokens += usage.candidatesTokens
      ..thoughtsTokens += usage.thoughtsTokens
      ..chargedNanoUsd += charged;
    if (usage.toolUsePromptTokens > 0) record.toolUseWarnings += 1;
    return charged;
  }

  /// Rezervasyonu hiç çağrı yapılmadan geri alır (ör. süre bütçesi bitti).
  /// Kapatılmış rezervasyonda etkisizdir.
  void cancel(SpendReservation reservation) {
    if (reservation._settled) return;
    reservation._settled = true;
    final record = _recordFor(reservation.day);
    if (record == null) return;
    record
      ..providerCalls -= 1
      ..reservedNanoUsd -= reservation.amountNanoUsd
      ..openReservedNanoUsd -= reservation.amountNanoUsd
      ..openReservedTokens -= reservation.tokens;
  }

  /// Bir sonraki rezervasyonu karşılayacak filigran: şimdiki taahhüt +
  /// yeni rezervasyon + bir blok (sınırla kırpılır). Sınırı olmayan
  /// boyutlarda şimdiki taahhüt + rezervasyon yazılır (bilgi amaçlı).
  SpendLeaseRequest leaseRequest({
    required int inputTokenEstimate,
    int maxOutputTokens = kMaxOutputTokens,
  }) {
    final today = _today;
    final amount = pricing.reservation(
      inputTokenEstimate: inputTokenEstimate,
      maxOutputTokens: maxOutputTokens,
    );
    final tokens = inputTokenEstimate + maxOutputTokens;
    int capped(int value, int limit) => value < limit ? value : limit;
    final calls = today.providerCalls + 1;
    final usedTokens = today.usedTokens + today.openReservedTokens + tokens;
    final nano = today.chargedNanoUsd + today.openReservedNanoUsd + amount;
    final target = switch (tier) {
      LedgerTier.free => SpendWatermark(
        nanoUsd: nano,
        calls: capped(
          calls + _block(freeRequestLimit),
          freeRequestLimit,
        ),
        tokens: capped(usedTokens + _block(freeTokenLimit), freeTokenLimit),
      ),
      LedgerTier.paid => SpendWatermark(
        nanoUsd: capped(nano + _block(limitNanoUsd), limitNanoUsd),
        calls: calls,
        tokens: usedTokens,
      ),
      LedgerTier.none => SpendWatermark(
        nanoUsd: nano,
        calls: calls,
        tokens: usedTokens,
      ),
    };
    return SpendLeaseRequest(
      day: today.day,
      watermark: today.lease.max(target),
    );
  }

  /// Kalıcı olarak yazılan filigranı uygular (yalnız yükseltir).
  void applyLease(DateTime day, SpendWatermark watermark) {
    final record = _recordFor(day);
    if (record == null) return;
    record.lease = record.lease.max(watermark);
  }

  static int _block(int limit) {
    final block = limit ~/ leaseBlocks;
    return block < 1 ? 1 : block;
  }

  bool _covered(DailySpend today, int amount, int tokens) {
    final lease = today.lease;
    switch (tier) {
      case LedgerTier.free:
        return today.providerCalls + 1 <= lease.calls &&
            today.usedTokens + today.openReservedTokens + tokens <=
                lease.tokens;
      case LedgerTier.paid:
        return today.chargedNanoUsd + today.openReservedNanoUsd + amount <=
            lease.nanoUsd;
      case LedgerTier.none:
        return true;
    }
  }

  /// Sağlayıcının günlük kota hatası: çağrılar bir sonraki Pasifik gece
  /// yarısına dek kapanır.
  void lockProviderQuota() {
    _quotaLockedUntil = nextPacificMidnight(clock());
  }

  DailySpend? _recordFor(DateTime day) {
    final today = _today;
    if (today.day == day) return today;
    if (_previous?.day == day) return _previous;
    return null;
  }
}
