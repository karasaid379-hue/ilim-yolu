/// Görünüm tercihlerini uygulamanın köküne uygular.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'auto_quality_monitor.dart';
import 'theme_providers.dart';

/// Etkin metin ölçekleyici: platform ölçeği ile [preferred]'ın (profilin
/// yazı boyutu, 1.0–2.0) büyüğü, en çok [AppearanceRules.maxTextScale].
/// Tercih platformu küçültemez; platform daha büyükse platformun
/// ölçekleyicisi (doğrusal olmayabilir) korunur.
TextScaler effectiveTextScaler(TextScaler platform, double preferred) {
  final platformScale = platform.scale(1);
  final target = AppearanceRules.textScale(
    platform: platformScale,
    preferred: preferred,
  );
  if (target > platformScale) return TextScaler.linear(target);
  return platform.clamp(maxScaleFactor: AppearanceRules.maxTextScale);
}

/// Platformun erişilebilirlik bayrakları, uygulama tercihleriyle
/// birleştirilmeden önceki hâliyle. Görünüm ekranı bunlarla, cihazda açık
/// olan bir ayarın uygulamada kapatılamayacağını gösterir.
class PlatformAccessibility extends InheritedWidget {
  /// Bayrakları ağaca koyar.
  const PlatformAccessibility({
    required this.reduceMotion,
    required this.reduceTransparency,
    required super.child,
    this.textScaler = TextScaler.noScaling,
    super.key,
  });

  /// Platformun metin ölçekleyicisi (profilin yazı boyutu uygulanmadan).
  /// Görünüm ekranı kaydırıcıyı sürüklerken önizlemeyi bununla hesaplar.
  final TextScaler textScaler;

  /// Platformda "hareketi azalt" (animasyonları kapat) açık mı.
  final bool reduceMotion;

  /// Platformda şeffaflığı azaltan ayar (yüksek kontrast) açık mı.
  final bool reduceTransparency;

  /// Ağaçtaki değer; yoksa platform `MediaQuery`'den okunur.
  static PlatformAccessibility of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlatformAccessibility>() ??
      PlatformAccessibility(
        reduceMotion: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
        reduceTransparency: MediaQuery.maybeHighContrastOf(context) ?? false,
        textScaler:
            MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
        child: const SizedBox.shrink(),
      );

  @override
  bool updateShouldNotify(PlatformAccessibility oldWidget) =>
      reduceMotion != oldWidget.reduceMotion ||
      reduceTransparency != oldWidget.reduceTransparency ||
      textScaler != oldWidget.textScaler;
}

/// Uygulamanın kökünde bir kez sarılır (`MaterialApp.builder`).
///
/// - Metin ölçeği: platform ile profilin yazı boyutunun büyüğü (en çok 2.0).
/// - Hareketi azalt: platform VEYA profil; `MediaQuery.disableAnimations`
///   ve [IyVisualSettings] (zemin, döngüler, geçişler).
/// - Şeffaflığı azalt: platform (yüksek kontrast) VEYA profil; cam yüzeyler
///   opak.
/// - Cam gece/gündüz: profilin tercihi, "Cihaza uy" ise platform.
/// - Görsel kalite: cihaz ayarı; "Otomatik"te kademe kare sürelerinden
///   seçilir ([AutoQualityMonitor]).
///
/// Uygulama tercihi platformun erişilebilirlik ayarını hiçbir zaman
/// zayıflatmaz.
class IlimAppearanceRoot extends ConsumerWidget {
  /// Kök.
  const IlimAppearanceRoot({required this.child, super.key});

  /// Uygulama.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final platform = MediaQuery.of(context);
    final prefs = ref.watch(appearancePrefsProvider);
    final quality = ref.watch(visualQualityProvider);
    final reduceMotion = AppearanceRules.reduceMotion(
      platform: platform.disableAnimations,
      app: prefs.reduceMotion,
    );
    return PlatformAccessibility(
      reduceMotion: platform.disableAnimations,
      reduceTransparency: platform.highContrast,
      textScaler: platform.textScaler,
      child: MediaQuery(
        data: platform.copyWith(
          textScaler: effectiveTextScaler(platform.textScaler, prefs.textScale),
          disableAnimations: reduceMotion,
        ),
        child: IyVisualSettings(
          quality: quality,
          reduceMotion: prefs.reduceMotion,
          reduceTransparency: prefs.reduceTransparency,
          camBrightness: ref.watch(camBrightnessProvider),
          child: AutoQualityMonitor(child: child),
        ),
      ),
    );
  }
}
