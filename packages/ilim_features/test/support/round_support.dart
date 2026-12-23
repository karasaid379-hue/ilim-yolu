/// Yarışma denetleyicisi ve ekranı testlerinin ortak düzeneği (A4 P6).
///
/// İki düzenek vardır:
/// - [RoundRig]: ekransız, yalnızca sağlayıcı kabı; sahte monotonik saat ve
///   elle `tick` (G21).
/// - [ScreenRig]: gerçek yönlendirici ve ekran; saat ve çerçeve birlikte
///   ilerler (G25). Ekranda sürekli bir `Ticker` çalıştığı için
///   `pumpAndSettle` yerine açık `pump` döngüleri kullanılır.
///
/// Dinî içerik uydurulmaz: sorular "Kukla soru N" biçimindedir.
library;

import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'harness.dart';

/// Testlerde kullanılan profil kimliği (kayıtta `profileId` ayrı denenir).
const int kuklaProfileId = 7;

/// Kukla soru. Şık sayısı kadar şıkkı vardır; doğru şık [answerIndex]
/// verilmezse `index % şık sayısı`dır (her turda doğru şık yeri değişir).
Question kuklaQuestion(
  int index, {
  int choices = 4,
  int? answerIndex,
  Difficulty difficulty = Difficulty.medium,
  String? text,
  List<String>? choiceTexts,
  HadithRef? hadith,
}) {
  final options =
      choiceTexts ?? [for (var i = 0; i < choices; i++) 'Kukla şık $index.$i'];
  return Question(
    id: 'kukla-${index.toString().padLeft(4, '0')}',
    topicId: 'ilmihal.namaz',
    levels: AgeLevel.values,
    difficulty: difficulty,
    text: text ?? 'Kukla soru $index',
    choices: options,
    answerIndex: answerIndex ?? index % options.length,
    explanation: 'Kukla açıklama $index',
    status: QuestionStatus.approved,
    version: 1,
    hadith: hadith,
  );
}

/// [count] soruluk liste (`kukla-0000`…).
List<Question> kuklaQuestions(int count, {int choices = 4}) => [
  for (var i = 0; i < count; i++) kuklaQuestion(i, choices: choices),
];

/// Ön ayara uygun yaş: 9 (≤10), 12 (11–12), 19 (13+).
int ageForPreset(AgePreset preset) => switch (preset) {
  AgePreset.upToTen => 9,
  AgePreset.elevenToTwelve => 12,
  AgePreset.thirteenAndUp => 19,
};

/// Yaşa göre tur ayarı. Bankadaki soru sayısı [count]; istenen 10'dur.
RoundConfig kuklaConfig({
  int age = 12,
  QuizMode mode = QuizMode.classic,
  bool penalty = false,
  int count = 10,
  RoundSource source = RoundSource.standard,
}) => RoundConfig(
  topics: TopicSelection.mixed,
  difficulty: Difficulty.medium,
  requestedCount: 10,
  availableCount: count,
  timeMode: mode,
  penalty: penalty,
  level: AgeLevel.fromAge(age),
  agePreset: AgePreset.forAge(age),
  source: source,
);

/// Bir adım: doğru, yanlış ya da süre dolması.
final class PlayStep {
  /// Cevap evresinin başından [ms] sonra doğru şık.
  const PlayStep.correct(this.ms) : result = 'correct';

  /// Cevap evresinin başından [ms] sonra yanlış şık.
  const PlayStep.wrong(this.ms) : result = 'wrong';

  /// Süre dolar.
  const PlayStep.timeout() : result = 'timeout', ms = null;

  /// `correct`, `wrong` ya da `timeout`.
  final String result;

  /// Cevap evresinin başından cevaba kadar geçen süre (ms).
  final int? ms;
}

/// `docs/03` Örnek A ve B'nin 10 adımı (vektör dosyasıyla aynı).
const List<PlayStep> exampleAB = [
  PlayStep.correct(3000),
  PlayStep.correct(5500),
  PlayStep.correct(2000),
  PlayStep.wrong(4000),
  PlayStep.correct(8000),
  PlayStep.correct(1000),
  PlayStep.correct(4000),
  PlayStep.timeout(),
  PlayStep.correct(6000),
  PlayStep.correct(2500),
];

/// `docs/03` kusursuz tur (Örnek C): 10 hızlı doğru, 1.000 + 105 = 1.105.
const List<PlayStep> exampleC = [
  PlayStep.correct(0),
  PlayStep.correct(200),
  PlayStep.correct(500),
  PlayStep.correct(800),
  PlayStep.correct(1000),
  PlayStep.correct(1000),
  PlayStep.correct(300),
  PlayStep.correct(100),
  PlayStep.correct(1000),
  PlayStep.correct(1000),
];

/// `tur sonu` kaydını bekleten sahte depo: [gate] açılana kadar
/// `saveFinished` tamamlanmaz.
final class GatedRounds implements RoundRepository {
  /// Depo.
  GatedRounds(this.inner);

  /// Asıl depo.
  final FakeRounds inner;

  /// Açık değilse kayıt bekler; `null` ise beklemez.
  Completer<void>? gate;

  /// `saveFinished` çağrı sayısı.
  int calls = 0;

  @override
  Future<void> saveFinished(FinishedRound round) async {
    calls++;
    final pending = gate;
    if (pending != null) await pending.future;
    await inner.saveFinished(round);
  }

  @override
  Future<FinishedRound?> byRunId(String runId) => inner.byRunId(runId);

  @override
  Future<List<FinishedRound>> history(int profileId, {int limit = 50}) =>
      inner.history(profileId, limit: limit);

  @override
  Future<List<Set<String>>> recentRoundQuestionIds(
    int profileId, {
    int rounds = 5,
  }) => inner.recentRoundQuestionIds(profileId, rounds: rounds);

  @override
  Future<List<DateTime>> finishedTimes(int profileId, {DateTime? since}) =>
      inner.finishedTimes(profileId, since: since);
}

/// `pick` hata atan banka (veritabanı hatası).
final class ThrowingQuestions implements QuestionRepository {
  @override
  Future<int> count(QuestionCriteria criteria) async => 10;

  @override
  Future<List<Question>> pick(QuestionCriteria criteria) async =>
      throw StateError('kukla veritabanı hatası');

  @override
  Future<List<Question>> byIds(List<String> ids) async => const [];

  @override
  Future<List<Question>> search(String query, {int limit = 20}) async =>
      const [];
}

/// Tur sırasında ekranda görünebilecek bütün yazılar: anlamsal etiket, değer
/// ve ipucu (ekran okuyucunun okuyacağı).
List<String> semanticsStrings(WidgetTester tester) {
  final strings = <String>[];
  // Görünümün anlamsal ağacı görünümün kendi `PipelineOwner`ındadır.
  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    for (final text in [data.label, data.value, data.hint]) {
      if (text.isNotEmpty) strings.add(text);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  if (root != null) visit(root);
  return strings;
}

/// Ağaçtaki bütün `Text` yazıları.
List<String> visibleTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    if (text.data != null) text.data!,
];

/// [finder] metninin gerçekten çizilen gliflerinin küresel sınırları
/// (boşluklar sayılmaz: sarılan satır sonundaki boşluk hizayı bozmaz).
/// `Text` kutusu genişliği doldursa da metnin yatay konumu buradan okunur.
Rect paintedTextRect(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  final plain = paragraph.text.toPlainText();
  Rect? rect;
  for (var i = 0; i < plain.length; i++) {
    if (plain[i].trim().isEmpty) continue;
    for (final box in paragraph.getBoxesForSelection(
      TextSelection(baseOffset: i, extentOffset: i + 1),
    )) {
      rect = rect == null ? box.toRect() : rect.expandToInclude(box.toRect());
    }
  }
  expect(rect, isNotNull, reason: 'metin çizilmemiş');
  return rect!.shift(paragraph.localToGlobal(Offset.zero));
}

/// [label] metni; Oyun'da büyük harfli yazıldığı için ikisi de bulunur.
Finder byLabel(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is Text && (widget.data == label || widget.data == trUpper(label)),
  description: 'metin "$label"',
);

/// Ekranda yalnız "Soru N / M" sayacı için "/" kullanılabilir (en yüksek
/// puan "/ 1000" yazılmaz) ve hiçbir yerde "%" yoktur.
void expectNoCapacityOrPercent(
  Iterable<String> strings, {
  required int capacity,
}) {
  final counter = RegExp(r'^Soru \d+ ?/ ?\d+$');
  final spoken = {
    capacity.toString(),
    '$capacity'.replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.'),
  };
  for (final text in strings) {
    expect(text, isNot(contains('%')), reason: 'yüzde yazılmaz: "$text"');
    if (text.contains('/')) {
      expect(
        counter.hasMatch(text),
        isTrue,
        reason: '"/" yalnız soru sayacı: "$text"',
      );
    }
    for (final number in spoken) {
      expect(
        text,
        isNot(contains(number)),
        reason: 'en yüksek puan yazılmaz: "$text"',
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Denetleyici düzeneği (ekransız)
// ---------------------------------------------------------------------------

/// Ekransız düzenek: sağlayıcı kabı, sahte monotonik saat, kayıt eden ses ve
/// titreşim, kayıt eden depolar.
final class RoundRig {
  /// Düzenek. [questionList] verilmezse [count] kukla soru kurulur.
  RoundRig({
    int age = 12,
    QuizMode mode = QuizMode.classic,
    bool penalty = false,
    int count = 10,
    List<Question>? questionList,
    RoundConfig? config,
    FakeRounds? rounds,
    RoundRepository? roundRepository,
    FakeQuestions? questions,
    QuestionRepository? questionRepository,
    QuestionReadAloud? readAloud,
    SoundPrefs sound = const SoundPrefs(),
    bool screenReader = false,
    bool readAloudButtonWithScreenReaderFlag = true,
  }) : config =
           config ??
           kuklaConfig(age: age, mode: mode, penalty: penalty, count: count),
       profile = sampleProfile(
         id: kuklaProfileId,
         age: age,
       ).copyWith(sound: sound),
       fakeRounds = rounds ?? FakeRounds(),
       fakeQuestions =
           questions ??
           FakeQuestions.fromList(questionList ?? kuklaQuestions(count)),
       readAloud = readAloud ?? const NoQuestionReadAloud() {
    final repository = roundRepository ?? fakeRounds;
    container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(
          FakeProfiles(profiles: [profile]),
        ),
        initialProfileProvider.overrideWithValue(profile),
        roundRepositoryProvider.overrideWithValue(repository),
        roundStatsRepositoryProvider.overrideWithValue(fakeRounds),
        mistakeRepositoryProvider.overrideWithValue(mistakes),
        badgeRepositoryProvider.overrideWithValue(badges),
        questionRepositoryProvider.overrideWithValue(
          questionRepository ?? fakeQuestions,
        ),
        contentRepositoryProvider.overrideWithValue(
          FakeContent(sampleCatalog()),
        ),
        deviceSettingsRepositoryProvider.overrideWithValue(
          FakeDeviceSettings(),
        ),
        contentPackStateProvider.overrideWithValue(testPackState),
        clockProvider.overrideWithValue(() => wallNow),
        monotonicElapsedProvider.overrideWithValue(clock.call),
        audioServiceProvider.overrideWithValue(audio),
        hapticServiceProvider.overrideWithValue(haptic),
        questionReadAloudProvider.overrideWithValue(this.readAloud),
        runIdGeneratorProvider.overrideWithValue(_nextRunId),
        roundAnnouncerProvider.overrideWithValue(announcements.add),
        screenReaderActiveProvider.overrideWith(
          () => ScreenReaderActive(screenReader),
        ),
        readAloudButtonWithScreenReader.overrideWithValue(
          readAloudButtonWithScreenReaderFlag,
        ),
      ],
    );
    addTearDown(container.dispose);
  }

  /// Turun ayarı.
  final RoundConfig config;

  /// Oyuncu.
  final Profile profile;

  /// Sahte depo (kayıtlar `fakeRounds.saved`).
  final FakeRounds fakeRounds;

  /// Sahte banka.
  final FakeQuestions fakeQuestions;

  /// Sahte yanlış deposu (`fakeRounds`'tan hesaplar).
  late final FakeMistakes mistakes = FakeMistakes(fakeRounds);

  /// Sahte rozet deposu.
  final FakeBadges badges = FakeBadges();

  /// Sesli okuyucu.
  final QuestionReadAloud readAloud;

  /// Elle ilerletilen monotonik saat.
  final ManualElapsed clock = ManualElapsed();

  /// Çalınan sesler.
  final RecordingAudioService audio = RecordingAudioService();

  /// Verilen titreşimler.
  final RecordingHapticService haptic = RecordingHapticService();

  /// Ekran okuyucuya yapılan duyurular.
  final List<String> announcements = [];

  /// Duvar saati (yalnız kayıt anları ve günlük ilerleme için).
  DateTime wallNow = DateTime(2026, 12, 15, 19);

  /// Üretilen tur kimlikleri (`run-1`, `run-2` …).
  final List<String> issuedRunIds = [];

  /// Cevap evresine giren soruların kimlikleri, sırayla (bütün turlar).
  final List<String> askedIds = [];

  /// Sağlayıcı kabı.
  late final ProviderContainer container;

  /// Cevap evresinin başladığı monotonik an (ara vermeden dönüş sayılmaz).
  Duration askStart = Duration.zero;

  ProviderSubscription<RoundUiState>? _screen;

  String _nextRunId() {
    final id = 'run-${issuedRunIds.length + 1}';
    issuedRunIds.add(id);
    return id;
  }

  /// Denetleyici.
  RoundController get controller =>
      container.read(roundControllerProvider.notifier);

  /// Anlık durum.
  RoundUiState get state => container.read(roundControllerProvider);

  /// Şu anki soru.
  Question get question => state.question!;

  /// Şu anki sorunun doğru şıkkı.
  int get correctChoice => question.answerIndex;

  /// Şu anki sorunun bir yanlış şıkkı.
  int get wrongChoice => (question.answerIndex + 1) % question.choices.length;

  /// Bu turun süre sınırı (ms); süresizde `null`.
  int? get limitMs => config.timeMode.answerSeconds == null
      ? null
      : config.timeMode.answerSeconds! * 1000;

  /// Başla'ya basılmış gibi turu bekletir, ekranı (denetleyiciyi)
  /// açar ve yüklemenin bitmesini bekler.
  Future<void> open({bool setPending = true}) async {
    if (setPending) {
      container.read(pendingRoundProvider.notifier).start(config);
    }
    _screen = container.listen<RoundUiState>(roundControllerProvider, (
      previous,
      next,
    ) {
      final entered =
          next.phase == RoundPhase.asking &&
          previous != null &&
          previous.phase != RoundPhase.paused &&
          (previous.phase != RoundPhase.asking ||
              previous.questionIndex != next.questionIndex);
      if (entered) {
        askStart = clock.now;
        askedIds.add(next.question!.id);
      }
    });
    await pumpEventQueue();
  }

  /// Ekranı kapatır (denetleyici atılır) ve bekleyen işleri bekler.
  Future<void> closeScreen() async {
    _screen?.close();
    _screen = null;
    await pumpEventQueue();
  }

  /// Bekleyen işleri (sahte depolar, kayıt) bekler.
  Future<void> settle() => pumpEventQueue();

  /// Saati [ms] ilerletir ve bir kez `tick` yapar.
  void pass(int ms) {
    clock.now += Duration(milliseconds: ms);
    controller.tick();
  }

  /// Geri sayımı bitirir; okuma evresi varsa "Hazırım" der.
  void enterAsking() {
    while (state.phase == RoundPhase.countdown) {
      pass(1000);
    }
    if (state.phase == RoundPhase.reading) controller.ready();
    expect(state.phase, RoundPhase.asking);
    askStart = clock.now;
  }

  /// Cevap evresinin başından [ms] sonra [choice]'a dokunur.
  void answerAt(int ms, int choice) {
    clock.now = askStart + Duration(milliseconds: ms);
    controller.answer(choice);
  }

  /// [answerAt] ile doğru şık.
  void correctAt(int ms) => answerAt(ms, correctChoice);

  /// [answerAt] ile yanlış şık.
  void wrongAt(int ms) => answerAt(ms, wrongChoice);

  /// Süre sınırını bir ms aşıp `tick` yapar (süre doldu).
  void expire() {
    clock.now = askStart + Duration(milliseconds: limitMs! + 1);
    controller.tick();
  }

  /// Ekranın yaptığı gibi: bekleyen bonus damlası bara iner.
  void landDrop() {
    if (state.pendingDrop > 0) controller.onBonusDropLanded();
  }

  /// Geri bildirimi bitirir (sonraki soru ya da tur sonu).
  void endFeedback() => pass(1300);

  /// Geri sayımı bitirir ve okuma evresine girer (okuma evresi yoksa cevap
  /// evresinde kalır).
  void enterReading() {
    while (state.phase == RoundPhase.countdown) {
      pass(1000);
    }
  }

  /// Bir adımı baştan sona oynar: cevap evresine gir, cevapla, damla bara
  /// insin, geri bildirimi bitir.
  void play(PlayStep step) {
    enterAsking();
    switch (step.result) {
      case 'correct':
        correctAt(step.ms!);
      case 'wrong':
        wrongAt(step.ms!);
      default:
        expire();
    }
    landDrop();
    endFeedback();
  }

  /// Bütün adımları oynar ve kaydın bitmesini bekler.
  Future<void> playAll(List<PlayStep> steps) async {
    for (final step in steps) {
      play(step);
    }
    await settle();
  }

  /// Çalınan sesler arasında [event] kaç kez var.
  int soundCount(SoundEvent event) =>
      audio.events.where((e) => e == event).length;
}

// ---------------------------------------------------------------------------
// Ekran düzeneği
// ---------------------------------------------------------------------------

/// Gerçek yönlendirici ve ekranla kurulan düzenek. Saat ve çerçeve birlikte
/// ilerler ([elapse]).
final class ScreenRig {
  ScreenRig._(
    this.tester,
    this.app,
    this.clock,
    this.audio,
    this.haptic,
    this.config,
    this.rounds,
    this.readAloud,
    this.questions,
  );

  /// Test.
  final WidgetTester tester;

  /// Kurulu uygulama.
  final Harness app;

  /// Elle ilerletilen monotonik saat.
  final ManualElapsed clock;

  /// Çalınan sesler.
  final RecordingAudioService audio;

  /// Verilen titreşimler.
  final RecordingHapticService haptic;

  /// Turun ayarı.
  final RoundConfig config;

  /// Sahte depo.
  final FakeRounds rounds;

  /// Sesli okuyucu.
  final QuestionReadAloud readAloud;

  /// Sahte banka.
  final FakeQuestions questions;

  /// Cevap evresinin başladığı monotonik an.
  Duration askStart = Duration.zero;

  /// Üretilen tur kimlikleri.
  final List<String> issuedRunIds = [];

  /// Sağlayıcı kabı.
  ProviderContainer get container => app.container;

  /// Denetleyici.
  RoundController get controller =>
      container.read(roundControllerProvider.notifier);

  /// Anlık durum.
  RoundUiState get state => container.read(roundControllerProvider);

  /// Şu anki soru.
  Question get question => state.question!;

  /// Şu anki sorunun doğru şıkkı.
  int get correctChoice => question.answerIndex;

  /// Şu anki sorunun bir yanlış şıkkı.
  int get wrongChoice => (question.answerIndex + 1) % question.choices.length;

  /// Bu turun süre sınırı (ms); süresizde `null`.
  int? get limitMs => config.timeMode.answerSeconds == null
      ? null
      : config.timeMode.answerSeconds! * 1000;

  /// Ekranı kurar, Başla'ya basılmış gibi turu başlatır.
  ///
  /// [age] profilin yaşıdır (varsayılan: paletin yaşı). Tur 400 ms'lik sayfa
  /// geçişinden sonra geri sayımdadır (saat ve çerçeve aynı oranda ilerler).
  static Future<ScreenRig> open(
    WidgetTester tester, {
    IyPalette palette = IyPalette.camNight,
    int? age,
    QuizMode mode = QuizMode.classic,
    bool penalty = false,
    int count = 10,
    double textScale = 1,
    Size size = const Size(390, 844),
    bool reduceMotion = true,
    bool reduceTransparency = false,
    List<Question>? questionList,
    FakeRounds? rounds,
    RoundRepository? roundRepository,
    FakeQuestions? questions,
    QuestionReadAloud? readAloud,
    RoundConfig? config,
    bool start = true,
    List<Override> overrides = const [],
    SoundPrefs sound = const SoundPrefs(),
    bool screenReader = false,
    bool highContrast = false,
  }) async {
    final profileAge = age ?? ageForPalette(palette);
    final profile = sampleProfile(
      id: kuklaProfileId,
      age: profileAge,
    ).copyWith(sound: sound);
    final clock = ManualElapsed();
    final audio = RecordingAudioService();
    final haptic = RecordingHapticService();
    final fakeRounds = rounds ?? FakeRounds();
    final fakeQuestions =
        questions ??
        FakeQuestions.fromList(questionList ?? kuklaQuestions(count));
    final reader = readAloud ?? const NoQuestionReadAloud();
    final issued = <String>[];
    final announcements = <String>[];
    final app = await pumpApp(
      tester,
      palette: palette,
      textScale: textScale,
      size: size,
      profile: profile,
      rounds: fakeRounds,
      roundRepository: roundRepository,
      questions: fakeQuestions,
      reduceMotion: reduceMotion,
      reduceTransparency: reduceTransparency,
      highContrast: highContrast,
      accessibleNavigation: screenReader,
      // Hareketli kipte Cam zemini döngüsel çalışır: pumpAndSettle bitmez.
      settleFirst: reduceMotion,
      overrides: [
        monotonicElapsedProvider.overrideWithValue(clock.call),
        audioServiceProvider.overrideWithValue(audio),
        hapticServiceProvider.overrideWithValue(haptic),
        questionReadAloudProvider.overrideWithValue(reader),
        roundAnnouncerProvider.overrideWithValue(announcements.add),
        runIdGeneratorProvider.overrideWithValue(() {
          final id = 'run-${issued.length + 1}';
          issued.add(id);
          return id;
        }),
        ...overrides,
      ],
    );
    final rig = ScreenRig._(
      tester,
      app,
      clock,
      audio,
      haptic,
      config ??
          kuklaConfig(
            age: profileAge,
            mode: mode,
            penalty: penalty,
            count: count,
          ),
      fakeRounds,
      reader,
      fakeQuestions,
    );
    rig.issuedRunIds.addAll(issued);
    rig._issued = issued;
    rig.announcements = announcements;
    if (start) await rig.begin();
    return rig;
  }

  late List<String> _issued;

  /// Ekran okuyucuya yapılan duyurular.
  late List<String> announcements;

  /// Üretilen tur kimlikleri (güncel).
  List<String> get runIds => List.unmodifiable(_issued);

  /// Turu başlatır: Başla'nın yaptığı gibi bekleyen ayar yazılır, `/tur`
  /// açılır; yükleme ve sayfa geçişi beklenir.
  Future<void> begin() async {
    app.container.read(pendingRoundProvider.notifier).start(config);
    app.router.go(roundPath);
    // Yükleme (sahte depolar) saat ilerlemeden bitsin: motor saat 0'da başlar.
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
    container.listen<RoundUiState>(roundControllerProvider, (previous, next) {
      final entered =
          next.phase == RoundPhase.asking &&
          previous != null &&
          previous.phase != RoundPhase.paused &&
          (previous.phase != RoundPhase.asking ||
              previous.questionIndex != next.questionIndex);
      if (entered) askStart = clock.now;
    });
    await elapse(400);
  }

  /// Saati ve çerçeveyi [ms] ilerletir (100 ms'lik adımlarla; her çerçevede
  /// bir `tick`).
  Future<void> elapse(int ms, {int step = 100}) async {
    var left = ms;
    while (left > 0) {
      final d = left < step ? left : step;
      clock.now += Duration(milliseconds: d);
      await tester.pump(Duration(milliseconds: d));
      left -= d;
    }
  }

  /// Geri sayımı bitirir; okuma evresi varsa "Hazırım"a dokunur.
  Future<void> toAsking() async {
    var guard = 0;
    while (state.phase == RoundPhase.countdown && guard++ < 100) {
      await elapse(100);
    }
    if (state.phase == RoundPhase.reading) {
      // Kullanıcı gibi: "Hazırım" görünüyorsa doğrudan dokunulur (sayfa
      // kaymaz; okuma ve cevap görüntüleri aynı hizada kalır). Büyük metinde
      // uzun sorunun altında kalırsa kaydırılarak ulaşılır.
      await tester.tap(byLabel('Hazırım'), warnIfMissed: false);
      await tester.pump();
      if (state.phase == RoundPhase.reading) {
        await tester.ensureVisible(byLabel('Hazırım'));
        await tester.pump();
        await tester.tap(byLabel('Hazırım'));
        await tester.pump();
      }
    }
    expect(state.phase, RoundPhase.asking);
    // `askStart` cevap evresine girildiği çerçevede dinleyiciyle yazılır
    // (begin). Burada `clock.now` yazılmaz: süre dolunca geri bildirim
    // `endFeedback` bitmeden biter ve evre daha önce başlamış olur.
  }

  /// Şık kutuları (A, B, C, D sırasıyla).
  List<IyAnswerTile> get tiles =>
      tester.widgetList<IyAnswerTile>(find.byType(IyAnswerTile)).toList();

  /// Şık kutularının durumları.
  List<IyAnswerState> get tileStates => [for (final t in tiles) t.state];

  /// [index]. şık kutusuna dokunur ve bir çerçeve çizer.
  Future<void> tapTile(int index) async {
    final finder = find.byType(IyAnswerTile).at(index);
    // Yalnız şık görünür alanın dışındaysa kaydırılır: golden'lar ekranın
    // gerçek (kaydırılmamış) başlangıç görünümünü gösterir.
    final viewport = tester.getRect(
      find.ancestor(of: finder, matching: find.byType(Scrollable)).first,
    );
    final tile = tester.getRect(finder);
    if (tile.top < viewport.top || tile.bottom > viewport.bottom) {
      await tester.ensureVisible(finder);
      await tester.pump();
    }
    await tester.tap(finder);
    await tester.pump();
  }

  /// Cevap evresinin başından [ms] sonra [choice]'a dokunur.
  Future<void> answerAt(int ms, int choice) async {
    final wait = (askStart + Duration(milliseconds: ms) - clock.now);
    if (wait > Duration.zero) await elapse(wait.inMilliseconds);
    await tapTile(choice);
  }

  /// [answerAt] ile doğru şık.
  Future<void> correctAt(int ms) => answerAt(ms, correctChoice);

  /// [answerAt] ile yanlış şık.
  Future<void> wrongAt(int ms) => answerAt(ms, wrongChoice);

  /// Süre dolana kadar bekler (sınır + 200 ms).
  Future<void> expire() async {
    final wait = askStart + Duration(milliseconds: limitMs! + 200) - clock.now;
    await elapse(wait.inMilliseconds);
  }

  /// Geri bildirimi bitirir (1300 ms).
  Future<void> endFeedback() => elapse(1300);

  /// Bir adımı baştan sona oynar (damla bara iner, geri bildirim biter).
  Future<void> play(PlayStep step) async {
    await toAsking();
    switch (step.result) {
      case 'correct':
        await correctAt(step.ms!);
      case 'wrong':
        await wrongAt(step.ms!);
      default:
        await expire();
    }
    await endFeedback();
  }

  /// Bütün adımları oynar ve kaydın bitmesini bekler.
  Future<void> playAll(List<PlayStep> steps) async {
    for (final step in steps) {
      await play(step);
    }
    await elapse(200);
  }

  /// Uygulamanın yaşam döngüsü durumunu değiştirir.
  void lifecycle(AppLifecycleState state) =>
      tester.binding.handleAppLifecycleStateChanged(state);

  /// Arka plana alıp geri dönme: inactive → hidden → paused → hidden →
  /// inactive → resumed (Android sırası). Dönüşte tur kendiliğinden sürmez.
  Future<void> backgroundAndReturn({int awayMs = 30000}) async {
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.paused);
    clock.now += Duration(milliseconds: awayMs);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
  }

  /// Sistem geri düğmesi.
  Future<void> systemBack() async {
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump();
  }

  /// Bu ekranın [GoRouter] konumu.
  String get location => app.location;

  /// Sonuç yolu: `/sonuc/<runId>`.
  String resultLocation(String runId) => sonucLocation(runId);
}
