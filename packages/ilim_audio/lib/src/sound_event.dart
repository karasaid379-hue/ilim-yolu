/// Arayüz ses olayları (docs/07-ses-tasarimi.md "Olay tablosu").
library;

/// Titreşim düzeyi.
enum HapticKind {
  /// Titreşim yok.
  none,

  /// Hafif.
  light,

  /// Orta.
  medium,
}

/// Arka plan sesi kipi.
enum BackgroundMode {
  /// Kapalı (varsayılan).
  off,

  /// Doğa: rüzgâr, su, kuş.
  nature,

  /// Yumuşak ton (ambiyans pad).
  softTone,
}

/// Tur içindeki ses olayı. Süre, göreli düzey ve titreşim docs/07 olay
/// tablosundandır; tablo değişirse bu değerler de değişir. Olayın hangi ayara
/// bağlı olduğu `SoundEvent.category` eşlemesindedir.
enum SoundEvent {
  /// Başlat: yükselen iki nota.
  start(maxMs: 600, gainDb: 0, haptic: HapticKind.light),

  /// Geri sayım 3 ve 2: kısa tık.
  countdownTick(maxMs: 120, gainDb: -6),

  /// Geri sayım 1: parlak tık.
  countdownLast(maxMs: 150, gainDb: -4),

  /// Doğru: yukarı giden çan.
  correct(maxMs: 400, gainDb: -2, haptic: HapticKind.light),

  /// Yanlış: alçak, yumuşak "bonk" (cezalandırmayan).
  wrong(maxMs: 350, gainDb: -6),

  /// Süre doldu: nötr kısa ton.
  timeUp(maxMs: 300, gainDb: -6),

  /// Seri x2: seriye bağlandı (iki nota kayarak birleşir).
  streakX2(
    maxMs: _streakMs,
    gainDb: _streakDb,
    pitchSteps: 0,
    afterFeedbackMs: _streakAfterMs,
  ),

  /// Seri x3: üst üste doğru, yükselen üç nota (hafif titreşim).
  streakX3(
    maxMs: _streakMs,
    gainDb: _streakDb,
    haptic: HapticKind.light,
    pitchSteps: 1,
    afterFeedbackMs: _streakAfterMs,
  ),

  /// Seri x4.
  streakX4(
    maxMs: _streakMs,
    gainDb: _streakDb,
    pitchSteps: 2,
    afterFeedbackMs: _streakAfterMs,
  ),

  /// Seri x5.
  streakX5(
    maxMs: _streakMs,
    gainDb: _streakDb,
    pitchSteps: 3,
    afterFeedbackMs: _streakAfterMs,
  ),

  /// Seri x6: en parlak (hafif titreşim).
  streakX6(
    maxMs: _streakMs,
    gainDb: _streakDb,
    haptic: HapticKind.light,
    pitchSteps: 4,
    afterFeedbackMs: _streakAfterMs,
  ),

  /// Bonus damlası bara indi: yumuşak "plink".
  bonusDropLanded(maxMs: 250, gainDb: -8, afterFeedbackMs: 680),

  /// Bar doldu (tur içinde bir kez).
  barFilled(
    maxMs: 600,
    gainDb: -4,
    haptic: HapticKind.medium,
    afterFeedbackMs: 680,
  ),

  /// Bar taştı (tur içinde bir kez).
  barOverflowed(
    maxMs: 800,
    gainDb: -4,
    haptic: HapticKind.medium,
    afterFeedbackMs: 680,
  ),

  /// Yıldız yandı: ışıltı.
  starLit(maxMs: 700, gainDb: -5, afterFeedbackMs: 680),

  /// Tur sonu: kısa tebrik cıngılı.
  roundEnd(maxMs: 1500, gainDb: 0, haptic: HapticKind.medium),

  /// Düğme dokunuşu: tok, çok hafif dokunuş.
  buttonTap(maxMs: 80, gainDb: -18),

  /// Şık seçme: tok, çok hafif dokunuş. Sonuç sesi duyulacaksa susar.
  answerSelect(maxMs: 100, gainDb: -16),

  /// Rozet kazanma: özel başarı sesi.
  badgeEarned(maxMs: 1000, gainDb: -2, haptic: HapticKind.medium);

  const SoundEvent({
    required this.maxMs,
    required this.gainDb,
    this.haptic = HapticKind.none,
    this.pitchSteps = 0,
    this.afterFeedbackMs = 0,
  });

  /// Seri seviyesinin olayı ([level] 2…6).
  factory SoundEvent.streak(int level) {
    if (level < _minStreakLevel || level > _maxStreakLevel) {
      throw ArgumentError.value(
        level,
        'level',
        'seri sesi yalnız x$_minStreakLevel…x$_maxStreakLevel',
      );
    }
    return _streakLadder[level - _minStreakLevel];
  }

  static const int _streakMs = 500;
  static const int _streakDb = -5;
  static const int _streakAfterMs = 340;
  static const int _minStreakLevel = 2;
  static const int _maxStreakLevel = 6;
  static const List<SoundEvent> _streakLadder = [
    streakX2,
    streakX3,
    streakX4,
    streakX5,
    streakX6,
  ];

  /// En uzun süre (ms).
  final int maxMs;

  /// En uzun süre.
  Duration get maxDuration => Duration(milliseconds: maxMs);

  /// Göreli düzey (dB).
  final int gainDb;

  /// Eşlik eden titreşim.
  final HapticKind haptic;

  /// Seri merdiveninde temel perdeden kaç perde yukarı (seri dışı 0).
  ///
  /// Yalnız ses dosyasını hazırlayanlar içindir: çalma sırasında perde
  /// kaydırılmaz ve hiçbir şey rastgele değişmez. Her seviyenin kendi sabit
  /// dosyası vardır.
  final int pitchSteps;

  /// Doğru sesinin başlangıcından en erken kaç ms sonra çalar (docs/07 "Doğru
  /// cevabın zaman çizgisi"). Daha erken gelen olay o ana kadar bekler; doğru
  /// sesi çalmadıysa ya da an geçtiyse hemen çalar.
  final int afterFeedbackMs;

  /// [afterFeedbackMs] süre olarak.
  Duration get afterFeedback => Duration(milliseconds: afterFeedbackMs);
}
