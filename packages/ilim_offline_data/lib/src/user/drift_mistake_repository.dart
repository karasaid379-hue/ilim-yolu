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
    // Soru başına son cevap: aynı profilin aynı soruya answered_at, run_id,
    // idx sırasında daha sonraki cevabı yok (answers_question_time). Tekrar
    // turları da sayılır. Sonuç, son cevabı en yeni olandan eskiye.
    final rows = await _database
        .customSelect(
          'SELECT a.question_id AS question_id '
          'FROM rounds r JOIN round_answers a ON a.run_id = r.run_id '
          'WHERE r.profile_id = ? AND a.correct = 0 AND NOT EXISTS ('
          'SELECT 1 FROM round_answers b '
          'JOIN rounds s ON s.run_id = b.run_id '
          'WHERE b.question_id = a.question_id '
          'AND (b.answered_at, b.run_id, b.idx) '
          '> (a.answered_at, a.run_id, a.idx) '
          'AND s.profile_id = r.profile_id) '
          'ORDER BY a.answered_at DESC, a.run_id DESC, a.idx DESC',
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
