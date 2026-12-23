import 'package:ilim_server/src/assistant/spend/pricing.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:test/test.dart';

/// Harcama filigranı: çökmeye karşı tutucu harcama (ADR 0024 §6 "Kalıcı
/// yazma"). Rezervasyon kalıcı filigranın altında kalmak zorundadır.
void main() {
  late DateTime now;
  DateTime clock() => now;

  setUp(() => now = DateTime.utc(2026, 12, 19, 12));

  const estimate = 2000;
  const tokensPerCall = estimate + kMaxOutputTokens;
  final amount = ModelPricing.geminiStandard.reservation(
    inputTokenEstimate: estimate,
    maxOutputTokens: kMaxOutputTokens,
  );

  SpendLedger ledger(
    LedgerTier tier, {
    int limit = 1000000000,
    int freeRequests = 300,
    int freeTokens = 1000000,
    SpendWatermark lease = SpendWatermark.zero,
    int restoredCharged = 0,
    int restoredCalls = 0,
    int restoredTokens = 0,
  }) => SpendLedger(
    tier: tier,
    limitNanoUsd: limit,
    freeRequestLimit: freeRequests,
    freeTokenLimit: freeTokens,
    clock: clock,
    requireLease: true,
    restoredLease: lease,
    restoredChargedNanoUsd: restoredCharged,
    restoredProviderCalls: restoredCalls,
    restoredTokens: restoredTokens,
  );

  ReserveResult reserve(SpendLedger l) =>
      l.reserve(inputTokenEstimate: estimate);

  Matcher denied(SpendDenial reason) =>
      isA<SpendDenied>().having((d) => d.reason, 'reason', reason);

  void lease(SpendLedger l) {
    final request = l.leaseRequest(inputTokenEstimate: estimate);
    l.applyLease(request.day, request.watermark);
  }

  group('ücretli katman', () {
    test('filigran yoksa rezervasyon yok: leaseNeeded', () {
      final l = ledger(LedgerTier.paid);
      expect(reserve(l), denied(SpendDenial.leaseNeeded));
      expect(l.today.providerCalls, 0, reason: 'red sayaca girmez');
    });

    test('filigran blok blok ilerler (tavanın 1/20si), tavanla kırpılır', () {
      final l = ledger(LedgerTier.paid);
      final request = l.leaseRequest(inputTokenEstimate: estimate);
      expect(request.day, DateTime.utc(2026, 12, 19));
      expect(request.watermark.nanoUsd, amount + 1000000000 ~/ 20);
      l.applyLease(request.day, request.watermark);
      // Blok dolana dek yeni yazma gerekmez.
      final perBlock = (amount + 1000000000 ~/ 20) ~/ amount;
      for (var i = 0; i < perBlock; i++) {
        expect(reserve(l), isA<SpendReserved>(), reason: '$i');
      }
      expect(reserve(l), denied(SpendDenial.leaseNeeded));
      // Tavana yaklaşınca filigran tavanı geçmez.
      final small = ledger(LedgerTier.paid, limit: amount + 10);
      expect(
        small.leaseRequest(inputTokenEstimate: estimate).watermark.nanoUsd,
        amount + 10,
      );
    });

    test('tavan denetimi filigrandan önce gelir', () {
      final l = ledger(LedgerTier.paid, limit: 0);
      expect(reserve(l), denied(SpendDenial.limitZero));
    });

    test('filigran yalnız yükselir', () {
      final l = ledger(LedgerTier.paid);
      const high = SpendWatermark(nanoUsd: 500, calls: 5, tokens: 50);
      l
        ..applyLease(l.today.day, high)
        ..applyLease(l.today.day, SpendWatermark.zero);
      expect(l.today.lease, high);
    });
  });

  group('ücretsiz katman', () {
    test('çağrı ve token boyutu filigranla sınırlı', () {
      final l = ledger(LedgerTier.free, freeRequests: 40);
      final w = l.leaseRequest(inputTokenEstimate: estimate).watermark;
      expect(w.calls, 1 + 40 ~/ 20);
      expect(w.tokens, tokensPerCall + 1000000 ~/ 20);
      lease(l);
      expect(reserve(l), isA<SpendReserved>());
      expect(reserve(l), isA<SpendReserved>());
      expect(reserve(l), isA<SpendReserved>());
      expect(reserve(l), denied(SpendDenial.leaseNeeded));
    });

    test('sınır denetimi filigrandan önce gelir', () {
      final l = ledger(LedgerTier.free, freeRequests: 0);
      expect(reserve(l), denied(SpendDenial.freeRequestLimit));
    });
  });

  test('sahte sağlayıcı (none) filigran istemez', () {
    final l = ledger(LedgerTier.none);
    expect(reserve(l), isA<SpendReserved>());
  });

  group('yeniden başlatma (çökme)', () {
    test('geri yüklenen değer toplu yazılandan ve filigrandan büyük olanı', () {
      // Çökmeden önce: toplu yazma 3 çağrı/1000 nano; filigran 10 çağrı,
      // 9000 nano, 50000 token. Gerçek harcama filigranı aşamaz.
      final l = ledger(
        LedgerTier.paid,
        lease: const SpendWatermark(nanoUsd: 9000, calls: 10, tokens: 50000),
        restoredCharged: 1000,
        restoredCalls: 3,
        restoredTokens: 100,
      );
      expect(l.today.chargedNanoUsd, 9000);
      expect(l.today.providerCalls, 10);
      expect(l.today.usedTokens, 50000);
      // Toplu yazılan daha büyükse o alınır.
      final m = ledger(
        LedgerTier.free,
        lease: const SpendWatermark(nanoUsd: 10, calls: 1, tokens: 1),
        restoredCharged: 2000,
        restoredCalls: 7,
        restoredTokens: 900,
      );
      expect(m.today.chargedNanoUsd, 2000);
      expect(m.today.providerCalls, 7);
      expect(m.today.usedTokens, 900);
    });

    test('filigran her an taahhüdün (harcanan + açık) üstündedir', () {
      final l = ledger(LedgerTier.paid, limit: 10 * 1000000000);
      for (var i = 0; i < 200; i++) {
        var r = reserve(l);
        if (r is SpendDenied && r.reason == SpendDenial.leaseNeeded) {
          lease(l);
          r = reserve(l);
        }
        final reservation = (r as SpendReserved).reservation;
        final t = l.today;
        expect(
          t.chargedNanoUsd + t.openReservedNanoUsd,
          lessThanOrEqualTo(t.lease.nanoUsd),
        );
        if (i.isEven) l.settle(reservation);
      }
    });
  });

  test('cancel: çağrı yapılmadan geri alınan rezervasyon sayılmaz', () {
    final l = ledger(LedgerTier.paid);
    lease(l);
    final r = (reserve(l) as SpendReserved).reservation;
    l.cancel(r);
    expect(l.today.providerCalls, 0);
    expect(l.today.openReservedNanoUsd, 0);
    expect(l.today.reservedNanoUsd, 0);
    expect(l.settle(r), 0, reason: 'iptal edilen kapatılmaz');
    l.cancel(r);
    expect(l.today.providerCalls, 0, reason: 'ikinci iptal etkisiz');
  });

  test('SpendWatermark.max her boyutta büyüğü alır', () {
    const a = SpendWatermark(nanoUsd: 1, calls: 9, tokens: 3);
    const b = SpendWatermark(nanoUsd: 5, calls: 2, tokens: 3);
    expect(a.max(b), const SpendWatermark(nanoUsd: 5, calls: 9, tokens: 3));
  });
}
