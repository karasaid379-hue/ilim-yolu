/// Şema v5 sonrası tek seferlik doldurma (A5).
///
/// Göçün yapamadığı işler: konu ve zorluk content.db'den, yerel gün cihazın
/// saat diliminden gelir; geçmiş turlar için rozetler geriye dönük verilir.
library;

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart';

import 'drift_badge_repository.dart';
import 'drift_round_repository.dart';
// Üretilen tablo sınıfı ilim_core'daki ProfileSettings ile aynı adda.
import 'user_database.dart' hide ProfileSettings;

/// Tek seferlik doldurma. Bir rozet değerlendirmesi hata alırsa bayrağı
/// kalkar ([BadgeRepository.markHistoryIncomplete]) ve sonraki açılışta yeniden
/// çalışır; yalnız eksikler yazılır.
///
/// user.db yazımları tek işlemdedir ve bayrak en son konur: yarıda kalırsa
/// hiçbir şey yazılmaz, sonraki açılışta aynı sonucu verir.
final class A5Backfill {
  /// Bir doldurma. [toLocal] yerel günü belirler.
  A5Backfill(
    this._database, {
    required this._questions,
    required this._content,
    this._toLocal = deviceLocalTime,
  });

  /// content.db'den bir seferde sorulan kimlik sayısı.
  static const int _lookupSize = 500;

  final UserDatabase _database;
  final QuestionRepository _questions;
  final ContentRepository _content;
  final ToLocalTime _toLocal;

  /// Gerekiyorsa doldurur.
  ///
  /// [contentAvailable] false ise (soru paketi kullanılamıyor) yalnız yerel
  /// gün yazılır ve bayrak konmaz: konu, zorluk ve rozetler paket gelince
  /// doldurulur.
  Future<void> run({required bool contentAvailable}) async {
    await _awardInterruptedRound(contentAvailable: contentAvailable);
    if (await _isDone()) return;
    // content.db okumaları user.db işleminin dışında.
    final questions = <Question>[];
    TopicCatalog? catalog;
    if (contentAvailable) {
      final ids = await _unknownQuestionIds();
      for (var start = 0; start < ids.length; start += _lookupSize) {
        questions.addAll(
          await _questions.byIds(ids.skip(start).take(_lookupSize).toList()),
        );
      }
      catalog = await _content.topicCatalog();
    }
    await _database.transaction(() async {
      if (await _isDone()) return;
      await _fillLocalDays();
      final known = catalog;
      if (known == null) return;
      await _fillTopics(questions);
      await _awardPastBadges(known);
      await _database
          .into(_database.appMeta)
          .insert(AppMetaCompanion.insert(key: a5BackfillKey, value: '1'));
    });
  }

  /// Son turun rozetleri verilmeden uygulama kapandıysa tamamlar.
  ///
  /// Önceki turların hepsi değerlendirilmişse (bayrak duruyorsa) yalnız o tur,
  /// kaydından hemen sonraki gibi değerlendirilir ([BadgeAwarder]); açılış,
  /// uzun bir geçmişin baştan taranmasını beklemez. Değerlendirilemiyorsa
  /// (paket yok, tur ya da konusu eksik) geri tarama istenir.
  Future<void> _awardInterruptedRound({required bool contentAvailable}) async {
    final query = _database.select(_database.appMeta)
      ..where((m) => m.key.equals(badgesPendingKey));
    final pending = await query.getSingleOrNull();
    if (pending == null) return;
    final badges = DriftBadgeRepository(_database);
    if (contentAvailable && await _isDone()) {
      final rounds = DriftRoundRepository(_database, toLocal: _toLocal);
      final round = await rounds.byRunId(pending.value);
      if (round != null && round.answers.every((a) => a.topicId != null)) {
        final catalog = await _content.topicCatalog();
        // Rozetler ve işaretin silinmesi tek işlemdedir (award).
        await BadgeAwarder(stats: rounds, badges: badges).awardAfter(
          round,
          groupOf: (topicId) => catalog.topicById(topicId)?.groupId,
        );
        return;
      }
    }
    await _database.transaction(() async {
      final marker = _database.delete(_database.appMeta)
        ..where((m) => m.key.equals(badgesPendingKey));
      await marker.go();
      await badges.markHistoryIncomplete();
    });
  }

  Future<bool> _isDone() => DriftBadgeRepository(_database).historyComplete();

  Future<List<String>> _unknownQuestionIds() async {
    final rows = await _database
        .customSelect(
          'SELECT DISTINCT question_id FROM round_answers '
          'WHERE topic_id IS NULL OR difficulty IS NULL',
        )
        .get();
    return [for (final row in rows) row.read<String>('question_id')];
  }

  /// Pakette olmayan sorunun cevabı NULL kalır.
  Future<void> _fillTopics(List<Question> questions) => _database.batch((
    batch,
  ) {
    for (final question in questions) {
      batch
        ..update(
          _database.roundAnswers,
          RoundAnswersCompanion(topicId: Value(question.topicId)),
          where: (a) => a.questionId.equals(question.id) & a.topicId.isNull(),
        )
        ..update(
          _database.roundAnswers,
          RoundAnswersCompanion(difficulty: Value(question.difficulty.name)),
          where: (a) =>
              a.questionId.equals(question.id) & a.difficulty.isNull(),
        );
    }
  });

  Future<void> _fillLocalDays() async {
    final query = _database.selectOnly(_database.rounds)
      ..addColumns([_database.rounds.runId, _database.rounds.finishedAt])
      ..where(_database.rounds.localDay.isNull());
    final rows = await query.get();
    await _database.batch((batch) {
      for (final row in rows) {
        final runId = row.read(_database.rounds.runId)!;
        final finishedAt = fromDbTime(row.read(_database.rounds.finishedAt)!);
        batch.update(
          _database.rounds,
          RoundsCompanion(
            localDay: Value(LocalDay.keyOf(_toLocal(finishedAt))),
          ),
          where: (r) => r.runId.equals(runId),
        );
      }
    });
  }

  /// Her profilin turlarını kronolojik oynatır. `earned_at` ve `run_id`
  /// kazandıran turundur; var olan rozet değişmez.
  Future<void> _awardPastBadges(TopicCatalog catalog) async {
    final rounds = DriftRoundRepository(_database, toLocal: _toLocal);
    final badges = DriftBadgeRepository(_database);
    final profiles = await _database.select(_database.profiles).get();
    for (final profile in profiles) {
      final history = await rounds.datedRounds(profile.id);
      final earned = BadgeRules.firstEarned(
        history,
        profileId: profile.id,
        groupOf: (topicId) => catalog.topicById(topicId)?.groupId,
      );
      await badges.award([
        for (final MapEntry(key: (id, detail), value: award) in earned.entries)
          (
            profileId: profile.id,
            id: id,
            detail: detail,
            runId: award.runId,
            earnedAt: award.at,
          ),
      ]);
    }
  }
}
