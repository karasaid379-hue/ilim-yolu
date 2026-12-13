import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'user_support.dart';

void main() {
  late UserDatabase database;
  late FakeClock clock;
  late DriftOutboxReader outbox;

  setUp(() async {
    database = memoryUserDatabase();
    clock = FakeClock();
    outbox = DriftOutboxReader(database, clock: clock);
    final profile = await DriftProfileRepository(
      database,
      clock: clock,
    ).create(name: 'Kukla', age: 30, avatarId: 'kukla-avatar');
    final rounds = DriftRoundRepository(database, clock: clock);
    for (var n = 1; n <= 3; n++) {
      await rounds.saveFinished(
        sampleRound(profileId: profile.id, runId: 'tur-$n'),
      );
    }
  });

  Future<List<int>> pendingIds({int limit = 100}) async => [
    for (final entry in await outbox.pending(limit: limit)) entry.id,
  ];

  test('bekleyenler yazım sırasıyla ve sınırlı döner', () async {
    expect(await pendingIds(), [1, 2, 3]);
    expect(await pendingIds(limit: 2), [1, 2]);
    expect((await outbox.pending()).every((e) => e.sentAt == null), isTrue);
  });

  test('gönderilen kayıt bekleyenlerden düşer, ilk anı korunur', () async {
    clock.advance();
    final first = clock.time;
    await outbox.markSent([1, 3]);

    expect(await pendingIds(), [2]);

    clock.advance();
    await outbox.markSent([1, 2]);
    await outbox.markSent(const []);

    expect(await pendingIds(), isEmpty);
    final rows = await database.select(database.outbox).get();
    final sentAt = {for (final row in rows) row.id: row.sentAt};
    expect(sentAt, {
      1: first.microsecondsSinceEpoch,
      2: clock.time.microsecondsSinceEpoch,
      3: first.microsecondsSinceEpoch,
    });
  });
}
