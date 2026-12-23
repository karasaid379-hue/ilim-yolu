/// Ses olayı → ayar kategorisi eşlemesi ve arka plan türleri arası dönüşüm.
///
/// Karar kuralları `ilim_core`'daki `SoundRules`'tadır; burada yalnız bir
/// `SoundEvent`'in hangi `SoundCategory`'ye girdiği söylenir. Tablo
/// `docs/07-ses-tasarimi.md` "Olay → ayar eşlemesi" bölümündedir.
library;

import 'package:ilim_core/ilim_core.dart';

import 'sound_event.dart';

/// Ses olayının ayar kategorisi.
extension SoundEventCategory on SoundEvent {
  /// Olayın bağlı olduğu kategori. `switch` kapsamlıdır: yeni bir olay
  /// eklenip eşlenmezse derleme hata verir; her olay tam bir kategoriye girer.
  SoundCategory get category => switch (this) {
    SoundEvent.correct => SoundCategory.correct,
    SoundEvent.wrong || SoundEvent.timeUp => SoundCategory.wrong,
    SoundEvent.buttonTap || SoundEvent.answerSelect => SoundCategory.tap,
    SoundEvent.streakX2 ||
    SoundEvent.streakX3 ||
    SoundEvent.streakX4 ||
    SoundEvent.streakX5 ||
    SoundEvent.streakX6 ||
    SoundEvent.bonusDropLanded => SoundCategory.streak,
    SoundEvent.badgeEarned => SoundCategory.badge,
    SoundEvent.roundEnd || SoundEvent.starLit => SoundCategory.roundEnd,
    SoundEvent.start ||
    SoundEvent.countdownTick ||
    SoundEvent.countdownLast ||
    SoundEvent.barFilled ||
    SoundEvent.barOverflowed => SoundCategory.flow,
  };

  /// Geri bildirim sesi mi (doğru, yanlış, süre doldu). Bu üç ses tek
  /// kanaldan çalar: yenisi öncekini keser.
  bool get isFeedback =>
      this == SoundEvent.correct ||
      this == SoundEvent.wrong ||
      this == SoundEvent.timeUp;

  /// Kutlama sesinin önceliği; kutlama olmayan olayda `null`. Aynı ana düşen
  /// kutlamalardan yalnız en önemlisi duyulur: taşma, dolma, yıldız, damla.
  int? get accentPriority => switch (this) {
    SoundEvent.barOverflowed => 3,
    SoundEvent.barFilled => 2,
    SoundEvent.starLit => 1,
    SoundEvent.bonusDropLanded => 0,
    _ => null,
  };
}

/// [BackgroundSound] (saklanan tercih) → [BackgroundMode] (ses servisi).
extension BackgroundSoundMode on BackgroundSound {
  /// Servisin kipi.
  BackgroundMode get mode => switch (this) {
    BackgroundSound.off => BackgroundMode.off,
    BackgroundSound.nature => BackgroundMode.nature,
    BackgroundSound.softTone => BackgroundMode.softTone,
  };
}

/// [BackgroundMode] → [BackgroundSound].
extension BackgroundModeSound on BackgroundMode {
  /// Saklanan tercih karşılığı.
  BackgroundSound get sound => switch (this) {
    BackgroundMode.off => BackgroundSound.off,
    BackgroundMode.nature => BackgroundSound.nature,
    BackgroundMode.softTone => BackgroundSound.softTone,
  };

  /// Arka plan sesinin göreli düzeyi (dB, docs/07 olay tablosu): Doğa −18,
  /// Yumuşak ton −20. [BackgroundMode.off] için `null`.
  int? get gainDb => switch (this) {
    BackgroundMode.off => null,
    BackgroundMode.nature => -18,
    BackgroundMode.softTone => -20,
  };
}
