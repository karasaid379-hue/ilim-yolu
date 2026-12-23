/// Büyük geçmiş: ölçüm aracı (`tool/buyuk_gecmis_olc.dart`) ve sorgu planı
/// testleri için kukla veri kümesi.
///
/// Turlar depo yerine doğrudan, hazırlanmış deyimlerle ve tek işlemde yazılır
/// (25.000 tur birkaç saniye). Bayraklar ve yük yine `ilim_core`
/// kurallarından gelir; satırların deponun yazdığıyla aynı olduğunu
/// `large_history_test.dart` denetler.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:sqlite3/sqlite3.dart';

import 'stats_support.dart';

/// Kukla geçmişin "şimdi"si; son tur bundan hemen öncedir.
final DateTime largeHistoryNow = DateTime.utc(2026, 6, 17, 12);

/// Soru havuzunun boyu (yayın eşiği: en az 300 onaylı soru).
const int largeHistoryQuestions = 300;

/// Kukla tur [n]: çoğu 10 soruluk, arada 20 ve 50 soruluk; her mod ve kaynak
/// var. Aynı [n] her zaman aynı turu verir.
FinishedRound largeHistoryRound(int n, {required int profileId}) {
  final random = Random(n * 7919 + profileId);
  final size = switch (random.nextInt(20)) {
    0 => 50,
    1 || 2 || 3 => 20,
    _ => 10,
  };
  final mode = switch (random.nextInt(10)) {
    0 => QuizMode.untimed,
    1 || 2 => QuizMode.relaxed,
    _ => QuizMode.classic,
  };
  final skill = 6 + random.nextInt(4);
  return tur(
    'olcum-$profileId-${n.toString().padLeft(6, '0')}',
    profileId: profileId,
    // Günde yaklaşık 5 tur; profiller birbirine karışır.
    finishedAt: largeHistoryNow.subtract(
      Duration(minutes: 288 * n + profileId),
    ),
    difficulty: Difficulty.values[random.nextInt(Difficulty.values.length)],
    mode: mode,
    source: random.nextInt(12) == 0 ? RoundSource.review : RoundSource.standard,
    paused: random.nextInt(10) == 0,
    questionCount: size,
    answers: [
      for (var i = 0; i < size; i++)
        () {
          final question = random.nextInt(largeHistoryQuestions);
          return cevap(
            i,
            'soru-${question.toString().padLeft(4, '0')}',
            correct: random.nextInt(10) < skill,
            topicId: topicGroups.keys.elementAt(question % topicGroups.length),
            difficulty: Difficulty.concrete[question % 3],
            bonus: random.nextInt(4) * 5,
            answerMs: 800 + random.nextInt(90) * 100,
          );
        }(),
    ],
  );
}

int _micros(DateTime time) => time.microsecondsSinceEpoch;

/// [file]'a şema v6 ile [profiles] profil ve profil başına [roundsPerProfile]
/// tur yazar. Yazılan cevap sayısını döner.
Future<int> writeLargeHistory(
  File file, {
  int profiles = 5,
  int roundsPerProfile = 5000,
}) async {
  // Şemayı uygulamanın kendi göçü kurar.
  final schema = UserDatabase(NativeDatabase(file));
  await schema.customSelect('SELECT 1').get();
  await schema.close();

  final database = sqlite3.open(file.path)
    ..execute('PRAGMA synchronous = OFF')
    ..execute('BEGIN');
  final profile = database.prepare(
    'INSERT INTO profiles (id, name, age, level, theme_mode, avatar_id, '
    'created_at, last_used_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
  );
  final round = database.prepare(
    'INSERT INTO rounds (run_id, profile_id, config_json, source, mode, '
    'pack_version, started_at, finished_at, paused, raw_score, streak_bonus, '
    'score, bar_capacity, correct_count, wrong_count, late_count, '
    'best_streak, median_correct_ms, scoring_version, penalty_points, '
    'average_response_ms, guarantee_percent, penalty_enabled, streak_step, '
    'streak_cap, counts_toward_score, speed_eligible, local_day) VALUES '
    '(${List.filled(28, '?').join(', ')})',
  );
  final answer = database.prepare(
    'INSERT INTO round_answers (run_id, idx, question_id, choice, correct, '
    'reading_ms, answer_ms, points, bonus, topic_id, difficulty, '
    'answered_at) VALUES (${List.filled(12, '?').join(', ')})',
  );
  final outbox = database.prepare(
    'INSERT INTO outbox (profile_id, kind, payload_json, created_at) '
    'VALUES (?, ?, ?, ?)',
  );
  var answers = 0;
  final now = _micros(largeHistoryNow);
  for (var p = 1; p <= profiles; p++) {
    profile.execute([
      p,
      'Kukla $p',
      20,
      'yetiskin',
      'auto',
      'amblem',
      now,
      now,
    ]);
  }
  // Eskiden yeniye: dosya, gerçek kullanımdaki ekleme sırasıyla dolar.
  for (var n = roundsPerProfile - 1; n >= 0; n--) {
    for (var p = 1; p <= profiles; p++) {
      final r = largeHistoryRound(n, profileId: p);
      final finishedAt = _micros(r.finishedAt);
      round.execute([
        r.runId,
        r.profileId,
        jsonEncode({
          'topics': r.topicIds.toList()..sort(),
          'difficulty': r.difficulty.name,
          'question_count': r.questionCount,
          'penalty': r.penaltyEnabled,
        }),
        r.source.name,
        r.mode.name,
        r.packVersion,
        _micros(r.startedAt),
        finishedAt,
        r.paused ? 1 : 0,
        r.rawScore,
        r.streakBonus,
        r.totalScore,
        r.barCapacity,
        r.correctCount,
        r.wrongCount,
        r.lateCount,
        r.bestStreak,
        r.medianCorrectMs,
        r.scoringVersion,
        r.penaltyPoints,
        r.averageResponseMs,
        r.guaranteePercent,
        r.penaltyEnabled ? 1 : 0,
        r.streakStep,
        r.streakCap,
        RoundRules.countsTowardScore(r) ? 1 : 0,
        RoundRules.qualifiesForFastest(r) ? 1 : 0,
        LocalDay.keyOf(deviceLocalTime(r.finishedAt)),
      ]);
      for (final a in r.answers) {
        answers++;
        answer.execute([
          r.runId,
          a.index,
          a.questionId,
          a.choice,
          a.correct ? 1 : 0,
          a.readingMs,
          a.answerMs,
          a.points,
          a.bonus,
          a.topicId,
          a.difficulty?.name,
          finishedAt,
        ]);
      }
      outbox.execute([
        r.profileId,
        roundFinishedOutboxKind,
        encodeRoundPayload(r),
        finishedAt,
      ]);
    }
  }
  database
    ..execute("INSERT INTO app_meta VALUES ('$a5BackfillKey', '1')")
    ..execute('COMMIT');
  for (final statement in [profile, round, answer, outbox]) {
    statement.close();
  }
  database.close();
  return answers;
}
