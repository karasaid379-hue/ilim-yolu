/// Tur deposu ve sıralama/istatistik sorguları (user.db).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart';

// Üretilen tablo sınıfı ilim_core'daki ProfileSettings ile aynı adda.
import 'user_database.dart' hide ProfileSettings;

/// Bir anı cihazın yerel saatine çevirir; yalnız testte başkası verilir.
typedef ToLocalTime = DateTime Function(DateTime instant);

/// [ToLocalTime] varsayılanı: cihazın şu anki saat dilimi.
DateTime deviceLocalTime(DateTime instant) => instant.toLocal();

/// SQL'de bir değişken listesine en çok bu kadar kimlik yazılır.
const int _chunkSize = 500;

/// [RoundRepository] ve [RoundStatsRepository] uygulaması. Puan hesaplamaz;
/// verilen değerleri yazar. İstatistik sorgularının anlamı `ilim_core`'daki
/// saf karşılıklarıyla aynıdır.
final class DriftRoundRepository
    implements RoundRepository, RoundStatsRepository {
  /// Bir depo oluşturur. [encodePayload] giden kutusu yükünü üretir;
  /// [toLocal] turun yerel gününü belirler.
  DriftRoundRepository(
    this._database, {
    this._clock = const SystemClock(),
    this._encodePayload = encodeRoundPayload,
    this._toLocal = deviceLocalTime,
  });

  final UserDatabase _database;
  final Clock _clock;
  final String Function(FinishedRound round) _encodePayload;
  final ToLocalTime _toLocal;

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
                  topicId: Value(answer.topicId),
                  difficulty: Value(answer.difficulty?.name),
                  answeredAt: Value(toDbTime(round.finishedAt)),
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

  @override
  Future<List<FinishedRound>> page(
    int profileId, {
    RoundCursor? before,
    int limit = 30,
  }) async {
    RangeError.checkNotNegative(limit, 'limit');
    // Satır değeri karşılaştırması rounds_profile_history üzerinde kaldığı
    // yerden sürer; atlama ve tekrar olmaz.
    final rows = await _database
        .customSelect(
          'SELECT * FROM rounds WHERE profile_id = ? '
          '${before == null ? '' : 'AND (finished_at, run_id) < (?, ?) '}'
          'ORDER BY finished_at DESC, run_id DESC LIMIT ?',
          variables: [
            Variable<int>(profileId),
            if (before != null) ...[
              Variable<int>(toDbTime(before.finishedAt)),
              Variable<String>(before.runId),
            ],
            Variable<int>(limit),
          ],
        )
        .get();
    return [
      for (final row in rows)
        _toRound(_database.rounds.map(row.data), const []),
    ];
  }

  @override
  Future<Map<int, int>> scoreTotals({
    Set<String>? topicIds,
    DifficultyFilter difficulty = DifficultyFilter.all,
    DateTime? since,
    DateTime? until,
  }) async {
    final wanted = difficulty.questionDifficulty;
    final rounds = StringBuffer('r.counts_toward_score = 1');
    final roundVariables = <Variable<Object>>[];
    if (since != null) {
      rounds.write(' AND r.finished_at >= ?');
      roundVariables.add(Variable<int>(toDbTime(since)));
    }
    if (until != null) {
      rounds.write(' AND r.finished_at < ?');
      roundVariables.add(Variable<int>(toDbTime(until)));
    }
    if (difficulty == DifficultyFilter.mixed) {
      rounds.write(
        ' AND CASE WHEN json_valid(r.config_json) '
        r"THEN json_extract(r.config_json, '$.difficulty') END = ?",
      );
      roundVariables.add(Variable<String>(Difficulty.mixed.name));
    }
    // CROSS JOIN profilleri dış döngüde tutar: her profilin turları
    // rounds_profile_score ile aranır.
    const from = 'FROM profiles p CROSS JOIN rounds r ON r.profile_id = p.id';

    final String sql;
    final answerVariables = <Variable<Object>>[];
    if (topicIds == null && wanted == null) {
      sql =
          'SELECT r.profile_id AS profile_id, SUM(r.score) AS total $from '
          'WHERE $rounds GROUP BY r.profile_id';
    } else {
      final answers = StringBuffer();
      if (topicIds != null) {
        final marks = List.filled(topicIds.length, '?').join(', ');
        answers.write(' AND a.topic_id IN ($marks)');
        answerVariables.addAll(topicIds.map(Variable<String>.new));
      }
      if (wanted != null) {
        answers.write(' AND a.difficulty = ?');
        answerVariables.add(Variable<String>(wanted.name));
      }
      // filteredRoundScore: tur başına max(0, Σ(points + bonus)). İç birleşim
      // uyan cevabı olmayan turu dışarıda bırakır.
      sql =
          'SELECT profile_id, SUM(MAX(0, share)) AS total FROM ('
          'SELECT r.profile_id AS profile_id, '
          'SUM(a.points + a.bonus) AS share $from '
          'JOIN round_answers a ON a.run_id = r.run_id$answers '
          'WHERE $rounds GROUP BY r.profile_id, r.run_id'
          ') GROUP BY profile_id';
    }
    final rows = await _database
        // Metindeki sırayla: önce birleşimin (cevap), sonra WHERE'in
        // değişkenleri.
        .customSelect(sql, variables: [...answerVariables, ...roundVariables])
        .get();
    return {
      for (final row in rows)
        row.read<int>('profile_id'): row.read<int>('total'),
    };
  }

  @override
  Future<Map<String, TopicStat>> topicStats(
    int profileId, {
    DateTime? since,
  }) async {
    // MistakeRules.topicStats: olağan turlar, soru başına (penceredeki) ilk
    // cevap. "İlk": aynı profilin aynı soruya answered_at, run_id, idx
    // sırasında daha önceki cevabı yok. NOT EXISTS, pencere işlevinin
    // tersine answers_question_time üzerinde nokta araması yapar.
    final window = since == null ? '' : ' AND b.answered_at >= ?';
    final rows = await _database
        .customSelect(
          'SELECT a.topic_id AS topic_id, COUNT(*) AS answered, '
          'SUM(a.correct) AS correct '
          'FROM rounds r JOIN round_answers a ON a.run_id = r.run_id '
          "WHERE r.profile_id = ? AND r.source <> 'review'"
          '${since == null ? '' : ' AND r.finished_at >= ?'} '
          'AND a.topic_id IS NOT NULL AND NOT EXISTS ('
          'SELECT 1 FROM round_answers b '
          'JOIN rounds s ON s.run_id = b.run_id '
          'WHERE b.question_id = a.question_id '
          'AND (b.answered_at, b.run_id, b.idx) '
          '< (a.answered_at, a.run_id, a.idx)$window '
          "AND s.profile_id = r.profile_id AND s.source <> 'review') "
          'GROUP BY a.topic_id',
          variables: [
            Variable<int>(profileId),
            if (since != null) ...[
              Variable<int>(toDbTime(since)),
              Variable<int>(toDbTime(since)),
            ],
          ],
        )
        .get();
    return {
      for (final row in rows)
        row.read<String>('topic_id'): TopicStat(
          answered: row.read<int>('answered'),
          correct: row.read<int>('correct'),
        ),
    };
  }

  @override
  Future<List<FinishedRound>> speedCandidates({
    DateTime? since,
    DateTime? until,
  }) =>
      // Turlar ve cevapları aynı anlık görüntüden.
      _database.transaction(() async {
        final rows = await _database
            .customSelect(
              'SELECT * FROM rounds WHERE speed_eligible = 1'
              '${since == null ? '' : ' AND finished_at >= ?'}'
              '${until == null ? '' : ' AND finished_at < ?'}',
              variables: [
                if (since != null) Variable<int>(toDbTime(since)),
                if (until != null) Variable<int>(toDbTime(until)),
              ],
            )
            .get();
        return _withAnswers([
          for (final row in rows) _database.rounds.map(row.data),
        ]);
      });

  @override
  Future<int> standardUntimedCount(int profileId) async {
    // RoundRules.isStandardUntimed.
    final row = await _database
        .customSelect(
          'SELECT COUNT(*) AS total FROM rounds '
          "WHERE profile_id = ? AND mode = 'untimed' AND source <> 'review' "
          'AND CASE WHEN json_valid(config_json) '
          r"THEN json_extract(config_json, '$.question_count') END >= ?",
          variables: [
            Variable<int>(profileId),
            const Variable<int>(RoundRules.untimedBadgeMinQuestions),
          ],
        )
        .getSingle();
    return row.read<int>('total');
  }

  @override
  Future<List<LocalDay>> localDays(int profileId) async {
    final query = _database.selectOnly(_database.rounds)
      ..addColumns([_database.rounds.localDay, _database.rounds.finishedAt])
      ..where(_database.rounds.profileId.equals(profileId));
    return [
      for (final row in await query.get())
        _localDayOf(
          row.read(_database.rounds.localDay),
          fromDbTime(row.read(_database.rounds.finishedAt)!),
        ),
    ];
  }

  /// Profilin bütün turları, cevapları ve kayıtlı yerel günüyle (rozet geri
  /// taraması için; ekran sorgusu değildir).
  Future<List<DatedRound>> datedRounds(int profileId) async {
    final query = _database.select(_database.rounds)
      ..where((r) => r.profileId.equals(profileId));
    final rows = await query.get();
    final rounds = await _withAnswers(rows);
    return [
      for (final (index, round) in rounds.indexed)
        DatedRound(
          round: round,
          localDay: _localDayOf(rows[index].localDay, round.finishedAt),
        ),
    ];
  }

  /// Kayıtlı gün; doldurma henüz çalışamadıysa (v4'ten kalan satır) anın o
  /// anki dilimdeki günü.
  LocalDay _localDayOf(String? key, DateTime finishedAt) =>
      key == null ? LocalDay.of(_toLocal(finishedAt)) : LocalDay.parse(key);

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
    countsTowardScore: Value(RoundRules.countsTowardScore(round)),
    speedEligible: Value(RoundRules.qualifiesForFastest(round)),
    localDay: Value(LocalDay.keyOf(_toLocal(round.finishedAt))),
  );

  Future<List<FinishedRound>> _withAnswers(List<RoundRow> rows) async {
    if (rows.isEmpty) return const [];
    final answers = <String, List<RoundAnswerRecord>>{};
    for (var start = 0; start < rows.length; start += _chunkSize) {
      final chunk = rows.skip(start).take(_chunkSize);
      final query = _database.select(_database.roundAnswers)
        ..where((a) => a.runId.isIn([for (final row in chunk) row.runId]))
        ..orderBy([(a) => OrderingTerm(expression: a.idx)]);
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
                topicId: answer.topicId,
                difficulty: Difficulty.values.asNameMap()[answer.difficulty],
              ),
            );
      }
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
