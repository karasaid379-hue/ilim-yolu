/// Kayıt (FinishedRound) testleri için ortak kukla veriler. Dinî içerik yoktur.
library;

import 'package:ilim_core/ilim_core.dart';

/// Tek bir sorunun sonucu (kukla). Süre dolduysa [ms] verilmez.
QuestionOutcome outcome(
  int index,
  AnswerResult result, {
  int points = 0,
  int penalty = 0,
  int bonus = 0,
  int streakAfter = 0,
  int? ms,
}) => QuestionOutcome(
  questionId: 'kukla-${index.toString().padLeft(4, '0')}',
  result: result,
  points: points,
  penalty: penalty,
  bonus: bonus,
  streakAfter: streakAfter,
  chosenIndex: result == AnswerResult.timeout ? null : 0,
  answerMs: result == AnswerResult.timeout ? null : ms,
);

/// Motor sonuçlarından cevap kayıtları (okuma süresi 0; süre dolanlar
/// [timeoutMs] ile).
List<RoundAnswerRecord> answersFromOutcomes(
  List<QuestionOutcome> outcomes, {
  int timeoutMs = 10000,
}) => [
  for (final (i, o) in outcomes.indexed)
    RoundAnswerRecord(
      index: i,
      questionId: o.questionId,
      choice: o.chosenIndex,
      correct: o.result == AnswerResult.correct,
      readingMs: 0,
      answerMs: o.answerMs ?? timeoutMs,
      points: o.points,
      bonus: o.bonus,
    ),
];

/// [questionCount] soruluk kukla tur ayarı. İstenen sayı 10'dur; bankada
/// [questionCount] soru vardır, bu yüzden `config.questionCount` o olur.
RoundConfig configFor({
  int questionCount = 10,
  AgePreset preset = AgePreset.thirteenAndUp,
  bool penalty = false,
  QuizMode mode = QuizMode.classic,
  RoundSource source = RoundSource.standard,
  Difficulty difficulty = Difficulty.mixed,
  TopicSelection topics = TopicSelection.mixed,
}) => RoundConfig(
  topics: topics,
  difficulty: difficulty,
  requestedCount: 10,
  availableCount: questionCount,
  timeMode: mode,
  penalty: penalty,
  level: switch (preset) {
    AgePreset.upToTen => AgeLevel.filiz,
    AgePreset.elevenToTwelve => AgeLevel.genc,
    AgePreset.thirteenAndUp => AgeLevel.yetiskin,
  },
  agePreset: preset,
  source: source,
);

/// Bütün alanları açıkça verilebilen bitmiş tur (kurucu doğrudan çağrılır).
///
/// Varsayılanlar bilerek "varsayılan v2 ayarı" değildir: hiçbir alan başka bir
/// alanla aynı değeri taşımasın ki yer değiştirme hatası yakalansın.
FinishedRound directRound({
  String runId = 'run-1',
  int profileId = 7,
  Iterable<String> topicIds = const ['b.konu', 'a.konu'],
  Difficulty difficulty = Difficulty.mixed,
  int questionCount = 2,
  bool penaltyEnabled = true,
  QuizMode mode = QuizMode.relaxed,
  RoundSource source = RoundSource.review,
  String packVersion = '1.0.0',
  DateTime? startedAt,
  DateTime? finishedAt,
  bool paused = true,
  int rawScore = 91,
  int streakBonus = 4,
  int totalScore = 95,
  int barCapacity = 200,
  int correctCount = 1,
  int wrongCount = 2,
  int lateCount = 3,
  int bestStreak = 5,
  int? medianCorrectMs = 3000,
  int scoringVersion = 2,
  int penaltyPoints = 66,
  int? averageResponseMs = 4321,
  int? guaranteePercent = 80,
  int streakStep = 3,
  int streakCap = 5,
  Iterable<RoundAnswerRecord>? answers,
}) => FinishedRound(
  runId: runId,
  profileId: profileId,
  topicIds: topicIds,
  difficulty: difficulty,
  questionCount: questionCount,
  penaltyEnabled: penaltyEnabled,
  mode: mode,
  source: source,
  packVersion: packVersion,
  startedAt: startedAt ?? DateTime.utc(2026, 1, 1, 10),
  finishedAt: finishedAt ?? DateTime.utc(2026, 1, 1, 10, 1),
  paused: paused,
  rawScore: rawScore,
  streakBonus: streakBonus,
  totalScore: totalScore,
  barCapacity: barCapacity,
  correctCount: correctCount,
  wrongCount: wrongCount,
  lateCount: lateCount,
  bestStreak: bestStreak,
  medianCorrectMs: medianCorrectMs,
  scoringVersion: scoringVersion,
  penaltyPoints: penaltyPoints,
  averageResponseMs: averageResponseMs,
  guaranteePercent: guaranteePercent,
  streakStep: streakStep,
  streakCap: streakCap,
  answers:
      answers ??
      const [
        RoundAnswerRecord(
          index: 0,
          questionId: 'kukla-0001',
          choice: 1,
          correct: true,
          readingMs: 2500,
          answerMs: 3000,
          points: 91,
          bonus: 0,
        ),
      ],
);
