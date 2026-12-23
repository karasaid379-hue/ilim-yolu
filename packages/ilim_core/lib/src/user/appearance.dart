/// Profil başına görünüm ve erişilebilirlik tercihleri.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

/// Cam temasının gece ya da gündüz görünümü.
enum CamAppearance {
  /// Cihazın açık/koyu ayarına uyar.
  system,

  /// Her zaman gece.
  night,

  /// Her zaman gündüz.
  day,
}

/// Görünüm tercihleri. Uygulama tercihi platformun erişilebilirlik ayarını
/// hiçbir zaman zayıflatmaz: etkin değerler [AppearanceRules] ile
/// platform değerleriyle birleştirilir (VEYA, en büyük).
@immutable
final class AppearancePrefs {
  /// Tercihler; varsayılanlar cihaz ayarına uyar.
  const AppearancePrefs({
    this.camAppearance = CamAppearance.system,
    this.textScale = AppearanceRules.minTextScale,
    this.reduceMotion = false,
    this.reduceTransparency = false,
    this.highContrast = false,
  });

  /// Cam gece/gündüz.
  final CamAppearance camAppearance;

  /// Yazı boyutu çarpanı (1.0–2.0, 0.1 adım; bkz.
  /// [AppearanceRules.normalizeTextScale]).
  final double textScale;

  /// "Hareketi azalt" uygulama tercihi.
  final bool reduceMotion;

  /// "Şeffaflığı azalt" uygulama tercihi.
  final bool reduceTransparency;

  /// "Yüksek kontrast" uygulama tercihi (platform ayarıyla VEYA'lanır;
  /// [AppearanceRules.highContrast]). "Şeffaflığı azalt"tan ayrı bir ayardır.
  final bool highContrast;

  /// Verilen alanları değiştirilmiş kopya.
  AppearancePrefs copyWith({
    CamAppearance? camAppearance,
    double? textScale,
    bool? reduceMotion,
    bool? reduceTransparency,
    bool? highContrast,
  }) => AppearancePrefs(
    camAppearance: camAppearance ?? this.camAppearance,
    textScale: textScale ?? this.textScale,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    reduceTransparency: reduceTransparency ?? this.reduceTransparency,
    highContrast: highContrast ?? this.highContrast,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppearancePrefs &&
          other.camAppearance == camAppearance &&
          other.textScale == textScale &&
          other.reduceMotion == reduceMotion &&
          other.reduceTransparency == reduceTransparency &&
          other.highContrast == highContrast;

  @override
  int get hashCode => Object.hash(
    camAppearance,
    textScale,
    reduceMotion,
    reduceTransparency,
    highContrast,
  );

  @override
  String toString() =>
      'AppearancePrefs(${camAppearance.name}, ×$textScale, '
      'motion: $reduceMotion, transparency: $reduceTransparency, '
      'contrast: $highContrast)';
}

/// Uygulama tercihini platform ayarıyla birleştirme kuralları
/// (erişilebilirlik ilkesi 4: uygulama ayarı platformu zayıflatamaz).
abstract final class AppearanceRules {
  /// Yazı boyutu tercihinin alt sınırı (Normal).
  static const double minTextScale = 1;

  /// Etkin metin ölçeğinin ve tercihin üst sınırı.
  static const double maxTextScale = 2;

  /// Yazı boyutu kaydırıcısının adımı.
  static const double textScaleStep = 0.1;

  /// Tercihi [minTextScale]–[maxTextScale] aralığına ve [textScaleStep]
  /// adımına oturtur (kayan nokta artığı kalmaz: 1.3, 1.30000001 değil).
  /// Sayı değilse (NaN) Normal.
  static double normalizeTextScale(double value) {
    if (value.isNaN) return minTextScale;
    final clamped = value.clamp(minTextScale, maxTextScale);
    return (clamped / textScaleStep).round() / 10;
  }

  /// Etkin metin ölçeği: platform ölçeği ile tercihin büyüğü, en çok
  /// [maxTextScale].
  static double textScale({
    required double platform,
    required double preferred,
  }) =>
      math.min(math.max(platform, normalizeTextScale(preferred)), maxTextScale);

  /// Etkin "hareketi azalt": platform VEYA uygulama.
  static bool reduceMotion({required bool platform, required bool app}) =>
      platform || app;

  /// Etkin "şeffaflığı azalt": platform VEYA uygulama.
  static bool reduceTransparency({required bool platform, required bool app}) =>
      platform || app;

  /// Etkin "yüksek kontrast": platform VEYA uygulama. "Şeffaflığı azalt"tan
  /// bağımsızdır.
  static bool highContrast({required bool platform, required bool app}) =>
      platform || app;
}
