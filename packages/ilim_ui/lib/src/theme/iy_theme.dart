import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/contrast.dart';
import '../tokens/iy_colors.dart';
import '../tokens/iy_components.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_motion.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_radii.dart';
import '../tokens/iy_score.dart';
import '../tokens/iy_shadows.dart';
import '../tokens/iy_shell.dart';
import '../tokens/iy_spacing.dart';
import '../tokens/iy_type.dart';

/// Temanın bütün token uzantılarını tek yerden okumak için yardımcı.
@immutable
class IyTheme {
  /// Uzantılardan oluşturur.
  const IyTheme({
    required this.colors,
    required this.spacing,
    required this.radii,
    required this.type,
    required this.shadows,
    required this.glass,
    required this.motion,
    required this.components,
    required this.score,
  });

  /// Bağlamdaki [Theme] üzerinden okur. [buildIyTheme] ile kurulmamışsa
  /// hata verir.
  factory IyTheme.of(BuildContext context) {
    final theme = Theme.of(context);
    T ext<T extends ThemeExtension<T>>() {
      final value = theme.extension<T>();
      assert(value != null, '$T bulunamadı: buildIyTheme ile tema kurun.');
      return value!;
    }

    return IyTheme(
      colors: ext<IyColors>(),
      spacing: ext<IySpacing>(),
      radii: ext<IyRadii>(),
      type: ext<IyType>(),
      shadows: ext<IyShadows>(),
      glass: ext<IyGlass>(),
      motion: ext<IyMotion>(),
      components: ext<IyComponents>(),
      score: ext<IyScoreLook>(),
    );
  }

  /// Renkler.
  final IyColors colors;

  /// Boşluklar.
  final IySpacing spacing;

  /// Köşeler.
  final IyRadii radii;

  /// Yazı stilleri.
  final IyType type;

  /// Gölgeler.
  final IyShadows shadows;

  /// Cam yüzeyler.
  final IyGlass glass;

  /// Hareket.
  final IyMotion motion;

  /// Bileşen ölçüleri ve renkleri.
  final IyComponents components;

  /// Puan barı, seri rozeti ve bonus damlası.
  final IyScoreLook score;

  /// Hangi palet.
  IyPalette get palette => colors.palette;

  /// Kabuk bileşenlerinin (avatar, alt gezinme, sıralama, Akıllı Rehber)
  /// ölçü ve renkleri.
  IyShellLook get shell => IyShellLook.forPalette(palette);
}

/// [theme] ve Cam için [camBrightness] değerinden paleti seçer. Cam dışı
/// temalarda [camBrightness] yok sayılır.
IyPalette paletteFor(
  AppTheme theme, {
  Brightness camBrightness = Brightness.dark,
}) => switch (theme) {
  AppTheme.oyun => IyPalette.oyun,
  AppTheme.modern => IyPalette.modern,
  AppTheme.cam =>
    camBrightness == Brightness.dark ? IyPalette.camNight : IyPalette.camDay,
};

/// Seçilen temanın [ThemeData] değerini token uzantılarıyla kurar.
///
/// Cam teması için [camBrightness] gece (`dark`, varsayılan) ya da gündüz
/// (`light`) paletini seçer.
ThemeData buildIyTheme(
  AppTheme theme, {
  Brightness camBrightness = Brightness.dark,
}) {
  final palette = paletteFor(theme, camBrightness: camBrightness);
  final colors = IyColors.forPalette(palette);
  final type = IyType.forPalette(palette);
  final brightness = palette.isDark ? Brightness.dark : Brightness.light;

  // ColorScheme opak renk ister; cam paletinde saydam yüzeyler yerine zemin
  // ortası kullanılır.
  final opaqueSurface = palette.isCam ? colors.bgMid : colors.surface;
  // Cam gece hata rengi yarı saydamdır (rgba(248,113,113,.60)); ColorScheme için
  // aynı renk opak kullanılır. Üstündeki yazı, iki aday arasında kontrastı
  // yüksek olandır.
  final error = colors.error.withValues(alpha: 1);
  final onError =
      contrastRatio(colors.onBackground, error) >=
          contrastRatio(colors.onAccent, error)
      ? colors.onBackground
      : colors.onAccent;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: colors.accent,
    onPrimary: colors.onAccent,
    secondary: colors.accentStrong,
    onSecondary: colors.onAccent,
    error: error,
    onError: onError,
    surface: opaqueSurface,
    onSurface: colors.text,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.bgMid,
    canvasColor: colors.bgMid,
    fontFamily: type.bodyFamily,
    package: kIyFontPackage,
  );

  final textColor = colors.onBackground;
  TextStyle on(TextStyle s) => s.copyWith(color: textColor);
  return base.copyWith(
    // Kaydırıcı yüzey (kart) üstünde durur. Varsayılan Material renkleri
    // Oyun'un beyaz kartında görünmez; dolu iz ve tutamak güçlü vurgu (beyaz
    // üstünde ≥ 3:1), boş iz çerçeve rengi.
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: colors.accentStrong,
      inactiveTrackColor: colors.border,
      thumbColor: colors.accentStrong,
      activeTickMarkColor: colors.onAccent,
      inactiveTickMarkColor: colors.textMuted,
    ),
    textTheme: base.textTheme.copyWith(
      displayLarge: on(type.display),
      headlineMedium: on(type.title),
      titleLarge: on(type.title),
      titleMedium: on(type.question),
      bodyLarge: on(type.body),
      bodyMedium: on(type.body),
      labelLarge: on(type.label),
      labelMedium: on(type.label),
      bodySmall: on(type.caption),
      labelSmall: on(type.caption),
    ),
    extensions: <ThemeExtension<dynamic>>[
      colors,
      const IySpacing(),
      IyRadii.forPalette(palette),
      type,
      IyShadows.forPalette(palette),
      IyGlass.forPalette(palette),
      const IyMotion(),
      IyComponents.forPalette(palette),
      IyScoreLook.forPalette(palette),
    ],
  );
}
