import 'package:ilim_server/src/assistant/limits/circuit_breaker.dart';
import 'package:ilim_server/src/assistant/limits/concurrency_gate.dart';
import 'package:ilim_server/src/assistant/limits/retry_policy.dart';
import 'package:test/test.dart';

/// B5 görev 13: eşzamanlılık, devre kesici, süre bütçesi ve yeniden deneme
/// (ADR 0024 §4, §5). Sahte monotonik saatle.
void main() {
  late Duration t;
  Duration clock() => t;

  setUp(() => t = Duration.zero);

  Duration ms(int v) => Duration(milliseconds: v);

  group('eşzamanlılık kapısı', () {
    test('en çok 8, dokuzuncu busy', () {
      final gate = ConcurrencyGate();
      final permits = [for (var i = 0; i < 8; i++) gate.tryAcquire()];
      expect(permits, everyElement(isNotNull));
      expect(gate.tryAcquire(), isNull);
      permits.first!.release();
      expect(gate.tryAcquire(), isNotNull);
    });

    test('bırakma iki kez sayılmaz', () {
      final gate = ConcurrencyGate(limit: 2);
      final a = gate.tryAcquire()!;
      gate.tryAcquire();
      a
        ..release()
        ..release();
      expect(gate.inFlight, 1);
    });

    test('geçersiz sınır', () {
      expect(() => ConcurrencyGate(limit: 0), throwsArgumentError);
    });
  });

  group('devre kesici', () {
    late CircuitBreaker breaker;
    setUp(() => breaker = CircuitBreaker(clock: clock));

    void fail(int n) {
      for (var i = 0; i < n; i++) {
        final pass = breaker.tryPass();
        expect(pass, isNotNull);
        breaker.recordFailure(pass!);
      }
    }

    CircuitPass pass() => breaker.tryPass()!;

    test('art arda 4 hata açmaz, 5. açar', () {
      fail(4);
      expect(breaker.state, CircuitState.closed);
      fail(1);
      expect(breaker.state, CircuitState.open);
      expect(breaker.tryPass(), isNull);
    });

    test('başarı sayacı sıfırlar', () {
      fail(4);
      breaker.recordSuccess(pass());
      fail(4);
      expect(breaker.state, CircuitState.closed);
    });

    test('60 sn açık, sonra tek deneme (yarı açık)', () {
      fail(5);
      t = ms(59999);
      expect(breaker.tryPass(), isNull);
      t = ms(60000);
      expect(breaker.state, CircuitState.halfOpen);
      final trial = breaker.tryPass();
      expect(trial?.trial, isTrue);
      expect(breaker.tryPass(), isNull, reason: 'yalnız tek deneme');
    });

    test('yarı açıkta başarı kapatır', () {
      fail(5);
      t = ms(60000);
      breaker.recordSuccess(pass());
      expect(breaker.state, CircuitState.closed);
      expect(breaker.tryPass(), isNotNull);
    });

    test('yarı açıkta hata yeniden 60 sn açar', () {
      fail(5);
      t = ms(60000);
      breaker.recordFailure(pass());
      expect(breaker.state, CircuitState.open);
      t = ms(119999);
      expect(breaker.tryPass(), isNull);
      t = ms(120000);
      expect(breaker.tryPass(), isNotNull);
    });

    test('trip: eşik beklenmeden 60 sn açar, sonra yarı açık', () {
      fail(1);
      breaker.trip(pass());
      expect(breaker.state, CircuitState.open);
      expect(breaker.tryPass(), isNull);
      t = ms(59999);
      expect(breaker.tryPass(), isNull);
      t = ms(60000);
      breaker.recordSuccess(pass());
      expect(breaker.state, CircuitState.closed);
    });

    test('yarı açık denemede trip yeniden 60 sn açar', () {
      breaker.trip(pass());
      t = ms(60000);
      final trial = pass();
      breaker.trip(trial);
      expect(breaker.tryPass(), isNull);
      t = ms(120000);
      expect(breaker.tryPass(), isNotNull);
    });

    test('bırakılan deneme hakkı geri verilir', () {
      fail(5);
      t = ms(60000);
      breaker.abandonTrial(pass());
      expect(breaker.tryPass(), isNotNull);
    });

    group('deneme jetonu (kod incelemesi küçük 5)', () {
      test('yalnız jeton sahibi denemeyi bırakır ya da sonuçlandırır', () {
        // Kapalıyken alınmış (jetonsuz) bir istek uzun sürüyor.
        final old = pass();
        fail(5);
        t = ms(60000);
        final trial = pass();
        expect(trial.trial, isTrue);
        // Eski isteğin geç gelen sonuçları denemeyi bozmaz.
        breaker
          ..abandonTrial(old)
          ..recordFailure(old)
          ..recordSuccess(old);
        expect(breaker.state, CircuitState.halfOpen);
        expect(breaker.tryPass(), isNull, reason: 'deneme hâlâ sürüyor');
        breaker.recordSuccess(trial);
        expect(breaker.state, CircuitState.closed);
      });

      test('eski deneme jetonu yeni denemeyi etkilemez', () {
        fail(5);
        t = ms(60000);
        final first = pass();
        breaker.recordFailure(first);
        t = ms(120000);
        final second = pass();
        breaker
          ..abandonTrial(first)
          ..recordSuccess(first);
        expect(breaker.tryPass(), isNull, reason: 'ikinci deneme sürüyor');
        breaker.recordFailure(second);
        expect(breaker.state, CircuitState.open);
      });
    });
  });

  group('süre bütçesi', () {
    test('kalan süre 3,5 sn den düşer, eksiye inmez', () {
      final budget = TimeBudget(clock: clock);
      expect(budget.remaining, ms(3500));
      t = ms(1200);
      expect(budget.remaining, ms(2300));
      t = ms(5000);
      expect(budget.remaining, Duration.zero);
    });

    test('ilk deneme 2,5 sn ile sınırlı', () {
      final budget = TimeBudget(clock: clock);
      expect(RetryPolicy.firstAttemptTimeout(budget), ms(2500));
      t = ms(2000);
      expect(RetryPolicy.firstAttemptTimeout(budget), ms(1500));
    });
  });

  group('yeniden deneme', () {
    Duration? retry(
      ProviderFailureKind kind,
      int remainingMs, [
      int done = 0,
    ]) => RetryPolicy.retryTimeout(
      failure: kind,
      remaining: ms(remainingMs),
      retriesDone: done,
    );

    test('kalan tam 2,0 sn: yeniden dener, süre 1,8 sn', () {
      expect(retry(ProviderFailureKind.unavailable, 2000), ms(1800));
    });

    test('kalan 1,99 sn: yeniden denemez', () {
      expect(retry(ProviderFailureKind.unavailable, 1990), isNull);
      expect(retry(ProviderFailureKind.internalError, 1990), isNull);
    });

    test('500 geçicidir, süre bütçesi izin verirse denenir', () {
      expect(retry(ProviderFailureKind.internalError, 2000), ms(1800));
    });

    test('kalan 3,0 sn: süre 2,5 sn ile sınırlı', () {
      expect(retry(ProviderFailureKind.unavailable, 3000), ms(2500));
      expect(retry(ProviderFailureKind.unavailable, 2600), ms(2400));
    });

    test('ilk deneme 2,5 sn de zaman aşımı: yeniden deneme yok', () {
      final budget = TimeBudget(clock: clock);
      t = ms(2500);
      expect(
        RetryPolicy.retryTimeout(
          failure: ProviderFailureKind.timeout,
          remaining: budget.remaining,
        ),
        isNull,
      );
      // Kalan 1,0 sn: tür geçici olsa da yetmez.
      expect(
        RetryPolicy.retryTimeout(
          failure: ProviderFailureKind.unavailable,
          remaining: budget.remaining,
        ),
        isNull,
      );
    });

    test('geçici türler yeniden denenir', () {
      for (final kind in [
        ProviderFailureKind.unavailable,
        ProviderFailureKind.internalError,
        ProviderFailureKind.connectionReset,
        ProviderFailureKind.malformedJson,
      ]) {
        expect(retry(kind, 3000), isNotNull, reason: kind.name);
      }
    });

    test('kalıcı türler yeniden denenmez', () {
      for (final kind in [
        ProviderFailureKind.timeout,
        ProviderFailureKind.clientError,
        ProviderFailureKind.paymentRequired,
        ProviderFailureKind.gatewayTimeout,
        ProviderFailureKind.serverError,
        ProviderFailureKind.safetyBlocked,
        ProviderFailureKind.maxTokens,
        ProviderFailureKind.dailyQuota,
        ProviderFailureKind.spendCap,
        // 429 dakikalık ya da ayırt edilemeyen: kısa soğuma, deneme yok.
        ProviderFailureKind.rateLimited,
      ]) {
        expect(retry(kind, 3500), isNull, reason: kind.name);
      }
    });

    test('en çok bir yeniden deneme', () {
      expect(retry(ProviderFailureKind.unavailable, 3000, 1), isNull);
    });
  });
}
