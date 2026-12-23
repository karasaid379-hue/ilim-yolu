import 'package:ilim_server/src/avatar/limits/counter_store.dart';
import 'package:test/test.dart';

import '../../support/avatar_fixture.dart';

void main() {
  const calls = AvatarCounter.providerCalls;
  const tokens = AvatarCounter.tokens;
  late TestClock clock;
  late InMemoryCounterStore store;

  setUp(() {
    clock = TestClock();
    store = InMemoryCounterStore(clock: clock.call);
  });

  test('sınıra kadar ayırır; dolunca null; sayaçlar ayrıdır', () async {
    expect(await store.tryReserve(calls, 1, limit: 2), isNotNull);
    expect(await store.tryReserve(calls, 1, limit: 2), isNotNull);
    expect(await store.tryReserve(calls, 1, limit: 2), isNull);
    expect(await store.usedToday(calls), 2);
    expect(await store.usedToday(tokens), 0);
    expect(await store.tryReserve(tokens, 3, limit: 2), isNull);
  });

  test('eşzamanlı isteklerde sınır aşılmaz', () async {
    final results = await Future.wait([
      for (var i = 0; i < 10; i++) store.tryReserve(calls, 1, limit: 3),
    ]);
    expect(results.nonNulls, hasLength(3));
  });

  test('bırakılan rezervasyon sayacı tüketmez; bir kez etkilidir', () async {
    final first = (await store.tryReserve(calls, 1, limit: 1))!;
    await first.release();
    await first.release();
    expect(await store.usedToday(calls), 0);
    expect(await store.tryReserve(calls, 1, limit: 1), isNotNull);
  });

  test('gerçek kullanımla düzeltilir', () async {
    final reservation = (await store.tryReserve(tokens, 1000, limit: 5000))!;
    await reservation.settle(300);
    await reservation.release();
    expect(await store.usedToday(tokens), 300);
    final second = (await store.tryReserve(tokens, 100, limit: 5000))!;
    await second.settle(900);
    expect(await store.usedToday(tokens), 1200);
  });

  test('UTC günü dönünce sıfırlanır; eski rezervasyon dokunmaz', () async {
    final old = (await store.tryReserve(calls, 1, limit: 1))!;
    clock.advance(const Duration(days: 1));
    expect(await store.usedToday(calls), 0);
    expect(await store.tryReserve(calls, 1, limit: 1), isNotNull);
    await old.release();
    expect(await store.usedToday(calls), 1);
  });

  test('geçersiz miktar', () {
    expect(store.tryReserve(calls, 0, limit: 1), throwsArgumentError);
  });
}
