/// Yarışma motoru: geri sayım, okuma evresi, cevap süresi, geri bildirim,
/// puanlama v2, seri, bar olayları, ara verme ve donma.
///
/// Saf durum makinesidir: zamanlayıcı ve akış yoktur, cihaz saati okunmaz.
/// Zaman yalnız enjekte edilen [MonotonicElapsed] ile okunur; arayüz motoru
/// [RoundEngine.tick] ile sürer (ör. tek bir `Ticker`). Her çağrı ürettiği
/// olayları sırayla döndürür.
///
/// Zaman kuralları (K2):
/// - Cevap `0 ≤ t ≤ L` aralığında kabul edilir (`t == L` oyuncu lehine).
/// - `t > L` iken motor önce süre dolmasını işler, ardından dokunuşu
///   reddeder. Cevap evresinde [tick] yalnız `t > L` iken süreyi doldurur;
///   öteki evreler `şimdi ≥ sınır` olunca geçer.
/// - Cevap evresi dışındaki dokunuşlar yok sayılır; bir soruda yalnız ilk
///   cevap geçerlidir.
/// - [tick] çağrı başına en çok bir zamanlı geçiş yapar; yeni evre geçişin
///   yapıldığı andan sayılır.
///
/// Ara verme (K3, karar 13): [pause]/[resume] "Devam Et" katmanlı ve
/// işaretlidir ([RoundSummary.wasPaused]); [freeze]/[unfreeze] (`inactive`)
/// işaretsiz ve katmansızdır. İkisi de evre zamanlayıcılarını dondurur;
/// askıya alma ilk başladığı andan (donmuşken ara verilirse donma anından)
/// sayılır ve devamda kalan süreden sürülür.
///
/// Ekran okuyucu yardımı (A6, [RoundAssist]): okuma evresi her yaşta açılır
/// ve süresizdir, "Hazırım" cevap süresini başlatır, geri bildirim
/// kendiliğinden geçmez ve [RoundEngine.advance] ile ilerlenir. Cevap modu,
/// puan formülü ve `reading_ms` değişmez.
library;

import '../content/question.dart';
import '../scoring/scoring_policy.dart';
import '../time/monotonic.dart';
import 'reading_time_policy.dart';
import 'round_assist.dart';
import 'round_config.dart';
import 'round_event.dart';
import 'round_scorer.dart';
import 'round_state.dart';
import 'round_summary.dart';
import 'round_timings.dart';

/// Bir turun motoru. Her tur için yeni bir örnek kurulur.
final class RoundEngine {
  /// Motor. [questions] boş olamaz; sorular verilen sırayla sorulur ve bar
  /// kapasitesi `questions.length × 100`'dür.
  ///
  /// Okuma evresi şu üç koşuldan biri doğruysa her soruda (süresiz modda da)
  /// açılır:
  /// 1. ekran okuyucu yardımı açık (`assist.screenReader`, her yaşta);
  /// 2. yaş kuralı (`config.agePreset.hasReadingPhase`, 10 yaş ve altı);
  /// 3. otomatik sesli okuma etkin ([readAloudEnabled]).
  RoundEngine({
    required this.config,
    required List<Question> questions,
    required this.policy,
    required this._elapsed,
    this.timings = const RoundTimings(),
    this.readingPolicy = const ReadingTimePolicy(),
    this.readAloudEnabled = false,
    this.assist = RoundAssist.none,
  }) : questions = List.unmodifiable(questions),
       _scorer = RoundScorer(
         policy: policy,
         mode: config.timeMode,
         penalty: config.penalty,
       ) {
    if (questions.isEmpty) {
      throw ArgumentError.value(questions, 'questions', 'boş olamaz');
    }
  }

  /// Turun ayarı.
  final RoundConfig config;

  /// Sorulacak sorular (sırayla).
  final List<Question> questions;

  /// Puanlama politikası.
  final ScoringPolicy policy;

  /// Geri sayım ve geri bildirim süreleri.
  final RoundTimings timings;

  /// Okuma süresi politikası.
  final ReadingTimePolicy readingPolicy;

  /// Otomatik sesli okuma **etkin** mi: kullanıcı tercihi açık ve okuyucu
  /// kullanılabilir (`ReadAloudPolicy`). Yalnız 11 yaş ve üstünde okuma
  /// evresini açar; 10 yaş ve altında evre yaş kuralıyla zaten açıktır ve
  /// tercihten bağımsızdır. Elle okuma düğmesi bu bayrağa bağlı değildir.
  /// Ekran okuyucu yardımında otomatik okuma çağıran taraftan kapalı
  /// verilmelidir.
  final bool readAloudEnabled;

  /// Tur boyunca sabit erişilebilirlik yardımı.
  final RoundAssist assist;

  final MonotonicElapsed _elapsed;

  /// Puanlama çekirdeği (sınıflandırma, puan, ceza, seri, özet). Dal 2
  /// sunucusu aynı çekirdeği [RoundScorer.replay] ile kullanır.
  final RoundScorer _scorer;

  RoundPhase _phase = RoundPhase.notStarted;
  int _index = 0;
  int _countdown = 0;

  /// Geçerli evrenin (askıya alma kadar kaydırılmış) başlangıcı.
  Duration _phaseStart = Duration.zero;

  /// Geçerli evrenin sınırı; süresiz cevap evresinde ve başlamadan/bittikten
  /// sonra `null`.
  Duration? _deadline;

  /// Ara verilmeden önceki evre.
  RoundPhase? _pausedFrom;
  bool _frozen = false;

  /// Askıya almanın (donma ya da ara verme) başladığı an.
  Duration? _suspendedAt;
  bool _wasPaused = false;

  bool _barFilled = false;
  bool _barOverflowed = false;

  /// Okuma evresi açık mı (bkz. kurucudaki üç koşul).
  bool get hasReadingPhase =>
      assist.screenReader ||
      config.agePreset.hasReadingPhase ||
      readAloudEnabled;

  /// Okuma ve geri bildirim evreleri süresiz mi (ekran okuyucu yardımı).
  bool get _phasesUntimed => assist.screenReader;

  /// Anlık durum.
  RoundState get state =>
      RoundState(phase: _phase, questionIndex: _index, streak: _scorer.streak);

  /// Donmuş mu ([freeze] çağrıldı, [unfreeze] henüz çağrılmadı).
  bool get isFrozen => _frozen;

  /// Bir sonraki zamanlı geçişin anı (monotonik). Cevap evresinde
  /// `cevap başı + L`; bu anda süre henüz dolmamıştır, ondan sonraki ilk
  /// tick doldurur. Süresiz cevap evresinde, ekran okuyucu yardımında okuma
  /// ve geri bildirim evrelerinde, ara verilmişken, donmuşken, başlamadan
  /// önce ve tur bitince `null`.
  Duration? get nextDeadline {
    if (_frozen || _phase == RoundPhase.paused) return null;
    return _deadline;
  }

  /// Geçerli evrenin süre okuması: evrenin toplam süresi ve kalan süresi.
  /// Sınırı olmayan evrede (süresiz cevap, başlamadan önce, tur bitince)
  /// `null`.
  ///
  /// Ara verilmiş ya da donmuşken kalan süre askıya alındığı anda durur;
  /// devamda kalan süreden sürer. Okuma evresinde sesli okuma başlayınca
  /// toplam en uzun okuma süresine uzar ([readAloudStarted]). Arayüz okuma
  /// hapını ve süre barını buradan besler (kendi saatini tutmaz).
  ({Duration total, Duration remaining})? get phaseTimer {
    final deadline = _deadline;
    if (deadline == null) return null;
    final now = _suspendedAt ?? _elapsed();
    final total = deadline - _phaseStart;
    var remaining = deadline - now;
    if (remaining.isNegative) remaining = Duration.zero;
    if (remaining > total) remaining = total;
    return (total: total, remaining: remaining);
  }

  /// Sonuçlanan soruların sonuçları (sırayla).
  List<QuestionOutcome> get outcomes => _scorer.outcomes;

  /// Canlı özet (tur sürerken de güncel).
  RoundSummary get summary =>
      _scorer.summary(questionCount: questions.length, wasPaused: _wasPaused);

  Question get _question => questions[_index];

  bool get _isLast => _index == questions.length - 1;

  /// Turu başlatır (geri sayım). Yalnız ilk çağrı etkilidir.
  List<RoundEvent> start() {
    if (_phase != RoundPhase.notStarted) return const [];
    final now = _elapsed();
    if (timings.countdownSteps <= 0) return _beginQuestion(now);
    _phase = RoundPhase.countdown;
    _countdown = timings.countdownSteps;
    _phaseStart = now;
    _deadline = now + timings.countdownStep;
    return [CountdownStep(_countdown)];
  }

  /// Saati okur ve sınırı geçilmişse en çok bir zamanlı geçiş yapar.
  List<RoundEvent> tick() {
    if (_frozen) return const [];
    final now = _elapsed();
    switch (_phase) {
      case RoundPhase.countdown:
        if (now < _deadline!) return const [];
        if (_countdown > 1) {
          _countdown--;
          _phaseStart = now;
          _deadline = now + timings.countdownStep;
          return [CountdownStep(_countdown)];
        }
        return _beginQuestion(now);
      case RoundPhase.reading:
        final deadline = _deadline;
        if (deadline == null || now < deadline) return const [];
        return _beginAsking(now);
      case RoundPhase.asking:
        final deadline = _deadline;
        if (deadline == null || now <= deadline) return const [];
        return _resolve(now);
      case RoundPhase.feedback:
        final deadline = _deadline;
        if (deadline == null || now < deadline) return const [];
        return _leaveFeedback(now);
      case RoundPhase.notStarted:
      case RoundPhase.paused:
      case RoundPhase.finished:
        return const [];
    }
  }

  /// [choice] şıkkına dokunuş. Cevap evresi dışında yok sayılır. Süre
  /// geçmişse (`t > L`) önce süre dolması işlenir ve dokunuş reddedilir.
  List<RoundEvent> answer(int choice) {
    if (_phase != RoundPhase.asking || _frozen) return const [];
    final now = _elapsed();
    // Süre sınırı puanlayıcının kuralıdır (yeniden oynatmayla aynı tam ms).
    final answerMs = (now - _phaseStart).inMilliseconds;
    if (!_scorer.accepts(answerMs)) return _resolve(now);
    RangeError.checkValidIndex(choice, _question.choices, 'choice');
    return _resolve(now, choice: choice, answerMs: answerMs);
  }

  /// "Hazırım": okuma evresini erken bitirir. Okuma dışında yok sayılır.
  List<RoundEvent> ready() => _endReading();

  /// Sesli okuma başladı: okuma evresinin otomatik bitişi en uzun okuma
  /// süresine ([ReadingTimePolicy.maxMs]) uzar. Okuma dışında yok sayılır;
  /// süresiz okumada (ekran okuyucu yardımı) uzatılacak sınır yoktur.
  List<RoundEvent> readAloudStarted() {
    if (_phase != RoundPhase.reading || _frozen) return const [];
    final deadline = _deadline;
    if (deadline == null) return const [];
    final longest = _phaseStart + readingPolicy.maxDuration;
    if (longest > deadline) _deadline = longest;
    return const [];
  }

  /// Sesli okuma bitti: cevap evresine geçilir. Okuma dışında yok sayılır.
  /// Ekran okuyucu yardımında yok sayılır: cevap süresini yalnız "Hazırım"
  /// başlatır.
  List<RoundEvent> readAloudFinished() {
    if (assist.screenReader) return const [];
    return _endReading();
  }

  /// "Sonraki soru": geri bildirim evresini bitirip sonraki soruya (son
  /// soruysa tur sonuna) geçer. Yalnız geri bildirim evresinde etkilidir:
  /// cevap verilmeden (okuma, cevap evresi), ara verilmişken, donmuşken ve
  /// ilk çağrıdan sonraki hızlı ikinci çağrıda yok sayılır; soru atlanmaz.
  /// Ekran okuyucu yardımında geri bildirim kendiliğinden geçmediği için
  /// ilerlemenin tek yoludur.
  List<RoundEvent> advance() {
    if (_phase != RoundPhase.feedback || _frozen) return const [];
    return _leaveFeedback(_elapsed());
  }

  /// Ara verir ("Devam Et" katmanı, işaretli). Tur başlamadıysa, bittiyse ya
  /// da zaten ara verilmişse yok sayılır.
  List<RoundEvent> pause() {
    if (!_isRunningPhase(_phase)) return const [];
    _suspend();
    _pausedFrom = _phase;
    _phase = RoundPhase.paused;
    _wasPaused = true;
    return const [RoundPaused()];
  }

  /// "Devam Et": ara vermeden önceki evreye döner; donma da yoksa
  /// zamanlayıcılar kalan süreden sürer.
  List<RoundEvent> resume() {
    if (_phase != RoundPhase.paused) return const [];
    _phase = _pausedFrom!;
    _pausedFrom = null;
    if (!_frozen) _release();
    return const [RoundResumed()];
  }

  /// Sessiz donma (`inactive`): zamanlayıcılar durur, evre ve işaret
  /// değişmez. Ara verilmişken, başlamadan önce ve tur bitince yok sayılır.
  List<RoundEvent> freeze() {
    if (_frozen || !_isRunningPhase(_phase)) return const [];
    _suspend();
    _frozen = true;
    return const [];
  }

  /// Donmayı kaldırır. Ara verilmemişse zamanlayıcılar kalan süreden
  /// sessizce sürer; ara verilmişse tur "Devam Et"i bekler.
  List<RoundEvent> unfreeze() {
    if (!_frozen) return const [];
    _frozen = false;
    if (_phase != RoundPhase.paused) _release();
    return const [];
  }

  static bool _isRunningPhase(RoundPhase phase) => switch (phase) {
    RoundPhase.countdown ||
    RoundPhase.reading ||
    RoundPhase.asking ||
    RoundPhase.feedback => true,
    RoundPhase.notStarted || RoundPhase.paused || RoundPhase.finished => false,
  };

  void _suspend() {
    _suspendedAt ??= _elapsed();
  }

  void _release() {
    final since = _suspendedAt;
    if (since == null) return;
    _suspendedAt = null;
    final shift = _elapsed() - since;
    _phaseStart += shift;
    final deadline = _deadline;
    if (deadline != null) _deadline = deadline + shift;
  }

  List<RoundEvent> _endReading() {
    if (_phase != RoundPhase.reading || _frozen) return const [];
    return _beginAsking(_elapsed());
  }

  /// Geri bildirimden sonraki soruya ya da tur sonuna geçer.
  List<RoundEvent> _leaveFeedback(Duration now) {
    if (_isLast) return _finish();
    _index++;
    return _beginQuestion(now);
  }

  List<RoundEvent> _beginQuestion(Duration now) {
    if (!hasReadingPhase) return _beginAsking(now);
    // Olaydaki süre formül süresidir (bilgi); süresiz okumada son tarih yok.
    final duration = readingPolicy.durationFor(_question);
    _phase = RoundPhase.reading;
    _phaseStart = now;
    _deadline = _phasesUntimed ? null : now + duration;
    return [ReadingStarted(_index, duration)];
  }

  List<RoundEvent> _beginAsking(Duration now) {
    final seconds = config.timeMode.answerSeconds;
    _phase = RoundPhase.asking;
    _phaseStart = now;
    _deadline = seconds == null ? null : now + Duration(seconds: seconds);
    return [AskingStarted(_index)];
  }

  /// Soruyu sonuçlandırır. [choice] `null` ise süre doldu.
  List<RoundEvent> _resolve(Duration now, {int? choice, int? answerMs}) {
    final outcome = _scorer.score(
      AnswerInput.forQuestion(
        _question,
        chosenIndex: choice,
        answerMs: choice == null ? null : answerMs,
      ),
    );
    _phase = RoundPhase.feedback;
    _phaseStart = now;
    _deadline = _phasesUntimed ? null : now + timings.feedbackHold;

    final events = <RoundEvent>[AnswerResolved(_index, outcome)];
    if (outcome.bonus > 0) events.add(BonusDropped(outcome.bonus));
    final current = summary;
    if (!_barFilled && current.totalScore >= current.barCapacity) {
      _barFilled = true;
      events.add(const BarFilled());
    }
    if (!_barOverflowed && current.totalScore > current.barCapacity) {
      _barOverflowed = true;
      events.add(const BarOverflowed());
    }
    return events;
  }

  List<RoundEvent> _finish() {
    _phase = RoundPhase.finished;
    _deadline = null;
    return [RoundFinished(summary)];
  }
}
