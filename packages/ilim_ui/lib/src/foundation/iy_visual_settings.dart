import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart';

/// Cam yüzeylerin nasıl çizileceği.
enum GlassMode {
  /// Gerçek arka plan bulanıklığı (`BackdropFilter.grouped`, en çok 2 geçiş).
  real,

  /// Önceden bulanıklaştırılmış statik zeminin kırpılıp yarı saydam dolguyla
  /// çizilmesi; çalışma zamanında bulanıklık yok.
  imitation,

  /// Opak düz dolgu ("şeffaflığı azalt").
  opaque,
}

/// Uygulama ayarları ve platform ayarlarının birleşmiş, çözülmüş hâli.
@immutable
class IyVisual {
  /// Çözülmüş değerler.
  const IyVisual({
    required this.quality,
    required this.reduceMotion,
    required this.reduceTransparency,
    required this.camBrightness,
  });

  /// Uygulama ayarı ile platform bayraklarını birleştirir.
  ///
  /// - hareketi azalt = uygulama ayarı veya platform `disableAnimations`;
  /// - şeffaflığı azalt = uygulama ayarı veya platform `highContrast`
  ///   (platformda ayrı bir "şeffaflığı azalt" bayrağı yoktur; iOS kanalı A6'da).
  factory IyVisual.resolve({
    required VisualQuality quality,
    required bool appReduceMotion,
    required bool appReduceTransparency,
    required bool platformDisableAnimations,
    required bool platformHighContrast,
    Brightness camBrightness = Brightness.dark,
  }) => IyVisual(
    quality: quality,
    reduceMotion: appReduceMotion || platformDisableAnimations,
    reduceTransparency: appReduceTransparency || platformHighContrast,
    camBrightness: camBrightness,
  );

  /// Görsel kalite.
  final VisualQuality quality;

  /// Döngüsel hareketler durur, geçişler anlık olur.
  final bool reduceMotion;

  /// Cam yüzeyler opak olur.
  final bool reduceTransparency;

  /// Cam temasının gece ya da gündüz oluşu.
  final Brightness camBrightness;

  /// Cam yüzeylerin çizim yolu.
  ///
  /// | koşul | mod |
  /// |---|---|
  /// | şeffaflığı azalt | opak |
  /// | Yüksek | gerçek |
  /// | Dengeli, Pil dostu | taklit (statik, önceden bulanık zemin) |
  GlassMode get glassMode {
    if (reduceTransparency) return GlassMode.opaque;
    return switch (quality) {
      VisualQuality.high => GlassMode.real,
      VisualQuality.balanced => GlassMode.imitation,
      VisualQuality.batterySaver => GlassMode.imitation,
    };
  }

  /// Zemin ve süs animasyonları çalışabilir mi.
  bool get animateBackground =>
      !reduceMotion && quality != VisualQuality.batterySaver;

  @override
  bool operator ==(Object other) =>
      other is IyVisual &&
      other.quality == quality &&
      other.reduceMotion == reduceMotion &&
      other.reduceTransparency == reduceTransparency &&
      other.camBrightness == camBrightness;

  @override
  int get hashCode =>
      Object.hash(quality, reduceMotion, reduceTransparency, camBrightness);
}

/// Uygulama düzeyindeki görsel ayarları ağaca taşır (kökte bir kez sarılır).
///
/// Bileşenler [IyVisualSettings.of] ile çözülmüş [IyVisual] değerini okur.
/// Ağaçta yoksa varsayılanlar (Dengeli kalite, gece) ve platform bayrakları
/// kullanılır.
class IyVisualSettings extends InheritedWidget {
  /// Ayarları kurar.
  const IyVisualSettings({
    required super.child,
    this.quality = VisualQuality.balanced,
    this.reduceMotion = false,
    this.reduceTransparency = false,
    this.camBrightness = Brightness.dark,
    super.key,
  });

  /// Görsel kalite ayarı.
  final VisualQuality quality;

  /// "Hareketi azalt" uygulama ayarı.
  final bool reduceMotion;

  /// "Şeffaflığı azalt" uygulama ayarı.
  final bool reduceTransparency;

  /// Cam teması gece ya da gündüz.
  final Brightness camBrightness;

  /// Çözülmüş değer; platform bayraklarını (`MediaQuery`) da hesaba katar.
  static IyVisual of(BuildContext context) {
    final settings = context
        .dependOnInheritedWidgetOfExactType<IyVisualSettings>();
    return IyVisual.resolve(
      quality: settings?.quality ?? VisualQuality.balanced,
      appReduceMotion: settings?.reduceMotion ?? false,
      appReduceTransparency: settings?.reduceTransparency ?? false,
      platformDisableAnimations:
          MediaQuery.maybeDisableAnimationsOf(context) ?? false,
      platformHighContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
      camBrightness: settings?.camBrightness ?? Brightness.dark,
    );
  }

  @override
  bool updateShouldNotify(IyVisualSettings oldWidget) =>
      quality != oldWidget.quality ||
      reduceMotion != oldWidget.reduceMotion ||
      reduceTransparency != oldWidget.reduceTransparency ||
      camBrightness != oldWidget.camBrightness;
}
