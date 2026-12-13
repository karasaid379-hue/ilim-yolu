/// user.db testleri için kukla veriler.
library;

import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

/// Elle ilerletilen saat.
final class FakeClock implements Clock {
  /// Şimdiki an; testler doğrudan değiştirir.
  DateTime time = DateTime.utc(2026, 1, 1, 12);

  @override
  DateTime now() => time;

  /// Saati [duration] ilerletir.
  void advance([Duration duration = const Duration(minutes: 1)]) =>
      time = time.add(duration);
}

/// Test sonunda kapanan bellek içi user.db.
UserDatabase memoryUserDatabase() {
  final database = UserDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  return database;
}

/// [table] tablosundaki satır sayısı.
Future<int> rowCount(UserDatabase database, String table) async {
  final row = await database
      .customSelect('SELECT count(*) AS n FROM $table')
      .getSingle();
  return row.read<int>('n');
}

/// Kukla cevap kaydı.
RoundAnswerRecord answer(int index, String questionId, {int? choice = 1}) =>
    RoundAnswerRecord(
      index: index,
      questionId: questionId,
      choice: choice,
      correct: choice != null,
      readingMs: 0,
      answerMs: 1500,
      points: choice == null ? 0 : 90,
      bonus: 0,
    );

/// Kukla bitmiş tur.
FinishedRound sampleRound({
  required int profileId,
  String runId = 'kukla-tur-1',
  DateTime? finishedAt,
  List<RoundAnswerRecord>? answers,
  Set<String> topicIds = const {'ornek.iki', 'kukla.ilk'},
  int? medianCorrectMs = 1500,
}) {
  final end = finishedAt ?? DateTime.utc(2026, 1, 1, 12, 5);
  return FinishedRound(
    runId: runId,
    profileId: profileId,
    topicIds: topicIds,
    difficulty: Difficulty.mixed,
    questionCount: 10,
    penalty: true,
    mode: QuizMode.relaxed,
    source: RoundSource.review,
    packVersion: '9.9.9',
    startedAt: end.subtract(const Duration(minutes: 2)),
    finishedAt: end,
    paused: true,
    rawScore: 180,
    streakBonus: 12,
    totalScore: 192,
    barCapacity: 1000,
    correctCount: 2,
    wrongCount: 0,
    lateCount: 1,
    bestStreak: 2,
    medianCorrectMs: medianCorrectMs,
    answers:
        answers ??
        [
          answer(0, 'kukla-0001'),
          answer(1, 'ornek-0001'),
          answer(2, 'kukla-0002', choice: null),
        ],
  );
}
