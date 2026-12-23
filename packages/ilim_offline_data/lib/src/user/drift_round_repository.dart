/// Tur deposu ve sıralama/istatistik sorguları (user.db).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart';

import 'drift_badge_repository.dart' show DriftBadgeRepository;
// Üretilen tablo sınıfı ilim_core'daki ProfileSettings ile aynı adda.
import 'user_database.dart' hide ProfileSettings;

/// `app_meta` anahtarı: kaydedilen turun rozetleri henüz değerlendirilmedi.
const String badgesPendingKey = 'badges_pending';

/// Bir anı cihazın yerel saatine çevirir; yalnız testte başkası verilir.
typedef ToLocalTime = DateTime Function(DateTime instant);

/// [ToLocalTime] varsayılanı: cihazın şu anki saat dilimi.
DateTime deviceLocalTime(DateTime instant) => instant.toLocal();

/// SQL'de bir değişken listesine en çok bu kadar kimlik yazılır.
const int _chunkSize = 500;

/// Profilin soru başına tek cevabı: [pick] `MIN` ise ilk, `MAX` ise son.
///
/// Cevap sırası bitiş anı, `run_id`, `idx`'tir (`answers_question_time` ile
/// aynı tanım; `answered_at` turun bitişidir). Turlar bu sırayla numaralanır;
/// SQLite, tek MIN/MAX bulunan gruplamada öteki sütunları o satırdan alır.
/// Yalnız bu profilin cevapları bir kez okunur: maliyet, öteki profillerin
/// geçmişine ve bir sorunun kaç kez sorulduğuna bağlı değildir.
///
/// Sütunlar `question_id`, `topic_id`, `correct`, `position`. İlk değişken
/// profildir; [rounds] ek tur koşuludur (değişkenleri sonra gelir).
String answerPerQuestionSql({required String pick, String? rounds}) =>
    'SELECT a.question_id AS question_id, a.topic_id AS topic_id, '
    'a.correct AS correct, $pick(r.seq * $_maxAnswers + a.idx) AS position '
    'FROM (SELECT run_id, '
    'ROW_NUMBER() OVER (ORDER BY finished_at, run_id) AS seq '
    'FROM rounds WHERE profile_id = ?'
    '${rounds == null ? '' : ' AND $rounds'}) r '
    'CROSS JOIN round_answers a ON a.run_id = r.run_id '
    'GROUP BY a.question_id';

/// Bir turdaki cevap sayısının üst sınırı ([answerPerQuestionSql] sırası).
const int _maxAnswers = 1000;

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

  /// Deponun veritabanı (tam denetim: `UserDataFullCheck`).
  UserDatabase get database => _database;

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
        final state = await _database
            .customSelect(
              'SELECT EXISTS (SELECT 1 FROM rounds WHERE run_id = ?) AS saved, '
              "(SELECT value FROM app_meta WHERE key = '$badgesPendingKey') "
              'AS pending',
              variables: [Variable<String>(round.runId)],
            )
            .getSingle();
        if (state.read<bool>('saved')) return;
        // İşaret tek tur tutar. Başka bir turun rozetleri hâlâ verilmediyse
        // onun yerini almadan geçmişin yeniden taranması istenir.
        if (state.readNullable<String>('pending') case final other?
            when other != round.runId) {
          await DriftBadgeRepository(_database).markHistoryIncomplete();
        }
        await _database.into(_database.rounds).insert(_roundRow(round));
        // Cevaplar tek çağrıda yazılır: veritabanı isolate'ine cevap başına
        // bir gidiş dönüş olmaz.
        await _database.batch(
          (batch) => batch.insertAll(_database.roundAnswers, [
            for (final answer in round.answers)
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
          ]),
        );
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
        // Rozetler ayrı işlemde verilir. Süreç arada kapanırsa bu işaret
        // kalır ve açılışta geri tarama eksik rozetleri verir.
        await _database
            .into(_database.appMeta)
            .insertOnConflictUpdate(
              AppMetaCompanion.insert(
                key: badgesPendingKey,
                value: round.runId,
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
    return _database.readSnapshot(() async {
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
    final rounds = _scoredRounds(difficulty, since: since, until: until);
    final answers = _matchingAnswers(topicIds, difficulty);
    final sql = answers == null
        // CROSS JOIN profilleri dış döngüde tutar: her profilin turları
        // rounds_profile_score ile aranır.
        ? 'SELECT r.profile_id AS profile_id, SUM(r.score) AS total '
              'FROM profiles p CROSS JOIN rounds r ON r.profile_id = p.id '
              'WHERE ${rounds.sql} GROUP BY r.profile_id'
        // filteredRoundScore: tur başına max(0, Σ(points + bonus)); uyan
        // cevabı olmayan tur (NULL) sayılmaz. Toplam tur başına alt sorguyla
        // alınır: bütün cevapları birleştirip gruplamak hepsini sıralatırdı.
        // MATERIALIZED, alt sorgunun iki kez hesaplanmasını önler.
        : 'WITH shares AS MATERIALIZED ('
              'SELECT r.profile_id AS profile_id, '
              '(SELECT SUM(a.points + a.bonus) FROM round_answers a '
              'WHERE a.run_id = r.run_id${answers.sql}) AS share '
              'FROM $_roundsByTime AND ${rounds.sql}) '
              'SELECT profile_id, SUM(MAX(0, share)) AS total FROM shares '
              'WHERE share IS NOT NULL GROUP BY profile_id';
    final rows = await _database
        // Metindeki sırayla: önce cevap, sonra tur değişkenleri.
        .customSelect(
          sql,
          variables: [...?answers?.variables, ...rounds.variables],
        )
        .get();
    return {
      for (final row in rows)
        row.read<int>('profile_id'): row.read<int>('total'),
    };
  }

  /// Bütün profillerin turları bitiş sırasıyla. Cevaplar da bu sırayla
  /// yazıldığından tur başına alt sorgu dosyayı baştan sona bir kez okur;
  /// profil profil gezmek aynı sayfaları yeniden okutur (ölçüldü: iki kat).
  static const String _roundsByTime =
      'rounds r INDEXED BY rounds_finished WHERE r.finished_at >= 0';

  /// Puana giren turların koşulu (`r` tur).
  static ({String sql, List<Variable<Object>> variables}) _scoredRounds(
    DifficultyFilter difficulty, {
    DateTime? since,
    DateTime? until,
  }) => (
    sql: [
      'r.counts_toward_score = 1',
      if (since != null) 'r.finished_at >= ?',
      if (until != null) 'r.finished_at < ?',
      if (difficulty == DifficultyFilter.mixed)
        'CASE WHEN json_valid(r.config_json) '
            r"THEN json_extract(r.config_json, '$.difficulty') END = ?",
    ].join(' AND '),
    variables: [
      if (since != null) Variable<int>(toDbTime(since)),
      if (until != null) Variable<int>(toDbTime(until)),
      if (difficulty == DifficultyFilter.mixed)
        Variable<String>(Difficulty.mixed.name),
    ],
  );

  /// Cevap süzgeci: `AND …` parçası (`a` cevap); cevap ayıklanmıyorsa `null`.
  static ({String sql, List<Variable<Object>> variables})? _matchingAnswers(
    Set<String>? topicIds,
    DifficultyFilter difficulty,
  ) {
    final wanted = difficulty.questionDifficulty;
    if (topicIds == null && wanted == null) return null;
    final marks = List.filled(topicIds?.length ?? 0, '?').join(', ');
    return (
      sql:
          '${topicIds == null ? '' : ' AND a.topic_id IN ($marks)'}'
          '${wanted == null ? '' : ' AND a.difficulty = ?'}',
      variables: [
        ...?topicIds?.map(Variable<String>.new),
        if (wanted != null) Variable<String>(wanted.name),
      ],
    );
  }

  @override
  Future<Map<String, TopicStat>> topicStats(
    int profileId, {
    DateTime? since,
  }) async {
    // MistakeRules.topicStats: olağan turlar, soru başına (penceredeki) ilk
    // cevap; ilk cevabın konusu yoksa soru sayılmaz.
    final rows = await _database
        .customSelect(
          'SELECT topic_id, COUNT(*) AS answered, SUM(correct) AS correct '
          'FROM (${answerPerQuestionSql(pick: 'MIN', rounds: "source <> 'review'"
              '${since == null ? '' : ' AND finished_at >= ?'}')}) WHERE topic_id IS NOT NULL GROUP BY topic_id',
          variables: [
            Variable<int>(profileId),
            if (since != null) Variable<int>(toDbTime(since)),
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
  Future<List<FinishedRound>> fastestRounds({
    Set<String>? topicIds,
    DifficultyFilter difficulty = DifficultyFilter.all,
    DateTime? since,
    DateTime? until,
  }) {
    // FastestBoard.compare SQL'de: uyan doğru sayısı çok, ortancası düşük,
    // bitişi eski, run_id küçük. Ortanca yalnız profilinin en çok doğrulu
    // turlarında hesaplanır; bütün adayların cevapları okunmaz.
    // speed_eligible turlar puana da girer (RoundRules).
    final rounds = _scoredRounds(difficulty, since: since, until: until);
    final answers = _matchingAnswers(topicIds, difficulty);
    final filter = answers?.sql ?? '';
    final count = answers == null
        ? 'r.correct_count'
        : '(SELECT COUNT(*) FROM round_answers a '
              'WHERE a.run_id = r.run_id AND a.correct = 1$filter)';
    final sql =
        'WITH eligible AS MATERIALIZED ('
        'SELECT r.profile_id AS profile_id, r.run_id AS run_id, '
        'r.finished_at AS finished_at, $count AS n '
        'FROM $_roundsByTime AND ${rounds.sql} AND r.speed_eligible = 1), '
        'top AS MATERIALIZED (SELECT * FROM ('
        'SELECT *, MAX(n) OVER (PARTITION BY profile_id) AS most '
        'FROM eligible) WHERE n = most AND n >= ?), '
        'times AS (SELECT t.*, a.answer_ms AS ms, '
        'ROW_NUMBER() OVER (PARTITION BY t.run_id ORDER BY a.answer_ms) AS k '
        'FROM top t CROSS JOIN round_answers a ON a.run_id = t.run_id '
        'WHERE a.correct = 1$filter), '
        // medianMs: ortadaki bir ya da iki değer, aşağı yuvarlanır.
        'medians AS (SELECT profile_id, run_id, finished_at, '
        'SUM(ms) / COUNT(*) AS median FROM times '
        'WHERE k IN ((n + 1) / 2, (n + 2) / 2) GROUP BY run_id) '
        'SELECT run_id FROM (SELECT run_id, ROW_NUMBER() OVER ('
        'PARTITION BY profile_id ORDER BY median, finished_at, run_id'
        ') AS place FROM medians) WHERE place = 1';
    // Seçim, turlar ve cevapları aynı anlık görüntüden.
    return _database.readSnapshot(() async {
      final best = await _database
          .customSelect(
            sql,
            variables: [
              ...?answers?.variables,
              ...rounds.variables,
              const Variable<int>(RoundRules.fastestMinFilteredCorrect),
              ...?answers?.variables,
            ],
          )
          .get();
      final query = _database.select(_database.rounds)
        ..where(
          (r) => r.runId.isIn([
            for (final row in best) row.read<String>('run_id'),
          ]),
        );
      return _withAnswers(await query.get());
    });
  }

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
    // Gün başına tek satır okunur; tur başına bir gün burada çoğaltılır.
    // Günü henüz yazılmamış turlar (v4'ten kalan) birleştirilmez.
    final rows = await _database
        .customSelect(
          'SELECT local_day, finished_at, COUNT(*) AS n FROM rounds '
          'WHERE profile_id = ? GROUP BY local_day, '
          'CASE WHEN local_day IS NULL THEN run_id END',
          variables: [Variable<int>(profileId)],
        )
        .get();
    return [
      for (final row in rows)
        ...List.filled(
          row.read<int>('n'),
          _localDayOf(
            row.readNullable<String>('local_day'),
            fromDbTime(row.read<int>('finished_at')),
          ),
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
