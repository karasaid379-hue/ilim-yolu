import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import 'iy_detail.dart';
import 'iy_palette.dart';

Color _c(String css) => parseCssColor(css);
List<Color> _cs(List<String> css) => [for (final c in css) _c(c)];
List<(double, double)> _k(List<List<double>> keys) => [
  for (final k in keys) (k[0], k[1]),
];

const Color _clear = Color(0x00000000);
const String _none = '0 0 0 rgba(0,0,0,0.00)';

/// Anahtar karelerden (zaman 0–1, değer) doğrusal ara değer.
///
/// Anahtarlar zamana göre sıralı olmalıdır; [t] dışarıdaysa uç değer döner.
double keyframeValue(List<(double, double)> keys, double t) {
  if (keys.isEmpty) return 1;
  if (t <= keys.first.$1) return keys.first.$2;
  for (var i = 1; i < keys.length; i++) {
    final (t1, v1) = keys[i];
    if (t <= t1) {
      final (t0, v0) = keys[i - 1];
      final span = t1 - t0;
      return span <= 0 ? v1 : v0 + (v1 - v0) * ((t - t0) / span);
    }
  }
  return keys.last.$2;
}

/// Tokenlardaki yazı ailesi adı: `display` başlık, `body` gövde ailesi.
enum IyFontRole {
  /// Başlık ailesi (Baloo 2, Sora, Instrument Serif).
  display,

  /// Gövde ailesi (Nunito, Plus Jakarta Sans, Manrope).
  body,
}

/// Puan satırı: simge, "Puan" etiketi ve ham puan
/// (tokens.json `themes.*.score.header`).
@immutable
class IyScoreHeaderLook {
  /// Değerler.
  const IyScoreHeaderLook({
    required this.rowHeight,
    required this.rowGap,
    required this.gap,
    required this.iconSize,
    required this.iconFill,
    required this.iconStops,
    required this.iconStroke,
    required this.iconStrokeWidth,
    required this.labelSize,
    required this.labelWeight,
    required this.labelColor,
    required this.numberSize,
    required this.numberWeight,
    required this.numberFont,
    required this.numberTabular,
  });

  /// Satırın en az yüksekliği, satır ile bar arası, öğeler arası (dp).
  final double rowHeight, rowGap, gap;

  /// Yıldız simgesi boyutu (0 ise simge yok).
  final double iconSize;

  /// Simge dolgusu (dikey degrade) ve durakları.
  final List<Color> iconFill;

  /// Simge degrade durakları.
  final List<double> iconStops;

  /// Simge çizgisi ve kalınlığı (24 birimlik çizim alanında).
  final Color iconStroke;

  /// Simge çizgi kalınlığı.
  final double iconStrokeWidth;

  /// "Puan" etiketi boyutu (0 ise etiket yok) ve ağırlığı.
  final double labelSize;

  /// Etiket ağırlığı (100–900).
  final int labelWeight;

  /// Etiket rengi.
  final Color labelColor;

  /// Ham puan boyutu ve ağırlığı.
  final double numberSize;

  /// Ham puan ağırlığı (100–900).
  final int numberWeight;

  /// Ham puan yazı ailesi.
  final IyFontRole numberFont;

  /// Rakamlar eşit genişlikte mi.
  final bool numberTabular;

  IyScoreHeaderLook _with({List<Color>? iconFill, Color? labelColor}) =>
      IyScoreHeaderLook(
        rowHeight: rowHeight,
        rowGap: rowGap,
        gap: gap,
        iconSize: iconSize,
        iconFill: iconFill ?? this.iconFill,
        iconStops: iconStops,
        iconStroke: iconStroke,
        iconStrokeWidth: iconStrokeWidth,
        labelSize: labelSize,
        labelWeight: labelWeight,
        labelColor: labelColor ?? this.labelColor,
        numberSize: numberSize,
        numberWeight: numberWeight,
        numberFont: numberFont,
        numberTabular: numberTabular,
      );
}

/// "Taştı" etiketi (tokens.json `themes.*.score.tag`).
@immutable
class IyScoreTagLook {
  /// Değerler.
  const IyScoreTagLook({
    required this.text,
    required this.fill,
    required this.border,
    required this.borderWidth,
    required this.shadow,
    required this.size,
    required this.weight,
    required this.font,
    required this.padH,
    required this.padV,
    required this.minHeight,
    required this.upper,
  });

  /// Metin rengi.
  final Color text;

  /// Dolgu (dikey degrade, eşit duraklı).
  final List<Color> fill;

  /// Çerçeve.
  final Color border;

  /// Çerçeve kalınlığı.
  final double borderWidth;

  /// Gölge (yoksa saydam).
  final BoxShadow shadow;

  /// Yazı boyutu.
  final double size;

  /// Yazı ağırlığı (100–900).
  final int weight;

  /// Yazı ailesi.
  final IyFontRole font;

  /// Yatay ve dikey iç boşluk, en az yükseklik.
  final double padH, padV, minHeight;

  /// Büyük harfle yazılır mı (Türkçe kurallarıyla).
  final bool upper;

  /// Yüksek kontrast türevi için verilen alanları değiştirilmiş kopya.
  IyScoreTagLook _with({
    Color? text,
    List<Color>? fill,
    Color? border,
    double? borderWidth,
  }) => IyScoreTagLook(
    text: text ?? this.text,
    fill: fill ?? this.fill,
    border: border ?? this.border,
    borderWidth: borderWidth ?? this.borderWidth,
    shadow: shadow,
    size: size,
    weight: weight,
    font: font,
    padH: padH,
    padV: padV,
    minHeight: minHeight,
    upper: upper,
  );
}

/// Bar gövdesi: iz, katmanlar, dilimler, taşma renk dönüşümü ve ön kenar
/// ışığı (tokens.json `themes.*.score.bar`).
@immutable
class IyScoreBarLook {
  /// Değerler.
  const IyScoreBarLook({
    required this.height,
    required this.inset,
    required this.track,
    required this.trackBorder,
    required this.trackBorderWidth,
    required this.trackInset,
    required this.trackInsetHeight,
    required this.trackSolid,
    required this.raw,
    required this.rawStops,
    required this.rawEdge,
    required this.rawGlow,
    required this.rawGlowBlur,
    required this.bonus,
    required this.bonusStops,
    required this.bonusEdge,
    required this.bonusGlow,
    required this.bonusGlowBlur,
    required this.edgeHeight,
    required this.overflow,
    required this.overflowStops,
    required this.overflowFeather,
    required this.overflowEdge,
    required this.overflowEdgeWidth,
    required this.pulseMin,
    required this.pulseMax,
    required this.pulseBlurMin,
    required this.pulseBlurMax,
    required this.leadGlow,
    required this.leadWidth,
    required this.leadRest,
    required this.leadSolidWidth,
    required this.frontEdge,
    required this.frontEdgeWidth,
    required this.highlight,
    required this.highlightInset,
    required this.highlightTop,
    required this.highlightHeight,
    required this.highlightOnFill,
    required this.slice,
    required this.sliceWidth,
    required this.sweep,
    required this.sweepWidth,
    required this.sweepSkew,
  });

  /// Bar yüksekliği ve iki yandan iç girinti (dp).
  final double height, inset;

  /// İz dolgusu, çerçevesi ve kalınlığı.
  final Color track, trackBorder;

  /// İz çerçeve kalınlığı.
  final double trackBorderWidth;

  /// İzin üst iç gölgesi (çizgi) ve yüksekliği.
  final Color trackInset;

  /// İç gölge yüksekliği.
  final double trackInsetHeight;

  /// "Şeffaflığı azalt" açıkken izin opak dolgusu.
  final Color trackSolid;

  /// Ham puan dolgusu (dikey degrade).
  final List<Color> raw;

  /// Ham puan degrade durakları.
  final List<double> rawStops;

  /// Ham puanın alt kenar gölgesi ve ışıması.
  final Color rawEdge, rawGlow;

  /// Ham puan ışıma bulanıklığı.
  final double rawGlowBlur;

  /// Altın bonus katmanı.
  final List<Color> bonus;

  /// Bonus degrade durakları.
  final List<double> bonusStops;

  /// Bonusun alt kenar gölgesi ve ışıması.
  final Color bonusEdge, bonusGlow;

  /// Bonus ışıma bulanıklığı ve alt kenar yüksekliği.
  final double bonusGlowBlur, edgeHeight;

  /// Taşma tonu: dolu barın rengi sağ uçtan sola bu tona dönüşür (dikey
  /// degrade).
  final List<Color> overflow;

  /// Taşma tonu degrade durakları.
  final List<double> overflowStops;

  /// Taşma tonunun ucundaki saydamlaşma şeridi (dp).
  final double overflowFeather;

  /// "Şeffaflığı azalt" açıkken taşma ucundaki keskin çizgi ve kalınlığı.
  final Color overflowEdge;

  /// Taşma ucu çizgisinin kalınlığı.
  final double overflowEdgeWidth;

  /// Taşma nefesi: ışımanın en düşük ve en yüksek rengi.
  final Color pulseMin, pulseMax;

  /// Taşma nefesi bulanıklığı.
  final double pulseBlurMin, pulseBlurMax;

  /// Ön kenar ışığı (blur değil, yatay degrade) rengi.
  final Color leadGlow;

  /// Ön kenar ışığının genişliği (dp) ve hareket bitince inen saydamlık
  /// çarpanı (0–1).
  final double leadWidth, leadRest;

  /// "Şeffaflığı azalt" açıkken ön kenarın düz çizgisi (dp).
  final double leadSolidWidth;

  /// Dolgunun ucundaki parlak kenar (Modern) ve kalınlığı.
  final Color frontEdge;

  /// Parlak kenar kalınlığı.
  final double frontEdgeWidth;

  /// Üst parlama çizgisi.
  final Color highlight;

  /// Parlama çizgisinin yan girintisi, üstten uzaklığı ve yüksekliği.
  final double highlightInset, highlightTop, highlightHeight;

  /// Parlama yalnızca dolu kısımda mı yoksa bütün izde mi.
  final bool highlightOnFill;

  /// Soru dilimi çizgisi ve kalınlığı.
  final Color slice;

  /// Dilim çizgisi kalınlığı.
  final double sliceWidth;

  /// "Doldu!" ışık süpürmesi rengi.
  final Color sweep;

  /// Süpürme bandının bar genişliğine oranı ve eğikliği (derece).
  final double sweepWidth, sweepSkew;

  /// Yüksek kontrast türevi için verilen alanları değiştirilmiş kopya.
  IyScoreBarLook _with({
    Color? track,
    Color? trackBorder,
    double? trackBorderWidth,
    Color? trackSolid,
    List<Color>? raw,
    List<Color>? bonus,
    Color? slice,
    Color? trackInset,
  }) => IyScoreBarLook(
    height: height,
    inset: inset,
    track: track ?? this.track,
    trackBorder: trackBorder ?? this.trackBorder,
    trackBorderWidth: trackBorderWidth ?? this.trackBorderWidth,
    trackInset: trackInset ?? this.trackInset,
    trackInsetHeight: trackInsetHeight,
    trackSolid: trackSolid ?? this.trackSolid,
    raw: raw ?? this.raw,
    rawStops: rawStops,
    rawEdge: rawEdge,
    rawGlow: rawGlow,
    rawGlowBlur: rawGlowBlur,
    bonus: bonus ?? this.bonus,
    bonusStops: bonusStops,
    bonusEdge: bonusEdge,
    bonusGlow: bonusGlow,
    bonusGlowBlur: bonusGlowBlur,
    edgeHeight: edgeHeight,
    overflow: overflow,
    overflowStops: overflowStops,
    overflowFeather: overflowFeather,
    overflowEdge: overflowEdge,
    overflowEdgeWidth: overflowEdgeWidth,
    pulseMin: pulseMin,
    pulseMax: pulseMax,
    pulseBlurMin: pulseBlurMin,
    pulseBlurMax: pulseBlurMax,
    leadGlow: leadGlow,
    leadWidth: leadWidth,
    leadRest: leadRest,
    leadSolidWidth: leadSolidWidth,
    frontEdge: frontEdge,
    frontEdgeWidth: frontEdgeWidth,
    highlight: highlight,
    highlightInset: highlightInset,
    highlightTop: highlightTop,
    highlightHeight: highlightHeight,
    highlightOnFill: highlightOnFill,
    slice: slice ?? this.slice,
    sliceWidth: sliceWidth,
    sweep: sweep,
    sweepWidth: sweepWidth,
    sweepSkew: sweepSkew,
  );
}

/// Eşik işaretleri (%30/%60/%80; üç işaret): sekiz kollu yıldız (hatem)
/// (tokens.json `themes.*.score.star`).
@immutable
class IyScoreStarLook {
  /// Değerler.
  const IyScoreStarLook({
    required this.size,
    required this.centerY,
    required this.off,
    required this.offFill,
    required this.offWidth,
    required this.on,
    required this.onStops,
    required this.outline,
    required this.outlineWidth,
    required this.facet,
    required this.facetRatio,
    required this.glow,
    required this.glowRadius,
    required this.burst,
    required this.burstWidth,
    required this.burstScale,
    required this.popScale,
    required this.turnDeg,
  });

  /// İşaret çapı ve merkezinin bar üstüne göre dikey konumu (dp).
  final double size, centerY;

  /// Sönük işaretin kontur rengi ve iç dolgusu (yoksa saydam).
  final Color off, offFill;

  /// Sönük kontur kalınlığı.
  final double offWidth;

  /// Ulaşılmış işaretin dolgusu (dikey degrade).
  final List<Color> on;

  /// Dolgu degrade durakları.
  final List<double> onStops;

  /// Ulaşılmış işaretin konturu.
  final Color outline;

  /// Kontur kalınlığı.
  final double outlineWidth;

  /// İçteki kristal yüzeyi (ikinci sekizgen) rengi.
  final Color facet;

  /// Kristal yüzeyinin dış yarıçapa oranı.
  final double facetRatio;

  /// Ulaşılmış işaretin radyal ışıması.
  final Color glow;

  /// Işıma yarıçapı (işaret çapına göre).
  final double glowRadius;

  /// Eşik geçilince açılan sekizgen halka rengi.
  final Color burst;

  /// Halka kalınlığı.
  final double burstWidth;

  /// Halka ölçeği: başlangıç ve bitiş (işaret yarıçapına göre).
  final List<double> burstScale;

  /// İşaret yandığında bir kerelik büyüme: (zaman 0–1, ölçek) anahtarları.
  final List<(double, double)> popScale;

  /// Yanarken bir kerelik dönüş (derece).
  final double turnDeg;

  /// Yüksek kontrast türevi için verilen alanları değiştirilmiş kopya.
  IyScoreStarLook _with({
    Color? off,
    Color? offFill,
    double? offWidth,
    Color? outline,
    double? outlineWidth,
  }) => IyScoreStarLook(
    size: size,
    centerY: centerY,
    off: off ?? this.off,
    offFill: offFill ?? this.offFill,
    offWidth: offWidth ?? this.offWidth,
    on: on,
    onStops: onStops,
    outline: outline ?? this.outline,
    outlineWidth: outlineWidth ?? this.outlineWidth,
    facet: facet,
    facetRatio: facetRatio,
    glow: glow,
    glowRadius: glowRadius,
    burst: burst,
    burstWidth: burstWidth,
    burstScale: burstScale,
    popScale: popScale,
    turnDeg: turnDeg,
  );
}

/// Oyun rozetindeki alev (tokens.json `themes.oyun.score.badge.flame`).
@immutable
class IyStreakFlameLook {
  /// Değerler.
  const IyStreakFlameLook({
    required this.size,
    required this.fill,
    required this.stops,
    required this.stroke,
    required this.strokeWidth,
    required this.cycle,
    required this.scale,
    required this.turn,
  });

  /// Boyut.
  final double size;

  /// Dolgu degradesi ve durakları.
  final List<Color> fill;

  /// Degrade durakları.
  final List<double> stops;

  /// Kontur.
  final Color stroke;

  /// Kontur kalınlığı (24 birimlik çizim alanında).
  final double strokeWidth;

  /// Titreme döngüsü.
  final Duration cycle;

  /// Döngünün ortasındaki ölçek ve dönme genliği (derece).
  final double scale, turn;
}

/// Seri artınca rozetin çevresindeki tek seferlik efekt: Cam ışık halkası,
/// Oyun kıvılcımları (tokens.json `themes.*.score.badge.fx`).
@immutable
class IyStreakFxLook {
  /// Değerler.
  const IyStreakFxLook({
    required this.spark,
    required this.color,
    required this.glow,
    required this.size,
    required this.scale,
    required this.travel,
    required this.duration,
  });

  /// `true` ise kıvılcım, değilse halka.
  final bool spark;

  /// Renk ve ışıma.
  final Color color, glow;

  /// Kıvılcım boyutu ya da halka kalınlığı.
  final double size;

  /// Başlangıç ve bitiş ölçeği.
  final List<double> scale;

  /// Kıvılcımların gittiği uzaklık (dp).
  final double travel;

  /// Süre.
  final Duration duration;
}

/// Seri madalyonu (tokens.json `themes.*.score.badge`).
@immutable
class IyStreakBadgeLook {
  /// Değerler.
  const IyStreakBadgeLook({
    required this.height,
    required this.minWidth,
    required this.padStart,
    required this.padEnd,
    required this.gap,
    required this.textSize,
    required this.textWeight,
    required this.font,
    required this.tracking,
    required this.text,
    required this.textMax,
    required this.ladder,
    required this.fill,
    required this.fillStops,
    required this.fillMax,
    required this.fillMaxStops,
    required this.border,
    required this.borderMax,
    required this.borderWidth,
    required this.outline,
    required this.outlineWidth,
    required this.shadow,
    required this.insetHighlight,
    required this.starFrom,
    required this.starTo,
    required this.starOpacity,
    required this.glow,
    required this.glowBlurMax,
    required this.halo,
    required this.haloScale,
    required this.haloSpin,
    required this.maxGlow,
    required this.maxBlurMin,
    required this.maxBlurMax,
    required this.maxScale,
    required this.maxSpread,
    required this.maxCycle,
    required this.pop,
    required this.popTurn,
    required this.dotSize,
    required this.dotGap,
    required this.dotTop,
    required this.dotOn,
    required this.dotOff,
    required this.dotOutline,
    required this.dotOutlineWidth,
    required this.flame,
    required this.fx,
  });

  /// Hap yüksekliği, en az genişliği, baş ve son iç boşluğu, simge aralığı.
  final double height, minWidth, padStart, padEnd, gap;

  /// Yazı boyutu.
  final double textSize;

  /// Yazı ağırlığı (100–900).
  final int textWeight;

  /// Yazı ailesi.
  final IyFontRole font;

  /// Harf aralığı.
  final double tracking;

  /// Metin rengi (x2–x5) ve x6'da.
  final Color text, textMax;

  /// Oyun: dolgu seviye renklerinden (`oyun.color.streakLadder`) gelir.
  final bool ladder;

  /// Dolgu (dikey degrade) ve durakları.
  final List<Color> fill;

  /// Dolgu durakları.
  final List<double> fillStops;

  /// x6 dolgusu ve durakları.
  final List<Color> fillMax;

  /// x6 dolgu durakları.
  final List<double> fillMaxStops;

  /// Çerçeve (x2–x5 ve x6).
  final Color border, borderMax;

  /// Çerçeve kalınlığı.
  final double borderWidth;

  /// Dış kontur (Oyun lacivert) ve kalınlığı.
  final Color outline;

  /// Dış kontur kalınlığı.
  final double outlineWidth;

  /// Gölge.
  final BoxShadow shadow;

  /// Üst iç parlama çizgisi.
  final Color insetHighlight;

  /// Arkadaki Nur yıldızı çapı: x2'de ve x6'da hap yüksekliğinin katı.
  final double starFrom, starTo;

  /// Yıldızın saydamlığı (0 ise yıldız yok).
  final double starOpacity;

  /// Seviyeyle artan ışıltı rengi.
  final Color glow;

  /// x6'daki en büyük ışıltı bulanıklığı.
  final double glowBlurMax;

  /// x6 hâlesi rengi.
  final Color halo;

  /// Hâle çapı (hap yüksekliğinin katı).
  final double haloScale;

  /// x6'da ışınların bir tam dönüş süresi.
  final Duration haloSpin;

  /// x6 nabzı ışıması.
  final Color maxGlow;

  /// x6 nabzı: en düşük ve en yüksek bulanıklık, ölçek, halka yayılması.
  final double maxBlurMin, maxBlurMax, maxScale, maxSpread;

  /// x6 nabız döngüsü.
  final Duration maxCycle;

  /// Büyüme anahtarları (zaman, ölçek).
  final List<(double, double)> pop;

  /// Büyüme sırasında dönme anahtarları (zaman, derece).
  final List<(double, double)> popTurn;

  /// Basamak noktaları: çap, aralık, haptan uzaklık.
  final double dotSize, dotGap, dotTop;

  /// Dolu ve boş nokta, nokta konturu.
  final Color dotOn, dotOff, dotOutline;

  /// Nokta kontur kalınlığı.
  final double dotOutlineWidth;

  /// Oyun alevi.
  final IyStreakFlameLook? flame;

  /// Artış efekti.
  final IyStreakFxLook? fx;

  /// Yüksek kontrast türevi için verilen alanları değiştirilmiş kopya.
  IyStreakBadgeLook _with({
    Color? text,
    Color? textMax,
    List<Color>? fill,
    List<Color>? fillMax,
    Color? border,
    Color? borderMax,
    double? borderWidth,
    Color? dotOff,
    Color? insetHighlight,
  }) => IyStreakBadgeLook(
    height: height,
    minWidth: minWidth,
    padStart: padStart,
    padEnd: padEnd,
    gap: gap,
    textSize: textSize,
    textWeight: textWeight,
    font: font,
    tracking: tracking,
    text: text ?? this.text,
    textMax: textMax ?? this.textMax,
    ladder: ladder,
    fill: fill ?? this.fill,
    fillStops: fillStops,
    fillMax: fillMax ?? this.fillMax,
    fillMaxStops: fillMaxStops,
    border: border ?? this.border,
    borderMax: borderMax ?? this.borderMax,
    borderWidth: borderWidth ?? this.borderWidth,
    outline: outline,
    outlineWidth: outlineWidth,
    shadow: shadow,
    insetHighlight: insetHighlight ?? this.insetHighlight,
    starFrom: starFrom,
    starTo: starTo,
    starOpacity: starOpacity,
    glow: glow,
    glowBlurMax: glowBlurMax,
    halo: halo,
    haloScale: haloScale,
    haloSpin: haloSpin,
    maxGlow: maxGlow,
    maxBlurMin: maxBlurMin,
    maxBlurMax: maxBlurMax,
    maxScale: maxScale,
    maxSpread: maxSpread,
    maxCycle: maxCycle,
    pop: pop,
    popTurn: popTurn,
    dotSize: dotSize,
    dotGap: dotGap,
    dotTop: dotTop,
    dotOn: dotOn,
    dotOff: dotOff ?? this.dotOff,
    dotOutline: dotOutline,
    dotOutlineWidth: dotOutlineWidth,
    flame: flame,
    fx: fx,
  );
}

/// Seri bonusunun düşen yıldızı ve iniş patlaması (tokens.json
/// `themes.*.score.drop`; adlar tuvaldeki damladan kalmadır).
@immutable
class IyBonusDropLook {
  /// Değerler.
  const IyBonusDropLook({
    required this.width,
    required this.height,
    required this.fill,
    required this.stops,
    required this.stroke,
    required this.strokeWidth,
    required this.shine,
    required this.glow,
    required this.glowBlur,
    required this.round,
    required this.lift,
    required this.land,
    required this.splashWidth,
    required this.splashHeight,
    required this.splashBorder,
    required this.splashBorderWidth,
    required this.splashGlow,
    required this.splashGlowBlur,
    required this.splashTop,
    required this.splashScale,
    required this.splashPeak,
  });

  /// Damla genişliği ve yüksekliği.
  final double width, height;

  /// Dolgu degradesi ve durakları.
  final List<Color> fill;

  /// Degrade durakları.
  final List<double> stops;

  /// Kontur (16 × 22 birimlik çizim alanında kalınlık).
  final Color stroke;

  /// Kontur kalınlığı.
  final double strokeWidth;

  /// Tepe yansıması ve ışıma.
  final Color shine, glow;

  /// Işıma bulanıklığı.
  final double glowBlur;

  /// Modern: sekiz kollu yıldız yerine sade dört köşeli parıltı yıldızı.
  final bool round;

  /// Rozet merkezinden yukarı kalkış ve bar üstünden aşağı iniş payı.
  final double lift, land;

  /// Sıçrama halkası boyutu.
  final double splashWidth, splashHeight;

  /// Sıçrama çerçevesi.
  final Color splashBorder;

  /// Sıçrama çerçeve kalınlığı.
  final double splashBorderWidth;

  /// Sıçrama ışıması.
  final Color splashGlow;

  /// Sıçrama ışıma bulanıklığı ve bar üstüne göre konumu.
  final double splashGlowBlur, splashTop;

  /// Sıçrama ölçeği: başlangıç ve bitiş.
  final List<double> splashScale;

  /// Saydamlığın en yüksek olduğu an (0–1).
  final double splashPeak;
}

/// Puan barı, seri rozeti ve bonus damlası tokenları.
///
/// Değerler `design/canvas-kaynak/*-Soru.dc.html` dosyalarından okunmuştur.
/// v3/v4 eklemeleri (soru dilimleri, sekiz kollu yıldız eşikler, taşma renk
/// dönüşümü, madalyonun yıldızı, noktaları ve hâlesi) tuvalde yoktur; renkleri temanın tuvaldeki
/// değerlerinden türetilmiştir. Cam gündüzün tuvalde örneği yoktur; gündüz
/// paletinden türetilmiştir.
@immutable
class IyScoreLook extends ThemeExtension<IyScoreLook> {
  /// Bütün parçalarla.
  const IyScoreLook({
    required this.header,
    required this.tag,
    required this.bar,
    required this.star,
    required this.badge,
    required this.drop,
  });

  /// Palete göre tokenlar.
  factory IyScoreLook.forPalette(
    IyPalette palette, {
    bool highContrast = false,
  }) => highContrast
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

  // ---- Yüksek kontrast (tokens.json `highContrast.score`) ----
  //
  // Normal paletten türetilir: etiket ve metin ≥ 7:1, iz opak ve 2 dp
  // çerçeveli, ham puan dolgusu izden ≥ 3:1 ayrışır.

  IyScoreLook _highContrast({
    required Color labelColor,
    required Color tagText,
    required Color tagBorder,
    required Color track,
    required Color trackBorder,
    required List<Color> raw,
    Color? badgeText,
    Color? badgeTextMax,
    List<Color>? badgeFillMax,
    Color? starOff,
    Color? dotOff,
    double? badgeBorderWidth,
  }) => IyScoreLook(
    header: header._with(labelColor: labelColor),
    tag: tag._with(
      text: tagText,
      border: tagBorder,
      borderWidth: IyDetail.highContrastBorderWidth,
    ),
    bar: bar._with(
      track: track,
      trackInset: _clear,
      trackSolid: track,
      trackBorder: trackBorder,
      trackBorderWidth: IyDetail.highContrastBorderWidth,
      raw: raw,
      slice: trackBorder,
    ),
    star: starOff == null ? star : star._with(off: starOff),
    badge: badge._with(
      text: badgeText,
      textMax: badgeTextMax,
      fillMax: badgeFillMax,
      dotOff: dotOff,
      borderWidth: badgeBorderWidth,
    ),
    drop: drop,
  );

  static final _oyunHc = _oyun._highContrast(
    labelColor: _c('#2B4766'),
    tagText: _c('#061A33'),
    tagBorder: _c('#061A33'),
    track: _c('#E8F1FA'),
    trackBorder: _c('#061A33'),
    raw: _cs(['#2FB96A', '#0A6030']),
    badgeText: _c('#061A33'),
    badgeTextMax: _c('#061A33'),
    badgeFillMax: _cs(['#FFF6C2', '#FFD23F', '#FFB02E']),
    dotOff: _c('#8AA0B8'),
  );

  static final _camNightHc = _camNight._highContrast(
    labelColor: _c('#D6EAF8'),
    tagText: _c('#2A1C00'),
    tagBorder: _c('#FFFFFF'),
    track: _c('#021016'),
    trackBorder: _c('#FFFFFF'),
    raw: _cs(['#9FF7EE', '#4FE0D2', '#2BD4C7']),
    starOff: _c('#FFFFFF'),
    dotOff: _c('#7FA3C0'),
    badgeBorderWidth: IyDetail.highContrastBorderWidth,
  );

  static final _camDayHc = _camDay._highContrast(
    labelColor: _c('#243D4F'),
    tagText: _c('#5A4200'),
    tagBorder: _c('#8A6100'),
    track: _c('#FFFFFF'),
    trackBorder: _c('#0B3C5D'),
    raw: _cs(['#0A7F8C', '#055560', '#043E45']),
    starOff: _c('#243D4F'),
    dotOff: _c('#6A8497'),
    badgeBorderWidth: IyDetail.highContrastBorderWidth,
  );

  static final _modernHc = _modern._highContrast(
    labelColor: _c('#30495A'),
    tagText: _c('#5A4200'),
    tagBorder: _c('#8A6100'),
    track: _c('#E4F1F3'),
    trackBorder: _c('#3F5864'),
    raw: _cs(['#075A62', '#075A62']),
    badgeTextMax: _c('#5A4200'),
    starOff: _c('#30495A'),
    dotOff: _c('#8AA0AB'),
  );

  /// Puan satırı.
  final IyScoreHeaderLook header;

  /// "Taştı" etiketi.
  final IyScoreTagLook tag;

  /// Bar.
  final IyScoreBarLook bar;

  /// Eşik işaretleri (sekiz kollu yıldız).
  final IyScoreStarLook star;

  /// Seri madalyonu.
  final IyStreakBadgeLook badge;

  /// Bonus damlası.
  final IyBonusDropLook drop;

  /// Eşik işaretinin bir kerelik büyümesi (bütün temalarda aynı).
  static final _starPop = _k([
    [0, 0.7],
    [0.45, 1.18],
    [1, 1],
  ]);

  // ---- Oyun ----

  static final _oyun = IyScoreLook(
    header: IyScoreHeaderLook(
      rowHeight: 32,
      rowGap: 14,
      gap: 8,
      iconSize: 26,
      iconFill: _cs(['#FFF6C2', '#FFD23F', '#F28C00']),
      iconStops: const [0, 0.45, 1],
      iconStroke: _c('#0B2545'),
      iconStrokeWidth: 1.4,
      labelSize: 0,
      labelWeight: 600,
      labelColor: _c('#4A6584'),
      numberSize: 26,
      numberWeight: 800,
      numberFont: IyFontRole.display,
      numberTabular: false,
    ),
    tag: IyScoreTagLook(
      text: _c('#0B2545'),
      fill: _cs(['#FFCF3D', '#FFCF3D']),
      border: _c('#0B2545'),
      borderWidth: 2,
      shadow: parseCssShadow('0 3 0 #0B2545'),
      size: 15,
      weight: 800,
      font: IyFontRole.display,
      padH: 9,
      padV: 0,
      minHeight: 26,
      upper: true,
    ),
    bar: IyScoreBarLook(
      height: 20,
      inset: 6,
      track: _c('#EEF6FD'),
      trackBorder: _clear,
      trackBorderWidth: 0,
      trackInset: _c('#D5E6F3'),
      trackInsetHeight: 3,
      trackSolid: _c('#EEF6FD'),
      raw: _cs(['#5FE08C', '#249E52']),
      rawStops: const [0, 1],
      rawEdge: _c('#1F8F4A'),
      rawGlow: _c('rgba(60,207,110,0.60)'),
      rawGlowBlur: 10,
      bonus: _cs(['#FFF6C2', '#FFD23F', '#F28C00']),
      bonusStops: const [0, 0.45, 1],
      bonusEdge: _c('#D07A00'),
      bonusGlow: _c('rgba(255,190,40,0.90)'),
      bonusGlowBlur: 12,
      edgeHeight: 4,
      overflow: _cs(['#FF8FB1', '#9B7BF0', '#7556D1']),
      overflowStops: const [0, 0.55, 1],
      overflowFeather: 20,
      overflowEdge: _c('#7556D1'),
      overflowEdgeWidth: 1.5,
      pulseMin: _c('rgba(155,123,240,0.25)'),
      pulseMax: _c('rgba(155,123,240,0.70)'),
      pulseBlurMin: 4,
      pulseBlurMax: 12,
      leadGlow: _c('rgba(255,255,255,0.65)'),
      leadWidth: 24,
      leadRest: 0,
      leadSolidWidth: 2,
      frontEdge: _clear,
      frontEdgeWidth: 0,
      highlight: _c('rgba(255,255,255,0.55)'),
      highlightInset: 6,
      highlightTop: 3,
      highlightHeight: 4,
      highlightOnFill: true,
      slice: _c('rgba(11,37,69,0.18)'),
      sliceWidth: 1.5,
      sweep: _c('rgba(255,255,255,0.80)'),
      sweepWidth: 0.3,
      sweepSkew: -20,
    ),
    star: IyScoreStarLook(
      size: 18,
      centerY: 10,
      off: _c('#0B2545'),
      offFill: _c('#FFFFFF'),
      offWidth: 1.5,
      on: _cs(['#FFF7C9', '#FFD23F', '#F08A00']),
      onStops: const [0, 0.45, 1],
      outline: _c('#0B2545'),
      outlineWidth: 1.5,
      facet: _c('rgba(255,255,255,0.55)'),
      facetRatio: 0.5,
      glow: _c('rgba(255,210,63,0.95)'),
      glowRadius: 0.9,
      burst: _c('#FFD23F'),
      burstWidth: 2,
      burstScale: const [1, 2],
      popScale: _starPop,
      turnDeg: 45,
    ),
    badge: IyStreakBadgeLook(
      height: 34,
      minWidth: 0,
      padStart: 7,
      padEnd: 12,
      gap: 3,
      textSize: 21,
      textWeight: 800,
      font: IyFontRole.display,
      tracking: 0,
      text: _c('#0B2545'),
      textMax: _c('#0B2545'),
      ladder: true,
      fill: _cs(['#FFCF3D', '#FFCF3D']),
      fillStops: const [0, 1],
      fillMax: _cs(['#FFF6C2', '#FFD23F', '#F28C00']),
      fillMaxStops: const [0, 0.45, 1],
      border: _c('#FFFFFF'),
      borderMax: _c('#FFFFFF'),
      borderWidth: 2.5,
      outline: _c('#0B2545'),
      outlineWidth: 2,
      shadow: parseCssShadow('0 3 0 rgba(11,37,69,0.35)'),
      insetHighlight: _clear,
      starFrom: 1.5,
      starTo: 2.2,
      starOpacity: 1,
      glow: _c('rgba(255,210,63,0.95)'),
      glowBlurMax: 12,
      halo: _c('rgba(255,210,63,0.55)'),
      haloScale: 2.6,
      haloSpin: const Duration(milliseconds: 24000),
      maxGlow: _c('rgba(255,190,40,1.00)'),
      maxBlurMin: 4,
      maxBlurMax: 14,
      maxScale: 1.08,
      maxSpread: 0,
      maxCycle: const Duration(milliseconds: 1100),
      pop: _k([
        [0, 0.2],
        [0.4, 1.45],
        [0.65, 0.88],
        [0.82, 1.08],
        [1, 1],
      ]),
      popTurn: _k([
        [0, -12],
        [0.4, 6],
        [0.65, -3],
        [0.82, 0],
        [1, 0],
      ]),
      dotSize: 6,
      dotGap: 3,
      dotTop: 4,
      dotOn: _c('#FFD23F'),
      dotOff: _c('#D5E6F3'),
      dotOutline: _c('#0B2545'),
      dotOutlineWidth: 1,
      flame: IyStreakFlameLook(
        size: 20,
        fill: _cs(['#FFF1A8', '#FF9F1A', '#E8431C']),
        stops: const [0, 0.5, 1],
        stroke: _c('#0B2545'),
        strokeWidth: 1.3,
        cycle: const Duration(milliseconds: 700),
        scale: 1.15,
        turn: 4,
      ),
      fx: IyStreakFxLook(
        spark: true,
        color: _c('#FFFFFF'),
        glow: _c('#FFF7C2'),
        size: 6,
        scale: const [0.4, 1],
        travel: 20,
        duration: const Duration(milliseconds: 1500),
      ),
    ),
    drop: IyBonusDropLook(
      width: 20,
      height: 26,
      fill: _cs(['#FFF6C2', '#FFD23F', '#F28C00']),
      stops: const [0, 0.45, 1],
      stroke: _c('#0B2545'),
      strokeWidth: 1.4,
      shine: _c('rgba(255,255,255,0.90)'),
      glow: _c('rgba(255,190,40,0.90)'),
      glowBlur: 5,
      round: false,
      lift: 6,
      land: 4,
      splashWidth: 28,
      splashHeight: 14,
      splashBorder: _c('#FFD23F'),
      splashBorderWidth: 2.5,
      splashGlow: _c('rgba(255,190,40,0.90)'),
      splashGlowBlur: 10,
      splashTop: -4,
      splashScale: const [0.2, 2.6],
      splashPeak: 0.12,
    ),
  );

  // ---- Cam gece ----

  static final _camHeader = IyScoreHeaderLook(
    rowHeight: 32,
    rowGap: 24,
    gap: 8,
    iconSize: 20,
    iconFill: _cs(['#F6D27E', '#F6D27E']),
    iconStops: const [0, 1],
    iconStroke: _clear,
    iconStrokeWidth: 0,
    labelSize: 13,
    labelWeight: 600,
    labelColor: _c('rgba(226,244,255,0.82)'),
    numberSize: 20,
    numberWeight: 600,
    numberFont: IyFontRole.display,
    numberTabular: false,
  );

  static IyScoreTagLook _camTag({
    required String text,
    required List<String> fill,
    required String border,
    required double borderWidth,
    required String shadow,
  }) => IyScoreTagLook(
    text: _c(text),
    fill: _cs(fill),
    border: _c(border),
    borderWidth: borderWidth,
    shadow: parseCssShadow(shadow),
    size: 12,
    weight: 800,
    font: IyFontRole.body,
    padH: 9,
    padV: 3,
    minHeight: 0,
    upper: false,
  );

  static IyScoreBarLook _camBar({
    required String track,
    required String trackBorder,
    required String trackInset,
    required String trackSolid,
    required List<String> raw,
    required String rawEdge,
    required String rawGlow,
    required List<String> bonus,
    required String bonusGlow,
    required List<String> overflow,
    required String overflowEdge,
    required String pulseMin,
    required String pulseMax,
    required double pulseBlurMin,
    required double pulseBlurMax,
    required String leadGlow,
    required String highlight,
    required String slice,
  }) => IyScoreBarLook(
    height: 18,
    inset: 0,
    track: _c(track),
    trackBorder: _c(trackBorder),
    trackBorderWidth: 1,
    trackInset: _c(trackInset),
    trackInsetHeight: 1,
    trackSolid: _c(trackSolid),
    raw: _cs(raw),
    rawStops: const [0, 0.55, 1],
    rawEdge: _c(rawEdge),
    rawGlow: _c(rawGlow),
    rawGlowBlur: 12,
    bonus: _cs(bonus),
    bonusStops: const [0, 0.55, 1],
    bonusEdge: _clear,
    bonusGlow: _c(bonusGlow),
    bonusGlowBlur: 12,
    edgeHeight: 0,
    overflow: _cs(overflow),
    overflowStops: const [0, 0.5, 1],
    overflowFeather: 20,
    overflowEdge: _c(overflowEdge),
    overflowEdgeWidth: 1,
    pulseMin: _c(pulseMin),
    pulseMax: _c(pulseMax),
    pulseBlurMin: pulseBlurMin,
    pulseBlurMax: pulseBlurMax,
    leadGlow: _c(leadGlow),
    leadWidth: 32,
    leadRest: 0.3,
    leadSolidWidth: 2,
    frontEdge: _clear,
    frontEdgeWidth: 0,
    highlight: _c(highlight),
    highlightInset: 6,
    highlightTop: 3,
    highlightHeight: 1.5,
    highlightOnFill: true,
    slice: _c(slice),
    sliceWidth: 1,
    sweep: _c('rgba(255,255,255,0.80)'),
    sweepWidth: 0.3,
    sweepSkew: -20,
  );

  static IyScoreStarLook _camStar({
    required String off,
    required List<String> on,
    required String outline,
    required double outlineWidth,
    required String glow,
    required String burst,
  }) => IyScoreStarLook(
    size: 12,
    centerY: -6,
    off: _c(off),
    offFill: _clear,
    offWidth: 1.25,
    on: _cs(on),
    onStops: const [0, 1],
    outline: _c(outline),
    outlineWidth: outlineWidth,
    facet: _c('rgba(255,255,255,0.45)'),
    facetRatio: 0.5,
    glow: _c(glow),
    glowRadius: 0.9,
    burst: _c(burst),
    burstWidth: 1.5,
    burstScale: const [1, 2],
    popScale: _starPop,
    turnDeg: 45,
  );

  static IyStreakBadgeLook _camBadge({
    required String border,
    required String dotOn,
    required String dotOff,
    required String glow,
    required String halo,
    required String maxGlow,
    required double maxBlurMin,
    required double maxBlurMax,
    required String fx,
  }) => IyStreakBadgeLook(
    height: 30,
    minWidth: 48,
    padStart: 11,
    padEnd: 11,
    gap: 0,
    textSize: 16,
    textWeight: 700,
    font: IyFontRole.display,
    tracking: 0.3,
    text: _c('#3A2600'),
    textMax: _c('#3A2600'),
    ladder: false,
    fill: _cs(['rgba(255,241,196,0.90)', 'rgba(246,210,126,0.85)']),
    fillStops: const [0, 1],
    fillMax: _cs(['rgba(255,241,196,0.90)', 'rgba(246,210,126,0.85)']),
    fillMaxStops: const [0, 1],
    border: _c(border),
    borderMax: _c(border),
    borderWidth: 1,
    outline: _clear,
    outlineWidth: 0,
    shadow: parseCssShadow(_none),
    insetHighlight: _c('rgba(255,255,255,0.55)'),
    starFrom: 1.6,
    starTo: 2.3,
    starOpacity: 0.85,
    glow: _c(glow),
    glowBlurMax: 16,
    halo: _c(halo),
    haloScale: 2.6,
    haloSpin: const Duration(milliseconds: 24000),
    maxGlow: _c(maxGlow),
    maxBlurMin: maxBlurMin,
    maxBlurMax: maxBlurMax,
    maxScale: 1,
    maxSpread: 0,
    maxCycle: const Duration(milliseconds: 1200),
    pop: _k([
      [0, 0.4],
      [0.45, 1.32],
      [0.7, 0.94],
      [1, 1],
    ]),
    popTurn: _k([
      [0, 0],
      [1, 0],
    ]),
    dotSize: 5,
    dotGap: 3,
    dotTop: 4,
    dotOn: _c(dotOn),
    dotOff: _c(dotOff),
    dotOutline: _clear,
    dotOutlineWidth: 0,
    flame: null,
    fx: IyStreakFxLook(
      spark: false,
      color: _c(fx),
      glow: _clear,
      size: 1.5,
      scale: const [0.7, 1.9],
      travel: 0,
      duration: const Duration(milliseconds: 700),
    ),
  );

  static IyBonusDropLook _camDrop({
    required List<String> fill,
    required String stroke,
    required String glow,
    required String splashBorder,
    required String splashGlow,
  }) => IyBonusDropLook(
    width: 16,
    height: 22,
    fill: _cs(fill),
    stops: const [0, 0.55, 1],
    stroke: _c(stroke),
    strokeWidth: 1,
    shine: _c('rgba(255,255,255,0.85)'),
    glow: _c(glow),
    glowBlur: 6,
    round: false,
    lift: 6,
    land: 2,
    splashWidth: 24,
    splashHeight: 12,
    splashBorder: _c(splashBorder),
    splashBorderWidth: 1.5,
    splashGlow: _c(splashGlow),
    splashGlowBlur: 10,
    splashTop: -3,
    splashScale: const [0.2, 2.6],
    splashPeak: 0.12,
  );

  static final _camNight = IyScoreLook(
    header: _camHeader,
    tag: _camTag(
      text: '#3A2600',
      fill: ['#FFF1C4', '#F6D27E'],
      border: 'rgba(0,0,0,0.00)',
      borderWidth: 0,
      shadow: '0 0 14 rgba(246,210,126,0.70)',
    ),
    bar: _camBar(
      track: 'rgba(255,255,255,0.08)',
      trackBorder: 'rgba(255,255,255,0.18)',
      trackInset: 'rgba(255,255,255,0.22)',
      trackSolid: '#19344B',
      raw: ['#9FF7EE', '#2BD4C7', '#1B9C8D'],
      rawEdge: 'rgba(0,60,70,0.25)',
      rawGlow: 'rgba(43,212,199,0.60)',
      bonus: ['#FFF3CF', '#F6D27E', '#D9A032'],
      bonusGlow: 'rgba(246,210,126,0.85)',
      overflow: ['#A9D4FF', '#5B9BF0', '#2F7FD0'],
      overflowEdge: '#A9D4FF',
      pulseMin: 'rgba(91,155,240,0.25)',
      pulseMax: 'rgba(91,155,240,0.60)',
      pulseBlurMin: 8,
      pulseBlurMax: 16,
      leadGlow: 'rgba(159,247,238,0.70)',
      highlight: 'rgba(255,255,255,0.42)',
      slice: 'rgba(255,255,255,0.22)',
    ),
    star: _camStar(
      off: 'rgba(226,244,255,0.78)',
      on: ['#F3DA6E', '#C9A332'],
      outline: 'rgba(0,0,0,0.00)',
      outlineWidth: 0,
      glow: 'rgba(255,220,140,0.95)',
      burst: 'rgba(255,236,190,0.95)',
    ),
    badge: _camBadge(
      border: 'rgba(255,236,180,0.85)',
      dotOn: '#F6D27E',
      dotOff: 'rgba(255,255,255,0.25)',
      glow: 'rgba(255,226,150,0.95)',
      halo: 'rgba(246,210,126,0.45)',
      maxGlow: 'rgba(255,226,150,0.95)',
      maxBlurMin: 10,
      maxBlurMax: 30,
      fx: 'rgba(255,236,190,0.95)',
    ),
    drop: _camDrop(
      fill: ['#FFFBE8', '#F6D27E', '#D99A2B'],
      stroke: 'rgba(255,250,230,0.95)',
      glow: 'rgba(255,220,140,0.90)',
      splashBorder: 'rgba(255,240,200,0.95)',
      splashGlow: 'rgba(255,220,140,0.85)',
    ),
  );

  // ---- Cam gündüz (gündüz paletinden türetilmiştir) ----

  static final _camDay = IyScoreLook(
    header: _camHeader._with(
      iconFill: _cs(['#E0A100', '#E0A100']),
      labelColor: _c('rgba(11,37,69,0.72)'),
    ),
    tag: _camTag(
      text: '#6B4F00',
      fill: ['#FDF2D3', '#FDF2D3'],
      border: '#E0A100',
      borderWidth: 1,
      shadow: _none,
    ),
    bar: _camBar(
      track: 'rgba(255,255,255,0.38)',
      trackBorder: 'rgba(11,60,93,0.14)',
      trackInset: 'rgba(255,255,255,0.60)',
      trackSolid: '#E6F5F9',
      raw: ['#1C97A0', '#0E7C86', '#0A5A61'],
      rawEdge: 'rgba(0,40,50,0.25)',
      rawGlow: 'rgba(14,124,134,0.35)',
      bonus: ['#F6D27E', '#E0A100', '#B98500'],
      bonusGlow: 'rgba(224,161,0,0.45)',
      overflow: ['#5B93DB', '#1E5AA8', '#163F7A'],
      overflowEdge: '#FFFFFF',
      pulseMin: 'rgba(30,90,168,0.20)',
      pulseMax: 'rgba(30,90,168,0.45)',
      pulseBlurMin: 4,
      pulseBlurMax: 10,
      leadGlow: 'rgba(255,255,255,0.70)',
      highlight: 'rgba(255,255,255,0.55)',
      slice: 'rgba(11,60,93,0.18)',
    ),
    star: _camStar(
      off: 'rgba(11,37,69,0.72)',
      on: ['#F6D27E', '#E0A100'],
      outline: '#8E6C14',
      outlineWidth: 1,
      glow: 'rgba(224,161,0,0.45)',
      burst: '#E0A100',
    ),
    badge: _camBadge(
      border: '#E0A100',
      dotOn: '#E0A100',
      dotOff: 'rgba(11,60,93,0.18)',
      glow: 'rgba(224,161,0,0.55)',
      halo: 'rgba(224,161,0,0.30)',
      maxGlow: 'rgba(224,161,0,0.70)',
      maxBlurMin: 4,
      maxBlurMax: 14,
      fx: 'rgba(224,161,0,0.85)',
    ),
    drop: _camDrop(
      fill: ['#FFF1C4', '#E0A100', '#B98500'],
      stroke: 'rgba(107,79,0,0.55)',
      glow: 'rgba(224,161,0,0.55)',
      splashBorder: '#E0A100',
      splashGlow: 'rgba(224,161,0,0.45)',
    ),
  );

  // ---- Modern ----

  static final _modern = IyScoreLook(
    header: IyScoreHeaderLook(
      rowHeight: 30,
      rowGap: 21,
      gap: 8,
      iconSize: 0,
      iconFill: _cs(['#E0A100', '#E0A100']),
      iconStops: const [0, 1],
      iconStroke: _clear,
      iconStrokeWidth: 0,
      labelSize: 13,
      labelWeight: 600,
      labelColor: _c('#546B77'),
      numberSize: 22,
      numberWeight: 800,
      numberFont: IyFontRole.body,
      numberTabular: true,
    ),
    tag: IyScoreTagLook(
      text: _c('#6B4F00'),
      fill: _cs(['#FDF2D3', '#FDF2D3']),
      border: _clear,
      borderWidth: 0,
      shadow: parseCssShadow(_none),
      size: 12,
      weight: 800,
      font: IyFontRole.body,
      padH: 9,
      padV: 3,
      minHeight: 0,
      upper: false,
    ),
    bar: IyScoreBarLook(
      height: 8,
      inset: 0,
      track: _c('#E3ECEF'),
      trackBorder: _clear,
      trackBorderWidth: 0,
      trackInset: _clear,
      trackInsetHeight: 0,
      trackSolid: _c('#E3ECEF'),
      raw: _cs(['#0E7C86', '#0E7C86']),
      rawStops: const [0, 1],
      rawEdge: _clear,
      rawGlow: _clear,
      rawGlowBlur: 0,
      bonus: _cs(['#E0A100', '#E0A100']),
      bonusStops: const [0, 1],
      bonusEdge: _clear,
      bonusGlow: _clear,
      bonusGlowBlur: 0,
      edgeHeight: 0,
      overflow: _cs(['#1E5AA8', '#1E5AA8']),
      overflowStops: const [0, 1],
      overflowFeather: 20,
      overflowEdge: _c('#FFFFFF'),
      overflowEdgeWidth: 2,
      pulseMin: _c('rgba(30,90,168,0.00)'),
      pulseMax: _c('rgba(30,90,168,0.40)'),
      pulseBlurMin: 0,
      pulseBlurMax: 6,
      leadGlow: _c('rgba(255,255,255,0.75)'),
      leadWidth: 12,
      leadRest: 0,
      leadSolidWidth: 2,
      frontEdge: _c('rgba(255,255,255,0.75)'),
      frontEdgeWidth: 2,
      highlight: _clear,
      highlightInset: 0,
      highlightTop: 0,
      highlightHeight: 0,
      highlightOnFill: false,
      slice: _c('rgba(255,255,255,0.90)'),
      sliceWidth: 2,
      sweep: _c('rgba(255,255,255,0.70)'),
      sweepWidth: 0.3,
      sweepSkew: -20,
    ),
    star: IyScoreStarLook(
      size: 10,
      centerY: -5,
      off: _c('#546B77'),
      offFill: _clear,
      offWidth: 1.25,
      on: _cs(['#E0A100', '#E0A100']),
      onStops: const [0, 1],
      outline: _c('#6B4F00'),
      outlineWidth: 1,
      facet: _clear,
      facetRatio: 0.5,
      glow: _c('rgba(224,161,0,0.60)'),
      glowRadius: 0.7,
      burst: _c('#E0A100'),
      burstWidth: 1.5,
      burstScale: const [1, 2],
      popScale: _starPop,
      turnDeg: 45,
    ),
    badge: IyStreakBadgeLook(
      height: 26,
      minWidth: 0,
      padStart: 10,
      padEnd: 10,
      gap: 0,
      textSize: 14,
      textWeight: 800,
      font: IyFontRole.body,
      tracking: 0,
      text: _c('#0A5A61'),
      textMax: _c('#6B4F00'),
      ladder: false,
      fill: _cs(['#E6F4F5', '#E6F4F5']),
      fillStops: const [0, 1],
      fillMax: _cs(['#FDF2D3', '#FDF2D3']),
      fillMaxStops: const [0, 1],
      border: _c('#B9DFE2'),
      borderMax: _c('#E0A100'),
      borderWidth: 1,
      outline: _clear,
      outlineWidth: 0,
      shadow: parseCssShadow(_none),
      insetHighlight: _clear,
      starFrom: 1.3,
      starTo: 1.9,
      starOpacity: 0,
      glow: _clear,
      glowBlurMax: 0,
      halo: _clear,
      haloScale: 0,
      haloSpin: const Duration(milliseconds: 24000),
      maxGlow: _c('rgba(224,161,0,0.45)'),
      maxBlurMin: 0,
      maxBlurMax: 0,
      maxScale: 1,
      maxSpread: 5,
      maxCycle: const Duration(milliseconds: 1400),
      pop: _k([
        [0, 0.6],
        [0.6, 1.12],
        [1, 1],
      ]),
      popTurn: _k([
        [0, 0],
        [1, 0],
      ]),
      dotSize: 5,
      dotGap: 3,
      dotTop: 4,
      dotOn: _c('#0E7C86'),
      dotOff: _c('#DBE5E9'),
      dotOutline: _clear,
      dotOutlineWidth: 0,
      flame: null,
      fx: null,
    ),
    drop: IyBonusDropLook(
      width: 8,
      height: 8,
      fill: _cs(['#E0A100', '#E0A100']),
      stops: const [0, 1],
      stroke: _clear,
      strokeWidth: 0,
      shine: _clear,
      glow: _c('rgba(224,161,0,0.70)'),
      glowBlur: 6,
      round: true,
      lift: 0,
      land: 4,
      splashWidth: 16,
      splashHeight: 16,
      splashBorder: _c('#E0A100'),
      splashBorderWidth: 1.5,
      splashGlow: _clear,
      splashGlowBlur: 0,
      splashTop: -4,
      splashScale: const [0.2, 2.4],
      splashPeak: 0.15,
    ),
  );

  @override
  IyScoreLook copyWith() => this;

  /// Tokenlar temalar arasında sabit geçer: yarıdan sonra hedef.
  @override
  IyScoreLook lerp(IyScoreLook? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
