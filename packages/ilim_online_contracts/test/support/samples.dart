import 'package:ilim_online_contracts/ilim_online_contracts.dart';

/// Geçerli bir UUID v4 (küçük harf).
const String sampleRunId = '3f2b8c1e-9a4d-4e7b-8c5a-1d2e3f4a5b6c';

/// [count] cevaplı, geçerli (klasik mod) cevap listesi. Soru kimlikleri kukla.
List<AnswerDto> sampleAnswers([int count = 10]) => [
  for (var i = 0; i < count; i++)
    AnswerDto(
      idx: i,
      questionId: 'kukla-${i.toString().padLeft(4, '0')}',
      choice: i % 4,
      answerMs: 1500 + i * 100,
    ),
];

/// Geçerli bir tur yüklemesi; her alan ayrı ayrı bozulabilsin diye
/// parametreleştirilmiştir. `topicIds`, `timeLimitMs` ve `answers` için
/// `null` geçmek "yok" demektir (sentinel gerekmediği için `Object?`).
RoundUploadDto sampleUpload({
  int uploadSchemaVersion = 2,
  String runId = sampleRunId,
  String packVersion = 'test-paket-1',
  int scoringVersion = 2,
  int questionCount = 10,
  QuizModeDto mode = QuizModeDto.classic,
  RoundSourceDto source = RoundSourceDto.standard,
  DifficultyDto difficulty = DifficultyDto.mixed,
  List<String>? topicIds = const ['konu.a', 'konu.b'],
  bool penaltyEnabled = false,
  bool wasPaused = false,
  int? timeLimitMs = 10000,
  int guaranteePercent = 60,
  int streakStep = 3,
  int streakCap = 5,
  DateTime? startedAtUtc,
  DateTime? finishedAtUtc,
  List<AnswerDto>? answers,
}) => RoundUploadDto(
  uploadSchemaVersion: uploadSchemaVersion,
  runId: runId,
  packVersion: packVersion,
  scoringVersion: scoringVersion,
  questionCount: questionCount,
  mode: mode,
  source: source,
  difficulty: difficulty,
  topicIds: topicIds,
  penaltyEnabled: penaltyEnabled,
  wasPaused: wasPaused,
  timeLimitMs: timeLimitMs,
  guaranteePercent: guaranteePercent,
  streakStep: streakStep,
  streakCap: streakCap,
  startedAtUtc: startedAtUtc ?? DateTime.utc(2026, 12, 18, 10),
  finishedAtUtc: finishedAtUtc ?? DateTime.utc(2026, 12, 18, 10, 2),
  answers: answers ?? sampleAnswers(questionCount),
);
