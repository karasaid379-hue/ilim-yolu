import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import 'iy_colors.dart';
import 'iy_palette.dart';

Color _c(String css) => parseCssColor(css);

/// Cam zemininin gece ve gündüz renkleri (`themes.cam.zemin.color` ve
/// `themes.cam.gunduz.zemin`). Zemin degradesi, kafes çizgisi ve yıldız dış
/// çizgisi [IyColors] / [IyCamColors] içindedir; burada onlar da tek yerden
/// okunur.
@immutable
class IyCamZeminLook {
  /// Renkler.
  const IyCamZeminLook({
    required this.brightness,
    required this.gradient,
    required this.aurora,
    required this.latticeLine,
    required this.latticeLit,
    required this.latticeLitWidth,
    required this.lightGlow,
    required this.glow,
    required this.hatem,
    required this.starOutline,
    required this.starTint,
    required this.vignette,
    required this.textScrim,
  });

  /// Işık halkalarının (kafes düğümlerindeki dalga) rengi; saydamlığı karede
  /// değişir. Tuval: `rgba(255,255,255,a)`.
  static const Color lightRingColor = Color(0xFFFFFFFF);

  /// Gece ya da gündüz.
  final Brightness brightness;

  /// Zemin degradesinin üç rengi (üst, orta, alt).
  final List<Color> gradient;

  /// Üç aurora lekesinin merkez rengi (kenarda saydam).
  final List<Color> aurora;

  /// Soluk kafes çizgisi.
  final Color latticeLine;

  /// Işığın altında beliren parlak kafes çizgisi ve kalınlığı.
  final Color latticeLit;

  /// Parlak kafes çizgisinin kalınlığı.
  final double latticeLitWidth;

  /// Işıkların kafesin üstüne doğrudan düşen yumuşak parıltısının saydamlığı.
  final double lightGlow;

  /// Nur yıldızı ışıma dairesinin merkez rengi.
  final Color glow;

  /// Hatem konturu.
  final Color hatem;

  /// Yıldız dış çizgisi (gecede yok).
  final Color? starOutline;

  /// Yıldız yüzey renklerinin `IyNurOrguTokens.starBlend` oranında karıştığı
  /// zemin rengi (gece `bgMid`, gündüz `bgTop`): yıldızlar zeminden kopuk
  /// durmasın (kullanıcı kararı 2026-12-14).
  final Color starTint;

  /// Kenar gölgesi (vinyet) rengi.
  final Color vignette;

  /// Zemine doğrudan konan gövde metninin altına serilen koyu katman
  /// ([CamZeminTextScrim]). Gece ışıkların (yol ışığı, şerit süpürmesi) kafes
  /// düğümlerinde parladığı anlarda metin kontrastını 4.5:1 üstünde tutar
  /// (docs/06 §4: %20–30 koyu katman). Gündüz saydamdır.
  final Color textScrim;

  /// Gece paleti.
  static final night = IyCamZeminLook(
    brightness: Brightness.dark,
    gradient: _gradient(IyPalette.camNight),
    aurora: [
      _c('rgba(31,181,176,0.22)'),
      _c('rgba(47,127,208,0.20)'),
      _c('rgba(31,157,107,0.14)'),
    ],
    latticeLine: IyCamColors.night.latticeLine,
    latticeLit: _c('#E9FCFF'),
    latticeLitWidth: 1.5,
    lightGlow: 0.1,
    glow: _c('rgba(255,236,170,0.55)'),
    hatem: _c('rgba(246,210,126,0.55)'),
    starOutline: null,
    starTint: IyColors.forPalette(IyPalette.camNight).bgMid,
    vignette: _c('rgba(1,8,16,0.62)'),
    textScrim: _c('rgba(3,19,31,0.25)'),
  );

  /// Gündüz paleti.
  static final day = IyCamZeminLook(
    brightness: Brightness.light,
    gradient: _gradient(IyPalette.camDay),
    aurora: [
      _c('rgba(255,255,255,0.60)'),
      _c('rgba(143,216,255,0.35)'),
      _c('rgba(191,242,230,0.40)'),
    ],
    latticeLine: IyCamColors.day.latticeLine,
    latticeLit: _c('#B9850F'),
    latticeLitWidth: 1.6,
    lightGlow: 0.45,
    glow: _c('rgba(255,214,120,0.50)'),
    hatem: _c('rgba(150,110,20,0.45)'),
    starOutline: IyCamColors.day.nurStarOutline,
    starTint: IyColors.forPalette(IyPalette.camDay).bgTop,
    vignette: _c('rgba(90,150,180,0.22)'),
    textScrim: _c('rgba(0,0,0,0)'),
  );

  /// Parlaklığa göre palet.
  static IyCamZeminLook of(Brightness brightness) =>
      brightness == Brightness.light ? day : night;

  static List<Color> _gradient(IyPalette palette) {
    final c = IyColors.forPalette(palette);
    return [c.bgTop, c.bgMid, c.bgBottom];
  }
}
