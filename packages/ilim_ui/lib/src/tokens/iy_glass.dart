import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import 'iy_detail.dart';
import 'iy_palette.dart';

Color _c(String css) => parseCssColor(css);

/// Tek bir cam yüzey tarifi.
@immutable
class GlassSpec {
  /// Cam yüzey tarifi. [blur] 0 ise gerçek bulanıklık yoktur (düz yüzey).
  const GlassSpec({
    required this.fillTop,
    required this.fillBottom,
    required this.border,
    required this.blur,
    required this.saturate,
    this.highlight,
    this.borderWidth = IyDetail.glassRimWidth,
  });

  /// Üst ve alt dolgu rengi (degrade).
  final Color fillTop, fillBottom;

  /// Çerçeve rengi.
  final Color border;

  /// Arka plan bulanıklığı (CSS blur px).
  final double blur;

  /// Doygunluk çarpanı (CSS `saturate`).
  final double saturate;

  /// Üst kenar parıltısı.
  final Color? highlight;

  /// Çerçeve kalınlığı (dp); yüksek kontrastta 2.
  final double borderWidth;

  /// Değerler arası geçiş.
  static GlassSpec lerp(GlassSpec a, GlassSpec b, double t) => GlassSpec(
    fillTop: Color.lerp(a.fillTop, b.fillTop, t)!,
    fillBottom: Color.lerp(a.fillBottom, b.fillBottom, t)!,
    border: Color.lerp(a.border, b.border, t)!,
    blur: lerpDouble(a.blur, b.blur, t)!,
    saturate: lerpDouble(a.saturate, b.saturate, t)!,
    highlight: Color.lerp(a.highlight, b.highlight, t),
    borderWidth: lerpDouble(a.borderWidth, b.borderWidth, t)!,
  );
}

/// Arka plan bulanıklığı tarifi: CSS `backdrop-filter: blur(px)
/// saturate(x)`. CSS'teki blur yarıçapı Flutter'daki sigma ile aynıdır.
@immutable
class GlassBlur {
  /// Tarif.
  const GlassBlur({required this.blur, this.saturate = 1});

  /// Bulanıklık (sigma, dp).
  final double blur;

  /// Doygunluk çarpanı.
  final double saturate;

  @override
  bool operator ==(Object other) =>
      other is GlassBlur && other.blur == blur && other.saturate == saturate;

  @override
  int get hashCode => Object.hash(blur, saturate);
}

/// Yüksek kalitede bileşenlerin kendi arka plan bulanıklığı (tuval;
/// `themes.cam.glass.backdrop`). Gece ve gündüzde aynıdır. Kart, soluk,
/// renkli ve seçili cam [GlassSpec.blur] ve [GlassSpec.saturate] kullanır.
abstract final class IyGlassBackdrop {
  /// Akıllı Rehber alt sayfası (Cam-Hazir `.sheet`).
  static const GlassBlur sheet = GlassBlur(blur: 26, saturate: 1.6);

  /// Şık (Cam-Soru).
  static const GlassBlur answer = GlassBlur(blur: 18, saturate: 1.6);

  /// Doğru / yanlış / süre doldu hapı (Cam-Soru).
  static const GlassBlur feedback = GlassBlur(blur: 16);

  /// Altın seri rozeti (Cam-Soru).
  static const GlassBlur streak = GlassBlur(blur: 12);

  /// Çip ve ikincil düğme (Cam-Ayarlar).
  static const GlassBlur control = GlassBlur(blur: 14);

  /// Anahtar yolu (Cam-Ayarlar).
  static const GlassBlur switchTrack = GlassBlur(blur: 12);

  /// Başlat küresi (Cam-Ana).
  static const GlassBlur orb = GlassBlur(blur: 14, saturate: 1.8);

  /// Soru kartı (Cam-Soru `.g`).
  static const GlassBlur questionCard = GlassBlur(blur: 22, saturate: 1.6);

  /// Tam ekran tur katmanlarının örtüsü (Cam-Soru tur sonu).
  static const GlassBlur overlay = GlassBlur(blur: 10);
}

/// Cam "küre" tarifi (büyük yuvarlak başlat düğmesi).
@immutable
class OrbSpec {
  /// Küre tarifi.
  const OrbSpec({required this.stops, required this.border});

  /// Radyal degrade durakları, merkezden dışa.
  final List<Color> stops;

  /// Çerçeve.
  final Color border;

  /// Değerler arası geçiş.
  static OrbSpec lerp(OrbSpec a, OrbSpec b, double t) => OrbSpec(
    stops: [
      for (var i = 0; i < a.stops.length; i++)
        Color.lerp(a.stops[i], b.stops[i % b.stops.length], t)!,
    ],
    border: Color.lerp(a.border, b.border, t)!,
  );
}

/// Cam yüzey tokenları. Oyun ve Modern'de bulanıklık 0'dır ve yüzeyler düz
/// renkle çizilir; "şeffaflığı azalt" açıkken Cam da [flat] değerlerine geçer.
@immutable
class IyGlass extends ThemeExtension<IyGlass> {
  /// Cam tokenları.
  const IyGlass({
    required this.surface,
    required this.subtle,
    required this.tinted,
    required this.selected,
    required this.orb,
    this.imitationUnderlay = const Color(0x00000000),
    this.realUnderlay = const Color(0x00000000),
  });

  /// Palete göre cam tarifleri. [highContrast] doğruysa yüzeyler neredeyse
  /// opaktır (palet değeri; "şeffaflığı azalt"tan bağımsız), kenarlar 2 dp'dir
  /// ve gerçek ya da taklit bulanıklık için ek koyu katman gerekmez.
  factory IyGlass.forPalette(IyPalette palette, {bool highContrast = false}) {
    if (highContrast) return _highContrast(palette);
    switch (palette) {
      case IyPalette.camNight:
        return IyGlass(
          surface: GlassSpec(
            fillTop: _c('rgba(255,255,255,0.18)'),
            fillBottom: _c('rgba(255,255,255,0.05)'),
            border: _c('rgba(255,255,255,0.22)'),
            blur: 22,
            saturate: 1.6,
            highlight: _c('rgba(255,255,255,0.38)'),
          ),
          subtle: GlassSpec(
            fillTop: _c('rgba(255,255,255,0.08)'),
            fillBottom: _c('rgba(255,255,255,0.08)'),
            border: _c('rgba(255,255,255,0.18)'),
            blur: 16,
            saturate: 1.5,
            highlight: _c('rgba(255,255,255,0.22)'),
          ),
          tinted: GlassSpec(
            fillTop: _c('rgba(94,234,212,0.50)'),
            fillBottom: _c('rgba(31,181,176,0.20)'),
            border: _c('rgba(178,255,244,0.65)'),
            blur: 22,
            saturate: 1.7,
            highlight: _c('rgba(255,255,255,0.45)'),
          ),
          // "Açık cam": seçili çip, karışık zorluk düğmesi, sıralama panosu ve
          // "ben" kutusu (Cam-Ayarlar glassOn, Cam-Siralama me kutusu).
          selected: GlassSpec(
            fillTop: _c('rgba(94,234,212,0.42)'),
            fillBottom: _c('rgba(31,181,176,0.16)'),
            border: _c('rgba(178,255,244,0.75)'),
            blur: 22,
            saturate: 1.7,
            highlight: _c('rgba(255,255,255,0.45)'),
          ),
          orb: OrbSpec(
            stops: [
              _c('rgba(255,255,255,0.50)'),
              _c('rgba(170,255,246,0.34)'),
              _c('rgba(43,212,199,0.28)'),
              _c('rgba(18,104,140,0.26)'),
              _c('rgba(8,52,84,0.34)'),
            ],
            border: _c('rgba(200,255,250,0.75)'),
          ),
          imitationUnderlay: _c('rgba(3,19,31,0.62)'),
          realUnderlay: _c('rgba(3,19,31,0.62)'),
        );
      case IyPalette.camDay:
        // Gündüzde yalnızca `surface` dolgu/çerçeve tokenı vardır
        // (`cam.gunduz`); diğer tarifler aynı ailede türetilmiştir.
        final top = _c('rgba(255,255,255,0.62)');
        final bottom = _c('rgba(255,255,255,0.38)');
        final border = _c('rgba(11,60,93,0.14)');
        // Üst iç ışık bütün gündüz camlarında vardır (`cam.gunduz.glassHighlight`,
        // `glassSubtleHighlight`): açık dolguda gece değerleri (.38, .22)
        // görünmüyordu, yalnız renkli camda ışık seçiliyordu.
        return IyGlass(
          surface: GlassSpec(
            fillTop: top,
            fillBottom: bottom,
            border: border,
            blur: 22,
            saturate: 1.6,
            highlight: _c('rgba(255,255,255,0.90)'),
          ),
          subtle: GlassSpec(
            fillTop: bottom,
            fillBottom: bottom,
            border: border,
            blur: 16,
            saturate: 1.5,
            highlight: _c('rgba(255,255,255,0.75)'),
          ),
          tinted: GlassSpec(
            fillTop: _c('rgba(94,234,212,0.50)'),
            fillBottom: _c('rgba(31,181,176,0.20)'),
            border: _c('rgba(11,60,93,0.30)'),
            blur: 22,
            saturate: 1.7,
            highlight: _c('rgba(255,255,255,0.60)'),
          ),
          selected: GlassSpec(
            fillTop: _c('rgba(94,234,212,0.42)'),
            fillBottom: _c('rgba(31,181,176,0.16)'),
            border: _c('rgba(11,60,93,0.30)'),
            blur: 22,
            saturate: 1.7,
            highlight: _c('rgba(255,255,255,0.45)'),
          ),
          orb: OrbSpec(
            stops: [
              _c('rgba(255,255,255,0.50)'),
              _c('rgba(170,255,246,0.34)'),
              _c('rgba(43,212,199,0.28)'),
              _c('rgba(18,104,140,0.26)'),
              _c('rgba(8,52,84,0.34)'),
            ],
            border: _c('rgba(11,60,93,0.30)'),
          ),
        );
      case IyPalette.oyun:
        return IyGlass.flat(
          fill: _c('#FFFFFF'),
          softFill: _c('#EEF6FD'),
          border: _c('#C9DEF0'),
        );
      case IyPalette.modern:
        return IyGlass.flat(
          fill: _c('#FFFFFF'),
          softFill: _c('#E6F4F5'),
          border: _c('#D5E1E6'),
        );
    }
  }

  static IyGlass _highContrast(IyPalette palette) {
    const w = 2.0;
    switch (palette) {
      case IyPalette.camNight:
        final border = _c('#FFFFFF');
        GlassSpec spec(String top, String bottom, {double blur = 22}) =>
            GlassSpec(
              fillTop: _c(top),
              fillBottom: _c(bottom),
              border: border,
              blur: blur,
              saturate: 1,
              borderWidth: w,
            );
        return IyGlass(
          surface: spec('rgba(16,56,96,0.96)', 'rgba(12,48,84,0.96)'),
          subtle: spec('rgba(12,46,76,0.96)', 'rgba(12,46,76,0.96)', blur: 16),
          tinted: spec('rgba(10,98,96,0.97)', 'rgba(8,84,84,0.97)'),
          selected: spec('rgba(12,110,106,0.97)', 'rgba(10,96,94,0.97)'),
          orb: OrbSpec(
            stops: [
              _c('rgba(8,96,94,0.97)'),
              _c('rgba(8,96,94,0.97)'),
              _c('rgba(8,70,88,0.97)'),
              _c('rgba(10,56,96,0.97)'),
              _c('rgba(8,40,76,0.97)'),
            ],
            border: border,
          ),
        );
      case IyPalette.camDay:
        final border = _c('#0B3C5D');
        GlassSpec spec(String top, String bottom, {double blur = 22}) =>
            GlassSpec(
              fillTop: _c(top),
              fillBottom: _c(bottom),
              border: border,
              blur: blur,
              saturate: 1,
              borderWidth: w,
            );
        return IyGlass(
          surface: spec('rgba(255,255,255,0.97)', 'rgba(250,253,255,0.97)'),
          subtle: spec(
            'rgba(240,249,253,0.97)',
            'rgba(240,249,253,0.97)',
            blur: 16,
          ),
          tinted: spec('rgba(165,232,226,0.97)', 'rgba(140,220,214,0.97)'),
          selected: spec('rgba(165,232,226,0.97)', 'rgba(150,224,218,0.97)'),
          orb: OrbSpec(
            stops: [
              _c('rgba(255,255,255,0.97)'),
              _c('rgba(214,246,243,0.97)'),
              _c('rgba(165,232,226,0.97)'),
              _c('rgba(140,220,214,0.97)'),
              _c('rgba(120,206,202,0.97)'),
            ],
            border: border,
          ),
        );
      case IyPalette.oyun:
        return IyGlass.flat(
          fill: _c('#FFFFFF'),
          softFill: _c('#E8F1FA'),
          border: _c('#061A33'),
          borderWidth: w,
        );
      case IyPalette.modern:
        return IyGlass.flat(
          fill: _c('#FFFFFF'),
          softFill: _c('#E4F1F3'),
          border: _c('#3F5864'),
          borderWidth: w,
        );
    }
  }

  /// Bulanıklıksız, opak yüzeyler (Oyun, Modern, şeffaflığı azalt).
  factory IyGlass.flat({
    required Color fill,
    required Color softFill,
    required Color border,
    double borderWidth = IyDetail.glassRimWidth,
  }) {
    GlassSpec spec(Color c) => GlassSpec(
      fillTop: c,
      fillBottom: c,
      border: border,
      blur: 0,
      saturate: 1,
      borderWidth: borderWidth,
    );
    return IyGlass(
      surface: spec(fill),
      subtle: spec(softFill),
      tinted: spec(softFill),
      selected: spec(softFill),
      orb: OrbSpec(
        stops: [fill, fill, softFill, softFill, softFill],
        border: border,
      ),
    );
  }

  /// Ana, soluk ve renkli cam ile seçili ("açık") cam ve küre.
  final GlassSpec surface, subtle, tinted, selected;

  /// Küre tarifi.
  final OrbSpec orb;

  /// Cam yüzey bulanıklıksız (taklit) çizildiğinde ve önceden bulanıklaştırılmış
  /// zemin görüntüsü yokken dolgunun altına serilen koyu katman.
  ///
  /// Bulanıklık yokken kafes çizgileri, yol ışığı, şerit süpürmesi ve yıldız
  /// ışıması yüzeyin arkasında keskin kalır; gece camında gövde metni
  /// (`text`, `textMuted`) en kötü anda 2,5:1'e iner (kart; soluk cam 2,8:1). Bu
  /// katmanla döngünün her anında ≥ 4.5:1 olur (en kötü: kart 4,76, soluk 5,80,
  /// renkli 4,56, seçili 5,34; `iy_surface_contrast_test`). Gerçek
  /// bulanıklıklı bir camın içindeki cam da bunu alır. Üst düzey gerçek camda
  /// [realUnderlay] kullanılır; opak kipte kullanılmaz; gündüz, Oyun ve
  /// Modern'de saydamdır.
  final Color imitationUnderlay;

  /// Cam yüzey gerçek bulanıklıkla (Yüksek) çizildiğinde dolgunun altına
  /// serilen koyu katman. Tuvalde yoktur. Bulanıklık zemin çizgilerini
  /// yumuşatır ama aydınlık bölgeleri (yol ışığı, şerit, aurora, nur
  /// yıldızının yayılan ışığı) karartmaz: katmansız gece kartında gövde
  /// metni döngü boyunca 3,45:1'e iniyordu; 0,45 ile 4,36, 0,55 ile renkli
  /// camın üst kenarında 4,36:1 kaldı. 0,62 ile bütün türlerde her anda
  /// ≥ 4.5:1 (`iy_surface_contrast_test`, Yüksek). Değer [imitationUnderlay]
  /// ile aynı çıktı ama ayrı ölçülür ve ayrı ayarlanır. Gündüz, Oyun ve
  /// Modern'de saydamdır.
  final Color realUnderlay;

  @override
  IyGlass copyWith({
    GlassSpec? surface,
    GlassSpec? subtle,
    GlassSpec? tinted,
    GlassSpec? selected,
    OrbSpec? orb,
    Color? imitationUnderlay,
    Color? realUnderlay,
  }) => IyGlass(
    surface: surface ?? this.surface,
    subtle: subtle ?? this.subtle,
    tinted: tinted ?? this.tinted,
    selected: selected ?? this.selected,
    orb: orb ?? this.orb,
    imitationUnderlay: imitationUnderlay ?? this.imitationUnderlay,
    realUnderlay: realUnderlay ?? this.realUnderlay,
  );

  @override
  IyGlass lerp(IyGlass? other, double t) {
    if (other == null) return this;
    return IyGlass(
      surface: GlassSpec.lerp(surface, other.surface, t),
      subtle: GlassSpec.lerp(subtle, other.subtle, t),
      tinted: GlassSpec.lerp(tinted, other.tinted, t),
      selected: GlassSpec.lerp(selected, other.selected, t),
      orb: OrbSpec.lerp(orb, other.orb, t),
      imitationUnderlay: Color.lerp(
        imitationUnderlay,
        other.imitationUnderlay,
        t,
      )!,
      realUnderlay: Color.lerp(realUnderlay, other.realUnderlay, t)!,
    );
  }
}
