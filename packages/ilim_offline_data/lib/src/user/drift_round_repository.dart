/// Tur deposu (user.db).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart';

// Üretilen tablo sınıfı ilim_core'daki ProfileSettings ile aynı adda.
import 'user_database.dart' hide ProfileSettings;

/// [RoundRepository] uygulaması. Puan hesaplamaz; verilen değerleri yazar.
final class DriftRoundRepository implements RoundRepository {
  /// Bir depo oluşturur. [encodePayload] giden kutusu yükünü üretir.
  DriftRoundRepository(
    this._database, {
    this._clock = const SystemClock(),
    this._encodePayload = encodeRoundPayload,
  });

  final UserDatabase _database;
  final Clock _clock;
  final String Function(FinishedRound round) _encodePayload;

  /// Turu, cevaplarını ve giden kutusu kaydını tek işlemde yazar.
  ///
  /// Aynı `runId` ile idempotenttir (K5): tur zaten yazılmışsa hiçbir şey
  /// yapmadan döner; ilk kayıt, giden kutusu satırı ve yükü değişmez. Böylece
  /// "Tekrar dene" aynı kimlikle kayıpsız yeniden yazar. Herhangi bir adım
  /// hata atarsa üç tabloya da hiçbir şey yazılmaz. Olmayan profil yine hata
  /// verir.
  @override
  Future<void> saveFinished(FinishedRound round) =>
      // drift işlemleri aynı bağlantıda sırayla çalışır: eşzamanlı çağrılarda
      // ikincisi birincinin yazdığını görür.
      _database.transaction(() async {
        final existing =
            await (_database.selectOnly(_database.rounds)
                  ..addColumns([_database.rounds.runId])
                  ..where(_database.rounds.runId.equals(round.runId)))
                .getSingleOrNull();
        if (existing != null) return;
        await _database.into(_database.rounds).insert(_roundRow(round));
        for (final answer in round.answers) {
          await _database
              .into(_database.roundAnswers)
              .insert(
                RoundAnswersCompanion.insert(
                  runId: round.runId,
                  idx: answer.index,
                  questionId: answer.questionId,
                  choice: Value(answer.choice),
                  correct: answer.correct,
                  readingMs: answer.readingMs,
                  answerMs: answer.answerMs,
                  points: answer.points,
                  bonus: answer.bonus,
                ),
              );
        }
        await _database
            .into(_database.outbox)
            .insert(
              OutboxCompanion.insert(
                profileId: round.profileId,
                kind: roundFinishedOutboxKind,
                payloadJson: _encodePayload(round),
                createdAt: toDbTime(_clock.now()),
              ),
            );
      });

  @override
  Future<FinishedRound?> byRunId(String runId) async {
    final query = _database.select(_database.rounds)
      ..where((r) => r.runId.equals(runId));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return (await _withAnswers([row])).single;
  }

  @override
  Future<List<FinishedRound>> history(int profileId, {int limit = 50}) async {
    RangeError.checkNotNegative(limit, 'limit');
    final query = _database.select(_database.rounds)
      ..where((r) => r.profileId.equals(profileId))
      ..orderBy([
        (r) => OrderingTerm(expression: r.finishedAt, mode: OrderingMode.desc),
        (r) => OrderingTerm(expression: r.runId, mode: OrderingMode.desc),
      ])
      ..limit(limit);
    return _withAnswers(await query.get());
  }

  @override
  Future<List<Set<String>>> recentRoundQuestionIds(
    int profileId, {
    int rounds = 5,
  }) async {
    RangeError.checkNotNegative(rounds, 'rounds');
    // İki sorgu aynı anlık görüntüyü görsün diye tek işlemde.
    return _database.transaction(() async {
      // Sıra [history] ile aynı: bitiş anı, eşitse run_id, yeniden eskiye.
      final runs = await _database
          .customSelect(
            'SELECT run_id FROM rounds WHERE profile_id = ? '
            'ORDER BY finished_at DESC, run_id DESC LIMIT ?',
            variables: [Variable<int>(profileId), Variable<int>(rounds)],
          )
          .get();
      final runIds = [for (final row in runs) row.read<String>('run_id')];
      if (runIds.isEmpty) return const <Set<String>>[];
      final marks = List.filled(runIds.length, '?').join(', ');
      final rows = await _database
          .customSelect(
            'SELECT run_id, question_id FROM round_answers '
            'WHERE run_id IN ($marks)',
            variables: [for (final id in runIds) Variable<String>(id)],
          )
          .get();
      final byRun = {for (final id in runIds) id: <String>{}};
      for (final row in rows) {
        byRun[row.read<String>('run_id')]!.add(row.read<String>('question_id'));
      }
      return [for (final id in runIds) byRun[id]!];
    });
  }

  @override
  Future<List<DateTime>> finishedTimes(int profileId, {DateTime? since}) async {
    final query = _database.selectOnly(_database.rounds)
      ..addColumns([_database.rounds.finishedAt])
      ..where(
        _database.rounds.profileId.equals(profileId) &
            (since == null
                ? const Constant(true)
                : _database.rounds.finishedAt.isBiggerThanValue(
                    toDbTime(since),
                  )),
      )
      ..orderBy([
        OrderingTerm(
          expression: _database.rounds.finishedAt,
          mode: OrderingMode.desc,
        ),
      ]);
    return [
      for (final row in await query.get())
        fromDbTime(row.read(_database.rounds.finishedAt)!),
    ];
  }

  RoundsCompanion _roundRow(FinishedRound round) => RoundsCompanion.insert(
    runId: round.runId,
    profileId: round.profileId,
    configJson: jsonEncode({
      'topics': round.topicIds.toList()..sort(),
      'difficulty': round.difficulty.name,
      'question_count': round.questionCount,
      // Geri uyum: eski okuyucular ve v3 → v4 göçü bu alanı kullanır.
      'penalty': round.penaltyEnabled,
    }),
    source: round.source.name,
    mode: round.mode.name,
    packVersion: round.packVersion,
    startedAt: toDbTime(round.startedAt),
    finishedAt: toDbTime(round.finishedAt),
    paused: round.paused,
    rawScore: round.rawScore,
    streakBonus: round.streakBonus,
    score: round.totalScore,
    barCapacity: round.barCapacity,
    correctCount: round.correctCount,
    wrongCount: round.wrongCount,
    lateCount: round.lateCount,
    bestStreak: round.bestStreak,
    medianCorrectMs: Value(round.medianCorrectMs),
    scoringVersion: Value(round.scoringVersion),
    penaltyPoints: Value(round.penaltyPoints),
    averageResponseMs: Value(round.averageResponseMs),
    guaranteePercent: Value(round.guaranteePercent),
    penaltyEnabled: Value(round.penaltyEnabled),
    streakStep: Value(round.streakStep),
    streakCap: Value(round.streakCap),
  );

  Future<List<FinishedRound>> _withAnswers(List<RoundRow> rows) async {
    if (rows.isEmpty) return const [];
    final query = _database.select(_database.roundAnswers)
      ..where((a) => a.runId.isIn([for (final row in rows) row.runId]))
      ..orderBy([(a) => OrderingTerm(expression: a.idx)]);
    final answers = <String, List<RoundAnswerRecord>>{};
    for (final answer in await query.get()) {
      answers
          .putIfAbsent(answer.runId, () => [])
          .add(
            RoundAnswerRecord(
              index: answer.idx,
              questionId: answer.questionId,
              choice: answer.choice,
              correct: answer.correct,
              readingMs: answer.readingMs,
              answerMs: answer.answerMs,
              points: answer.points,
              bonus: answer.bonus,
            ),
          );
    }
    return [
      for (final row in rows) _toRound(row, answers[row.runId] ?? const []),
    ];
  }

  FinishedRound _toRound(RoundRow row, List<RoundAnswerRecord> answers) {
    final config = jsonDecode(row.configJson) as Map<String, Object?>;
    return FinishedRound(
      runId: row.runId,
      profileId: row.profileId,
      topicIds: (config['topics']! as List<Object?>).cast<String>(),
      difficulty: Difficulty.values.byName(config['difficulty']! as String),
      questionCount: config['question_count']! as int,
      penaltyEnabled: row.penaltyEnabled,
      mode: QuizMode.values.byName(row.mode),
      source: RoundSource.values.byName(row.source),
      packVersion: row.packVersion,
      startedAt: fromDbTime(row.startedAt),
      finishedAt: fromDbTime(row.finishedAt),
      paused: row.paused,
      rawScore: row.rawScore,
      streakBonus: row.streakBonus,
      totalScore: row.score,
      barCapacity: row.barCapacity,
      correctCount: row.correctCount,
      wrongCount: row.wrongCount,
      lateCount: row.lateCount,
      bestStreak: row.bestStreak,
      medianCorrectMs: row.medianCorrectMs,
      scoringVersion: row.scoringVersion,
      penaltyPoints: row.penaltyPoints,
      averageResponseMs: row.averageResponseMs,
      guaranteePercent: row.guaranteePercent,
      streakStep: row.streakStep,
      streakCap: row.streakCap,
      answers: answers,
    );
  }
}
