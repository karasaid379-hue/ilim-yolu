import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'large_history.dart';
import 'user_support.dart';

/// Ölçüm ve sorgu planı testlerinin kukla geçmişi, uygulamanın yazdığıyla
/// aynı satırlardan oluşur; yoksa ölçülen veri gerçeği temsil etmez.
void main() {
  // Üç ayrı dosya/bellek veritabanı; aynı bağlantıyı paylaşmazlar.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('doğrudan yazılan geçmiş, deponun yazdığıyla aynıdır', () async {
    final folder = Directory.systemTemp.createTempSync('ilim_gecmis_');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File.fromUri(folder.uri.resolve(userDbFileName));
    final written = await writeLargeHistory(
      file,
      profiles: 2,
      roundsPerProfile: 40,
    );
    final direct = UserDatabase(NativeDatabase(file));
    addTearDown(direct.close);

    final saved = memoryUserDatabase();
    final profiles = DriftProfileRepository(saved);
    final clock = FakeClock();
    final rounds = DriftRoundRepository(saved, clock: clock);
    for (var p = 1; p <= 2; p++) {
      await profiles.create(name: 'Kukla $p', age: 20, avatarId: 'amblem');
    }
    for (var n = 39; n >= 0; n--) {
      for (var p = 1; p <= 2; p++) {
        final round = largeHistoryRound(n, profileId: p);
        clock.time = round.finishedAt;
        await rounds.saveFinished(round);
      }
    }

    Future<List<Map<String, Object?>>> all(UserDatabase db, String sql) async =>
        [for (final row in await db.customSelect(sql).get()) row.data];
    for (final sql in [
      'SELECT * FROM rounds ORDER BY run_id',
      'SELECT * FROM round_answers ORDER BY run_id, idx',
      'SELECT * FROM outbox ORDER BY id',
    ]) {
      expect(await all(direct, sql), await all(saved, sql), reason: sql);
    }
    expect(await rowCount(direct, 'round_answers'), written);
  });
}
