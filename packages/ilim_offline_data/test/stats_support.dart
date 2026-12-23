/// Sıralama, istatistik ve rozet testleri için kukla turlar.
library;

import 'dart:math';

import 'package:ilim_core/ilim_core.dart';

/// Kukla alt konular ve grupları.
const Map<String, String> topicGroups = {
  'kukla.ilk': 'kukla',
  'kukla.son': 'kukla',
  'ornek.iki': 'ornek',
  'deneme.uc': 'deneme',
};

/// [topicGroups] eşlemesi.
String? groupOf(String topicId) => topicGroups[topicId];

/// Konusu ve zorluğu olan kukla cevap.
RoundAnswerRecord cevap(
  int index,
  String questionId, {
  bool correct = true,
  String? topicId = 'kukla.ilk',
  Difficulty? difficulty = Difficulty.easy,
  int bonus = 0,
  int answerMs = 1500,
}) => RoundAnswerRecord(
  index: index,
  questionId: questionId,
  choice: correct ? 1 : 0,
  correct: correct,
  readingMs: 0,
  answerMs: answerMs,
  points: correct ? 90 : -30,
  bonus: bonus,
  topicId: topicId,
  difficulty: difficulty,
);

/// Kukla tur; puanı ve sayaçları [answers]'tan tutarlı biçimde gelir.
/// Varsayılanı hız standardıdır (klasik, 10 soru, ara verilmemiş).
FinishedRound tur(
  String runId, {
  required int profileId,
  required DateTime finishedAt,
  List<RoundAnswerRecord> answers = const [],
  Difficulty difficulty = Difficulty.medium,
  QuizMode mode = QuizMode.classic,
  RoundSource source = RoundSource.standard,
  bool paused = false,
  int questionCount = 10,
  int? guaranteePercent = 80,
  int? bestStreak,
}) {
  final raw = answers.fold(0, (sum, a) => sum + a.points);
  final bonus = answers.fold(0, (sum, a) => sum + a.bonus);
  final correct = answers.where((a) => a.correct).length;
  return FinishedRound(
    runId: runId,
    profileId: profileId,
    topicIds: const {},
    difficulty: difficulty,
    questionCount: questionCount,
    penaltyEnabled: true,
    mode: mode,
    source: source,
    packVersion: '9.9.9',
    startedAt: finishedAt.subtract(const Duration(minutes: 2)),
    finishedAt: finishedAt,
    paused: paused,
    rawScore: raw,
    streakBonus: bonus,
    totalScore: max(0, raw + bonus),
    barCapacity: questionCount * 100,
    correctCount: correct,
    wrongCount: answers.length - correct,
    lateCount: 0,
    bestStreak: bestStreak ?? correct,
    medianCorrectMs: null,
    scoringVersion: 2,
    penaltyPoints: 0,
    averageResponseMs: null,
    guaranteePercent: guaranteePercent,
    streakStep: 3,
    streakCap: 5,
    answers: answers,
  );
}

/// [seed]'e göre aynı karışık geçmiş: bütün modlar ve kaynaklar, ara
/// verilenler, eski (c'siz) turlar, konusuz cevaplar, eşit bitiş anları,
/// eksi puanlar ve tekrar eden sorular.
List<FinishedRound> randomHistory(
  int seed, {
  required List<int> profileIds,
  required DateTime now,
  int count = 120,
}) {
  final random = Random(seed);
  T one<T>(List<T> values) => values[random.nextInt(values.length)];
  return [
    for (var n = 0; n < count; n++)
      () {
        final rightOutOfTen = random.nextBool() ? 9 : 5;
        return tur(
          'tur-${n.toString().padLeft(3, '0')}',
          profileId: one(profileIds),
          // Altı saatlik dilimlere yuvarlanır: eşit bitiş anı sık olur.
          finishedAt: now.subtract(Duration(hours: 6 * random.nextInt(240))),
          difficulty: one(Difficulty.values),
          mode: one([
            QuizMode.classic,
            QuizMode.classic,
            QuizMode.relaxed,
            QuizMode.untimed,
          ]),
          source: random.nextInt(5) == 0
              ? RoundSource.review
              : RoundSource.standard,
          paused: random.nextInt(6) == 0,
          questionCount: random.nextInt(5) == 0 ? 15 : 10,
          guaranteePercent: random.nextInt(8) == 0 ? null : 80,
          answers: [
            for (var i = 0; i < 10; i++)
              cevap(
                i,
                'soru-${random.nextInt(60)}',
                correct: random.nextInt(10) < rightOutOfTen,
                topicId: one([...topicGroups.keys, null]),
                difficulty: one([...Difficulty.concrete, null]),
                bonus: random.nextInt(4) * 5,
                answerMs: 500 + random.nextInt(40) * 100,
              ),
          ],
        );
      }(),
  ];
}
