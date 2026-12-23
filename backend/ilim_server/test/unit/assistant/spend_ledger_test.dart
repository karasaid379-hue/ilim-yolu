import 'package:ilim_server/src/assistant/spend/pacific_time.dart';
import 'package:ilim_server/src/assistant/spend/pricing.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:test/test.dart';

/// B5 görev 15: harcama sayacı (ADR 0022 §8, ADR 0024 §6). Sahte saatle.
void main() {
  late DateTime now;
  DateTime clock() => now;

  setUp(() => now = DateTime.utc(2026, 12, 19, 12));

  const usd = 1000000000; // nano-USD
  const pricing = ModelPricing.geminiStandard;

  group('maliyet formülü', () {
    test('fiyat 1,50 / 7,50 USD/MTok', () {
      expect(pricing.inputNanoUsdPerToken * 1000000, 1.5 * usd);
      expect(pricing.outputNanoUsdPerToken * 1000000, 7.5 * usd);
    });

    test('düşünme token çıktı fiyatıyla, toplam token kullanılmaz', () {
      // ADR 0022 §8 örneği: 3000 girdi, 80 yanıt, 400 düşünme = 0,0081 USD.
      final usage = TokenUsage(
        promptTokens: 3000,
        candidatesTokens: 80,
        thoughtsTokens: 400,
      );
      expect(pricing.cost(usage), 8100000);
      expect(usage.billedOutputTokens, 480);
    });

    test('düşünme yoksa yalnız yanıt', () {
      expect(
        pricing.cost(TokenUsage(promptTokens: 1000, candidatesTokens: 50)),
        1000 * 1500 + 50 * 7500,
      );
    });

    test('araç girdi token girdi fiyatıyla eklenir', () {
      expect(
        pricing.cost(
          TokenUsage(
            promptTokens: 100,
            candidatesTokens: 0,
            toolUsePromptTokens: 10,
          ),
        ),
        110 * 1500,
      );
    });

    test('rezervasyon = girdi tahmini × girdi + 1024 × çıktı', () {
      expect(kMaxOutputTokens, 1024);
      expect(
        pricing.reservation(inputTokenEstimate: 4000, maxOutputTokens: 1024),
        4000 * 1500 + 1024 * 7500,
      );
    });

    test('girdi tahmini bayt sayısıdır (tutucu)', () {
      expect(conservativeInputTokenEstimate([100, 23]), 123);
    });

    test('mikro-USD yukarı yuvarlanır', () {
      expect(nanoToMicroCeil(0), 0);
      expect(nanoToMicroCeil(1), 1);
      expect(nanoToMicroCeil(1000), 1);
      expect(nanoToMicroCeil(1001), 2);
    });

    test('eksi token kabul edilmez', () {
      expect(
        () => TokenUsage(promptTokens: -1, candidatesTokens: 0),
        throwsArgumentError,
      );
    });
  });

  group('ücretli katman', () {
    final reservation = pricing.reservation(
      inputTokenEstimate: 1000,
      maxOutputTokens: kMaxOutputTokens,
    );

    SpendLedger paid(int limit, {int restored = 0}) => SpendLedger(
      tier: LedgerTier.paid,
      limitNanoUsd: limit,
      clock: clock,
      restoredChargedNanoUsd: restored,
    );

    test('tavan 0 ise hiç çağrı yok', () {
      final ledger = paid(0);
      final result = ledger.reserve(inputTokenEstimate: 1);
      expect(
        result,
        isA<SpendDenied>().having((d) => d.reason, 'r', SpendDenial.limitZero),
      );
      expect(ledger.today.providerCalls, 0);
    });

    test('açık rezervasyonlar tavana sayılır (atomik)', () {
      final ledger = paid(reservation * 2);
      expect(ledger.reserve(inputTokenEstimate: 1000), isA<SpendReserved>());
      expect(ledger.reserve(inputTokenEstimate: 1000), isA<SpendReserved>());
      expect(
        ledger.reserve(inputTokenEstimate: 1000),
        isA<SpendDenied>().having(
          (d) => d.reason,
          'r',
          SpendDenial.limitReached,
        ),
      );
      expect(ledger.today.openReservedNanoUsd, reservation * 2);
    });

    test('yanıt sonrası gerçek maliyetle düzeltilir, yer açılır', () {
      final usage = TokenUsage(
        promptTokens: 900,
        candidatesTokens: 60,
        thoughtsTokens: 200,
      );
      // Tavan: iki rezervasyon + birinin gerçek maliyeti.
      final ledger = paid(reservation * 2 + pricing.cost(usage));
      final a = (ledger.reserve(
        inputTokenEstimate: 1000,
      ) as SpendReserved).reservation;
      ledger.reserve(inputTokenEstimate: 1000);
      expect(ledger.reserve(inputTokenEstimate: 1000), isA<SpendDenied>());
      ledger.settle(a, usage: usage);
      expect(ledger.today.chargedNanoUsd, pricing.cost(usage));
      expect(ledger.today.openReservedNanoUsd, reservation);
      expect(ledger.today.thoughtsTokens, 200);
      expect(ledger.reserve(inputTokenEstimate: 1000), isA<SpendReserved>());
    });

    test('yanıt gelmezse rezervasyon tam tutar kalır', () {
      final ledger = paid(reservation * 10);
      final r = (ledger.reserve(
        inputTokenEstimate: 1000,
      ) as SpendReserved).reservation;
      ledger.settle(r);
      expect(ledger.today.chargedNanoUsd, reservation);
      expect(ledger.today.openReservedNanoUsd, 0);
    });

    test('ikinci kapatma yok sayılır', () {
      final ledger = paid(reservation * 10);
      final r = (ledger.reserve(
        inputTokenEstimate: 1000,
      ) as SpendReserved).reservation;
      ledger
        ..settle(r)
        ..settle(r);
      expect(ledger.today.chargedNanoUsd, reservation);
      expect(r.settled, isTrue);
    });

    test('yeniden başlatmada bugünün kaydı geri yüklenir', () {
      final ledger = paid(reservation * 3, restored: reservation * 2 + 1);
      expect(ledger.reserve(inputTokenEstimate: 1000), isA<SpendDenied>());
    });

    test('UTC 00.00 sıfırlanır; önceki günün rezervasyonu o güne yazılır', () {
      now = DateTime.utc(2026, 12, 19, 23, 59, 59);
      final ledger = paid(reservation);
      final r = (ledger.reserve(
        inputTokenEstimate: 1000,
      ) as SpendReserved).reservation;
      expect(ledger.reserve(inputTokenEstimate: 1000), isA<SpendDenied>());
      now = DateTime.utc(2026, 12, 20);
      expect(ledger.today.chargedNanoUsd, 0);
      ledger.settle(r);
      expect(ledger.today.chargedNanoUsd, 0, reason: 'dünün kaydına yazıldı');
      expect(ledger.reserve(inputTokenEstimate: 1000), isA<SpendReserved>());
    });

    test('eksi tavan kabul edilmez', () {
      expect(() => paid(-1), throwsArgumentError);
    });
  });

  group('ücretsiz katman', () {
    test('USD tavanı uygulanmaz, sayaç ve varsayımsal USD tutulur', () {
      final ledger = SpendLedger(
        tier: LedgerTier.free,
        limitNanoUsd: 0,
        clock: clock,
      );
      final r = (ledger.reserve(
        inputTokenEstimate: 500,
      ) as SpendReserved).reservation;
      final usage = TokenUsage(
        promptTokens: 400,
        candidatesTokens: 30,
        thoughtsTokens: 100,
      );
      ledger.settle(r, usage: usage);
      expect(ledger.today.providerCalls, 1);
      expect(ledger.today.promptTokens, 400);
      expect(ledger.today.chargedNanoUsd, pricing.cost(usage));
    });

    test('günlük çağrı sınırı (B5_FREE_DAILY_REQUEST_LIMIT)', () {
      final ledger = SpendLedger(
        tier: LedgerTier.free,
        limitNanoUsd: 0,
        freeRequestLimit: 3,
        clock: clock,
      );
      for (var i = 0; i < 3; i++) {
        final r = (ledger.reserve(
          inputTokenEstimate: 10,
        ) as SpendReserved).reservation;
        ledger.settle(
          r,
          usage: TokenUsage(promptTokens: 5, candidatesTokens: 5),
        );
      }
      expect(
        ledger.reserve(inputTokenEstimate: 10),
        isA<SpendDenied>().having(
          (d) => d.reason,
          'r',
          SpendDenial.freeRequestLimit,
        ),
      );
      now = DateTime.utc(2026, 12, 20);
      expect(ledger.reserve(inputTokenEstimate: 10), isA<SpendReserved>());
    });

    test('günlük token sınırı: tahmin rezerve edilir, gerçekle düzeltilir', () {
      // Her rezervasyon 976 + 1024 = 2000 token. Sınır 5000: üçüncüsü
      // (6000) sığmaz; ilki 1000 gerçek tokenla kapanınca 5000'e sığar.
      final ledger = SpendLedger(
        tier: LedgerTier.free,
        limitNanoUsd: 0,
        freeTokenLimit: 5000,
        clock: clock,
      );
      final a = (ledger.reserve(
        inputTokenEstimate: 976,
      ) as SpendReserved).reservation;
      expect(ledger.reserve(inputTokenEstimate: 976), isA<SpendReserved>());
      expect(
        ledger.reserve(inputTokenEstimate: 976),
        isA<SpendDenied>().having(
          (d) => d.reason,
          'r',
          SpendDenial.freeTokenLimit,
        ),
      );
      // Gerçek kullanım 600 + 100 + 300 = 1000 token.
      ledger.settle(
        a,
        usage: TokenUsage(
          promptTokens: 600,
          candidatesTokens: 100,
          thoughtsTokens: 300,
        ),
      );
      expect(ledger.today.usedTokens, 1000);
      expect(
        ledger.reserve(inputTokenEstimate: 976),
        isNot(isA<SpendDenied>()),
      );
    });

    test('yanıtsız çağrıda rezerve token tam sayılır', () {
      final ledger = SpendLedger(
        tier: LedgerTier.free,
        limitNanoUsd: 0,
        clock: clock,
      );
      final r = (ledger.reserve(
        inputTokenEstimate: 100,
      ) as SpendReserved).reservation;
      ledger.settle(r);
      expect(ledger.today.usedTokens, 100 + kMaxOutputTokens);
    });

    test('yeniden başlatmada çağrı ve token sayısı geri yüklenir', () {
      final ledger = SpendLedger(
        tier: LedgerTier.free,
        limitNanoUsd: 0,
        freeRequestLimit: 5,
        restoredProviderCalls: 5,
        clock: clock,
      );
      expect(ledger.reserve(inputTokenEstimate: 1), isA<SpendDenied>());
      final tokens = SpendLedger(
        tier: LedgerTier.free,
        limitNanoUsd: 0,
        freeTokenLimit: 2000,
        restoredTokens: 1000,
        clock: clock,
      );
      expect(tokens.reserve(inputTokenEstimate: 1), isA<SpendDenied>());
    });

    test('ücretli katmanda ücretsiz sayaç sınırları uygulanmaz', () {
      final ledger = SpendLedger(
        tier: LedgerTier.paid,
        limitNanoUsd: usd,
        freeRequestLimit: 0,
        freeTokenLimit: 0,
        clock: clock,
      );
      expect(ledger.reserve(inputTokenEstimate: 1), isA<SpendReserved>());
    });

    test('günlük kota hatası Pasifik gece yarısına dek kilitler', () {
      final ledger = SpendLedger(
        tier: LedgerTier.free,
        limitNanoUsd: 0,
        clock: clock,
      )..lockProviderQuota();
      expect(ledger.quotaLockedUntil, DateTime.utc(2026, 12, 20, 8));
      expect(
        ledger.reserve(inputTokenEstimate: 1),
        isA<SpendDenied>().having(
          (d) => d.reason,
          'r',
          SpendDenial.quotaLocked,
        ),
      );
      // UTC gece yarısı kilidi açmaz.
      now = DateTime.utc(2026, 12, 20, 7, 59);
      expect(ledger.reserve(inputTokenEstimate: 1), isA<SpendDenied>());
      now = DateTime.utc(2026, 12, 20, 8);
      expect(ledger.reserve(inputTokenEstimate: 1), isA<SpendReserved>());
      expect(ledger.quotaLockedUntil, isNull);
    });
  });

  group('Pasifik gece yarısı', () {
    test('kış (PST, UTC−8)', () {
      expect(
        nextPacificMidnight(DateTime.utc(2026, 12, 19, 12)),
        DateTime.utc(2026, 12, 20, 8),
      );
      expect(
        nextPacificMidnight(DateTime.utc(2026, 12, 20, 7, 59)),
        DateTime.utc(2026, 12, 20, 8),
      );
    });

    test('yaz (PDT, UTC−7)', () {
      expect(
        nextPacificMidnight(DateTime.utc(2026, 7, 1, 6, 59)),
        DateTime.utc(2026, 7, 1, 7),
      );
      expect(
        nextPacificMidnight(DateTime.utc(2026, 7, 1, 7)),
        DateTime.utc(2026, 7, 2, 7),
      );
    });

    test('yaz saatine geçiş günü (8 Mart 2026)', () {
      // 01.00 PST: sonraki gece yarısı 9 Mart 00.00 PDT.
      expect(
        nextPacificMidnight(DateTime.utc(2026, 3, 8, 9)),
        DateTime.utc(2026, 3, 9, 7),
      );
      // 7 Mart 23.59 PST: sonraki gece yarısı 8 Mart 00.00 PST.
      expect(
        nextPacificMidnight(DateTime.utc(2026, 3, 8, 7, 59)),
        DateTime.utc(2026, 3, 8, 8),
      );
    });

    test('kış saatine dönüş günü (1 Kasım 2026)', () {
      // 01.30 PDT: sonraki gece yarısı 2 Kasım 00.00 PST.
      expect(
        nextPacificMidnight(DateTime.utc(2026, 11, 1, 8, 30)),
        DateTime.utc(2026, 11, 2, 8),
      );
      // 31 Ekim 23.59 PDT: sonraki gece yarısı 1 Kasım 00.00 PDT.
      expect(
        nextPacificMidnight(DateTime.utc(2026, 11, 1, 6, 59)),
        DateTime.utc(2026, 11, 1, 7),
      );
    });

    test('yaz saati sınır anları', () {
      expect(isPacificDaylightTime(DateTime.utc(2026, 3, 8, 9, 59)), isFalse);
      expect(isPacificDaylightTime(DateTime.utc(2026, 3, 8, 10)), isTrue);
      expect(isPacificDaylightTime(DateTime.utc(2026, 11, 1, 8, 59)), isTrue);
      expect(isPacificDaylightTime(DateTime.utc(2026, 11, 1, 9)), isFalse);
    });
  });
}
