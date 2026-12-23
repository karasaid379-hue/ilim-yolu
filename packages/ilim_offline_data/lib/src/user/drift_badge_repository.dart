/// Rozet deposu (user.db).
library;

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart';

// Üretilen tablo sınıfı ilim_core'daki ProfileSettings ile aynı adda.
import 'drift_round_repository.dart' show badgesPendingKey;
import 'user_database.dart' hide ProfileSettings;

/// `app_meta` anahtarı: geçmiş turlar tarandı. Yokken açılışta `A5Backfill`
/// çalışır.
const String a5BackfillKey = 'a5_backfill_v1';

/// [BadgeRepository] uygulaması.
final class DriftBadgeRepository implements BadgeRepository {
  /// Bir depo oluşturur.
  DriftBadgeRepository(this._database);

  final UserDatabase _database;

  @override
  Future<List<EarnedBadge>> earned(int profileId) =>
      _select((b) => b.profileId.equals(profileId));

  @override
  Future<List<EarnedBadge>> byRunId(String runId) =>
      _select((b) => b.runId.equals(runId));

  @override
  Future<void> award(
    Iterable<EarnedBadge> badges, {
    String? evaluatedRunId,
  }) async {
    final rows = [
      for (final badge in badges)
        BadgesCompanion.insert(
          profileId: badge.profileId,
          badgeId: badge.id.code,
          detail: Value(badge.detail),
          runId: Value(badge.runId),
          earnedAt: toDbTime(badge.earnedAt),
        ),
    ];
    // Rozetler ve "değerlendirildi" bilgisi birlikte yazılır.
    await _database.transaction(() async {
      // Var olan satır (profil, rozet, ayrıntı) değişmez: ilk kazanım korunur.
      if (rows.isNotEmpty) {
        await _database.batch(
          (batch) => batch.insertAll(
            _database.badges,
            rows,
            mode: InsertMode.insertOrIgnore,
          ),
        );
      }
      // Yalnız bu turun işareti: başka bir tur hâlâ bekliyor olabilir.
      if (evaluatedRunId == null) return;
      await (_database.delete(_database.appMeta)..where(
            (m) =>
                m.key.equals(badgesPendingKey) & m.value.equals(evaluatedRunId),
          ))
          .go();
    });
  }

  @override
  Future<bool> historyComplete() async {
    final query = _database.select(_database.appMeta)
      ..where((m) => m.key.equals(a5BackfillKey));
    return await query.getSingleOrNull() != null;
  }

  @override
  Future<void> markHistoryIncomplete() async {
    await (_database.delete(
      _database.appMeta,
    )..where((m) => m.key.equals(a5BackfillKey))).go();
  }

  Future<List<EarnedBadge>> _select(
    Expression<bool> Function(Badges badges) filter,
  ) async {
    final query = _database.select(_database.badges)
      ..where(filter)
      ..orderBy([
        (b) => OrderingTerm(expression: b.earnedAt),
        (b) => OrderingTerm(expression: b.badgeId),
        (b) => OrderingTerm(expression: b.detail),
      ]);
    return [
      for (final row in await query.get())
        // Tanınmayan kod (ileri sürümden kalma) gösterilmez.
        if (BadgeId.fromCode(row.badgeId) case final id?)
          (
            profileId: row.profileId,
            id: id,
            detail: row.detail,
            runId: row.runId,
            earnedAt: fromDbTime(row.earnedAt),
          ),
    ];
  }
}
