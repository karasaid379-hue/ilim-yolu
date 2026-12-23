import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart';

/// Hareket süreleri ve eğrileri (bütün temalarda ortak).
@immutable
class IyMotion extends ThemeExtension<IyMotion> {
  /// Hareket tokenları.
  const IyMotion({
    this.micro = const Duration(milliseconds: 150),
    this.feedbackIn = const Duration(milliseconds: 250),
    this.pop = const Duration(milliseconds: 500),
    this.flash = const Duration(milliseconds: 900),
    this.feedbackHold = const Duration(milliseconds: 1300),
    this.countdownStep = const Duration(milliseconds: 1000),
    this.readingMin = const Duration(
      milliseconds: ReadingTimePolicy.defaultMinMs,
    ),
    this.readingMax = const Duration(
      milliseconds: ReadingTimePolicy.defaultMaxMs,
    ),
    this.pointsRise = const Duration(milliseconds: 1100),
    this.pointsRiseModern = const Duration(milliseconds: 1000),
    this.countUp = const Duration(milliseconds: 1200),
    this.transfer = const Duration(milliseconds: 1400),
    this.streakPop = const Duration(milliseconds: 450),
    this.streakFade = const Duration(milliseconds: 250),
    this.bonusDropFall = const Duration(milliseconds: 700),
    this.bonusDropSplash = const Duration(milliseconds: 300),
    this.overflowPulse = const Duration(milliseconds: 2400),
    this.scoreFill = const Duration(milliseconds: 700),
    this.starBurst = const Duration(milliseconds: 600),
    this.starPop = const Duration(milliseconds: 420),
    this.fullSweep = const Duration(milliseconds: 700),
    this.overflowShift = const Duration(milliseconds: 1200),
    this.leadFade = const Duration(milliseconds: 250),
    this.overflowSpill = const Duration(milliseconds: 900),
    this.pressSlide = const Duration(milliseconds: 80),
    this.switchSlide = const Duration(milliseconds: 200),
    this.countdownStarSpin = const Duration(milliseconds: 6000),
    this.assistantPulse = const Duration(milliseconds: 900),
    this.mascotCycle = const Duration(milliseconds: 15600),
    this.startBreathOyun = const Duration(milliseconds: 2400),
    this.startBreathCam = const Duration(milliseconds: 4800),
    this.startBreathModern = const Duration(milliseconds: 4000),
    this.easeStandard = const Cubic(0.2, 0.8, 0.2, 1.0),
    this.easeSpring = const Cubic(0.2, 0.9, 0.3, 1.2),
    this.easeDrop = const Cubic(0.55, 0.0, 1.0, 0.45),
    this.easeFill = const Cubic(0.16, 1.0, 0.3, 1.0),
    this.easeOverflow = const Cubic(0.37, 0.0, 0.63, 1.0),
  });

  /// Süreler. Puan barı (v4, kullanıcı kararı 2026-12-14): `scoreFill`
  /// katmanların genişleme geçişi, `overflowShift` taşmada renk cephesinin
  /// kayması, `overflowPulse` taşma nefesi, `starPop` eşik işaretinin bir
  /// kerelik büyüyüp dönmesi, `starBurst` eşik halkası, `leadFade` ön kenar
  /// ışığının dinlenmeye inmesi, `overflowSpill` taşmada her ek puanda barın
  /// sağ ucundan saçılan yıldız parıltısı; `fullSweep` "Doldu!" ışık süpürmesi (tuval
  /// `shine .7s`).
  ///
  /// Bileşen süreleri: `pressSlide` basınca 3B yüzün kayması ve cam düğmenin
  /// küçülmesi (tuval `.08s`), `switchSlide` anahtar düğmesinin kayması
  /// (`.2s`), `countdownStarSpin` Oyun geri sayımındaki yıldızın bir turu,
  /// `assistantPulse` dinleme dalgasının devri, `mascotCycle` maskot Nur'un
  /// sallanma ve alev devrinin ortak katı (2,6 sn ve 1,2 sn'nin 15,6 sn'si),
  /// `startBreath*` büyük başlat düğmesinin nefes devri (temaya göre).
  ///
  /// Tur (A4): `readingMin` ve `readingMax` okuma evresinin alt ve üst sınırı
  /// (karar 1; süre `ReadingTimePolicy` ile soru uzunluğundan hesaplanır),
  /// `pointsRise` doğru cevaptaki "+puan" yükselmesi (Cam ve Oyun tuval
  /// `rise 1.1s`), `pointsRiseModern` Modern'deki karşılığı (`rise 1s`).
  final Duration micro,
      feedbackIn,
      pop,
      flash,
      feedbackHold,
      countdownStep,
      readingMin,
      readingMax,
      pointsRise,
      pointsRiseModern,
      countUp,
      transfer,
      streakPop,
      streakFade,
      bonusDropFall,
      bonusDropSplash,
      overflowPulse,
      scoreFill,
      starBurst,
      starPop,
      fullSweep,
      overflowShift,
      leadFade,
      overflowSpill,
      pressSlide,
      switchSlide,
      countdownStarSpin,
      assistantPulse,
      mascotCycle,
      startBreathOyun,
      startBreathCam,
      startBreathModern;

  /// Standart, yaylı ve damla eğrileri; puan barı dolgusu (`easeFill`) ve
  /// taşma renk cephesi (`easeOverflow`).
  final Cubic easeStandard, easeSpring, easeDrop, easeFill, easeOverflow;

  @override
  IyMotion copyWith({
    Duration? micro,
    Duration? feedbackIn,
    Duration? pop,
    Duration? flash,
    Duration? feedbackHold,
    Duration? countdownStep,
    Duration? readingMin,
    Duration? readingMax,
    Duration? pointsRise,
    Duration? pointsRiseModern,
    Duration? countUp,
    Duration? transfer,
    Duration? streakPop,
    Duration? streakFade,
    Duration? bonusDropFall,
    Duration? bonusDropSplash,
    Duration? overflowPulse,
    Duration? scoreFill,
    Duration? starBurst,
    Duration? starPop,
    Duration? fullSweep,
    Duration? overflowShift,
    Duration? leadFade,
    Duration? overflowSpill,
    Duration? pressSlide,
    Duration? switchSlide,
    Duration? countdownStarSpin,
    Duration? assistantPulse,
    Duration? mascotCycle,
    Duration? startBreathOyun,
    Duration? startBreathCam,
    Duration? startBreathModern,
    Cubic? easeStandard,
    Cubic? easeSpring,
    Cubic? easeDrop,
    Cubic? easeFill,
    Cubic? easeOverflow,
  }) => IyMotion(
    micro: micro ?? this.micro,
    feedbackIn: feedbackIn ?? this.feedbackIn,
    pop: pop ?? this.pop,
    flash: flash ?? this.flash,
    feedbackHold: feedbackHold ?? this.feedbackHold,
    countdownStep: countdownStep ?? this.countdownStep,
    readingMin: readingMin ?? this.readingMin,
    readingMax: readingMax ?? this.readingMax,
    pointsRise: pointsRise ?? this.pointsRise,
    pointsRiseModern: pointsRiseModern ?? this.pointsRiseModern,
    countUp: countUp ?? this.countUp,
    transfer: transfer ?? this.transfer,
    streakPop: streakPop ?? this.streakPop,
    streakFade: streakFade ?? this.streakFade,
    bonusDropFall: bonusDropFall ?? this.bonusDropFall,
    bonusDropSplash: bonusDropSplash ?? this.bonusDropSplash,
    overflowPulse: overflowPulse ?? this.overflowPulse,
    scoreFill: scoreFill ?? this.scoreFill,
    starBurst: starBurst ?? this.starBurst,
    starPop: starPop ?? this.starPop,
    fullSweep: fullSweep ?? this.fullSweep,
    overflowShift: overflowShift ?? this.overflowShift,
    leadFade: leadFade ?? this.leadFade,
    overflowSpill: overflowSpill ?? this.overflowSpill,
    pressSlide: pressSlide ?? this.pressSlide,
    switchSlide: switchSlide ?? this.switchSlide,
    countdownStarSpin: countdownStarSpin ?? this.countdownStarSpin,
    assistantPulse: assistantPulse ?? this.assistantPulse,
    mascotCycle: mascotCycle ?? this.mascotCycle,
    startBreathOyun: startBreathOyun ?? this.startBreathOyun,
    startBreathCam: startBreathCam ?? this.startBreathCam,
    startBreathModern: startBreathModern ?? this.startBreathModern,
    easeStandard: easeStandard ?? this.easeStandard,
    easeSpring: easeSpring ?? this.easeSpring,
    easeDrop: easeDrop ?? this.easeDrop,
    easeFill: easeFill ?? this.easeFill,
    easeOverflow: easeOverflow ?? this.easeOverflow,
  );

  /// Hareket tokenları temalar arasında sabit olduğundan geçiş anlıktır.
  @override
  IyMotion lerp(IyMotion? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Puan çubuğu ve rozet sabitleri (`shared.score`).
abstract final class IyScoreTokens {
  /// Soru başına çubuk kapasitesi.
  static const int barCapacityPerQuestion = scoreBarCapacityPerQuestion;

  /// Nur yıldızı eşikleri (kapasite oranı).
  static const List<double> starThresholds = scoreStarThresholds;

  /// Seri rozetleri.
  static const List<String> streakBadges = ['x2', 'x3', 'x4', 'x5', 'x6'];

  /// "/ en yüksek" ve yüzde gösterilmez.
  static const bool showMaxScore = false;
  static const bool showPercent = false;

  /// Toplam kapasiteye eşitken çubuk doludur.
  static const bool fullAtCapacity = true;

  /// Taşma, aynı çubuğun sağ uçtan sola orantılı renk dönüşümüdür (ikinci
  /// dolgu katmanı değil).
  static const String overflowLayer = 'same-bar-color-shift';

  /// Soru dilimi işaretleri çizilir.
  static const bool segmentTicks = true;

  /// Eşik simgesi (sekiz kollu yıldız; kullanıcı kararı 2026-12-14).
  static const String thresholdIcon = 'sekiz-kollu-yildiz';

  /// Taşma parıltısı (kullanıcı kararı 2026-12-14): bar dolduktan sonra her
  /// ek puanda barın sağ ucundan saçılan yıldız sayısı, uçuş mesafesi (dp)
  /// ve yıldız çapı (dp). Taşma sürerken uçta bir yıldız nefesle parlar.
  static const int overflowSpillCount = 5;

  /// Yıldızların uçtan uzaklaşma mesafesi (dp).
  static const double overflowSpillDistance = 16;

  /// Saçılan yıldızın çapı (dp); uçta duran yıldız bunun 1,4 katıdır.
  static const double overflowSpillSize = 7;
}
