import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import 'iy_palette.dart';

Color _c(String css) => parseCssColor(css);

/// Bir şık kutusunun ya da geri bildirim hapının bir durumdaki görünümü
/// (tokens.json `component.answer.*` ve `component.feedback.*`).
@immutable
class IyTileLook {
  /// Görünüm.
  const IyTileLook({
    required this.fill,
    required this.fillEnd,
    required this.border,
    required this.borderWidth,
    required this.edge,
    required this.text,
    this.highlight = const Color(0x00000000),
  });

  /// Üst ve alt dolgu (aynıysa düz renk).
  final Color fill, fillEnd;

  /// Çerçeve rengi ve kalınlığı (dp).
  final Color border;

  /// Çerçeve kalınlığı.
  final double borderWidth;

  /// Oyun'daki 3B alt kenar rengi (diğer temalarda saydam).
  final Color edge;

  /// Metin rengi.
  final Color text;

  /// Cam üst iç ışığı (`inset 0 1px 0`; `IyGlassRim.sheen`). Saydamsa yok.
  final Color highlight;

  /// Metnin arkasına koyu bir ön katman ekler (Cam gece: yarı saydam renkli
  /// dolguda 4.5:1 metin kontrastı için). Katman dolgunun üstüne biner; saydam
  /// ise değişmez.
  IyTileLook scrimmed(Color scrim) => scrim.a == 0
      ? this
      : IyTileLook(
          fill: Color.alphaBlend(scrim, fill),
          fillEnd: Color.alphaBlend(scrim, fillEnd),
          border: border,
          borderWidth: borderWidth,
          edge: edge,
          text: text,
          highlight: highlight,
        );

  /// Sönük görünüm: dolgu, çerçeve ve alt kenar [opacity] ile, metin ayrı olarak
  /// [textOpacity] ile saydamlaştırılır. Metin dolguyla birlikte sönmez; böylece
  /// metin kontrastı dolgudan bağımsız korunur.
  IyTileLook faded({required double opacity, required double textOpacity}) =>
      opacity >= 1 && textOpacity >= 1
      ? this
      : IyTileLook(
          fill: fadeColor(fill, opacity),
          fillEnd: fadeColor(fillEnd, opacity),
          border: fadeColor(border, opacity),
          borderWidth: borderWidth,
          edge: fadeColor(edge, opacity),
          text: fadeColor(text, textOpacity),
          highlight: fadeColor(highlight, opacity),
        );

  /// Değerler arası geçiş.
  static IyTileLook lerp(IyTileLook a, IyTileLook b, double t) => IyTileLook(
    fill: Color.lerp(a.fill, b.fill, t)!,
    fillEnd: Color.lerp(a.fillEnd, b.fillEnd, t)!,
    border: Color.lerp(a.border, b.border, t)!,
    borderWidth: lerpDouble(a.borderWidth, b.borderWidth, t)!,
    edge: Color.lerp(a.edge, b.edge, t)!,
    text: Color.lerp(a.text, b.text, t)!,
    highlight: Color.lerp(a.highlight, b.highlight, t)!,
  );
}

/// [color]un alfasını [opacity] ile çarpar.
Color fadeColor(Color color, double opacity) =>
    color.withValues(alpha: color.a * opacity);

const Color _clear = Color(0x00000000);

IyTileLook _look(
  String fill,
  String text, {
  String? fillEnd,
  String? border,
  double borderWidth = 0,
  String? edge,
  String? highlight,
}) => IyTileLook(
  fill: _c(fill),
  fillEnd: _c(fillEnd ?? fill),
  border: border == null ? _clear : _c(border),
  borderWidth: border == null ? 0 : borderWidth,
  edge: edge == null ? _clear : _c(edge),
  text: _c(text),
  highlight: highlight == null ? _clear : _c(highlight),
);

/// Bileşen ölçüleri ve bileşene özgü renkler (tokens.json `component`).
///
/// Değerler `design/canvas-kaynak/*.dc.html` dosyalarından okunmuştur.
/// Paletlerde ortak olan renkler [IyColors] içinde kalır.
@immutable
class IyComponents extends ThemeExtension<IyComponents> {
  /// Tüm alanlarla oluşturur; hazır paletler için [IyComponents.forPalette].
  const IyComponents({
    required this.buttonHeight,
    required this.buttonRadius,
    required this.buttonLabelSize,
    required this.secondaryHeight,
    required this.secondaryRadius,
    required this.chipHeight,
    required this.chipLabelSize,
    required this.segmentedHeight,
    required this.segmentedRadius,
    required this.segmentedPadding,
    required this.segmentedGap,
    required this.segmentedTrackRadius,
    required this.segmentedLabelSize,
    required this.switchWidth,
    required this.switchHeight,
    required this.switchKnob,
    required this.stepperButton,
    required this.stepperValueWidth,
    required this.stepperValueSize,
    required this.fieldHeight,
    required this.fieldRadius,
    required this.fieldBorderWidth,
    required this.fieldTextSize,
    required this.fieldNumericTextSize,
    required this.feedbackHeight,
    required this.feedbackRadius,
    required this.feedbackLabelSize,
    required this.timerHeight,
    required this.timerPadding,
    required this.timerLowThreshold,
    required this.answerHeight,
    required this.answerRadius,
    required this.answerKeySize,
    required this.answerLabelSize,
    required this.countdownSize,
    required this.countdownNumberSize,
    required this.startSize,
    required this.startRing,
    required this.startLabelSize,
    required this.chipDepth,
    required this.segmentedDepth,
    required this.readingOpacity,
    required this.dimOpacity,
    required this.readingTextOpacity,
    required this.dimTextOpacity,
    required this.fieldFill,
    required this.fieldBorder,
    required this.fieldFillNumeric,
    required this.fieldBorderNumeric,
    required this.fieldFocusBorder,
    required this.switchOnTrack,
    required this.switchOnEdge,
    required this.switchOffTrack,
    required this.switchOffEdge,
    required this.switchKnobColor,
    required this.switchKnobEnd,
    required this.switchKnobShadow,
    required this.switchOnGlow,
    required this.segmentedSelectedShadow,
    required this.segmentedTrack,
    required this.segmentedSelectedFill,
    required this.segmentedSelectedEdge,
    required this.segmentedSelectedText,
    required this.segmentedUnselectedText,
    required this.timerTrack,
    required this.timerFill,
    required this.timerFillEnd,
    required this.timerLowFill,
    required this.timerLowFillEnd,
    required this.timerGlow,
    required this.timerLowGlow,
    required this.startHighlight,
    required this.startRingTrack,
    required this.startShadow,
    required this.startHalo,
    required this.keyFill,
    required this.keyBorder,
    required this.keyText,
    required this.keyResultFill,
    required this.keyResultBorder,
    required this.keyCorrectText,
    required this.keyWrongText,
    required this.answerIdle,
    required this.answerCorrect,
    required this.answerReveal,
    required this.answerWrong,
    required this.answerDim,
    required this.feedbackCorrect,
    required this.feedbackWrong,
    required this.feedbackLate,
  });

  /// Palete göre bileşen tokenları. [highContrast] doğruysa yüksek kontrast
  /// türevi döner: durum dolguları opak, kenarlar ≥ 2 dp, metin ≥ 7:1.
  factory IyComponents.forPalette(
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

  /// Cam gece'de yarı saydam renkli dolguların (doğru/yanlış şık, geri bildirim
  /// hapı, renkli cam düğme ve hap) üstüne bindirilen koyu ön katman. Tuvaldeki
  /// dolgu rengi korunur, yalnızca metin kontrastı 4.5:1'e çıkarılır
  /// (en kötü durum 4.7:1). Diğer paletlerde saydamdır. Yüksek kontrastta
  /// dolgular opaktır; katman gerekmez ([highContrast]).
  static Color textScrim(IyPalette palette, {bool highContrast = false}) =>
      !highContrast && palette == IyPalette.camNight
      ? _c('rgba(3,19,31,0.15)')
      : _clear;

  /// Başlat küresindeki alt yazının (11,5 dp gövde metni) altına serilen ince
  /// katman. Küre degradesi ve iç gölgesi alt yazının altında tuvalde 4.5:1'in
  /// biraz altına iner (çizimden ölçülen en kötü: Cam gece 4.42, Cam gündüz
  /// 4.30, Modern 4.34); katman yalnızca metnin kapladığı alana serilir ve
  /// küreyi değiştirmez (katmanla en kötü: Cam gece 4.67, Cam gündüz 5.13,
  /// Modern 4.88; `iy_start_button_contrast_test`). Açık metinde koyu, koyu
  /// metinde açık katmandır; Oyun'da (opak yeşil küre, koyu metin) saydamdır.
  static Color startSubtitleScrim(
    IyPalette palette, {
    bool highContrast = false,
  }) => highContrast
      ? _clear
      : switch (palette) {
          IyPalette.oyun => _clear,
          IyPalette.camNight => _c('rgba(3,19,31,0.18)'),
          IyPalette.camDay => _c('rgba(255,255,255,0.12)'),
          IyPalette.modern => _c('rgba(3,19,31,0.08)'),
        };

  // ---- Ölçüler (dp) ----

  /// Birincil düğme yüksekliği, köşesi ve etiket boyutu.
  final double buttonHeight, buttonRadius, buttonLabelSize;

  /// İkincil düğme yüksekliği ve köşesi.
  final double secondaryHeight, secondaryRadius;

  /// Hap yüksekliği ve etiket boyutu.
  final double chipHeight, chipLabelSize;

  /// Segmentli seçici: seçenek yüksekliği ve köşesi, iç boşluk, aralık, kap
  /// köşesi, etiket boyutu.
  final double segmentedHeight,
      segmentedRadius,
      segmentedPadding,
      segmentedGap,
      segmentedTrackRadius,
      segmentedLabelSize;

  /// Anahtar: genişlik, yükseklik ve düğme çapı.
  final double switchWidth, switchHeight, switchKnob;

  /// Sayı ayarlayıcı: düğme boyutu, değer genişliği ve yazı boyutu.
  final double stepperButton, stepperValueWidth, stepperValueSize;

  /// Metin alanı: yükseklik, köşe, çerçeve kalınlığı, yazı boyutları.
  final double fieldHeight,
      fieldRadius,
      fieldBorderWidth,
      fieldTextSize,
      fieldNumericTextSize;

  /// Geri bildirim hapı: en az yükseklik, köşe, etiket boyutu.
  final double feedbackHeight, feedbackRadius, feedbackLabelSize;

  /// Süre çubuğu: yükseklik, iç boşluk ve rengin değiştiği kalan oran.
  final double timerHeight, timerPadding, timerLowThreshold;

  /// Şık kutusu: en az yükseklik, köşe, harf rozeti boyutu, yazı boyutu.
  final double answerHeight, answerRadius, answerKeySize, answerLabelSize;

  /// Geri sayım: çap ve rakam boyutu.
  final double countdownSize, countdownNumberSize;

  /// Büyük başlat düğmesi: çap, Oyun'da beyaz halka kalınlığı, etiket boyutu.
  final double startSize, startRing, startLabelSize;

  /// Oyun: hap, sayı ayarlayıcı ve seçili segmentin 3B alt kenar kalınlığı
  /// (diğer temalarda 0).
  final double chipDepth, segmentedDepth;

  /// Okuma süresindeki ve sönük şıkların dolgu, çerçeve ve rozet saydamlığı
  /// (tuvaldeki değer).
  final double readingOpacity, dimOpacity;

  /// Aynı şıklardaki metnin ve rozet harfinin saydamlığı. Tuvalde metin de
  /// dolguyla birlikte sönüyordu; metin kontrastı 4.5:1 altına düştüğü için
  /// metin ayrı, daha yüksek bir değerle çizilir (tokens.json `$aciklama`).
  final double readingTextOpacity, dimTextOpacity;

  // ---- Renkler ----

  /// Metin alanı dolgusu, çerçevesi, sayı alanı dolgusu ve çerçevesi, odak.
  final Color fieldFill,
      fieldBorder,
      fieldFillNumeric,
      fieldBorderNumeric,
      fieldFocusBorder;

  /// Anahtar renkleri.
  final Color switchOnTrack,
      switchOnEdge,
      switchOffTrack,
      switchOffEdge,
      switchKnobColor,
      switchKnobEnd;

  /// Anahtar düğmesinin gölgesi ve açıkken yolun ışıması (yoksa saydam).
  final BoxShadow switchKnobShadow, switchOnGlow;

  /// Seçili segmentin gölgesi (yoksa saydam).
  final BoxShadow segmentedSelectedShadow;

  /// Segmentli seçici renkleri.
  final Color segmentedTrack,
      segmentedSelectedFill,
      segmentedSelectedEdge,
      segmentedSelectedText,
      segmentedUnselectedText;

  /// Süre çubuğu renkleri.
  final Color timerTrack,
      timerFill,
      timerFillEnd,
      timerLowFill,
      timerLowFillEnd,
      timerGlow,
      timerLowGlow;

  /// Büyük başlat düğmesi renkleri.
  final Color startHighlight, startRingTrack, startShadow, startHalo;

  /// Şık harf rozeti: boşta dolgu, çerçeve ve harf; sonuç durumunda dolgu ve
  /// çerçeve; doğru ve yanlış harf rengi.
  final Color keyFill,
      keyBorder,
      keyText,
      keyResultFill,
      keyResultBorder,
      keyCorrectText,
      keyWrongText;

  /// Şık durumları.
  final IyTileLook answerIdle,
      answerCorrect,
      answerReveal,
      answerWrong,
      answerDim;

  /// Geri bildirim hapı durumları.
  final IyTileLook feedbackCorrect, feedbackWrong, feedbackLate;

  // ---- Paletler ----

  static final _oyun = IyComponents(
    buttonHeight: 60,
    buttonRadius: 22,
    buttonLabelSize: 24,
    secondaryHeight: 52,
    secondaryRadius: 18,
    chipHeight: 48,
    chipLabelSize: 14.5,
    segmentedHeight: 40,
    segmentedRadius: 12,
    segmentedPadding: 4,
    segmentedGap: 4,
    segmentedTrackRadius: 16,
    segmentedLabelSize: 14,
    switchWidth: 56,
    switchHeight: 34,
    switchKnob: 26,
    stepperButton: 48,
    stepperValueWidth: 40,
    stepperValueSize: 28,
    fieldHeight: 52,
    fieldRadius: 16,
    fieldBorderWidth: 3,
    fieldTextSize: 19,
    fieldNumericTextSize: 28,
    feedbackHeight: 50,
    feedbackRadius: 999,
    feedbackLabelSize: 24,
    timerHeight: 18,
    timerPadding: 3,
    timerLowThreshold: 0.3,
    answerHeight: 60,
    answerRadius: 20,
    answerKeySize: 36,
    answerLabelSize: 18,
    countdownSize: 230,
    countdownNumberSize: 110,
    startSize: 196,
    startRing: 9,
    startLabelSize: 34,
    chipDepth: 4,
    segmentedDepth: 3,
    readingOpacity: 0.6,
    dimOpacity: 0.5,
    readingTextOpacity: 0.8,
    dimTextOpacity: 0.8,
    fieldFill: _c('#F3F9FF'),
    fieldBorder: _c('#D5E6F3'),
    fieldFillNumeric: _c('#FFFAF0'),
    fieldBorderNumeric: _c('#FFCF3D'),
    fieldFocusBorder: _c('#1673C9'),
    switchOnTrack: _c('#3CCF6E'),
    switchOnEdge: _c('#24A052'),
    switchOffTrack: _c('#C7D9EA'),
    switchOffEdge: _c('#A9C1D8'),
    switchKnobColor: _c('#FFFFFF'),
    switchKnobEnd: _c('#FFFFFF'),
    switchKnobShadow: parseCssShadow('0 3 0 rgba(11,37,69,0.25)'),
    switchOnGlow: const BoxShadow(color: _clear),
    segmentedSelectedShadow: const BoxShadow(color: _clear),
    segmentedTrack: _c('#EEF6FD'),
    segmentedSelectedFill: _c('#2FD3C9'),
    segmentedSelectedEdge: _c('#1A9F97'),
    segmentedSelectedText: _c('#0B2545'),
    segmentedUnselectedText: _c('#4A6584'),
    // Tuvalde iz rgba(255,255,255,.30) (dolgu/iz 1.95:1); A6: koyu kuyu.
    timerTrack: _c('rgba(4,34,74,0.45)'),
    timerFill: _c('#FFCF3D'),
    timerFillEnd: _c('#FFCF3D'),
    timerLowFill: _c('#FF6B57'),
    timerLowFillEnd: _c('#FF6B57'),
    timerGlow: _clear,
    timerLowGlow: _clear,
    startHighlight: _c('#3CCF6E'),
    startRingTrack: _c('#FFFFFF'),
    startShadow: _c('rgba(11,37,69,0.25)'),
    startHalo: _clear,
    keyFill: _c('#5AA9F5'),
    keyBorder: _clear,
    keyText: _c('#0B2545'),
    keyResultFill: _c('#FFFFFF'),
    keyResultBorder: _clear,
    keyCorrectText: _c('#0B2545'),
    keyWrongText: _c('#0B2545'),
    answerIdle: _look('#FFFFFF', '#0B2545', edge: '#C9DEF0'),
    answerCorrect: _look('#178543', '#FFFFFF', edge: '#0F5F2F'),
    answerReveal: _look(
      '#E3F9EA',
      '#0B2545',
      border: '#3CCF6E',
      borderWidth: 3,
      edge: '#24A052',
    ),
    answerWrong: _look('#C8303D', '#FFFFFF', edge: '#94202B'),
    answerDim: _look('#FFFFFF', '#0B2545', edge: '#C9DEF0'),
    feedbackCorrect: _look('#178543', '#FFFFFF', edge: '#0F5F2F'),
    feedbackWrong: _look('#C8303D', '#FFFFFF', edge: '#94202B'),
    feedbackLate: _look('#FFCF3D', '#0B2545', edge: '#D9A514'),
  );

  static final _camNight = IyComponents(
    buttonHeight: 56,
    buttonRadius: 18,
    buttonLabelSize: 17,
    secondaryHeight: 48,
    secondaryRadius: 16,
    chipHeight: 48,
    chipLabelSize: 14,
    segmentedHeight: 38,
    segmentedRadius: 11,
    segmentedPadding: 3,
    segmentedGap: 3,
    segmentedTrackRadius: 14,
    segmentedLabelSize: 13.5,
    switchWidth: 54,
    switchHeight: 32,
    switchKnob: 24,
    stepperButton: 48,
    stepperValueWidth: 42,
    stepperValueSize: 22,
    fieldHeight: 50,
    fieldRadius: 15,
    fieldBorderWidth: 1,
    fieldTextSize: 17,
    fieldNumericTextSize: 20,
    feedbackHeight: 44,
    feedbackRadius: 999,
    feedbackLabelSize: 16,
    timerHeight: 12,
    timerPadding: 2,
    timerLowThreshold: 0.3,
    answerHeight: 60,
    answerRadius: 18,
    answerKeySize: 32,
    answerLabelSize: 16.5,
    countdownSize: 212,
    countdownNumberSize: 92,
    startSize: 196,
    startRing: 0,
    startLabelSize: 21,
    chipDepth: 0,
    segmentedDepth: 0,
    readingOpacity: 0.6,
    dimOpacity: 1,
    readingTextOpacity: 0.7,
    dimTextOpacity: 1,
    fieldFill: _c('rgba(255,255,255,0.08)'),
    fieldBorder: _c('rgba(255,255,255,0.18)'),
    fieldFillNumeric: _c('rgba(255,255,255,0.08)'),
    fieldBorderNumeric: _c('rgba(255,255,255,0.18)'),
    fieldFocusBorder: _c('#7FE7DC'),
    switchOnTrack: _c('rgba(94,234,212,0.55)'),
    switchOnEdge: _c('rgba(178,255,244,0.80)'),
    switchOffTrack: _c('rgba(255,255,255,0.12)'),
    switchOffEdge: _c('rgba(255,255,255,0.26)'),
    switchKnobColor: _c('#FFFFFF'),
    switchKnobEnd: _c('#D9F3FF'),
    switchKnobShadow: parseCssShadow('0 2 6 rgba(0,0,0,0.35)'),
    switchOnGlow: parseCssShadow('0 0 16 rgba(43,212,199,0.45)'),
    segmentedSelectedShadow: parseCssShadow('0 2 10 rgba(0,0,0,0.18)'),
    segmentedTrack: _c('rgba(255,255,255,0.08)'),
    segmentedSelectedFill: _c('rgba(255,255,255,0.88)'),
    segmentedSelectedEdge: _clear,
    segmentedSelectedText: _c('#05324A'),
    segmentedUnselectedText: _c('rgba(226,244,255,0.88)'),
    timerTrack: _c('rgba(255,255,255,0.08)'),
    timerFill: _c('#8FD8FF'),
    timerFillEnd: _c('#7FE7DC'),
    timerLowFill: _c('#F6D27E'),
    timerLowFillEnd: _c('#F2A93B'),
    timerGlow: _c('rgba(127,231,220,0.70)'),
    timerLowGlow: _c('rgba(246,210,126,0.80)'),
    startHighlight: _c('rgba(255,255,255,0.60)'),
    startRingTrack: _clear,
    startShadow: _c('rgba(0,10,25,0.45)'),
    startHalo: _c('rgba(143,216,255,0.50)'),
    keyFill: _c('rgba(255,255,255,0.14)'),
    keyBorder: _c('rgba(255,255,255,0.28)'),
    keyText: _c('#F2FBFF'),
    keyResultFill: _c('rgba(255,255,255,0.92)'),
    keyResultBorder: _clear,
    keyCorrectText: _c('#0F7A4F'),
    keyWrongText: _c('#B4232F'),
    answerIdle: _look(
      'rgba(255,255,255,0.16)',
      '#F2FBFF',
      fillEnd: 'rgba(255,255,255,0.05)',
      border: 'rgba(255,255,255,0.24)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.30)',
    ),
    answerCorrect: _look(
      'rgba(74,222,128,0.55)',
      '#FFFFFF',
      fillEnd: 'rgba(22,140,90,0.42)',
      border: 'rgba(190,255,215,0.85)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.50)',
    ),
    answerReveal: _look(
      'rgba(34,197,94,0.18)',
      '#FFFFFF',
      border: 'rgba(134,239,172,0.90)',
      borderWidth: 2,
      highlight: 'rgba(255,255,255,0.30)',
    ),
    answerWrong: _look(
      'rgba(248,113,113,0.60)',
      '#FFFFFF',
      fillEnd: 'rgba(170,30,45,0.48)',
      border: 'rgba(255,200,205,0.85)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.45)',
    ),
    answerDim: _look(
      'rgba(255,255,255,0.04)',
      'rgba(242,251,255,0.55)',
      border: 'rgba(255,255,255,0.12)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.12)',
    ),
    feedbackCorrect: _look(
      'rgba(74,222,128,0.55)',
      '#FFFFFF',
      fillEnd: 'rgba(22,140,90,0.40)',
      border: 'rgba(190,255,215,0.80)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.50)',
    ),
    feedbackWrong: _look(
      'rgba(248,113,113,0.60)',
      '#FFFFFF',
      fillEnd: 'rgba(170,30,45,0.45)',
      border: 'rgba(255,200,205,0.80)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.45)',
    ),
    feedbackLate: _look(
      'rgba(250,204,21,0.55)',
      '#FFFFFF',
      fillEnd: 'rgba(180,120,10,0.40)',
      border: 'rgba(255,236,170,0.80)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.45)',
    ),
  );

  /// Cam gündüz: tuvalde gündüz bileşen örneği yoktur; değerler gündüz
  /// paletinin renklerinden (`cam.gunduz`) türetilmiştir.
  static final _camDay = IyComponents(
    buttonHeight: 56,
    buttonRadius: 18,
    buttonLabelSize: 17,
    secondaryHeight: 48,
    secondaryRadius: 16,
    chipHeight: 48,
    chipLabelSize: 14,
    segmentedHeight: 38,
    segmentedRadius: 11,
    segmentedPadding: 3,
    segmentedGap: 3,
    segmentedTrackRadius: 14,
    segmentedLabelSize: 13.5,
    switchWidth: 54,
    switchHeight: 32,
    switchKnob: 24,
    stepperButton: 48,
    stepperValueWidth: 42,
    stepperValueSize: 22,
    fieldHeight: 50,
    fieldRadius: 15,
    fieldBorderWidth: 1,
    fieldTextSize: 17,
    fieldNumericTextSize: 20,
    feedbackHeight: 44,
    feedbackRadius: 999,
    feedbackLabelSize: 16,
    timerHeight: 12,
    timerPadding: 2,
    timerLowThreshold: 0.3,
    answerHeight: 60,
    answerRadius: 18,
    answerKeySize: 32,
    answerLabelSize: 16.5,
    countdownSize: 212,
    countdownNumberSize: 92,
    startSize: 196,
    startRing: 0,
    startLabelSize: 21,
    chipDepth: 0,
    segmentedDepth: 0,
    readingOpacity: 0.6,
    dimOpacity: 1,
    readingTextOpacity: 0.7,
    dimTextOpacity: 1,
    fieldFill: _c('rgba(255,255,255,0.62)'),
    fieldBorder: _c('rgba(11,60,93,0.14)'),
    fieldFillNumeric: _c('rgba(255,255,255,0.62)'),
    fieldBorderNumeric: _c('rgba(11,60,93,0.14)'),
    fieldFocusBorder: _c('#0E7C86'),
    switchOnTrack: _c('#0E7C86'),
    switchOnEdge: _c('#0A5A61'),
    switchOffTrack: _c('rgba(11,60,93,0.18)'),
    switchOffEdge: _c('rgba(11,60,93,0.45)'),
    switchKnobColor: _c('#FFFFFF'),
    switchKnobEnd: _c('#FFFFFF'),
    switchKnobShadow: parseCssShadow('0 2 6 rgba(0,0,0,0.35)'),
    switchOnGlow: const BoxShadow(color: _clear),
    segmentedSelectedShadow: const BoxShadow(color: _clear),
    segmentedTrack: _c('rgba(255,255,255,0.38)'),
    segmentedSelectedFill: _c('#0A5A61'),
    segmentedSelectedEdge: _clear,
    segmentedSelectedText: _c('#FFFFFF'),
    segmentedUnselectedText: _c('#0B2545'),
    timerTrack: _c('rgba(11,60,93,0.12)'),
    timerFill: _c('#0E7C86'),
    timerFillEnd: _c('#0A5A61'),
    timerLowFill: _c('#C0392B'),
    timerLowFillEnd: _c('#C0392B'),
    timerGlow: _clear,
    timerLowGlow: _clear,
    startHighlight: _c('rgba(255,255,255,0.60)'),
    startRingTrack: _clear,
    startShadow: _c('rgba(0,10,25,0.45)'),
    startHalo: _c('rgba(11,60,93,0.30)'),
    keyFill: _c('rgba(255,255,255,0.62)'),
    keyBorder: _c('rgba(11,60,93,0.28)'),
    keyText: _c('#0B2545'),
    keyResultFill: _c('#FFFFFF'),
    keyResultBorder: _clear,
    keyCorrectText: _c('#1B7F53'),
    keyWrongText: _c('#C0392B'),
    answerIdle: _look(
      'rgba(255,255,255,0.62)',
      '#0B2545',
      fillEnd: 'rgba(255,255,255,0.38)',
      border: 'rgba(11,60,93,0.14)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.90)',
    ),
    answerCorrect: _look(
      'rgba(74,222,128,0.46)',
      '#0B2545',
      fillEnd: 'rgba(27,127,83,0.26)',
      border: 'rgba(27,127,83,0.55)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.85)',
    ),
    answerReveal: _look(
      'rgba(222,244,232,0.70)',
      '#0B2545',
      fillEnd: 'rgba(186,230,207,0.46)',
      border: '#1B7F53',
      borderWidth: 2,
      highlight: 'rgba(255,255,255,0.90)',
    ),
    answerWrong: _look(
      'rgba(248,113,113,0.46)',
      '#0B2545',
      fillEnd: 'rgba(192,57,43,0.24)',
      border: 'rgba(192,57,43,0.50)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.85)',
    ),
    answerDim: _look(
      'rgba(255,255,255,0.42)',
      'rgba(11,37,69,0.72)',
      fillEnd: 'rgba(255,255,255,0.24)',
      border: 'rgba(11,60,93,0.10)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.60)',
    ),
    feedbackCorrect: _look(
      'rgba(74,222,128,0.50)',
      '#0B2545',
      fillEnd: 'rgba(27,127,83,0.30)',
      border: 'rgba(27,127,83,0.55)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.85)',
    ),
    feedbackWrong: _look(
      'rgba(248,113,113,0.50)',
      '#0B2545',
      fillEnd: 'rgba(192,57,43,0.28)',
      border: 'rgba(192,57,43,0.50)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.85)',
    ),
    feedbackLate: _look(
      'rgba(250,204,21,0.55)',
      '#0B2545',
      fillEnd: 'rgba(224,161,0,0.30)',
      border: 'rgba(185,133,0,0.55)',
      borderWidth: 1,
      highlight: 'rgba(255,255,255,0.85)',
    ),
  );

  static final _modern = IyComponents(
    buttonHeight: 56,
    buttonRadius: 16,
    buttonLabelSize: 17,
    secondaryHeight: 50,
    secondaryRadius: 16,
    chipHeight: 48,
    chipLabelSize: 14,
    segmentedHeight: 38,
    segmentedRadius: 10,
    segmentedPadding: 3,
    segmentedGap: 2,
    segmentedTrackRadius: 12,
    segmentedLabelSize: 13.5,
    switchWidth: 50,
    switchHeight: 30,
    switchKnob: 24,
    stepperButton: 48,
    stepperValueWidth: 40,
    stepperValueSize: 18,
    fieldHeight: 52,
    fieldRadius: 14,
    fieldBorderWidth: 1,
    fieldTextSize: 17,
    fieldNumericTextSize: 28,
    feedbackHeight: 40,
    feedbackRadius: 12,
    feedbackLabelSize: 15,
    timerHeight: 8,
    timerPadding: 0,
    timerLowThreshold: 0.3,
    answerHeight: 58,
    answerRadius: 16,
    answerKeySize: 30,
    answerLabelSize: 16.5,
    countdownSize: 132,
    countdownNumberSize: 64,
    startSize: 184,
    startRing: 0,
    startLabelSize: 20,
    chipDepth: 0,
    segmentedDepth: 0,
    readingOpacity: 0.6,
    dimOpacity: 0.45,
    readingTextOpacity: 0.7,
    dimTextOpacity: 0.7,
    fieldFill: _c('#FFFFFF'),
    fieldBorder: _c('#D5E1E6'),
    fieldFillNumeric: _c('#FFFFFF'),
    fieldBorderNumeric: _c('#D5E1E6'),
    fieldFocusBorder: _c('#0E7C86'),
    switchOnTrack: _c('#0E7C86'),
    switchOnEdge: _c('#0E7C86'),
    switchOffTrack: _c('#CFDBE0'),
    switchOffEdge: _c('#CFDBE0'),
    switchKnobColor: _c('#FFFFFF'),
    switchKnobEnd: _c('#FFFFFF'),
    switchKnobShadow: parseCssShadow('0 1 3 rgba(15,36,48,0.25)'),
    switchOnGlow: const BoxShadow(color: _clear),
    segmentedSelectedShadow: parseCssShadow('0 1 3 rgba(15,36,48,0.14)'),
    segmentedTrack: _c('#EEF3F5'),
    segmentedSelectedFill: _c('#FFFFFF'),
    segmentedSelectedEdge: _clear,
    segmentedSelectedText: _c('#0E7C86'),
    segmentedUnselectedText: _c('#546B77'),
    timerTrack: _c('#E3ECEF'),
    timerFill: _c('#0E7C86'),
    timerFillEnd: _c('#0E7C86'),
    // Tuvalde #E0A100 (iz üstünde 1.89:1); A6: #8A6100.
    timerLowFill: _c('#8A6100'),
    timerLowFillEnd: _c('#8A6100'),
    timerGlow: _clear,
    timerLowGlow: _clear,
    startHighlight: _c('#1C97A0'),
    startRingTrack: _c('#CFDDE2'),
    startShadow: _c('rgba(10,90,97,0.28)'),
    startHalo: _clear,
    keyFill: _clear,
    keyBorder: _c('#C3D2D9'),
    keyText: _c('#546B77'),
    keyResultFill: _clear,
    keyResultBorder: _c('#FFFFFF'),
    keyCorrectText: _c('#FFFFFF'),
    keyWrongText: _c('#FFFFFF'),
    answerIdle: _look('#FFFFFF', '#0F2430', border: '#D5E1E6', borderWidth: 1),
    answerCorrect: _look(
      '#1B7F53',
      '#FFFFFF',
      border: '#1B7F53',
      borderWidth: 1,
    ),
    answerReveal: _look(
      '#E3F3EA',
      '#0F2430',
      border: '#1B7F53',
      borderWidth: 2,
    ),
    answerWrong: _look('#C0392B', '#FFFFFF', border: '#C0392B', borderWidth: 1),
    answerDim: _look('#FFFFFF', '#0F2430', border: '#E3ECEF', borderWidth: 1),
    feedbackCorrect: _look('#E3F3EA', '#14643F'),
    feedbackWrong: _look('#FBE9E7', '#A3261B'),
    feedbackLate: _look('#FDF2D3', '#6B4F00'),
  );

  // ---- Yüksek kontrast türevleri (tokens.json `highContrast.component`) ----
  //
  // Ölçüler (boyut, köşe, yazı) normal paletle aynıdır; değişen yalnızca renk,
  // saydamlık ve kenar kalınlığıdır. Durum dolguları opaktır; doğru ve yanlış
  // renk + ikon + metinle verilir (widget tarafı). Kenarlar ≥ 2 dp.

  static final _oyunHc = _oyun._with(
    fieldFill: _c('#FFFFFF'),
    fieldBorder: _c('#061A33'),
    fieldFillNumeric: _c('#FFFFFF'),
    fieldBorderNumeric: _c('#061A33'),
    fieldFocusBorder: _c('#0A3A78'),
    switchOnTrack: _c('#0A6030'),
    switchOnEdge: _c('#06401F'),
    switchOffTrack: _c('#5B7391'),
    switchOffEdge: _c('#061A33'),
    segmentedTrack: _c('#E8F1FA'),
    segmentedSelectedFill: _c('#2FD3C9'),
    segmentedSelectedEdge: _c('#061A33'),
    segmentedSelectedText: _c('#061A33'),
    segmentedUnselectedText: _c('#2B4766'),
    timerTrack: _c('#04224A'),
    timerFill: _c('#FFCF3D'),
    timerFillEnd: _c('#FFCF3D'),
    timerLowFill: _c('#FF8A75'),
    timerLowFillEnd: _c('#FF8A75'),
    startHighlight: _c('#52DB82'),
    keyBorder: _c('#061A33'),
    keyResultBorder: _c('#061A33'),
    keyText: _c('#061A33'),
    keyCorrectText: _c('#061A33'),
    keyWrongText: _c('#061A33'),
    readingOpacity: 1,
    dimOpacity: 1,
    readingTextOpacity: 1,
    dimTextOpacity: 1,
    answerIdle: _look(
      '#FFFFFF',
      '#061A33',
      border: '#061A33',
      borderWidth: 2,
      edge: '#061A33',
    ),
    answerCorrect: _look(
      '#0A6030',
      '#FFFFFF',
      border: '#06401F',
      borderWidth: 2,
      edge: '#06401F',
    ),
    answerReveal: _look(
      '#E3F9EA',
      '#061A33',
      border: '#0A6030',
      borderWidth: 3,
      edge: '#0A6030',
    ),
    answerWrong: _look(
      '#A01520',
      '#FFFFFF',
      border: '#6B0D15',
      borderWidth: 2,
      edge: '#6B0D15',
    ),
    answerDim: _look(
      '#E8F1FA',
      '#2B4766',
      border: '#5B7391',
      borderWidth: 2,
      edge: '#5B7391',
    ),
    feedbackCorrect: _look(
      '#0A6030',
      '#FFFFFF',
      border: '#06401F',
      borderWidth: 2,
      edge: '#06401F',
    ),
    feedbackWrong: _look(
      '#A01520',
      '#FFFFFF',
      border: '#6B0D15',
      borderWidth: 2,
      edge: '#6B0D15',
    ),
    feedbackLate: _look(
      '#FFCF3D',
      '#061A33',
      border: '#8A6100',
      borderWidth: 2,
      edge: '#8A6100',
    ),
  );

  static final _camNightHc = _camNight._with(
    fieldBorderWidth: 2,
    fieldFill: _c('rgba(5,34,59,0.97)'),
    fieldBorder: _c('#FFFFFF'),
    fieldFillNumeric: _c('rgba(5,34,59,0.97)'),
    fieldBorderNumeric: _c('#FFFFFF'),
    fieldFocusBorder: _c('#8FF0E6'),
    switchOnTrack: _c('#0A7A74'),
    switchOnEdge: _c('#FFFFFF'),
    switchOffTrack: _c('#3A5F80'),
    switchOffEdge: _c('#FFFFFF'),
    switchOnGlow: const BoxShadow(color: _clear),
    segmentedTrack: _c('rgba(5,34,59,0.97)'),
    segmentedSelectedFill: _c('#FFFFFF'),
    segmentedSelectedText: _c('#021016'),
    segmentedUnselectedText: _c('#FFFFFF'),
    segmentedSelectedShadow: const BoxShadow(color: _clear),
    timerTrack: _c('#021016'),
    timerFill: _c('#8FF0E6'),
    timerFillEnd: _c('#8FF0E6'),
    timerLowFill: _c('#FFD84A'),
    timerLowFillEnd: _c('#FFD84A'),
    timerGlow: _clear,
    timerLowGlow: _clear,
    startHighlight: _clear,
    startHalo: _clear,
    keyFill: _c('#05223B'),
    keyBorder: _c('#FFFFFF'),
    keyText: _c('#FFFFFF'),
    keyResultFill: _c('#FFFFFF'),
    keyCorrectText: _c('#0B5C34'),
    keyWrongText: _c('#8F1522'),
    readingOpacity: 1,
    dimOpacity: 1,
    readingTextOpacity: 1,
    dimTextOpacity: 1,
    answerIdle: _look(
      'rgba(16,56,96,0.97)',
      '#FFFFFF',
      border: '#FFFFFF',
      borderWidth: 2,
    ),
    answerCorrect: _look(
      'rgba(11,92,52,0.98)',
      '#FFFFFF',
      border: '#A6F7C4',
      borderWidth: 2,
    ),
    answerReveal: _look(
      'rgba(5,34,59,0.98)',
      '#FFFFFF',
      border: '#A6F7C4',
      borderWidth: 3,
    ),
    answerWrong: _look(
      'rgba(143,21,34,0.98)',
      '#FFFFFF',
      border: '#FFB8BE',
      borderWidth: 2,
    ),
    answerDim: _look(
      'rgba(8,30,52,0.98)',
      '#C9DCEB',
      border: '#7FA3C0',
      borderWidth: 2,
    ),
    feedbackCorrect: _look(
      'rgba(11,92,52,0.98)',
      '#FFFFFF',
      border: '#A6F7C4',
      borderWidth: 2,
    ),
    feedbackWrong: _look(
      'rgba(143,21,34,0.98)',
      '#FFFFFF',
      border: '#FFB8BE',
      borderWidth: 2,
    ),
    feedbackLate: _look(
      '#FFD84A',
      '#021016',
      border: '#FFFFFF',
      borderWidth: 2,
    ),
  );

  static final _camDayHc = _camDay._with(
    fieldBorderWidth: 2,
    fieldFill: _c('#FFFFFF'),
    fieldBorder: _c('#0B3C5D'),
    fieldFillNumeric: _c('#FFFFFF'),
    fieldBorderNumeric: _c('#0B3C5D'),
    fieldFocusBorder: _c('#055560'),
    switchOnTrack: _c('#055560'),
    switchOnEdge: _c('#043E45'),
    switchOffTrack: _c('#6A8497'),
    switchOffEdge: _c('#0B3C5D'),
    segmentedTrack: _c('#E3F0F7'),
    segmentedSelectedFill: _c('#043E45'),
    segmentedSelectedText: _c('#FFFFFF'),
    segmentedUnselectedText: _c('#031420'),
    timerTrack: _c('#FFFFFF'),
    timerFill: _c('#055560'),
    timerFillEnd: _c('#055560'),
    timerLowFill: _c('#92190B'),
    timerLowFillEnd: _c('#92190B'),
    startHalo: _clear,
    keyFill: _c('#FFFFFF'),
    keyBorder: _c('#0B3C5D'),
    keyText: _c('#031420'),
    keyResultFill: _c('#FFFFFF'),
    keyResultBorder: _c('#0B3C5D'),
    keyCorrectText: _c('#08532F'),
    keyWrongText: _c('#92190B'),
    readingOpacity: 1,
    dimOpacity: 1,
    readingTextOpacity: 1,
    dimTextOpacity: 1,
    answerIdle: _look(
      'rgba(255,255,255,0.98)',
      '#031420',
      border: '#0B3C5D',
      borderWidth: 2,
    ),
    answerCorrect: _look(
      'rgba(207,239,221,0.98)',
      '#031420',
      border: '#08532F',
      borderWidth: 2,
    ),
    answerReveal: _look(
      'rgba(255,255,255,0.98)',
      '#031420',
      border: '#08532F',
      borderWidth: 3,
    ),
    answerWrong: _look(
      'rgba(250,215,210,0.98)',
      '#031420',
      border: '#92190B',
      borderWidth: 2,
    ),
    answerDim: _look(
      'rgba(232,241,245,0.98)',
      '#243D4F',
      border: '#6A8497',
      borderWidth: 2,
    ),
    feedbackCorrect: _look(
      'rgba(207,239,221,0.98)',
      '#031420',
      border: '#08532F',
      borderWidth: 2,
    ),
    feedbackWrong: _look(
      'rgba(250,215,210,0.98)',
      '#031420',
      border: '#92190B',
      borderWidth: 2,
    ),
    feedbackLate: _look(
      'rgba(255,233,168,0.98)',
      '#031420',
      border: '#8A6100',
      borderWidth: 2,
    ),
  );

  static final _modernHc = _modern._with(
    fieldBorderWidth: 2,
    fieldBorder: _c('#3F5864'),
    fieldBorderNumeric: _c('#3F5864'),
    fieldFocusBorder: _c('#075A62'),
    switchOnTrack: _c('#075A62'),
    switchOnEdge: _c('#04464C'),
    switchOffTrack: _c('#6B8290'),
    switchOffEdge: _c('#3F5864'),
    segmentedTrack: _c('#E4F1F3'),
    segmentedSelectedFill: _c('#FFFFFF'),
    segmentedSelectedText: _c('#04464C'),
    segmentedUnselectedText: _c('#30495A'),
    timerTrack: _c('#E4F1F3'),
    timerFill: _c('#075A62'),
    timerFillEnd: _c('#075A62'),
    timerLowFill: _c('#8A6100'),
    timerLowFillEnd: _c('#8A6100'),
    startHighlight: _c('#075A62'),
    startRingTrack: _c('#8AA0AB'),
    keyBorder: _c('#3F5864'),
    keyText: _c('#30495A'),
    keyResultBorder: _c('#FFFFFF'),
    readingOpacity: 1,
    dimOpacity: 1,
    readingTextOpacity: 1,
    dimTextOpacity: 1,
    answerIdle: _look('#FFFFFF', '#08161D', border: '#3F5864', borderWidth: 2),
    answerCorrect: _look(
      '#0A6038',
      '#FFFFFF',
      border: '#0A6038',
      borderWidth: 2,
    ),
    answerReveal: _look(
      '#E6F5EC',
      '#08161D',
      border: '#0A6038',
      borderWidth: 3,
    ),
    answerWrong: _look('#A31F12', '#FFFFFF', border: '#A31F12', borderWidth: 2),
    answerDim: _look('#F1F5F6', '#30495A', border: '#8399A5', borderWidth: 2),
    feedbackCorrect: _look(
      '#E6F5EC',
      '#064A28',
      border: '#0A6038',
      borderWidth: 2,
    ),
    feedbackWrong: _look(
      '#FCEBE9',
      '#8A170C',
      border: '#A31F12',
      borderWidth: 2,
    ),
    feedbackLate: _look(
      '#FDF3D2',
      '#5A4200',
      border: '#8A6100',
      borderWidth: 2,
    ),
  );

  /// Verilen alanlar değiştirilmiş kopya (yüksek kontrast türevleri için).
  IyComponents _with({
    double? buttonHeight,
    double? buttonRadius,
    double? buttonLabelSize,
    double? secondaryHeight,
    double? secondaryRadius,
    double? chipHeight,
    double? chipLabelSize,
    double? segmentedHeight,
    double? segmentedRadius,
    double? segmentedPadding,
    double? segmentedGap,
    double? segmentedTrackRadius,
    double? segmentedLabelSize,
    double? switchWidth,
    double? switchHeight,
    double? switchKnob,
    double? stepperButton,
    double? stepperValueWidth,
    double? stepperValueSize,
    double? fieldHeight,
    double? fieldRadius,
    double? fieldBorderWidth,
    double? fieldTextSize,
    double? fieldNumericTextSize,
    double? feedbackHeight,
    double? feedbackRadius,
    double? feedbackLabelSize,
    double? timerHeight,
    double? timerPadding,
    double? timerLowThreshold,
    double? answerHeight,
    double? answerRadius,
    double? answerKeySize,
    double? answerLabelSize,
    double? countdownSize,
    double? countdownNumberSize,
    double? startSize,
    double? startRing,
    double? startLabelSize,
    double? chipDepth,
    double? segmentedDepth,
    double? readingOpacity,
    double? dimOpacity,
    double? readingTextOpacity,
    double? dimTextOpacity,
    Color? fieldFill,
    Color? fieldBorder,
    Color? fieldFillNumeric,
    Color? fieldBorderNumeric,
    Color? fieldFocusBorder,
    Color? switchOnTrack,
    Color? switchOnEdge,
    Color? switchOffTrack,
    Color? switchOffEdge,
    Color? switchKnobColor,
    Color? switchKnobEnd,
    BoxShadow? switchKnobShadow,
    BoxShadow? switchOnGlow,
    BoxShadow? segmentedSelectedShadow,
    Color? segmentedTrack,
    Color? segmentedSelectedFill,
    Color? segmentedSelectedEdge,
    Color? segmentedSelectedText,
    Color? segmentedUnselectedText,
    Color? timerTrack,
    Color? timerFill,
    Color? timerFillEnd,
    Color? timerLowFill,
    Color? timerLowFillEnd,
    Color? timerGlow,
    Color? timerLowGlow,
    Color? startHighlight,
    Color? startRingTrack,
    Color? startShadow,
    Color? startHalo,
    Color? keyFill,
    Color? keyBorder,
    Color? keyText,
    Color? keyResultFill,
    Color? keyResultBorder,
    Color? keyCorrectText,
    Color? keyWrongText,
    IyTileLook? answerIdle,
    IyTileLook? answerCorrect,
    IyTileLook? answerReveal,
    IyTileLook? answerWrong,
    IyTileLook? answerDim,
    IyTileLook? feedbackCorrect,
    IyTileLook? feedbackWrong,
    IyTileLook? feedbackLate,
  }) => IyComponents(
    buttonHeight: buttonHeight ?? this.buttonHeight,
    buttonRadius: buttonRadius ?? this.buttonRadius,
    buttonLabelSize: buttonLabelSize ?? this.buttonLabelSize,
    secondaryHeight: secondaryHeight ?? this.secondaryHeight,
    secondaryRadius: secondaryRadius ?? this.secondaryRadius,
    chipHeight: chipHeight ?? this.chipHeight,
    chipLabelSize: chipLabelSize ?? this.chipLabelSize,
    segmentedHeight: segmentedHeight ?? this.segmentedHeight,
    segmentedRadius: segmentedRadius ?? this.segmentedRadius,
    segmentedPadding: segmentedPadding ?? this.segmentedPadding,
    segmentedGap: segmentedGap ?? this.segmentedGap,
    segmentedTrackRadius: segmentedTrackRadius ?? this.segmentedTrackRadius,
    segmentedLabelSize: segmentedLabelSize ?? this.segmentedLabelSize,
    switchWidth: switchWidth ?? this.switchWidth,
    switchHeight: switchHeight ?? this.switchHeight,
    switchKnob: switchKnob ?? this.switchKnob,
    stepperButton: stepperButton ?? this.stepperButton,
    stepperValueWidth: stepperValueWidth ?? this.stepperValueWidth,
    stepperValueSize: stepperValueSize ?? this.stepperValueSize,
    fieldHeight: fieldHeight ?? this.fieldHeight,
    fieldRadius: fieldRadius ?? this.fieldRadius,
    fieldBorderWidth: fieldBorderWidth ?? this.fieldBorderWidth,
    fieldTextSize: fieldTextSize ?? this.fieldTextSize,
    fieldNumericTextSize: fieldNumericTextSize ?? this.fieldNumericTextSize,
    feedbackHeight: feedbackHeight ?? this.feedbackHeight,
    feedbackRadius: feedbackRadius ?? this.feedbackRadius,
    feedbackLabelSize: feedbackLabelSize ?? this.feedbackLabelSize,
    timerHeight: timerHeight ?? this.timerHeight,
    timerPadding: timerPadding ?? this.timerPadding,
    timerLowThreshold: timerLowThreshold ?? this.timerLowThreshold,
    answerHeight: answerHeight ?? this.answerHeight,
    answerRadius: answerRadius ?? this.answerRadius,
    answerKeySize: answerKeySize ?? this.answerKeySize,
    answerLabelSize: answerLabelSize ?? this.answerLabelSize,
    countdownSize: countdownSize ?? this.countdownSize,
    countdownNumberSize: countdownNumberSize ?? this.countdownNumberSize,
    startSize: startSize ?? this.startSize,
    startRing: startRing ?? this.startRing,
    startLabelSize: startLabelSize ?? this.startLabelSize,
    chipDepth: chipDepth ?? this.chipDepth,
    segmentedDepth: segmentedDepth ?? this.segmentedDepth,
    readingOpacity: readingOpacity ?? this.readingOpacity,
    dimOpacity: dimOpacity ?? this.dimOpacity,
    readingTextOpacity: readingTextOpacity ?? this.readingTextOpacity,
    dimTextOpacity: dimTextOpacity ?? this.dimTextOpacity,
    fieldFill: fieldFill ?? this.fieldFill,
    fieldBorder: fieldBorder ?? this.fieldBorder,
    fieldFillNumeric: fieldFillNumeric ?? this.fieldFillNumeric,
    fieldBorderNumeric: fieldBorderNumeric ?? this.fieldBorderNumeric,
    fieldFocusBorder: fieldFocusBorder ?? this.fieldFocusBorder,
    switchOnTrack: switchOnTrack ?? this.switchOnTrack,
    switchOnEdge: switchOnEdge ?? this.switchOnEdge,
    switchOffTrack: switchOffTrack ?? this.switchOffTrack,
    switchOffEdge: switchOffEdge ?? this.switchOffEdge,
    switchKnobColor: switchKnobColor ?? this.switchKnobColor,
    switchKnobEnd: switchKnobEnd ?? this.switchKnobEnd,
    switchKnobShadow: switchKnobShadow ?? this.switchKnobShadow,
    switchOnGlow: switchOnGlow ?? this.switchOnGlow,
    segmentedSelectedShadow:
        segmentedSelectedShadow ?? this.segmentedSelectedShadow,
    segmentedTrack: segmentedTrack ?? this.segmentedTrack,
    segmentedSelectedFill: segmentedSelectedFill ?? this.segmentedSelectedFill,
    segmentedSelectedEdge: segmentedSelectedEdge ?? this.segmentedSelectedEdge,
    segmentedSelectedText: segmentedSelectedText ?? this.segmentedSelectedText,
    segmentedUnselectedText:
        segmentedUnselectedText ?? this.segmentedUnselectedText,
    timerTrack: timerTrack ?? this.timerTrack,
    timerFill: timerFill ?? this.timerFill,
    timerFillEnd: timerFillEnd ?? this.timerFillEnd,
    timerLowFill: timerLowFill ?? this.timerLowFill,
    timerLowFillEnd: timerLowFillEnd ?? this.timerLowFillEnd,
    timerGlow: timerGlow ?? this.timerGlow,
    timerLowGlow: timerLowGlow ?? this.timerLowGlow,
    startHighlight: startHighlight ?? this.startHighlight,
    startRingTrack: startRingTrack ?? this.startRingTrack,
    startShadow: startShadow ?? this.startShadow,
    startHalo: startHalo ?? this.startHalo,
    keyFill: keyFill ?? this.keyFill,
    keyBorder: keyBorder ?? this.keyBorder,
    keyText: keyText ?? this.keyText,
    keyResultFill: keyResultFill ?? this.keyResultFill,
    keyResultBorder: keyResultBorder ?? this.keyResultBorder,
    keyCorrectText: keyCorrectText ?? this.keyCorrectText,
    keyWrongText: keyWrongText ?? this.keyWrongText,
    answerIdle: answerIdle ?? this.answerIdle,
    answerCorrect: answerCorrect ?? this.answerCorrect,
    answerReveal: answerReveal ?? this.answerReveal,
    answerWrong: answerWrong ?? this.answerWrong,
    answerDim: answerDim ?? this.answerDim,
    feedbackCorrect: feedbackCorrect ?? this.feedbackCorrect,
    feedbackWrong: feedbackWrong ?? this.feedbackWrong,
    feedbackLate: feedbackLate ?? this.feedbackLate,
  );

  @override
  IyComponents copyWith() => this;

  /// Bileşen tokenları temalar arasında sabit geçer: yarıdan sonra hedef.
  @override
  IyComponents lerp(IyComponents? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
