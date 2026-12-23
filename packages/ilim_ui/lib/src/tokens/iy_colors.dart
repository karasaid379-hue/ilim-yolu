import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import 'iy_palette.dart';

Color _c(String css) => parseCssColor(css);

List<Color> _lerpList(List<Color> a, List<Color> b, double t) => [
  for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i % b.length], t)!,
];

/// Cam temasına özgü renkler (gece ve gündüz).
@immutable
class IyCamColors {
  /// Cam renkleri.
  const IyCamColors({
    required this.aurora,
    required this.lamp,
    required this.motifStar,
    required this.latticeLine,
    required this.lightWave,
    required this.nurStarLight,
    required this.nurStarMid,
    required this.nurStarDark,
    required this.nurStarOutline,
    required this.scoreOverflowLayer,
  });

  /// Zemin ışıma renkleri.
  final List<Color> aurora;

  /// Kandil rengi (inci).
  final Color lamp;

  /// Zemin yıldızı.
  final Color motifStar;

  /// Nur Örgüsü kafes çizgisi.
  final Color latticeLine;

  /// Işık dalgası.
  final Color lightWave;

  /// Nur yıldızı açık, orta ve koyu altın tonları.
  final Color nurStarLight, nurStarMid, nurStarDark;

  /// Nur yıldızı dış çizgisi (gündüz; gecede saydam).
  final Color nurStarOutline;

  /// Puan çubuğu taşma katmanı.
  final Color scoreOverflowLayer;

  /// Gece paleti.
  static final night = IyCamColors(
    aurora: [_c('#1FB5B0'), _c('#2F7FD0'), _c('#1F9D6B'), _c('#8FD8FF')],
    lamp: _c('#FFF4D6'),
    motifStar: _c('rgba(220,245,255,0.60)'),
    latticeLine: _c('rgba(143,216,255,0.11)'),
    lightWave: _c('rgba(220,250,255,0.55)'),
    nurStarLight: _c('#F3DA6E'),
    nurStarMid: _c('#C9A332'),
    nurStarDark: _c('#8E6C14'),
    nurStarOutline: const Color(0x00000000),
    scoreOverflowLayer: _c('#FFE7A3'),
  );

  /// Gündüz paleti (tokens.json `cam.gunduz`).
  static final day = IyCamColors(
    aurora: night.aurora,
    lamp: night.lamp,
    motifStar: night.motifStar,
    latticeLine: _c('rgba(11,60,93,0.11)'),
    lightWave: _c('rgba(255,226,150,0.45)'),
    nurStarLight: night.nurStarLight,
    nurStarMid: night.nurStarMid,
    nurStarDark: night.nurStarDark,
    nurStarOutline: _c('rgba(11,60,93,0.24)'),
    scoreOverflowLayer: night.scoreOverflowLayer,
  );

  /// Değerler arası geçiş.
  static IyCamColors lerp(IyCamColors a, IyCamColors b, double t) =>
      IyCamColors(
        aurora: _lerpList(a.aurora, b.aurora, t),
        lamp: Color.lerp(a.lamp, b.lamp, t)!,
        motifStar: Color.lerp(a.motifStar, b.motifStar, t)!,
        latticeLine: Color.lerp(a.latticeLine, b.latticeLine, t)!,
        lightWave: Color.lerp(a.lightWave, b.lightWave, t)!,
        nurStarLight: Color.lerp(a.nurStarLight, b.nurStarLight, t)!,
        nurStarMid: Color.lerp(a.nurStarMid, b.nurStarMid, t)!,
        nurStarDark: Color.lerp(a.nurStarDark, b.nurStarDark, t)!,
        nurStarOutline: Color.lerp(a.nurStarOutline, b.nurStarOutline, t)!,
        scoreOverflowLayer: Color.lerp(
          a.scoreOverflowLayer,
          b.scoreOverflowLayer,
          t,
        )!,
      );
}

/// Oyun temasına özgü renkler.
@immutable
class IyOyunColors {
  /// Oyun renkleri.
  const IyOyunColors({
    required this.surfaceShadow,
    required this.surfaceSoftShadow,
    required this.green,
    required this.greenShadow,
    required this.yellow,
    required this.yellowShadow,
    required this.turquoise,
    required this.turquoiseShadow,
    required this.pink,
    required this.pinkShadow,
    required this.blue,
    required this.orange,
    required this.purple,
    required this.purpleShadow,
    required this.correct,
    required this.correctShadow,
    required this.wrong,
    required this.wrongShadow,
    required this.goldTop,
    required this.goldMid,
    required this.goldBottom,
    required this.timerLow,
    required this.streakLadder,
  });

  /// Kart ve yumuşak kartın 3B alt gölgesi.
  final Color surfaceShadow, surfaceSoftShadow;

  /// Yeşil, sarı, turkuaz, pembe ve gölgeleri.
  final Color green, greenShadow, yellow, yellowShadow;

  /// Turkuaz ve pembe ile gölgeleri.
  final Color turquoise, turquoiseShadow, pink, pinkShadow;

  /// Mavi, turuncu, mor ve morun 3B alt kenarı.
  final Color blue, orange, purple, purpleShadow;

  /// Doğru ve yanlış cevap renkleri ile gölgeleri.
  final Color correct, correctShadow, wrong, wrongShadow;

  /// Altın yıldız degradesi.
  final Color goldTop, goldMid, goldBottom;

  /// Süre azaldığında çubuk rengi.
  final Color timerLow;

  /// Seri x2–x6 rozet renkleri.
  final List<Color> streakLadder;

  /// Varsayılan Oyun renkleri.
  static final standard = IyOyunColors(
    surfaceShadow: _c('#C9DEF0'),
    surfaceSoftShadow: _c('#D5E6F3'),
    green: _c('#3CCF6E'),
    greenShadow: _c('#24A052'),
    yellow: _c('#FFCF3D'),
    yellowShadow: _c('#D9A514'),
    turquoise: _c('#2FD3C9'),
    turquoiseShadow: _c('#1A9F97'),
    pink: _c('#FF8FB1'),
    pinkShadow: _c('#E0628A'),
    blue: _c('#5AA9F5'),
    orange: _c('#FF8A1F'),
    purple: _c('#9B7BF0'),
    purpleShadow: _c('#7556D1'),
    correct: _c('#178543'),
    correctShadow: _c('#0F5F2F'),
    wrong: _c('#C8303D'),
    wrongShadow: _c('#94202B'),
    goldTop: _c('#FFF7C9'),
    goldMid: _c('#FFD23F'),
    goldBottom: _c('#F08A00'),
    timerLow: _c('#FF6B57'),
    streakLadder: [
      _c('#FFCF3D'),
      _c('#FF8A1F'),
      _c('#FF8FB1'),
      _c('#9B7BF0'),
      _c('#FFD23F'),
    ],
  );

  /// Yüksek kontrast Oyun renkleri (tokens.json `highContrast.themes.oyun`).
  /// Dolgular, üstündeki koyu metin (`#061A33`) ≥ 7:1 olacak kadar açılır;
  /// doğru ve yanlış dolguları beyaz metin ≥ 7:1 olacak kadar koyulur; 3B alt
  /// kenarlar koyu lacivertir.
  static final highContrast = IyOyunColors(
    surfaceShadow: _c('#0B2545'),
    surfaceSoftShadow: _c('#0B2545'),
    green: _c('#52DB82'),
    greenShadow: _c('#0A6030'),
    yellow: _c('#FFCF3D'),
    yellowShadow: _c('#8A6100'),
    turquoise: _c('#2FD3C9'),
    turquoiseShadow: _c('#0A6F69'),
    pink: _c('#FFA8C2'),
    pinkShadow: _c('#A8335C'),
    blue: _c('#8CC6FA'),
    orange: _c('#FF9F45'),
    purple: _c('#C2ADF8'),
    purpleShadow: _c('#4B2FA0'),
    correct: _c('#0A6030'),
    correctShadow: _c('#06401F'),
    wrong: _c('#A01520'),
    wrongShadow: _c('#6B0D15'),
    goldTop: _c('#FFF7C9'),
    goldMid: _c('#FFD23F'),
    goldBottom: _c('#F08A00'),
    timerLow: _c('#FF8A75'),
    streakLadder: [
      _c('#FFCF3D'),
      _c('#FF9F45'),
      _c('#FFA8C2'),
      _c('#C2ADF8'),
      _c('#FFD23F'),
    ],
  );

  /// Değerler arası geçiş.
  static IyOyunColors lerp(IyOyunColors a, IyOyunColors b, double t) {
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return IyOyunColors(
      surfaceShadow: l(a.surfaceShadow, b.surfaceShadow),
      surfaceSoftShadow: l(a.surfaceSoftShadow, b.surfaceSoftShadow),
      green: l(a.green, b.green),
      greenShadow: l(a.greenShadow, b.greenShadow),
      yellow: l(a.yellow, b.yellow),
      yellowShadow: l(a.yellowShadow, b.yellowShadow),
      turquoise: l(a.turquoise, b.turquoise),
      turquoiseShadow: l(a.turquoiseShadow, b.turquoiseShadow),
      pink: l(a.pink, b.pink),
      pinkShadow: l(a.pinkShadow, b.pinkShadow),
      blue: l(a.blue, b.blue),
      orange: l(a.orange, b.orange),
      purple: l(a.purple, b.purple),
      purpleShadow: l(a.purpleShadow, b.purpleShadow),
      correct: l(a.correct, b.correct),
      correctShadow: l(a.correctShadow, b.correctShadow),
      wrong: l(a.wrong, b.wrong),
      wrongShadow: l(a.wrongShadow, b.wrongShadow),
      goldTop: l(a.goldTop, b.goldTop),
      goldMid: l(a.goldMid, b.goldMid),
      goldBottom: l(a.goldBottom, b.goldBottom),
      timerLow: l(a.timerLow, b.timerLow),
      streakLadder: _lerpList(a.streakLadder, b.streakLadder, t),
    );
  }
}

/// Modern temasına özgü renkler.
@immutable
class IyModernColors {
  /// Modern renkleri.
  const IyModernColors({
    required this.hairline,
    required this.accentSoft,
    required this.successSoft,
    required this.errorSoft,
    required this.warningSoft,
  });

  /// İnce ayırıcı çizgi.
  final Color hairline;

  /// Vurgunun yumuşak zemini.
  final Color accentSoft;

  /// Başarı, hata ve uyarının yumuşak zeminleri.
  final Color successSoft, errorSoft, warningSoft;

  /// Varsayılan Modern renkleri.
  static final standard = IyModernColors(
    hairline: _c('#E3ECEF'),
    accentSoft: _c('#E6F4F5'),
    successSoft: _c('#E3F3EA'),
    errorSoft: _c('#FBE9E7'),
    warningSoft: _c('#FDF2D3'),
  );

  /// Yüksek kontrast Modern renkleri: yumuşak zeminler çok açık, çizgi koyu.
  static final highContrast = IyModernColors(
    hairline: _c('#3F5864'),
    accentSoft: _c('#E4F1F3'),
    successSoft: _c('#EEF8F2'),
    errorSoft: _c('#FEF3F2'),
    warningSoft: _c('#FDF3D2'),
  );

  /// Değerler arası geçiş.
  static IyModernColors lerp(IyModernColors a, IyModernColors b, double t) =>
      IyModernColors(
        hairline: Color.lerp(a.hairline, b.hairline, t)!,
        accentSoft: Color.lerp(a.accentSoft, b.accentSoft, t)!,
        successSoft: Color.lerp(a.successSoft, b.successSoft, t)!,
        errorSoft: Color.lerp(a.errorSoft, b.errorSoft, t)!,
        warningSoft: Color.lerp(a.warningSoft, b.warningSoft, t)!,
      );
}

/// Marka renkleri (bütün temalarda ortak).
@immutable
class IyBrandColors {
  /// Marka renkleri.
  const IyBrandColors({
    required this.inci,
    required this.acikMavi,
    required this.turkuaz,
    required this.zumrut,
    required this.kobalt,
  });

  /// Inci, açık mavi, turkuaz, zümrüt, kobalt.
  final Color inci, acikMavi, turkuaz, zumrut, kobalt;

  /// Varsayılan marka renkleri.
  static final standard = IyBrandColors(
    inci: _c('#FFF4D6'),
    acikMavi: _c('#8FD8FF'),
    turkuaz: _c('#1FB5B0'),
    zumrut: _c('#1F9D6B'),
    kobalt: _c('#1E5AA8'),
  );
}

/// Renk token uzantısı. Ortak anlamsal alanlar her paletle gelir; temaya özgü
/// renkler [cam], [oyun] ve [modern] gruplarındadır.
@immutable
class IyColors extends ThemeExtension<IyColors> {
  /// Tüm alanlarla oluşturur; hazır paletler için [IyColors.forPalette].
  const IyColors({
    required this.palette,
    required this.brand,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.surface,
    required this.surfaceSoft,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.onBackground,
    required this.accent,
    required this.accentStrong,
    required this.onAccent,
    required this.gold,
    required this.success,
    required this.successBorder,
    required this.error,
    required this.errorBorder,
    required this.warning,
    required this.scoreLiquid,
    required this.scoreBonus,
    required this.overflowGlow,
    this.highContrast = false,
    this.cam,
    this.oyun,
    this.modern,
  });

  /// Hangi palet.
  final IyPalette palette;

  /// Marka renkleri.
  final IyBrandColors brand;

  /// Zemin degradesi (Oyun ve Modern'de üçü aynıdır).
  final Color bgTop, bgMid, bgBottom;

  /// Kart yüzeyi ve yumuşak yüzey.
  final Color surface, surfaceSoft;

  /// Çerçeve rengi.
  final Color border;

  /// Yüzey üzerindeki metin ve soluk metin.
  final Color text, textMuted;

  /// Sayfa zemini üzerindeki metin (Oyun'da beyaz).
  final Color onBackground;

  /// Vurgu, güçlü vurgu ve vurgu üstündeki metin.
  final Color accent, accentStrong, onAccent;

  /// Altın (ödül, bonus metni).
  final Color gold;

  /// Doğru, yanlış, uyarı dolgu ve çerçeveleri.
  final Color success, successBorder, error, errorBorder, warning;

  /// Puan çubuğu sıvısı, bonus katmanı ve taşma ışıması.
  final Color scoreLiquid, scoreBonus, overflowGlow;

  /// Yüksek kontrast paleti mi (gövde metni ≥ 7:1, büyük metin ≥ 4.5:1,
  /// arayüz kenarları ≥ 3:1 ve 2 dp). "Şeffaflığı azalt"tan bağımsızdır.
  /// Bileşenler kenar kalınlığını, ikonları ve dolguları bununla seçer.
  final bool highContrast;

  /// Cam'a özgü renkler (yalnızca Cam paletlerinde).
  final IyCamColors? cam;

  /// Oyun'a özgü renkler (yalnızca Oyun paletinde).
  final IyOyunColors? oyun;

  /// Modern'e özgü renkler (yalnızca Modern paletinde).
  final IyModernColors? modern;

  /// Palete göre hazır renkler. [highContrast] doğruysa dört paletin yüksek
  /// kontrast karşılığı döner (palet değeri yine aynıdır: [palette]).
  factory IyColors.forPalette(IyPalette palette, {bool highContrast = false}) =>
      highContrast
      ? switch (palette) {
          IyPalette.oyun => _oyunHc,
          IyPalette.camNight => _camNightHc,
          IyPalette.camDay => _camDayHc,
          IyPalette.modern => _modernHc,
        }
      : switch (palette) {
          IyPalette.oyun => _oyun,
          IyPalette.camNight => _camNight,
          IyPalette.camDay => _camDay,
          IyPalette.modern => _modern,
        };

  static final _oyun = IyColors(
    palette: IyPalette.oyun,
    brand: IyBrandColors.standard,
    // Tuvalde #1673C9; A6'da #1568BB (normal mod kontrast düzeltmesi: küçük
    // beyaz metin desen çizgisinin üstünde de ≥ 4.5:1; docs/06 §1).
    bgTop: _c('#1568BB'),
    bgMid: _c('#1568BB'),
    bgBottom: _c('#1568BB'),
    surface: _c('#FFFFFF'),
    surfaceSoft: _c('#EEF6FD'),
    border: _c('#C9DEF0'),
    text: _c('#0B2545'),
    textMuted: _c('#4A6584'),
    onBackground: _c('#FFFFFF'),
    accent: _c('#2FD3C9'),
    accentStrong: _c('#1A9F97'),
    onAccent: _c('#0B2545'),
    gold: _c('#FFD23F'),
    success: _c('#178543'),
    successBorder: _c('#0F5F2F'),
    error: _c('#C8303D'),
    errorBorder: _c('#94202B'),
    warning: _c('#FFCF3D'),
    scoreLiquid: _c('#3CCF6E'),
    scoreBonus: _c('#FFD23F'),
    overflowGlow: _c('#FF8A1F'),
    oyun: IyOyunColors.standard,
  );

  static final _camNight = IyColors(
    palette: IyPalette.camNight,
    brand: IyBrandColors.standard,
    bgTop: _c('#07304D'),
    bgMid: _c('#05223B'),
    bgBottom: _c('#03131F'),
    surface: _c('rgba(255,255,255,0.18)'),
    surfaceSoft: _c('rgba(255,255,255,0.08)'),
    border: _c('rgba(255,255,255,0.22)'),
    text: _c('#F2FBFF'),
    textMuted: _c('rgba(226,244,255,0.78)'),
    onBackground: _c('#F2FBFF'),
    accent: _c('#7FE7DC'),
    accentStrong: _c('#2BD4C7'),
    onAccent: _c('#03131F'),
    gold: _c('#F6D27E'),
    success: _c('rgba(74,222,128,0.45)'),
    successBorder: _c('rgba(190,255,215,0.85)'),
    error: _c('rgba(248,113,113,0.60)'),
    errorBorder: _c('rgba(255,200,205,0.85)'),
    warning: _c('rgba(250,204,21,0.55)'),
    scoreLiquid: _c('#2BD4C7'),
    scoreBonus: _c('#F6D27E'),
    overflowGlow: _c('#FFE7A3'),
    cam: IyCamColors.night,
  );

  static final _camDay = IyColors(
    palette: IyPalette.camDay,
    brand: IyBrandColors.standard,
    bgTop: _c('#EAF6FB'),
    bgMid: _c('#D6EEF6'),
    bgBottom: _c('#C3E3EE'),
    surface: _c('rgba(255,255,255,0.62)'),
    surfaceSoft: _c('rgba(255,255,255,0.38)'),
    border: _c('rgba(11,60,93,0.14)'),
    text: _c('#0B2545'),
    textMuted: _c('rgba(11,37,69,0.72)'),
    onBackground: _c('#0B2545'),
    accent: _c('#0E7C86'),
    accentStrong: _c('#0A5A61'),
    onAccent: _c('#FFFFFF'),
    gold: _c('#6B4F00'),
    success: _c('#1B7F53'),
    successBorder: _c('#1B7F53'),
    error: _c('#C0392B'),
    errorBorder: _c('#C0392B'),
    warning: _c('#E0A100'),
    scoreLiquid: _c('#0E7C86'),
    scoreBonus: _c('#E0A100'),
    overflowGlow: _c('#E0A100'),
    cam: IyCamColors.day,
  );

  static final _modern = IyColors(
    palette: IyPalette.modern,
    brand: IyBrandColors.standard,
    bgTop: _c('#F5F8F8'),
    bgMid: _c('#F5F8F8'),
    bgBottom: _c('#F5F8F8'),
    surface: _c('#FFFFFF'),
    surfaceSoft: _c('#E6F4F5'),
    border: _c('#D5E1E6'),
    text: _c('#0F2430'),
    textMuted: _c('#546B77'),
    onBackground: _c('#0F2430'),
    accent: _c('#0E7C86'),
    accentStrong: _c('#0A5A61'),
    onAccent: _c('#FFFFFF'),
    gold: _c('#6B4F00'),
    success: _c('#197A4F'),
    successBorder: _c('#197A4F'),
    error: _c('#C0392B'),
    errorBorder: _c('#C0392B'),
    // Tuvalde #E0A100 (beyaz üstünde 2.27:1); A6: #8A6100 (5.54:1).
    warning: _c('#8A6100'),
    scoreLiquid: _c('#0E7C86'),
    scoreBonus: _c('#E0A100'),
    overflowGlow: _c('#E0A100'),
    modern: IyModernColors.standard,
  );

  // ---- Yüksek kontrast (tokens.json `highContrast`; tuvalde yok, türetildi) ----

  /// Oyun: koyu lacivert zemin üstünde beyaz metin (11:1), beyaz kart üstünde
  /// koyu lacivert metin; kenar koyu lacivert, 2 dp.
  static final _oyunHc = IyColors(
    palette: IyPalette.oyun,
    brand: IyBrandColors.standard,
    bgTop: _c('#0A3A78'),
    bgMid: _c('#0A3A78'),
    bgBottom: _c('#0A3A78'),
    surface: _c('#FFFFFF'),
    surfaceSoft: _c('#E8F1FA'),
    border: _c('#061A33'),
    text: _c('#061A33'),
    textMuted: _c('#2B4766'),
    onBackground: _c('#FFFFFF'),
    accent: _c('#2FD3C9'),
    accentStrong: _c('#075A55'),
    onAccent: _c('#061A33'),
    gold: _c('#FFD23F'),
    success: _c('#0A6030'),
    successBorder: _c('#06401F'),
    error: _c('#A01520'),
    errorBorder: _c('#6B0D15'),
    warning: _c('#FFCF3D'),
    scoreLiquid: _c('#52DB82'),
    scoreBonus: _c('#FFD23F'),
    overflowGlow: _c('#FF9F45'),
    highContrast: true,
    oyun: IyOyunColors.highContrast,
  );

  /// Cam gece: koyu zemin, opak koyu cam, beyaz metin (≥ 11:1) ve beyaz kenar.
  static final _camNightHc = IyColors(
    palette: IyPalette.camNight,
    brand: IyBrandColors.standard,
    bgTop: _c('#07304D'),
    bgMid: _c('#05223B'),
    bgBottom: _c('#03131F'),
    surface: _c('rgba(16,56,96,0.96)'),
    surfaceSoft: _c('rgba(12,46,76,0.96)'),
    border: _c('#FFFFFF'),
    text: _c('#FFFFFF'),
    textMuted: _c('#D6EAF8'),
    onBackground: _c('#FFFFFF'),
    accent: _c('#8FF0E6'),
    accentStrong: _c('#4FE0D2'),
    onAccent: _c('#021016'),
    gold: _c('#FFE08A'),
    success: _c('#0B5C34'),
    successBorder: _c('#A6F7C4'),
    error: _c('#8F1522'),
    errorBorder: _c('#FFB8BE'),
    warning: _c('#FFD84A'),
    scoreLiquid: _c('#4FE0D2'),
    scoreBonus: _c('#FFE08A'),
    overflowGlow: _c('#FFE7A3'),
    highContrast: true,
    cam: IyCamColors.night,
  );

  /// Cam gündüz: çok açık zemin, opak beyaz cam, koyu lacivert metin (≥ 15:1),
  /// koyu mavi kenar.
  static final _camDayHc = IyColors(
    palette: IyPalette.camDay,
    brand: IyBrandColors.standard,
    bgTop: _c('#F7FCFE'),
    bgMid: _c('#EDF7FB'),
    bgBottom: _c('#E3F2F8'),
    surface: _c('rgba(255,255,255,0.97)'),
    surfaceSoft: _c('rgba(240,249,253,0.97)'),
    border: _c('#0B3C5D'),
    text: _c('#031420'),
    textMuted: _c('#243D4F'),
    onBackground: _c('#031420'),
    accent: _c('#055560'),
    accentStrong: _c('#043E45'),
    onAccent: _c('#FFFFFF'),
    gold: _c('#5A4200'),
    success: _c('#08532F'),
    successBorder: _c('#08532F'),
    error: _c('#92190B'),
    errorBorder: _c('#92190B'),
    warning: _c('#8A6100'),
    scoreLiquid: _c('#055560'),
    scoreBonus: _c('#8A6100'),
    overflowGlow: _c('#8A6100'),
    highContrast: true,
    cam: IyCamColors.day,
  );

  /// Modern: beyaz zemin ve kart, çok koyu metin (≥ 9:1), koyu çizgi (2 dp).
  static final _modernHc = IyColors(
    palette: IyPalette.modern,
    brand: IyBrandColors.standard,
    bgTop: _c('#FFFFFF'),
    bgMid: _c('#FFFFFF'),
    bgBottom: _c('#FFFFFF'),
    surface: _c('#FFFFFF'),
    surfaceSoft: _c('#E4F1F3'),
    border: _c('#3F5864'),
    text: _c('#08161D'),
    textMuted: _c('#30495A'),
    onBackground: _c('#08161D'),
    accent: _c('#075A62'),
    accentStrong: _c('#04464C'),
    onAccent: _c('#FFFFFF'),
    gold: _c('#5A4200'),
    success: _c('#0A6038'),
    successBorder: _c('#0A6038'),
    error: _c('#961B0F'),
    errorBorder: _c('#961B0F'),
    warning: _c('#8A6100'),
    scoreLiquid: _c('#075A62'),
    scoreBonus: _c('#8A6100'),
    overflowGlow: _c('#8A6100'),
    highContrast: true,
    modern: IyModernColors.highContrast,
  );

  @override
  IyColors copyWith({
    Color? bgTop,
    Color? bgMid,
    Color? bgBottom,
    Color? surface,
    Color? surfaceSoft,
    Color? border,
    Color? text,
    Color? textMuted,
    Color? onBackground,
    Color? accent,
    Color? accentStrong,
    Color? onAccent,
    Color? gold,
    Color? success,
    Color? successBorder,
    Color? error,
    Color? errorBorder,
    Color? warning,
    Color? scoreLiquid,
    Color? scoreBonus,
    Color? overflowGlow,
  }) => IyColors(
    palette: palette,
    brand: brand,
    bgTop: bgTop ?? this.bgTop,
    bgMid: bgMid ?? this.bgMid,
    bgBottom: bgBottom ?? this.bgBottom,
    surface: surface ?? this.surface,
    surfaceSoft: surfaceSoft ?? this.surfaceSoft,
    border: border ?? this.border,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    onBackground: onBackground ?? this.onBackground,
    accent: accent ?? this.accent,
    accentStrong: accentStrong ?? this.accentStrong,
    onAccent: onAccent ?? this.onAccent,
    gold: gold ?? this.gold,
    success: success ?? this.success,
    successBorder: successBorder ?? this.successBorder,
    error: error ?? this.error,
    errorBorder: errorBorder ?? this.errorBorder,
    warning: warning ?? this.warning,
    scoreLiquid: scoreLiquid ?? this.scoreLiquid,
    scoreBonus: scoreBonus ?? this.scoreBonus,
    overflowGlow: overflowGlow ?? this.overflowGlow,
    highContrast: highContrast,
    cam: cam,
    oyun: oyun,
    modern: modern,
  );

  @override
  IyColors lerp(IyColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    final near = t < 0.5;
    return IyColors(
      palette: near ? palette : other.palette,
      brand: brand,
      bgTop: l(bgTop, other.bgTop),
      bgMid: l(bgMid, other.bgMid),
      bgBottom: l(bgBottom, other.bgBottom),
      surface: l(surface, other.surface),
      surfaceSoft: l(surfaceSoft, other.surfaceSoft),
      border: l(border, other.border),
      text: l(text, other.text),
      textMuted: l(textMuted, other.textMuted),
      onBackground: l(onBackground, other.onBackground),
      accent: l(accent, other.accent),
      accentStrong: l(accentStrong, other.accentStrong),
      onAccent: l(onAccent, other.onAccent),
      gold: l(gold, other.gold),
      success: l(success, other.success),
      successBorder: l(successBorder, other.successBorder),
      error: l(error, other.error),
      errorBorder: l(errorBorder, other.errorBorder),
      warning: l(warning, other.warning),
      scoreLiquid: l(scoreLiquid, other.scoreLiquid),
      scoreBonus: l(scoreBonus, other.scoreBonus),
      overflowGlow: l(overflowGlow, other.overflowGlow),
      highContrast: near ? highContrast : other.highContrast,
      cam: cam != null && other.cam != null
          ? IyCamColors.lerp(cam!, other.cam!, t)
          : (near ? cam : other.cam),
      oyun: oyun != null && other.oyun != null
          ? IyOyunColors.lerp(oyun!, other.oyun!, t)
          : (near ? oyun : other.oyun),
      modern: modern != null && other.modern != null
          ? IyModernColors.lerp(modern!, other.modern!, t)
          : (near ? modern : other.modern),
    );
  }
}
