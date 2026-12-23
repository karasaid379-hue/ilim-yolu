/// Görünüm tercihlerini uygulamanın köküne uygular.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'audio_root.dart';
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
    this.highContrast = false,
    this.textScaler = TextScaler.noScaling,
    super.key,
  });

  /// Platformun metin ölçekleyicisi (profilin yazı boyutu uygulanmadan).
  /// Görünüm ekranı kaydırıcıyı sürüklerken önizlemeyi bununla hesaplar.
  final TextScaler textScaler;

  /// Platformda "hareketi azalt" (animasyonları kapat) açık mı.
  final bool reduceMotion;

  /// Platformda şeffaflığı azaltan ayar açık mı ([platformReduceTransparencyProvider];
  /// Android'de böyle bir ayar yoktur). Yüksek kontrast değildir.
  final bool reduceTransparency;

  /// Platformda yüksek kontrast (Android "yüksek kontrastlı metin", iOS
  /// "kontrastı artır") açık mı. "Şeffaflığı azalt"tan ayrıdır.
  final bool highContrast;

  /// Ağaçtaki değer; yoksa platform `MediaQuery`'den okunur.
  static PlatformAccessibility of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlatformAccessibility>() ??
      PlatformAccessibility(
        reduceMotion: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
        reduceTransparency: false,
        highContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
        textScaler:
            MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
        child: const SizedBox.shrink(),
      );

  @override
  bool updateShouldNotify(PlatformAccessibility oldWidget) =>
      reduceMotion != oldWidget.reduceMotion ||
      reduceTransparency != oldWidget.reduceTransparency ||
      highContrast != oldWidget.highContrast ||
      textScaler != oldWidget.textScaler;
}

/// Platformun "şeffaflığı azalt" ayarı. Android'de böyle bir ayar yoktur ve
/// platform yüksek kontrastı buraya GİRMEZ (ayrı özelliktir, bkz.
/// [IlimAppearanceRoot]); iOS'ta uygulama katmanı bu sağlayıcıyı platform
/// kanalıyla besler (`apps/ilim_yolu/lib/accessibility_channel.dart`,
/// `platformReduceTransparencyOverride`). Testler değiştirebilir.
final platformReduceTransparencyProvider = Provider<bool>((ref) => false);

/// Uygulamanın kökünde bir kez sarılır (`MaterialApp.builder`).
///
/// - Metin ölçeği: platform ile profilin yazı boyutunun büyüğü (en çok 2.0).
/// - Hareketi azalt: platform VEYA profil; `MediaQuery.disableAnimations`
///   ve [IyVisualSettings] (zemin, döngüler, geçişler).
/// - Şeffaflığı azalt: platform ([platformReduceTransparencyProvider]) VEYA
///   profil; cam yüzeyler opak. Platformun yüksek kontrastı bunu AÇMAZ.
/// - Yüksek kontrast: platform (`MediaQuery.highContrast`) VEYA profil
///   ([AppearancePrefs.highContrast]); "şeffaflığı azalt"tan bağımsız,
///   ayrı bir palettir ([IyVisual.highContrast]). `MaterialApp` temayı
///   `MediaQuery`'yi bilmeden kurduğu için etkin değer açıksa ve tema henüz
///   yüksek kontrast değilse, kök altına aynı paletin yüksek kontrast
///   teması konur.
/// - Cam gece/gündüz: profilin tercihi, "Cihaza uy" ise platform.
/// - Görsel kalite: cihaz ayarı; "Otomatik"te kademe kare sürelerinden
///   seçilir ([AutoQualityMonitor]).
///
/// - Ses: ses tercihleri, yaşam döngüsü ve ekran okuyucu durumu
///   ([IlimAudioRoot], bu kökün içinde kurulur).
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
    final highContrast = AppearanceRules.highContrast(
      platform: platform.highContrast,
      app: prefs.highContrast,
    );
    final platformReduceTransparency = ref.watch(
      platformReduceTransparencyProvider,
    );
    final reduceMotion = AppearanceRules.reduceMotion(
      platform: platform.disableAnimations,
      app: prefs.reduceMotion,
    );
    Widget body = IyVisualSettings(
      quality: quality,
      reduceMotion: prefs.reduceMotion,
      // Platformun şeffaflığı azaltması uygulama değeriyle VEYA'lanır;
      // platformun yüksek kontrastı ise `MediaQuery` üzerinden
      // `IyVisualSettings.of` içinde birleşir (aşağıda `platform` korunur).
      reduceTransparency:
          prefs.reduceTransparency || platformReduceTransparency,
      highContrast: prefs.highContrast,
      camBrightness: ref.watch(camBrightnessProvider),
      child: AutoQualityMonitor(child: IlimAudioRoot(child: child)),
    );
    // Kenardan kenara: sistem simgeleri etkin temanın zeminine uyar (yüksek
    // kontrast temasının altında kalacak biçimde en içte sarılır).
    body = IySystemBars(child: body);
    final colors = Theme.of(context).extension<IyColors>();
    if (highContrast && colors != null && !colors.highContrast) {
      body = Theme(
        data: ref.watch(highContrastThemeProvider(colors.palette)),
        child: body,
      );
    }
    return PlatformAccessibility(
      reduceMotion: platform.disableAnimations,
      reduceTransparency: platformReduceTransparency,
      highContrast: platform.highContrast,
      textScaler: platform.textScaler,
      child: MediaQuery(
        data: platform.copyWith(
          textScaler: effectiveTextScaler(platform.textScaler, prefs.textScale),
          disableAnimations: reduceMotion,
        ),
        child: body,
      ),
    );
  }
}
