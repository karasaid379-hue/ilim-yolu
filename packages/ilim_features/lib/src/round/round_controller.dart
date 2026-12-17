/// Yarışma denetleyicisi (A4 P6, G22): `RoundEngine`'i sürer; olayları ses,
/// titreşim ve ekran durumuna çevirir; yaşam döngüsünü, sesli okumayı ve
/// kaydı yönetir.
///
/// Puan burada hesaplanmaz: bütün sayılar `ilim_core`'daki motorun
/// özetinden (`RoundSummary`) gelir. Zaman yalnız enjekte edilen monotonik
/// saatle ölçülür; duvar saati ([clockProvider]) yalnız kaydın başlangıç ve
/// bitiş anlarına girer.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleState;

import '../data/data_providers.dart';
import '../session/parent_gate_providers.dart';
import '../session/profile_providers.dart';
import '../session/round_providers.dart';
import '../stats/stats_providers.dart';
import 'round_providers.dart';

/// Ekranın genel durumu.
enum RoundStage {
  /// Sorular yükleniyor.
  loading,

  /// Tur başlatılamadı (soru yok, kaynak yok ya da veri hatası). Zamanlayıcı
  /// çalışmaz.
  failed,

  /// Tur sürüyor (geri sayım, okuma, cevap, geri bildirim ya da ara).
  running,

  /// Tur bitti; kayıt durumu [RoundUiState.saveStatus]'tadır.
  finished,

  /// Oyuncu turdan onayla çıktı; hiçbir şey kaydedilmedi.
  exited,
}

/// Turun neden başlatılamadığı (ekrandaki açıklama buna göre seçilir).
enum RoundStartFailure {
  /// Bu ayarlarla soru bulunamadı (boş liste).
  noQuestions,

  /// Veri hatası, desteklenmeyen tur kaynağı ya da eksik tur ayarı.
  error,
}

/// Biten turun kayıt durumu.
enum RoundSaveStatus {
  /// Henüz kayıt yok (tur sürüyor).
  idle,

  /// Yazılıyor.
  saving,

  /// Yazıldı.
  saved,

  /// Yazılamadı; "Tekrar dene" aynı kimlikle yeniden yazar.
  error,
}

/// Süre barının anlık okuması.
@immutable
final class RoundTimerReading {
  /// Okuma.
  const RoundTimerReading({required this.fraction, required this.secondsLeft});

  /// Kalan süre oranı (1 = dolu).
  final double fraction;

  /// Kalan süre, yukarı yuvarlanmış tam saniye.
  final int secondsLeft;

  @override
  bool operator ==(Object other) =>
      other is RoundTimerReading &&
      other.fraction == fraction &&
      other.secondsLeft == secondsLeft;

  @override
  int get hashCode => Object.hash(fraction, secondsLeft);

  @override
  String toString() => 'RoundTimerReading($fraction, $secondsLeft sn)';
}

const Object _keep = Object();

/// Yarışma ekranının durumu. Puanlar [summary]'dedir (motorun özeti);
/// ekran bunlarla aritmetik yapmaz.
@immutable
final class RoundUiState {
  /// Durum.
  const RoundUiState({
    required this.stage,
    required this.summary,
    this.phase = RoundPhase.notStarted,
    this.questionIndex = 0,
    this.questionCount = 0,
    this.question,
    this.countdownStep,
    this.readingDuration,
    this.timed = false,
    this.readAloudAvailable = false,
    this.chosenIndex,
    this.result,
    this.outcome,
    this.streak = 0,
    this.shownBonus = 0,
    this.pendingDrop = 0,
    this.frozen = false,
    this.exitConfirmOpen = false,
    this.saveStatus = RoundSaveStatus.idle,
    this.runId,
    this.config,
    this.timings = const RoundTimings(),
    this.hasReadingPhase = false,
    this.failure,
    this.ticking = false,
    this.results = const [],
  });

  /// Genel durum.
  final RoundStage stage;

  /// Motorun evresi.
  final RoundPhase phase;

  /// Şu anki (ya da son) sorunun sırası (0'dan).
  final int questionIndex;

  /// Turdaki soru sayısı.
  final int questionCount;

  /// Şu anki soru; geri sayımda ve yüklemede `null`.
  final Question? question;

  /// Geri sayımda gösterilen sayı (3, 2, 1); başka evrede `null`.
  final int? countdownStep;

  /// Okuma evresinin süresi; okuma evresi dışında `null`.
  final Duration? readingDuration;

  /// Süreli mod mu (süresizde süre barı ve saniye yok).
  final bool timed;

  /// Sesli okuma kullanılabilir mi ("Soruyu sesli oku" düğmesi).
  final bool readAloudAvailable;

  /// Seçilen şık (bu soruda); cevaptan önce ve süre dolunca `null`.
  final int? chosenIndex;

  /// Bu sorunun sonucu; cevaptan önce `null`.
  final AnswerResult? result;

  /// Bu sorunun puanlanmış sonucu; cevaptan önce `null`.
  final QuestionOutcome? outcome;

  /// Art arda doğru sayısı.
  final int streak;

  /// Motorun canlı özeti (ham puan, bonus, toplam, sayılar, yıldız).
  final RoundSummary summary;

  /// Bara inmiş seri bonusu ([summary] bonusundan, yoldaki damla kadar az).
  final int shownBonus;

  /// Rozetten bara düşmekte olan bonus; yoksa 0.
  final int pendingDrop;

  /// Süre sessizce donmuş mu (`inactive`; "Devam Et" yok).
  final bool frozen;

  /// Çıkış onayı açık mı (tur durur, soru görünmez).
  final bool exitConfirmOpen;

  /// Kayıt durumu.
  final RoundSaveStatus saveStatus;

  /// Turun kimliği; sorular yüklenince üretilir.
  final String? runId;

  /// Turun ayarı.
  final RoundConfig? config;

  /// Geri sayım ve geri bildirim süreleri (motorunkiyle aynı).
  final RoundTimings timings;

  /// Turda okuma evresi var mı (10 yaş ve altı ya da sesli okuma). Ekran
  /// okuma hapının yerini her soruda ayırır: okumadan cevaba geçerken
  /// yerleşim zıplamaz.
  final bool hasReadingPhase;

  /// Tur başlatılamadıysa nedeni; başka durumda `null`.
  final RoundStartFailure? failure;

  /// Motorun zamanlı bir geçişi bekleniyor mu. Ekranın `Ticker`'ı yalnız bu
  /// doğruyken çalışır (ara verildi, çıkış onayı, donma ve süresiz cevap
  /// evresinde durur).
  final bool ticking;

  /// Sonuçlanan soruların sonuçları, soru sırasıyla (Modern "Soru
  /// sonuçları" satırı).
  final List<AnswerResult> results;

  RoundUiState _copy({
    RoundStage? stage,
    RoundPhase? phase,
    int? questionIndex,
    int? questionCount,
    Object? question = _keep,
    Object? countdownStep = _keep,
    Object? readingDuration = _keep,
    bool? timed,
    bool? readAloudAvailable,
    Object? chosenIndex = _keep,
    Object? result = _keep,
    Object? outcome = _keep,
    int? streak,
    RoundSummary? summary,
    int? shownBonus,
    int? pendingDrop,
    bool? frozen,
    bool? exitConfirmOpen,
    RoundSaveStatus? saveStatus,
    bool? ticking,
    List<AnswerResult>? results,
  }) => RoundUiState(
    stage: stage ?? this.stage,
    phase: phase ?? this.phase,
    questionIndex: questionIndex ?? this.questionIndex,
    questionCount: questionCount ?? this.questionCount,
    question: identical(question, _keep)
        ? this.question
        : question as Question?,
    countdownStep: identical(countdownStep, _keep)
        ? this.countdownStep
        : countdownStep as int?,
    readingDuration: identical(readingDuration, _keep)
        ? this.readingDuration
        : readingDuration as Duration?,
    timed: timed ?? this.timed,
    readAloudAvailable: readAloudAvailable ?? this.readAloudAvailable,
    chosenIndex: identical(chosenIndex, _keep)
        ? this.chosenIndex
        : chosenIndex as int?,
    result: identical(result, _keep) ? this.result : result as AnswerResult?,
    outcome: identical(outcome, _keep)
        ? this.outcome
        : outcome as QuestionOutcome?,
    streak: streak ?? this.streak,
    summary: summary ?? this.summary,
    shownBonus: shownBonus ?? this.shownBonus,
    pendingDrop: pendingDrop ?? this.pendingDrop,
    frozen: frozen ?? this.frozen,
    exitConfirmOpen: exitConfirmOpen ?? this.exitConfirmOpen,
    saveStatus: saveStatus ?? this.saveStatus,
    runId: runId,
    config: config,
    timings: timings,
    hasReadingPhase: hasReadingPhase,
    failure: failure,
    ticking: ticking ?? this.ticking,
    results: results ?? this.results,
  );

  @override
  String toString() =>
      'RoundUiState(${stage.name}, ${phase.name}, soru $questionIndex/'
      '$questionCount, seri $streak, ${saveStatus.name})';
}

/// Yarışma ekranının denetleyicisi. Ekran açılınca bekleyen tur ayarını
/// ([pendingRoundProvider]) ve etkin profili okur, soruları yükler ve
/// turu başlatır. Ekran kapanınca (sağlayıcı atılınca) tamamlanmamış tur
/// kaydedilmez.
final roundControllerProvider =
    NotifierProvider.autoDispose<RoundController, RoundUiState>(
      RoundController.new,
    );

/// [roundControllerProvider]'ın denetleyicisi.
class RoundController extends Notifier<RoundUiState> {
  static final RoundSummary _emptySummary = RoundSummary.fromOutcomes(
    const [],
    questionCount: 0,
  );
  static const ReadingTimePolicy _readingPolicy = ReadingTimePolicy();

  // Bağımlılıklar (build'de bir kez okunur; tur ortasında değişmez).
  late AudioService _audio;
  late HapticService _haptic;
  late QuestionReadAloud _reader;
  late MonotonicElapsed _elapsed;
  late RoundTimings _timings;
  late ValueNotifier<RoundTimerReading> _timer;
  late ValueNotifier<double> _reading;

  /// Yükleme ve kayıt gibi bekleyen işlerin geçerliliği: atılınca ve
  /// "Tekrar oyna"da artar, eski işler sonuç yazmaz.
  int _generation = 0;

  RoundConfig? _config;
  int? _profileId;

  // Turun kendisi.
  RoundEngine? _engine;
  ScoringPolicy? _policy;
  List<Question> _questions = const [];
  bool _readAloud = false;
  DateTime? _startedAt;
  final List<RoundAnswerRecord> _records = [];
  FinishedRound? _finished;

  /// Işıltı sesi çalınmış en yüksek yıldız sayısı (yıldız başına bir kez).
  int _starsLit = 0;
  bool _barFilledPlayed = false;

  /// Çıkış onayı turu kendisi durdurdu mu (Vazgeç'te kendiliğinden sürer).
  bool _pausedByExit = false;

  // Askıya alma (donma ya da ara) süresinin birikimi: okuma süresinden
  // düşülür.
  Duration? _suspendedSince;
  Duration _suspendedTotal = Duration.zero;
  Duration? _readingStart;
  Duration _readingSuspendedBase = Duration.zero;
  int _currentReadingMs = 0;

  // Sesli okuma.
  bool _speaking = false;
  int _speakGeneration = 0;

  /// Süre barının okuması; her karede güncellenir, ekranın geri kalanı
  /// yeniden kurulmaz.
  ValueListenable<RoundTimerReading> get timer => _timer;

  /// Okuma evresinin kalan süre oranı (1 → 0), motordan
  /// (`RoundEngine.phaseTimer`): okuma hapı kendi saatini tutmaz. Ara
  /// verme, çıkış onayı, donma ve sesli okumanın uzatması burada da görünür.
  ValueListenable<double> get readingRemaining => _reading;

  /// Durum her yazıldığında ekranın `Ticker`'ının gerekip gerekmediği de
  /// yazılır: motorun bir sonraki zamanlı geçişi varsa.
  @override
  set state(RoundUiState value) {
    final engine = _engine;
    final ticking =
        value.stage == RoundStage.running &&
        engine != null &&
        engine.nextDeadline != null;
    super.state = value.ticking == ticking
        ? value
        : value._copy(ticking: ticking);
  }

  @override
  RoundUiState build() {
    final generation = ++_generation;
    _audio = ref.read(audioServiceProvider);
    _haptic = ref.read(hapticServiceProvider);
    _reader = ref.read(questionReadAloudProvider);
    _elapsed = ref.read(monotonicElapsedProvider);
    _timings = ref.read(roundTimingsProvider);
    final timer = _timer = ValueNotifier(
      const RoundTimerReading(fraction: 1, secondsLeft: 0),
    );
    final reading = _reading = ValueNotifier(1);
    ref.onDispose(() {
      _generation++;
      _stopSpeaking();
      _engine = null;
      timer.dispose();
      reading.dispose();
    });
    final config = ref.read(pendingRoundProvider);
    final profile = ref.read(activeProfileProvider);
    if (config == null || profile == null) {
      return RoundUiState(
        stage: RoundStage.failed,
        summary: _emptySummary,
        failure: RoundStartFailure.error,
        timings: _timings,
      );
    }
    _config = config;
    _profileId = profile.id;
    unawaited(_load(generation));
    return RoundUiState(
      stage: RoundStage.loading,
      summary: _emptySummary,
      config: config,
      timings: _timings,
    );
  }

  // ---------------------------------------------------------------------
  // Yükleme
  // ---------------------------------------------------------------------

  Future<void> _load(int generation) async {
    final config = _config!;
    final List<Question> questions;
    try {
      final source = ref.read(roundQuestionSourceProvider);
      questions = await source.load(config, profileId: _profileId!);
    } on Object catch (error) {
      if (generation != _generation) return;
      // İleti kişisel veri ya da dosya yolu taşıyabilir: yalnız tür.
      debugPrint('Tur yüklenemedi (${error.runtimeType})');
      state = RoundUiState(
        stage: RoundStage.failed,
        summary: _emptySummary,
        config: config,
        timings: _timings,
        failure: RoundStartFailure.error,
      );
      return;
    }
    if (generation != _generation) return;
    if (questions.isEmpty) {
      state = RoundUiState(
        stage: RoundStage.failed,
        summary: _emptySummary,
        config: config,
        timings: _timings,
        failure: RoundStartFailure.noQuestions,
      );
      return;
    }
    var readAloud = false;
    try {
      readAloud = const ReadAloudPolicy().enabled(await _reader.capabilities());
    } on Object catch (error) {
      debugPrint('Sesli okuma yetenekleri okunamadı (${error.runtimeType})');
    }
    if (generation != _generation) return;
    _start(questions, readAloud: readAloud);
  }

  void _start(List<Question> questions, {required bool readAloud}) {
    final config = _config!;
    final policy = _policy = ScoringPolicy.forPreset(config.agePreset);
    final engine = _engine = RoundEngine(
      config: config,
      questions: questions,
      policy: policy,
      elapsed: _elapsed,
      timings: _timings,
      readAloudEnabled: readAloud,
    );
    _questions = questions;
    _readAloud = readAloud;
    _startedAt = ref.read(clockProvider)();
    _records.clear();
    _finished = null;
    _starsLit = 0;
    _barFilledPlayed = false;
    _pausedByExit = false;
    _suspendedSince = null;
    _suspendedTotal = Duration.zero;
    _readingStart = null;
    _currentReadingMs = 0;
    _resetTimer();
    _reading.value = 1;
    state = RoundUiState(
      stage: RoundStage.running,
      summary: engine.summary,
      questionCount: questions.length,
      timed: config.timeMode.answerSeconds != null,
      readAloudAvailable: readAloud,
      runId: ref.read(runIdGeneratorProvider)(),
      config: config,
      timings: _timings,
      hasReadingPhase: engine.hasReadingPhase,
    );
    _handle(engine.start());
  }

  // ---------------------------------------------------------------------
  // Ekrandan gelen çağrılar
  // ---------------------------------------------------------------------

  bool get _running => state.stage == RoundStage.running;

  /// Saati okur ve motoru bir kez sürer (ekrandaki tek `Ticker`). Süre
  /// barının ve okuma hapının okumasını günceller; durum yalnız bir geçiş
  /// olunca değişir.
  void tick() {
    // Kap atıldıktan sonra gelen son çerçeve yok sayılır.
    if (!ref.mounted) return;
    final engine = _engine;
    if (engine == null || !_running) return;
    _handle(engine.tick());
    _updateTimer();
  }

  /// [choice] şıkkına dokunuş. Cevap evresi dışında, donmuşken, ara
  /// verilmişken ve çıkış onayı açıkken yok sayılır.
  void answer(int choice) {
    final engine = _engine;
    final question = state.question;
    if (engine == null || !_running || state.exitConfirmOpen) return;
    if (question == null || choice < 0 || choice >= question.choices.length) {
      return;
    }
    _handle(engine.answer(choice));
  }

  /// "Hazırım": okuma evresini bitirir; süren sesli okuma durur.
  void ready() {
    final engine = _engine;
    if (engine == null || !_running || state.exitConfirmOpen) return;
    _handle(engine.ready());
  }

  /// Bonus damlası bara indi: bonus sayıya girer ("plink").
  void onBonusDropLanded() {
    final drop = state.pendingDrop;
    if (drop <= 0) return;
    if (state.stage != RoundStage.running &&
        state.stage != RoundStage.finished) {
      return;
    }
    _play(SoundEvent.bonusDropLanded);
    state = state._copy(shownBonus: state.shownBonus + drop, pendingDrop: 0);
  }

  /// Puan barında bir yıldız eşiği yandı ([lit] yanan yıldız sayısı): ışıltı
  /// sesi görselle aynı karede, yıldız başına turda bir kez çalar. Ses barın
  /// kendi dolgusuna bağlıdır; ara verilince bar durduğu için ses de bekler,
  /// hareketi azaltta değer gelir gelmez çalar.
  void onStarLit(int lit) {
    if (_engine == null || lit <= _starsLit) return;
    if (state.stage != RoundStage.running &&
        state.stage != RoundStage.finished) {
      return;
    }
    _starsLit = lit;
    _play(SoundEvent.starLit);
  }

  /// Puan barı kapasiteye ulaştı ("Doldu!" anı): turda bir kez ses ve
  /// titreşim.
  void onBarFilled() {
    if (_barFilledPlayed || _engine == null) return;
    if (state.stage != RoundStage.running &&
        state.stage != RoundStage.finished) {
      return;
    }
    _barFilledPlayed = true;
    _play(SoundEvent.barFilled);
  }

  /// Uygulamanın yaşam döngüsü (karar 13): `inactive` süreyi sessizce
  /// dondurur; `hidden`/`paused` tam ara verir ("Devam Et"); `resumed`
  /// donmayı kaldırır ama ara verilmiş tur kendiliğinden sürmez.
  void lifecycleChanged(AppLifecycleState lifecycle) {
    final engine = _engine;
    if (engine == null || !_running) return;
    switch (lifecycle) {
      case AppLifecycleState.inactive:
        engine.freeze();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        engine.pause();
        // Arka plandan dönüşte "Devam Et" gösterilir; Vazgeç turu sürdürmez.
        _pausedByExit = false;
        _stopSpeaking();
      case AppLifecycleState.resumed:
        engine.unfreeze();
    }
    _syncEngine();
  }

  /// "Devam Et": ara verilen tur kalan süreden sürer.
  void resume() {
    final engine = _engine;
    if (engine == null || !_running || state.exitConfirmOpen) return;
    engine.resume();
    _syncEngine();
    _updateTimer();
  }

  /// Çıkış onayını açar. Tur sürüyorsa durur (soru gizlenir); Vazgeç
  /// onayı açıldığı katmana döner.
  void requestExit() {
    if (state.exitConfirmOpen) return;
    switch (state.stage) {
      case RoundStage.running:
        final engine = _engine!;
        final alreadyPaused = engine.state.phase == RoundPhase.paused;
        if (!alreadyPaused) engine.pause();
        _pausedByExit =
            !alreadyPaused && engine.state.phase == RoundPhase.paused;
        _stopSpeaking();
        _syncSuspension();
        state = state._copy(
          exitConfirmOpen: true,
          phase: engine.state.phase,
          frozen: engine.isFrozen,
        );
      case RoundStage.finished:
        state = state._copy(exitConfirmOpen: true);
      case RoundStage.loading:
      case RoundStage.failed:
      case RoundStage.exited:
        return;
    }
  }

  /// Çıkış onayından vazgeçer: onayın durdurduğu tur kalan süreden sürer;
  /// ara verilmiş tur "Devam Et" katmanına döner.
  void cancelExit() {
    if (!state.exitConfirmOpen) return;
    final engine = _engine;
    if (_running && engine != null && _pausedByExit) engine.resume();
    _pausedByExit = false;
    state = state._copy(exitConfirmOpen: false);
    if (_running && engine != null) {
      _syncEngine();
      _updateTimer();
    }
  }

  /// Onaylı çıkış: tur kapanır, hiçbir şey kaydedilmez.
  void confirmExit() {
    if (!state.exitConfirmOpen) return;
    _stopSpeaking();
    _generation++;
    _engine = null;
    state = state._copy(stage: RoundStage.exited, exitConfirmOpen: false);
  }

  /// Kayıt hatasından sonra aynı tur kimliğiyle yeniden yazar.
  Future<void> retrySave() async {
    if (state.stage != RoundStage.finished ||
        state.saveStatus != RoundSaveStatus.error) {
      return;
    }
    await _save();
  }

  /// Aynı ayarla yeni tur: yeni kimlik, soru seçimi yeniden yapılır. Bekleyen
  /// tur ayarı silinmez. Yalnız kaydedilmiş turdan sonra.
  Future<void> playAgain() async {
    if (state.stage != RoundStage.finished ||
        state.saveStatus != RoundSaveStatus.saved ||
        state.exitConfirmOpen) {
      return;
    }
    final generation = ++_generation;
    _stopSpeaking();
    _engine = null;
    state = RoundUiState(
      stage: RoundStage.loading,
      summary: _emptySummary,
      config: _config,
      timings: _timings,
    );
    await _load(generation);
  }

  /// "Soruyu sesli oku": soruyu (yeniden) okur. Yetenek yoksa bir şey
  /// yapmaz.
  void speakQuestion() {
    final question = state.question;
    if (!_readAloud || !_running || question == null) return;
    switch (state.phase) {
      case RoundPhase.reading:
      case RoundPhase.asking:
      case RoundPhase.feedback:
        _stopSpeaking();
        _speak(question);
      case RoundPhase.notStarted:
      case RoundPhase.countdown:
      case RoundPhase.paused:
      case RoundPhase.finished:
        return;
    }
  }

  // ---------------------------------------------------------------------
  // Motor olayları
  // ---------------------------------------------------------------------

  void _handle(List<RoundEvent> events) {
    final engine = _engine;
    if (events.isEmpty || engine == null) return;
    var next = state;
    Question? speak;
    var save = false;
    for (final event in events) {
      switch (event) {
        case CountdownStep(:final step):
          _play(step > 1 ? SoundEvent.countdownTick : SoundEvent.countdownLast);
          next = next._copy(countdownStep: step);
        case ReadingStarted(:final index, :final duration):
          _readingStart = _elapsed();
          _readingSuspendedBase = _suspendedTotal;
          _reading.value = 1;
          // Süre barı okuma evresinde de dolu durur (tuval): cevaba geçince
          // yerleşim zıplamaz.
          _resetTimer();
          next = next._copy(
            questionIndex: index,
            question: _questions[index],
            countdownStep: null,
            readingDuration: duration,
            chosenIndex: null,
            result: null,
            outcome: null,
          );
          if (_readAloud) speak = _questions[index];
        case AskingStarted(:final index):
          _currentReadingMs = _readingMs();
          _stopSpeaking();
          _resetTimer();
          next = next._copy(
            questionIndex: index,
            question: _questions[index],
            countdownStep: null,
            readingDuration: null,
            chosenIndex: null,
            result: null,
            outcome: null,
          );
        case AnswerResolved(:final index, :final outcome):
          _stopSpeaking();
          _record(index, outcome);
          final summary = engine.summary;
          _answerSounds(outcome);
          next = next._copy(
            chosenIndex: outcome.chosenIndex,
            result: outcome.result,
            outcome: outcome,
            streak: outcome.streakAfter,
            summary: summary,
            results: List.unmodifiable([
              for (final o in engine.outcomes) o.result,
            ]),
          );
        case BonusDropped(:final amount):
          // Önceki damla henüz inmediyse önce o sayıya girer.
          next = next._copy(
            shownBonus: next.shownBonus + next.pendingDrop,
            pendingDrop: amount,
          );
        case BarFilled():
          // "Doldu!" sesi puan barının anından gelir (onBarFilled).
          break;
        case BarOverflowed():
          _play(SoundEvent.barOverflowed);
        case RoundFinished(:final summary):
          _play(SoundEvent.roundEnd);
          _finished = _buildFinished(summary);
          next = next._copy(stage: RoundStage.finished, summary: summary);
          save = true;
        case RoundPaused():
        case RoundResumed():
          break;
      }
    }
    state = next._copy(phase: engine.state.phase, frozen: engine.isFrozen);
    final toSpeak = speak;
    if (toSpeak != null && engine.state.phase == RoundPhase.reading) {
      _speak(toSpeak);
    }
    if (save) unawaited(_save());
  }

  void _answerSounds(QuestionOutcome outcome) {
    switch (outcome.result) {
      case AnswerResult.correct:
        _play(SoundEvent.correct);
        final level = StreakRules.badgeLevel(outcome.streakAfter);
        if (level >= StreakRules.minBadge) _play(SoundEvent.streak(level));
      case AnswerResult.wrong:
        _play(SoundEvent.wrong);
      case AnswerResult.timeout:
        _play(SoundEvent.timeUp);
    }
  }

  void _play(SoundEvent event) {
    _audio.play(event);
    _haptic.trigger(event.haptic);
  }

  /// Motorun evresini ve donmasını duruma yansıtır.
  void _syncEngine() {
    final engine = _engine;
    if (engine == null) return;
    _syncSuspension();
    state = state._copy(phase: engine.state.phase, frozen: engine.isFrozen);
  }

  void _syncSuspension() {
    final engine = _engine;
    if (engine == null) return;
    final suspended =
        engine.isFrozen || engine.state.phase == RoundPhase.paused;
    final since = _suspendedSince;
    if (suspended && since == null) {
      _suspendedSince = _elapsed();
    } else if (!suspended && since != null) {
      _suspendedTotal += _elapsed() - since;
      _suspendedSince = null;
    }
  }

  /// Okuma evresinin süresi (askıya alma hariç); okuma yoksa 0.
  int _readingMs() {
    final start = _readingStart;
    if (start == null) return 0;
    _readingStart = null;
    final spent =
        _elapsed() - start - (_suspendedTotal - _readingSuspendedBase);
    return spent.isNegative ? 0 : spent.inMilliseconds;
  }

  void _record(int index, QuestionOutcome outcome) {
    final limitSeconds = _config!.timeMode.answerSeconds ?? 0;
    final question = _questions[index];
    _records.add(
      RoundAnswerRecord(
        index: index,
        questionId: outcome.questionId,
        choice: outcome.chosenIndex,
        correct: outcome.result == AnswerResult.correct,
        readingMs: _currentReadingMs,
        // Süre dolunca cevap süresi sınırın kendisidir.
        answerMs:
            outcome.answerMs ?? Duration(seconds: limitSeconds).inMilliseconds,
        // Sorunun ham puana katkısı (ceza düşülmüş); toplamı ham puandır.
        points: outcome.points - outcome.penalty,
        bonus: outcome.bonus,
        topicId: question.topicId,
        difficulty: question.difficulty,
      ),
    );
    _currentReadingMs = 0;
  }

  FinishedRound _buildFinished(RoundSummary summary) {
    final now = ref.read(clockProvider)();
    return FinishedRound.fromSummary(
      summary,
      _config!,
      _policy!,
      profileId: _profileId!,
      runId: state.runId!,
      packVersion: _packVersion(),
      startedAt: _startedAt ?? now,
      finishedAt: now,
      answers: _records,
    );
  }

  String _packVersion() {
    try {
      return switch (ref.read(contentPackStateProvider)) {
        ContentPackReady(:final manifest) => manifest.packVersion,
        ContentPackUnavailable() => '',
      };
    } on Object catch (error) {
      debugPrint('Paket sürümü okunamadı (${error.runtimeType})');
      return '';
    }
  }

  // ---------------------------------------------------------------------
  // Süre barı
  // ---------------------------------------------------------------------

  void _resetTimer() {
    _timer.value = RoundTimerReading(
      fraction: 1,
      secondsLeft: _config?.timeMode.answerSeconds ?? 0,
    );
  }

  /// Süre barını (cevap evresi) ve okuma hapını (okuma evresi) motorun
  /// evre süresinden ([RoundEngine.phaseTimer]) günceller. Ara verilmişken
  /// ve donmuşken okuma durur; değerler kalan süreyi gösterir.
  void _updateTimer() {
    final engine = _engine;
    if (engine == null) return;
    final timer = engine.phaseTimer;
    if (timer == null || timer.total <= Duration.zero) return;
    final fraction =
        timer.remaining.inMicroseconds / timer.total.inMicroseconds;
    switch (engine.state.phase) {
      case RoundPhase.reading:
        _reading.value = fraction;
      case RoundPhase.asking:
        if (_config?.timeMode.answerSeconds == null) return;
        const msPerSecond = Duration.millisecondsPerSecond;
        _timer.value = RoundTimerReading(
          fraction: fraction,
          secondsLeft:
              (timer.remaining.inMilliseconds + msPerSecond - 1) ~/ msPerSecond,
        );
      case RoundPhase.notStarted:
      case RoundPhase.countdown:
      case RoundPhase.feedback:
      case RoundPhase.paused:
      case RoundPhase.finished:
        return;
    }
  }

  // ---------------------------------------------------------------------
  // Sesli okuma
  // ---------------------------------------------------------------------

  String _speechText(Question question) =>
      [question.text, ...question.choices].join('\n');

  void _speak(Question question) {
    final engine = _engine;
    if (!_readAloud || engine == null) return;
    // Süren bir okuma varsa önce durur: iki okuma üst üste binmez.
    _stopSpeaking();
    final generation = ++_speakGeneration;
    _speaking = true;
    // Okuma sürerken okuma evresi en uzun okuma süresine uzar; hap da
    // uzayan süreyi gösterir.
    engine.readAloudStarted();
    _updateTimer();
    final Future<void> spoken;
    try {
      spoken = _reader.speak(
        _speechText(question),
        locale: readAloudLocaleTr,
        maxDuration: _readingPolicy.maxDuration,
      );
    } on Object catch (error) {
      debugPrint('Sesli okuma başlamadı (${error.runtimeType})');
      _speaking = false;
      _handle(engine.readAloudFinished());
      return;
    }
    unawaited(
      spoken.then(
        (_) => _onSpoken(generation),
        onError: (Object error) {
          debugPrint('Sesli okuma kesildi (${error.runtimeType})');
          _onSpoken(generation);
        },
      ),
    );
  }

  void _onSpoken(int generation) {
    if (generation != _speakGeneration) return;
    _speaking = false;
    final engine = _engine;
    if (engine == null || !_running) return;
    _handle(engine.readAloudFinished());
  }

  void _stopSpeaking() {
    if (!_speaking) return;
    _speaking = false;
    _speakGeneration++;
    unawaited(
      _reader.stop().catchError((Object error) {
        debugPrint('Sesli okuma durdurulamadı (${error.runtimeType})');
      }),
    );
  }

  // ---------------------------------------------------------------------
  // Kayıt
  // ---------------------------------------------------------------------

  Future<void> _save() async {
    final round = _finished;
    if (round == null) return;
    if (state.saveStatus == RoundSaveStatus.saving ||
        state.saveStatus == RoundSaveStatus.saved) {
      return;
    }
    final generation = _generation;
    final rounds = ref.read(roundRepositoryProvider);
    // Kap, ekran kayıt sürerken kapansa da günlük ilerlemeyi yenilemek için
    // önceden alınır (atılan sağlayıcının `ref`'i kullanılamaz).
    final container = ref.container;
    state = state._copy(saveStatus: RoundSaveStatus.saving);
    try {
      await rounds.saveFinished(round);
    } on Object catch (error) {
      debugPrint('Tur kaydedilemedi (${error.runtimeType})');
      if (generation == _generation && ref.mounted) {
        state = state._copy(saveStatus: RoundSaveStatus.error);
      }
      return;
    }
    // Kayıt yazıldı: ekran açık olsun olmasın rozetler verilir ve kayda bağlı
    // veriler yenilenir. "Kaydedildi" rozetlerden sonra yazılır: sonuç ekranı
    // yeni rozeti görür.
    await _awardBadges(container, round);
    try {
      invalidateRoundData(container);
    } on Object catch (error) {
      // Kap da atıldıysa (uygulama kapanıyor) yenilenecek ekran yoktur.
      debugPrint('Tur verileri yenilenemedi (${error.runtimeType})');
    }
    if (generation != _generation || !ref.mounted) return;
    state = state._copy(saveStatus: RoundSaveStatus.saved);
  }

  /// Rozet hatası turun kaydını bozmaz. Eksik kalan değerlendirme (konu ağacı
  /// ya da rozet deposu hatası) geri tarama istenerek işaretlenir: rozetler
  /// sonraki açılışta, kazandıran turun tarihiyle verilir.
  Future<void> _awardBadges(
    ProviderContainer container,
    FinishedRound round,
  ) async {
    TopicCatalog? catalog;
    var incomplete = false;
    try {
      // Depodan doğrudan: sağlayıcının yeniden denemeleri "kaydedildi"yi
      // geciktirmesin.
      catalog = await container.read(contentRepositoryProvider).topicCatalog();
    } on Object catch (error) {
      // Konu ağacı olmadan yalnız Konu Ustası değerlendirilemez.
      debugPrint('Konu ağacı okunamadı (${error.runtimeType})');
      incomplete = true;
    }
    try {
      await BadgeAwarder(
        stats: container.read(roundStatsRepositoryProvider),
        badges: container.read(badgeRepositoryProvider),
      ).awardAfter(
        round,
        groupOf: (topicId) => catalog?.topicById(topicId)?.groupId,
      );
    } on Object catch (error) {
      debugPrint('Rozetler değerlendirilemedi (${error.runtimeType})');
      incomplete = true;
    }
    if (!incomplete) return;
    try {
      await container.read(badgeRepositoryProvider).markHistoryIncomplete();
    } on Object catch (error) {
      debugPrint('Geri tarama istenemedi (${error.runtimeType})');
    }
  }
}
