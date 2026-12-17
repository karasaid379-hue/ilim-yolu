/// Profil başına ses, sesli okuma ve titreşim tercihleri (A6).
///
/// Davranış: `docs/07-ses-tasarimi.md`. Tercihler yalnız cihazda kalır
/// (user.db, `profiles` tablosu); giden kutusuna girmez. Bu dosya Flutter'a
/// ve ses motoruna bağımlı değildir: olay → tercih eşlemesinin `SoundEvent`
/// tarafı `ilim_audio`'dadır ve [SoundCategory] üzerinden bu kurallara bağlanır.
library;

import 'package:meta/meta.dart';

import 'age_rules.dart';

/// Arka plan sesi seçimi.
///
/// `ilim_audio`'daki `BackgroundMode` ile aynı üç değeri taşır; bağımlılık
/// yönü (`ilim_audio` → `ilim_core`) yüzünden iki tür ayrıdır ve eşleme
/// `ilim_audio`'dadır.
enum BackgroundSound {
  /// Kapalı (varsayılan).
  off('off'),

  /// Doğa.
  nature('nature'),

  /// Yumuşak ton.
  softTone('soft_tone');

  const BackgroundSound(this.storageName);

  /// Veritabanında saklanan ad (`off` / `nature` / `soft_tone`).
  final String storageName;

  /// [name] saklama adının karşılığı. Bilinmeyen, boş ya da `null` değer
  /// (ileri sürümden kalma) [off] sayılır.
  static BackgroundSound fromStorageName(String? name) {
    for (final value in values) {
      if (value.storageName == name) return value;
    }
    return off;
  }
}

/// Bir ses olayının hangi ayara bağlı olduğunu söyleyen kategori.
///
/// Her `SoundEvent` tam bir kategoriye girer (eşleme `ilim_audio`'dadır).
/// Altı kategorinin kendi alt anahtarı vardır (Ses ekranı); [flow]'un yoktur
/// ve yalnız efekt ana anahtarına ve genel susturmaya bağlıdır.
enum SoundCategory {
  /// Doğru cevap sesi.
  correct,

  /// Yanlış cevap (ve süre doldu) sesi.
  wrong,

  /// Düğme ve şık seçme tıkı.
  tap,

  /// Seri bonusu sesleri.
  streak,

  /// Rozet kazanma sesi.
  badge,

  /// Tur sonu kutlaması.
  roundEnd,

  /// Turun akışı: başlat, geri sayım, bar doldu/taştı. Alt anahtarı yoktur.
  flow,
}

/// Ses, sesli okuma ve titreşim tercihleri.
///
/// "Sesleri kapat" ([muted]) efekt ana anahtarından ([sfxEnabled]) **ayrıdır**
/// ve alttaki tercihlerin hiçbirini silmez: geri açılınca önceki tercihler
/// aynen geçerlidir. Ses düzeyi değerleri 0–100'dür; kalıcı katman
/// [SoundRules.normalizeVolume] ile oturtur.
@immutable
final class SoundPrefs {
  /// Tercihler; varsayılanlar `docs/07-ses-tasarimi.md` ayar tablosundadır.
  const SoundPrefs({
    this.muted = false,
    this.sfxEnabled = true,
    this.sfxCorrect = true,
    this.sfxWrong = true,
    this.sfxTap = false,
    this.sfxStreak = true,
    this.sfxBadge = true,
    this.sfxRoundEnd = true,
    this.sfxVolume = SoundRules.defaultSfxVolume,
    this.background = BackgroundSound.off,
    this.backgroundVolume = SoundRules.defaultBackgroundVolume,
    this.readAloud,
    this.haptics = true,
    this.instrumentFree = false,
  });

  /// Genel susturma: efekt ve arka plan sesini birlikte susturur.
  final bool muted;

  /// Efekt sesleri ana anahtarı.
  final bool sfxEnabled;

  /// Doğru cevap sesi.
  final bool sfxCorrect;

  /// Yanlış cevap sesi.
  final bool sfxWrong;

  /// Düğme ve şık seçme sesi (varsayılan kapalı).
  final bool sfxTap;

  /// Seri bonusu sesi.
  final bool sfxStreak;

  /// Rozet sesi.
  final bool sfxBadge;

  /// Tur tamamlanma sesi.
  final bool sfxRoundEnd;

  /// Efekt ses düzeyi (0–100).
  final int sfxVolume;

  /// Arka plan sesi.
  final BackgroundSound background;

  /// Arka plan ses düzeyi (0–100).
  final int backgroundVolume;

  /// Otomatik sesli okuma. `null`: yaş varsayılanı
  /// ([AgeRules.readAloudDefault]); kullanıcı değiştirince kalıcıdır.
  final bool? readAloud;

  /// Titreşim.
  final bool haptics;

  /// Enstrümansız mod. Ertelenmiş özellik: yalnız veri alanıdır, arayüzde
  /// gösterilmez ve davranışı yoktur.
  final bool instrumentFree;

  /// Verilen alanları değiştirilmiş kopya. [readAloud] `null` verilirse
  /// değişmez; yaş varsayılanına döndürmek için [resetReadAloud] kullanılır.
  SoundPrefs copyWith({
    bool? muted,
    bool? sfxEnabled,
    bool? sfxCorrect,
    bool? sfxWrong,
    bool? sfxTap,
    bool? sfxStreak,
    bool? sfxBadge,
    bool? sfxRoundEnd,
    int? sfxVolume,
    BackgroundSound? background,
    int? backgroundVolume,
    bool? readAloud,
    bool resetReadAloud = false,
    bool? haptics,
    bool? instrumentFree,
  }) => SoundPrefs(
    muted: muted ?? this.muted,
    sfxEnabled: sfxEnabled ?? this.sfxEnabled,
    sfxCorrect: sfxCorrect ?? this.sfxCorrect,
    sfxWrong: sfxWrong ?? this.sfxWrong,
    sfxTap: sfxTap ?? this.sfxTap,
    sfxStreak: sfxStreak ?? this.sfxStreak,
    sfxBadge: sfxBadge ?? this.sfxBadge,
    sfxRoundEnd: sfxRoundEnd ?? this.sfxRoundEnd,
    sfxVolume: sfxVolume ?? this.sfxVolume,
    background: background ?? this.background,
    backgroundVolume: backgroundVolume ?? this.backgroundVolume,
    readAloud: resetReadAloud ? null : (readAloud ?? this.readAloud),
    haptics: haptics ?? this.haptics,
    instrumentFree: instrumentFree ?? this.instrumentFree,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SoundPrefs &&
          other.muted == muted &&
          other.sfxEnabled == sfxEnabled &&
          other.sfxCorrect == sfxCorrect &&
          other.sfxWrong == sfxWrong &&
          other.sfxTap == sfxTap &&
          other.sfxStreak == sfxStreak &&
          other.sfxBadge == sfxBadge &&
          other.sfxRoundEnd == sfxRoundEnd &&
          other.sfxVolume == sfxVolume &&
          other.background == background &&
          other.backgroundVolume == backgroundVolume &&
          other.readAloud == readAloud &&
          other.haptics == haptics &&
          other.instrumentFree == instrumentFree;

  @override
  int get hashCode => Object.hash(
    muted,
    sfxEnabled,
    sfxCorrect,
    sfxWrong,
    sfxTap,
    sfxStreak,
    sfxBadge,
    sfxRoundEnd,
    sfxVolume,
    background,
    backgroundVolume,
    readAloud,
    haptics,
    instrumentFree,
  );

  @override
  String toString() =>
      'SoundPrefs(muted: $muted, sfx: $sfxEnabled, ${background.name}, '
      'readAloud: $readAloud, haptics: $haptics)';
}

/// Ses tercihlerinden etkin kararları üreten kurallar. Ses motoru, tur
/// denetleyicisi ve ayar ekranı kararları buradan alır.
abstract final class SoundRules {
  /// Efekt ses düzeyi varsayılanı (yüzde).
  static const int defaultSfxVolume = 80;

  /// Arka plan ses düzeyi varsayılanı (yüzde).
  static const int defaultBackgroundVolume = 35;

  /// Ses düzeyinin alt sınırı.
  static const int minVolume = 0;

  /// Ses düzeyinin üst sınırı.
  static const int maxVolume = 100;

  /// [value] düzeyini 0–100 aralığına ve tam sayıya oturtur. Sayı değilse
  /// (NaN) [fallback] döner; sonsuz değerler sınıra yaslanır.
  static int normalizeVolume(num value, {required int fallback}) {
    if (value.isNaN) return fallback;
    return value.clamp(minVolume, maxVolume).round();
  }

  /// Efekt ses düzeyi: NaN [defaultSfxVolume] olur.
  static int normalizeSfxVolume(num value) =>
      normalizeVolume(value, fallback: defaultSfxVolume);

  /// Arka plan ses düzeyi: NaN [defaultBackgroundVolume] olur.
  static int normalizeBackgroundVolume(num value) =>
      normalizeVolume(value, fallback: defaultBackgroundVolume);

  /// 0–100 düzeyinin motora verilen 0.0–1.0 karşılığı.
  static double volumeFraction(int volume) =>
      normalizeVolume(volume, fallback: 0) / maxVolume;

  /// [category] kategorisinin kendi anahtarı açık mı (ana anahtar ve genel
  /// susturma hariç). [SoundCategory.flow]'un anahtarı yoktur: hep açık.
  static bool categoryEnabled(SoundPrefs prefs, SoundCategory category) =>
      switch (category) {
        SoundCategory.correct => prefs.sfxCorrect,
        SoundCategory.wrong => prefs.sfxWrong,
        SoundCategory.tap => prefs.sfxTap,
        SoundCategory.streak => prefs.sfxStreak,
        SoundCategory.badge => prefs.sfxBadge,
        SoundCategory.roundEnd => prefs.sfxRoundEnd,
        SoundCategory.flow => true,
      };

  /// [category] kategorisindeki efekt çalınmalı mı: genel susturma kapalı,
  /// ana anahtar açık ve kategori anahtarı açık.
  static bool effectAudible(SoundPrefs prefs, SoundCategory category) =>
      !prefs.muted && prefs.sfxEnabled && categoryEnabled(prefs, category);

  /// Arka plan sesi çalmalı mı: genel susturma kapalı ve bir ses seçili.
  /// [screenReader] açıkken (tur başında okunur) arka plan sesi hiç çalmaz.
  static bool backgroundAudible(
    SoundPrefs prefs, {
    bool screenReader = false,
  }) =>
      !prefs.muted && !screenReader && prefs.background != BackgroundSound.off;

  /// Otomatik sesli okuma etkin mi: kullanıcının seçimi, yoksa yaş
  /// varsayılanı ([AgeRules.readAloudDefault]). Yaş 1–99 dışındaysa
  /// [RangeError].
  static bool effectiveReadAloud(SoundPrefs prefs, int age) =>
      prefs.readAloud ?? AgeRules.forAge(age).readAloudDefault;
}
