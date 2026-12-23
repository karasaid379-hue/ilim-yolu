import 'package:ilim_core/ilim_core.dart';

import 'fake_monotonic.dart';

/// Test sorusu (içerik uydurulmaz: "Kukla soru N").
Question testQuestion(
  int index, {
  int choices = 4,
  int answerIndex = 0,
  Difficulty difficulty = Difficulty.easy,
  String? text,
  List<String>? choiceTexts,
}) {
  final options =
      choiceTexts ?? [for (var i = 0; i < choices; i++) 'Kukla şık $i'];
  return Question(
    id: 'kukla-${index.toString().padLeft(4, '0')}',
    topicId: 'ilmihal.namaz',
    levels: const [
      AgeLevel.fidan,
      AgeLevel.filiz,
      AgeLevel.genc,
      AgeLevel.yetiskin,
    ],
    difficulty: difficulty,
    text: text ?? 'Kukla soru $index',
    choices: options,
    answerIndex: answerIndex,
    explanation: 'Kukla açıklama $index',
    status: QuestionStatus.approved,
    version: 1,
  );
}

/// [count] soruluk liste (`kukla-0000`…).
List<Question> testQuestions(
  int count, {
  int choices = 4,
  int answerIndex = 0,
}) => [
  for (var i = 0; i < count; i++)
    testQuestion(i, choices: choices, answerIndex: answerIndex),
];

/// [count] soruluk liste; [special] içindeki sıralarda verilen soru kullanılır
/// (kimlikler benzersiz kalır: özel soru kendi sırasının kimliğini taşımalı).
List<Question> questionsWith(int count, Map<int, Question> special) => [
  for (var i = 0; i < count; i++) special[i] ?? testQuestion(i),
];

/// Soru metni + şıklarda toplam [n] karakter (boşluksuz) olan soru.
/// Okuma süresi = clamp(n × 100 ms, 3 sn, 20 sn).
Question sizedQuestion(int index, int n) => testQuestion(
  index,
  text: 'a' * (n - 6),
  choiceTexts: const ['bb', 'cc', 'dd'],
);

/// Bir ön ayara uygun içerik seviyesi.
AgeLevel _levelFor(AgePreset preset) => switch (preset) {
  AgePreset.upToTen => AgeLevel.filiz,
  AgePreset.elevenToTwelve => AgeLevel.genc,
  AgePreset.thirteenAndUp => AgeLevel.yetiskin,
};

/// [count] soruluk tur ayarı. İstenen sayı 10–50 arası 5'in katına
/// yuvarlanır; bankadaki sayı tam [count] olur.
RoundConfig testConfig({
  AgePreset preset = AgePreset.elevenToTwelve,
  QuizMode mode = QuizMode.classic,
  bool penalty = false,
  int count = 10,
}) {
  final requested = count <= 10 ? 10 : ((count + 4) ~/ 5) * 5;
  return RoundConfig(
    topics: TopicSelection.mixed,
    difficulty: Difficulty.mixed,
    requestedCount: requested,
    availableCount: count,
    timeMode: mode,
    penalty: penalty,
    level: _levelFor(preset),
    agePreset: preset,
  );
}

/// Bir adım: doğru, yanlış ya da süre dolması.
final class Step {
  const Step.correct(this.ms) : result = 'correct';
  const Step.wrong(this.ms) : result = 'wrong';
  const Step.timeout() : result = 'timeout', ms = null;

  /// `correct`, `wrong` ya da `timeout`.
  final String result;

  /// Cevap evresinin başından cevaba kadar geçen süre (ms).
  final int? ms;
}

/// Vektör dosyasındaki adım listesini [Step]'e çevirir.
List<Step> stepsFrom(List<Map<String, Object?>> rows) => [
  for (final row in rows)
    switch (row['result']) {
      'correct' => Step.correct(row['ms']! as int),
      'wrong' => Step.wrong(row['ms']! as int),
      _ => const Step.timeout(),
    },
];

/// [RoundEngine] sürücüsü: sahte monotonik saat ve sık kullanılan akışlar.
///
/// Geçişler her zaman motorun bildirdiği `nextDeadline` anında tetiklenir;
/// böylece testler motorun iç zamanlama ayrıntısına (geç tick'te sürenin
/// nereden sayıldığına) bağımlı olmaz.
final class RoundHarness {
  RoundHarness({
    AgePreset preset = AgePreset.elevenToTwelve,
    QuizMode mode = QuizMode.classic,
    bool penalty = false,
    int count = 10,
    List<Question>? questions,
    RoundConfig? config,
    bool readAloud = false,
    bool screenReader = false,
    RoundTimings timings = const RoundTimings(),
    ReadingTimePolicy readingPolicy = const ReadingTimePolicy(),
    Duration startAt = Duration.zero,
  }) : clock = FakeMonotonic(startAt),
       questions = questions ?? testQuestions(count) {
    final cfg =
        config ??
        testConfig(
          preset: preset,
          mode: mode,
          penalty: penalty,
          count: this.questions.length,
        );
    this.config = cfg;
    engine = RoundEngine(
      config: cfg,
      questions: this.questions,
      policy: ScoringPolicy.forPreset(cfg.agePreset),
      timings: timings,
      readingPolicy: readingPolicy,
      elapsed: clock.elapsed,
      readAloudEnabled: readAloud,
      assist: RoundAssist(screenReader: screenReader),
    );
  }

  final FakeMonotonic clock;
  final List<Question> questions;
  late final RoundConfig config;
  late final RoundEngine engine;

  Duration _askStart = Duration.zero;

  /// Son cevap evresinin başladığı an (sahte saat).
  Duration get askStart => _askStart;

  RoundPhase get phase => engine.state.phase;

  Question get currentQuestion => questions[engine.state.questionIndex];

  /// Şu anki sorunun doğru şıkkı.
  int get correctChoice => currentQuestion.answerIndex;

  /// Şu anki sorunun bir yanlış şıkkı.
  int get wrongChoice =>
      (currentQuestion.answerIndex + 1) % currentQuestion.choices.length;

  List<RoundEvent> _track(List<RoundEvent> events) {
    if (events.any((e) => e is AskingStarted)) _askStart = clock.now;
    return events;
  }

  List<RoundEvent> start() => _track(engine.start());

  List<RoundEvent> tick() => _track(engine.tick());

  List<RoundEvent> answer(int choice) => _track(engine.answer(choice));

  List<RoundEvent> ready() => _track(engine.ready());

  List<RoundEvent> readAloudStarted() => _track(engine.readAloudStarted());

  List<RoundEvent> readAloudFinished() => _track(engine.readAloudFinished());

  List<RoundEvent> advance() => _track(engine.advance());

  List<RoundEvent> pause() => _track(engine.pause());

  List<RoundEvent> resume() => _track(engine.resume());

  List<RoundEvent> freeze() => _track(engine.freeze());

  List<RoundEvent> unfreeze() => _track(engine.unfreeze());

  /// Saati motorun bir sonraki süre sınırına getirip tick eder.
  List<RoundEvent> tickAtDeadline() {
    clock.setTo(engine.nextDeadline!);
    return tick();
  }

  /// Geri sayımı ve (varsa) okuma evresini bitirip cevap evresine geçer.
  ///
  /// [useReady] doğruysa okuma evresi "Hazırım" ile kapatılır, değilse
  /// okuma süresi sonuna kadar beklenir (süresiz okumada, yani ekran okuyucu
  /// yardımında yalnız "Hazırım" mümkündür).
  List<RoundEvent> enterAsking({bool useReady = true}) {
    final events = <RoundEvent>[];
    if (phase == RoundPhase.notStarted) events.addAll(start());
    while (phase == RoundPhase.countdown || phase == RoundPhase.reading) {
      if (phase == RoundPhase.reading && useReady) {
        events.addAll(ready());
      } else {
        events.addAll(tickAtDeadline());
      }
    }
    return events;
  }

  /// Cevap evresinin başından [ms] sonra [choice]'a dokunur.
  List<RoundEvent> answerAt(int ms, int choice) {
    clock.setTo(_askStart + Duration(milliseconds: ms));
    return answer(choice);
  }

  List<RoundEvent> correctAt(int ms) => answerAt(ms, correctChoice);

  List<RoundEvent> wrongAt(int ms) => answerAt(ms, wrongChoice);

  /// Süre sınırını bir milisaniye aşıp tick eder (süre doldu).
  List<RoundEvent> expire() {
    clock.setTo(engine.nextDeadline! + const Duration(milliseconds: 1));
    return tick();
  }

  /// Geri bildirimin bitiş anında tick eder (sonraki soru ya da tur sonu).
  /// Ekran okuyucu yardımında geri bildirim süresizdir: `advance()` çağrılır.
  List<RoundEvent> finishFeedback() =>
      engine.assist.screenReader ? advance() : tickAtDeadline();

  /// Bir adımı baştan sona oynar: cevap evresine gir, cevapla, geri
  /// bildirimi bitir. Bütün olayları sırayla döndürür.
  List<RoundEvent> play(Step step, {bool useReady = true}) {
    final events = <RoundEvent>[...enterAsking(useReady: useReady)];
    switch (step.result) {
      case 'correct':
        events.addAll(correctAt(step.ms!));
      case 'wrong':
        events.addAll(wrongAt(step.ms!));
      default:
        events.addAll(expire());
    }
    events.addAll(finishFeedback());
    return events;
  }

  /// Bütün adımları oynar.
  List<RoundEvent> playAll(List<Step> steps, {bool useReady = true}) => [
    for (final step in steps) ...play(step, useReady: useReady),
  ];
}

/// Olay listesi sorguları.
extension RoundEventQuery on Iterable<RoundEvent> {
  List<T> ofKind<T extends RoundEvent>() => whereType<T>().toList();
}
