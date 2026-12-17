/// Sıralama, rozet ve yanlış testleri için kukla turlar. Dinî içerik yoktur.
library;

import 'dart:math';

import 'package:ilim_core/ilim_core.dart';

import 'finished_round_support.dart';

/// Kukla eşleme: konu kimliğinin ilk parçası gruptur.
String? groupOf(String topicId) => topicId.split('.').first;

/// Kukla cevap. Doğruysa varsayılan 90 puan, değilse 0.
RoundAnswerRecord answer(
  int index, {
  String? id,
  bool correct = true,
  int ms = 3000,
  int? points,
  int bonus = 0,
  String? topic = 'ilmihal.namaz',
  Difficulty? difficulty = Difficulty.easy,
}) => RoundAnswerRecord(
  index: index,
  questionId: id ?? 'kukla-$index',
  choice: correct ? 0 : 1,
  correct: correct,
  readingMs: 0,
  answerMs: ms,
  points: points ?? (correct ? 90 : 0),
  bonus: bonus,
  topicId: topic,
  difficulty: difficulty,
);

/// [correct] doğru, [wrong] yanlış cevaplık liste.
List<RoundAnswerRecord> answers(
  int correct, {
  int wrong = 0,
  String prefix = 'kukla',
  String? topic = 'ilmihal.namaz',
  Difficulty? difficulty = Difficulty.easy,
  int ms = 3000,
}) => [
  for (var i = 0; i < correct + wrong; i++)
    answer(
      i,
      id: '$prefix-$i',
      correct: i < correct,
      topic: topic,
      difficulty: difficulty,
      ms: ms,
    ),
];

/// Toplamları cevaplarından tutarlı hesaplanan bitmiş tur. Varsayılan: olağan,
/// klasik, ara verilmemiş, 10 soruluk, profil 1.
FinishedRound statsRound(
  String runId, {
  int profileId = 1,
  DateTime? finishedAt,
  QuizMode mode = QuizMode.classic,
  RoundSource source = RoundSource.standard,
  Difficulty difficulty = Difficulty.mixed,
  List<RoundAnswerRecord>? items,
  int? questionCount,
  bool paused = false,
  int? bestStreak,
  int? guaranteePercent = 60,
}) {
  final list = items ?? answers(10);
  final raw = list.fold(0, (sum, a) => sum + a.points);
  final bonus = list.fold(0, (sum, a) => sum + a.bonus);
  final correct = list.where((a) => a.correct).length;
  return directRound(
    runId: runId,
    profileId: profileId,
    difficulty: difficulty,
    questionCount: questionCount ?? list.length,
    penaltyEnabled: false,
    mode: mode,
    source: source,
    finishedAt: finishedAt ?? DateTime.utc(2026, 3, 10, 12),
    paused: paused,
    rawScore: raw,
    streakBonus: bonus,
    totalScore: max(0, raw + bonus),
    barCapacity: list.length * 100,
    correctCount: correct,
    wrongCount: list.length - correct,
    lateCount: 0,
    bestStreak: bestStreak ?? 0,
    penaltyPoints: 0,
    guaranteePercent: guaranteePercent,
    answers: list,
  );
}
