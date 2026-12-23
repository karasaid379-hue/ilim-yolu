/// Yanlış ve zayıf konu sorguları (user.db).
library;

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart';

import 'drift_round_repository.dart';
// Üretilen tablo sınıfı ilim_core'daki ProfileSettings ile aynı adda.
import 'user_database.dart' hide ProfileSettings;

/// [MistakeRepository] uygulaması; `MistakeRules` ile eşdeğerdir.
final class DriftMistakeRepository implements MistakeRepository {
  /// Bir depo oluşturur.
  DriftMistakeRepository(this._database);

  final UserDatabase _database;

  @override
  Future<List<String>> unresolvedQuestionIds(int profileId) async {
    // Soru başına son cevap; tekrar turları da sayılır. Sonuç, son cevabı en
    // yeni olandan eskiye.
    final rows = await _database
        .customSelect(
          'SELECT question_id FROM (${answerPerQuestionSql(pick: 'MAX')}) '
          'WHERE correct = 0 ORDER BY position DESC',
          variables: [Variable<int>(profileId)],
        )
        .get();
    return [for (final row in rows) row.read<String>('question_id')];
  }

  @override
  Future<List<String>> weakTopicIds(
    int profileId, {
    required DateTime now,
  }) async {
    final stats = await DriftRoundRepository(
      _database,
    ).topicStats(profileId, since: now.subtract(MistakeRules.weakTopicWindow));
    return [
      for (final entry in stats.entries)
        if (MistakeRules.isWeak(entry.value)) entry.key,
    ]..sort();
  }
}
