/// Giden kutusu okuyucusu (user.db).
library;

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart';

// Üretilen tablo sınıfı ilim_core'daki ProfileSettings ile aynı adda.
import 'user_database.dart' hide ProfileSettings;

/// [OutboxReader] uygulaması. Kayıtları [DriftRoundRepository] yazar.
final class DriftOutboxReader implements OutboxReader {
  /// Bir okuyucu oluşturur.
  DriftOutboxReader(this._database, {this._clock = const SystemClock()});

  final UserDatabase _database;
  final Clock _clock;

  @override
  Future<List<OutboxEntry>> pending({int limit = 100}) async {
    RangeError.checkNotNegative(limit, 'limit');
    final query = _database.select(_database.outbox)
      ..where((o) => o.sentAt.isNull())
      ..orderBy([(o) => OrderingTerm(expression: o.id)])
      ..limit(limit);
    return [
      for (final row in await query.get())
        OutboxEntry(
          id: row.id,
          kind: row.kind,
          payloadJson: row.payloadJson,
          createdAt: fromDbTime(row.createdAt),
        ),
    ];
  }

  @override
  Future<void> markSent(List<int> ids) async {
    if (ids.isEmpty) return;
    // İlk gönderim anı korunur.
    final query = _database.update(_database.outbox)
      ..where((o) => o.id.isIn(ids) & o.sentAt.isNull());
    await query.write(OutboxCompanion(sentAt: Value(toDbTime(_clock.now()))));
  }
}
