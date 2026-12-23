import 'package:flutter/painting.dart'
    show BoxShadow, Color, FontWeight, Offset, Shadow;

import '../foundation/css_values.dart';

/// Bileşenlerin tuvalden alınan sabit ölçü, süre ve oranları
/// (tokens.json `shared.detail`). Tema ve palete özgü olmayan değerler burada
/// toplanır; paletle değişenler (ör. `Oyun`, `Cam`, `Modern` sonekliler)
/// bileşen yine adıyla seçer. Dp değerleri 390 dp genişlikli tuvaldedir.
abstract final class IyDetail {
  // ---- Odak halkası ve etkileşim ----

  /// Odak halkasının varsayılan köşe yarıçapı (dp).
  static const double focusRadius = 12.0;

  /// Odak halkası kalınlığı (dp).
  static const double focusRingWidth = 2.0;

  /// Yüksek kontrastta arayüz kenarlarının kalınlığı (dp;
  /// tokens.json `highContrast.borderWidth`).
  static const double highContrastBorderWidth = 2.0;

  /// Yüksek kontrastta odak halkasının kalınlığı (dp;
  /// tokens.json `highContrast.focusRingWidth`).
  static const double highContrastFocusRingWidth = 3.0;

  /// Devre dışı düğme ve segmentin saydamlığı.
  static const double disabledOpacity = 0.5;

  /// Cam düğmenin basılıyken ölçeği.
  static const double pressScale = 0.98;

  /// Oyun: basılınca 3B yüzün kaydığı kalınlık oranı (tuval `.go:active`
  /// 10 → 6 = 0.6).
  static const double pressDepthFraction = 0.6;

  /// Oyun metin düğmesinin etiket boyutu (dp).
  static const double textButtonLabelSizeOyun = 15.0;

  /// Segment seçeneğinin en küçük genişliği (dp).
  static const double segmentedMinWidth = 52.0;

  // ---- Şık kutusu ----

  /// Cam: doğru şıkkın durağan ölçeği.
  static const double answerCorrectScaleCam = 1.0;

  /// Oyun: doğru şıkkın girişte başladığı ölçek.
  static const double answerPopFromOyun = 0.3;

  /// Cam: doğru şıkkın girişte başladığı ölçek.
  static const double answerPopFromCam = 0.5;

  /// Harf rozeti boyutu (dp).
  static const double answerKeyLabelSize = 14.0;

  /// Modern: harf rozeti boyutu (dp).
  static const double answerKeyLabelSizeModern = 13.0;

  /// Harf rozeti çerçevesi (dp).
  static const double answerKeyBorderWidth = 1.0;

  /// Modern: harf rozeti çerçevesi (dp).
  static const double answerKeyBorderWidthModern = 1.5;

  /// Sonuç simgesi boyutu (dp).
  static const double answerResultIconSize = 24.0;

  /// Şık iç boşluğuna eklenen pay (dp): yatay `m + 2`, dikey `s + 2`.
  static const double answerPadExtra = 2.0;

  /// Oyun: yanlış şık sallanması (ms).
  static const double answerWrongMsOyun = 450.0;

  /// Cam: yanlış şık sallanması (ms).
  static const double answerWrongMsCam = 400.0;

  /// Modern: yanlış şık itmesi (ms).
  static const double answerWrongMsModern = 350.0;

  /// Oyun: doğru şıkkın oturması (ms).
  static const double answerCorrectMsOyun = 550.0;

  /// Cam: doğru şıkkın oturması (ms).
  static const double answerCorrectMsCam = 500.0;

  // ---- Büyük başlat düğmesi ----

  /// Oyun: düğmenin yukarı çıkış mesafesi (dp).
  static const double startBob = 6.0;

  /// Oyun: gölge için alt pay (dp).
  static const double startBottomExtra = 18.0;

  /// Oyun ve Cam: gölgenin aşağı kayması (dp).
  static const double startShadowDrop = 18.0;

  /// Cam ve Modern gölge bulanıklığı (dp).
  static const double startShadowBlur = 40.0;

  /// Cam: hâle halkasının dışa taşması (dp).
  static const double startHalo = 16.0;

  /// Cam: hâlenin dışındaki ek boşluk (dp).
  static const double startHaloPad = 6.0;

  /// Cam: hâle halkasının en yüksek saydamlığı.
  static const double startHaloOpacity = 0.7;

  /// Cam: hâle halkasının başlangıç ölçeği.
  static const double startHaloScaleFrom = 0.92;

  /// Cam: hâle halkasının ölçek artışı.
  static const double startHaloScaleSpan = 0.26;

  /// Cam: nefes ölçeği artışı.
  static const double startBreathScaleCam = 0.025;

  /// Modern: nefes ölçeği artışı.
  static const double startBreathScaleModern = 0.015;

  /// Cam: küre çerçevesi (dp).
  static const double startOrbBorderWidth = 1.5;

  /// Cam: küredeki parlak lekenin üst konumu (dp).
  static const double startHighlightTop = 12.0;

  /// Cam: küredeki parlak lekenin yan boşluğu (dp).
  static const double startHighlightSide = 42.0;

  /// Cam: küredeki parlak lekenin yüksekliği (dp).
  static const double startHighlightHeight = 54.0;

  /// Modern: ilerleme halkası ile düğme arası (dp).
  static const double startModernInset = 12.0;

  /// Modern: gölgenin aşağı kayması (dp).
  static const double startModernShadowDrop = 20.0;

  /// Altyazı boyutu (dp).
  static const double startSubtitleSize = 11.5;

  /// Modern: ilerleme halkası kalınlığı (dp).
  static const double startRingStroke = 3.0;

  // ---- Geri sayım ----

  /// Oyun: "Hazır ol" boyutu (dp).
  static const double countdownLabelSizeOyun = 34.0;

  /// Cam: "Hazır ol" boyutu (dp).
  static const double countdownLabelSizeCam = 22.0;

  /// Modern: "Hazır ol" boyutu (dp).
  static const double countdownLabelSizeModern = 20.0;

  /// Modern: sayının harf aralığı.
  static const double countdownNumberSpacingModern = -2.0;

  /// Cam: sayının ışıma bulanıklığı (dp).
  static const double countdownTextGlowBlur = 28.0;

  /// Cam: sayı ışımasının saydamlığı.
  static const double countdownTextGlowAlpha = 0.7;

  /// Cam: diskin ışıma bulanıklığı (dp).
  static const double countdownOrbGlowBlur = 60.0;

  /// Cam: disk ışımasının saydamlığı.
  static const double countdownOrbGlowAlpha = 0.35;

  /// Halka kalınlığı (dp).
  static const double countdownRingWidth = 5.0;

  /// Modern: halka kalınlığı (dp).
  static const double countdownRingWidthModern = 4.0;

  /// Halkanın kenardan içeri payı (boyutun oranı).
  static const double countdownRingInset = 0.04;

  /// Modern: halkanın kenardan içeri payı (boyutun oranı).
  static const double countdownRingInsetModern = 0.05;

  /// Cam ve Oyun halka izinin saydamlığı.
  static const double countdownRingTrackAlpha = 0.12;

  // ---- Süre çubuğu ve asistan ----

  /// Süre çubuğu ışıma bulanıklığı (dp).
  static const double timerGlowBlur = 12.0;

  /// Asistan konuşma balonunun kuyruk köşesi (dp).
  static const double assistantTailRadius = 3.0;

  /// Oyun, Cam ve Modern için yanlış şıkkın hareket süresi.
  static Duration answerWrong(bool oyun, bool modern) => Duration(
    milliseconds:
        (oyun
                ? answerWrongMsOyun
                : modern
                ? answerWrongMsModern
                : answerWrongMsCam)
            .round(),
  );

  /// Doğru şıkkın hareket süresi (Modern'de doğru şıkta hareket yoktur).
  static Duration answerCorrect({required bool oyun}) => Duration(
    milliseconds: (oyun ? answerCorrectMsOyun : answerCorrectMsCam).round(),
  );

  /// Yanlış şıkkın yatay sallanma konumları (dp). Anahtar kareler eşit
  /// aralıklıdır: 0, a0, a1, ..., 0.
  static const List<double> answerShakeOyun = [-9, 8, -5, 3];

  /// Cam için yanlış şık sallanması.
  static const List<double> answerShakeCam = [-7, 6, -3];

  /// Modern için yanlış şık itmesi.
  static const List<double> answerShakeModern = [-5, 4];

  /// Başlat düğmesindeki parlak lekenin ve küre dolgusunun durakları.
  static const List<double> startOrbStops = [0, 0.2, 0.48, 0.78, 1];

  /// Cam yüzeylerin degrade açısı (CSS `linear-gradient(160deg, ...)`, derece).
  static const double glassGradientAngle = 160.0;

  /// Cam kenar çizgisinin kalınlığı (dp; tuval `border: 1px solid`). Dört
  /// kenarda eşittir ([IyGlassRim]).
  static const double glassRimWidth = 1.0;

  /// Cam üst iç ışığının aşağı kayması (dp; tuval `inset 0 1px 0`). Işık kenar
  /// çizgisinin içinde, köşe yarıçapını izleyerek çizilir ve yan kenarlara
  /// doğru incelerek söner.
  static const double glassSheenOffset = 1.0;

  /// Cam üst iç ışığının yumuşatması (bulanıklık sigması, dp). Işık keskin bir
  /// çizgi gibi değil, kenara yaslanan yumuşak bir parıltı gibi görünür.
  static const double glassSheenSoftness = 2.0;

  /// Oyun `.pop` bölüm eğrisi `cubic-bezier(.2,.9,.3,1.3)` birinci sayı.
  static const double popCurveOyun0 = 0.2;

  /// Oyun `.pop` eğrisi ikinci sayı.
  static const double popCurveOyun1 = 0.9;

  /// Oyun `.pop` eğrisi üçüncü sayı.
  static const double popCurveOyun2 = 0.3;

  /// Oyun `.pop` eğrisi dördüncü sayı.
  static const double popCurveOyun3 = 1.3;

  /// Oyun `.pop` tepe ölçeği (%50).
  static const double popPeakOyun = 1.2;

  /// Oyun `.pop` oturma ölçeği (%75).
  static const double popSettleOyun = 0.95;

  /// Cam `.pop` bölüm eğrisi `cubic-bezier(.2,.9,.3,1.2)` birinci sayı.
  static const double popCurveCam0 = 0.2;

  /// Cam `.pop` eğrisi ikinci sayı.
  static const double popCurveCam1 = 0.9;

  /// Cam `.pop` eğrisi üçüncü sayı.
  static const double popCurveCam2 = 0.3;

  /// Cam `.pop` eğrisi dördüncü sayı.
  static const double popCurveCam3 = 1.2;

  /// Cam `.pop` tepe ölçeği (%45).
  static const double popPeakCam = 1.12;

  /// Oyun büyük başlat düğmesinde simge, etiket ve alt yazı arası (dp).
  static const double startGapOyun = 2.0;

  /// Cam büyük başlat düğmesinde öğeler arası (dp).
  static const double startGapCam = 4.0;

  /// Modern büyük başlat düğmesinde öğeler arası (dp).
  static const double startGapModern = 4.0;

  /// Cam küresinin radyal degrade yarıçapı (CSS farthest-corner: 171,8 / 196).
  static const double startOrbRadiusCam = 0.8766;

  /// Modern küresinin radyal degrade yarıçapı (CSS farthest-corner: 155,2 / 160).
  static const double startOrbRadiusModern = 0.97;

  /// Modern hedef halkasının kenardan içeri payı (dp; r88, merkez 92, viewBox 184).
  static const double startRingInsetModern = 4.0;

  /// Cam büyük başlat düğmesi etiket rengi.
  static final Color startLabelCam = parseCssColor('#FFFFFF');

  /// Cam büyük başlat düğmesi alt yazı rengi.
  static final Color startSubtitleCam = parseCssColor('rgba(236,250,255,0.85)');

  /// Cam küresi alt iç ışıması (`inset 0 -20px 40px`).
  static final BoxShadow startInsetBottomCam = parseCssShadow(
    '0 -20 40 rgba(31,181,176,0.45)',
  );

  /// Cam küresi üst iç ışığı (`inset 0 10px 24px`).
  static final BoxShadow startInsetTopCam = parseCssShadow(
    '0 10 24 rgba(255,255,255,0.3)',
  );

  /// Modern küresi üst iç çizgisi (`inset 0 1px 0`).
  static final BoxShadow startInsetHighlightModern = parseCssShadow(
    '0 1 0 rgba(255,255,255,0.25)',
  );

  /// Cam gece metin düğmesi rengi.
  static final Color textButtonCamNight = parseCssColor('#BFEAFF');

  /// Cam ve Modern metin düğmesi etiket boyutu (dp).
  static const double textButtonLabelSize = 14.0;

  /// Oyun orta boy birincil düğme yüksekliği (dp).
  static const double buttonMediumHeight = 56.0;

  /// Oyun orta boy birincil düğme köşesi (dp).
  static const double buttonMediumRadius = 20.0;

  /// Oyun orta boy birincil düğmenin 3B alt kenarı (dp).
  static const double buttonMediumDepthOyun = 6.0;

  /// Oyun orta boy birincil düğme etiket boyutu (dp).
  static const double buttonMediumLabelSizeOyun = 22.0;

  /// Cam birincil düğme parıltısı (`.sheen`) devri (ms).
  static const double sheenPeriodMs = 5500.0;

  /// Parıltının devrin ilk bölümünde beklediği oran.
  static const double sheenHold = 0.62;

  /// Parıltı bandının başlangıç konumu (genişliğe oranla).
  static const double sheenFrom = -0.6;

  /// Parıltı bandının bitiş konumu (genişliğe oranla).
  static const double sheenTo = 1.3;

  /// Parıltı bandı genişliği (kutu genişliğine oranla).
  static const double sheenWidth = 0.5;

  /// Parıltı bandının eğimi (derece).
  static const double sheenSkewDeg = -18.0;

  /// Parıltı bandının degrade açısı (derece).
  static const double sheenAngleDeg = 105.0;

  /// Parıltı bandının orta rengi.
  static final Color sheenColor = parseCssColor('rgba(255,255,255,0.28)');

  /// Açılır filtre hapının (sonda ok) etiket boyutu (dp).
  static const double chipFilterLabelSize = 13.5;

  /// Filtre hapı aşağı ok boyutu (dp).
  static const double chipChevronSize = 14.0;

  /// Oyun seçili hap onay işareti boyutu (dp).
  static const double chipCheckSizeOyun = 16.0;

  /// Oyun seçili hap onay işareti çizgi kalınlığı.
  static const double chipCheckStrokeOyun = 3.4;

  /// Modern seçili hap onay işareti boyutu (dp).
  static const double chipCheckSizeModern = 15.0;

  /// Modern seçili hap onay işareti çizgi kalınlığı.
  static const double chipCheckStrokeModern = 2.6;

  /// Oyun sayı ayarlayıcı düğme glifi ("−", "+") boyutu (dp).
  static const double stepperGlyphSizeOyun = 24.0;

  /// Cam sayı ayarlayıcı düğme glifi boyutu (dp).
  static const double stepperGlyphSizeCam = 22.0;

  /// Modern sayı ayarlayıcı düğme glifi boyutu (dp).
  static const double stepperGlyphSizeModern = 20.0;

  /// Cam sayı ayarlayıcı düğme glifi rengi.
  static final Color stepperGlyphCam = parseCssColor('#FFFFFF');

  /// Cam sayı ayarlayıcıda düğme ile değer arası (dp).
  static const double stepperGapCam = 6.0;

  /// Segment seçeneğinin yatay iç boşluğu, genişlemeyen kip (dp).
  static const double segmentedPadX = 10.0;

  /// Segment seçeneğinin yatay iç boşluğu, genişleyen (flex) kip (dp).
  static const double segmentedPadXFill = 6.0;

  /// Sıkı segment (sıralama dönemi) etiket boyutu.
  static const double segDenseLabelSize = 12.5;

  /// Sıkı segment seçeneğinin yatay iç boşluğu (dp).
  static const double segDensePadX = 7.0;

  /// Sıralama filtre düğmesinin ad satırı boyutu.
  static const double boardFilterLabelSize = 10.5;

  /// Sıralama filtre düğmesinin değer satırı boyutu.
  static const double boardFilterValueSize = 12.5;

  /// Sıralama filtrelerinin tek satıra sığdığı en dar ekran (dp).
  static const double boardOneRowMinWidth = 390.0;

  /// Geçmişteki rozet girişinde madalya önizlemesi (dp).
  static const double historyMedalSize = 28.0;

  /// Oyun koyu segment (sıralama kapsamı) yüksekliği (dp).
  static const double segDarkHeight = 42.0;

  /// Oyun koyu segment köşesi (dp).
  static const double segDarkRadius = 14.0;

  /// Oyun koyu segment etiket boyutu (dp).
  static const double segDarkLabelSize = 15.0;

  /// Oyun koyu segmentin beyaz iz köşesi (dp).
  static const double segDarkTrackRadius = 18.0;

  /// Oyun koyu segment iz iç boşluğu ve aralığı (dp).
  static const double segDarkTrackPad = 4.0;

  /// Oyun kompakt koyu segment (profil sekmeleri) yüksekliği (dp).
  static const double segDarkCompactHeight = 36.0;

  /// Oyun kompakt koyu segment köşesi (dp).
  static const double segDarkCompactRadius = 10.0;

  /// Oyun kompakt koyu segment etiket boyutu (dp).
  static const double segDarkCompactLabelSize = 13.5;

  /// Oyun kompakt koyu segment iz köşesi (dp).
  static const double segDarkCompactTrackRadius = 14.0;

  /// Oyun kompakt koyu segment yatay iç boşluğu (dp).
  static const double segDarkCompactPadX = 12.0;

  /// Modern kapsam anahtarı seçenek yüksekliği (dp).
  static const double segScopeHeight = 40.0;

  /// Modern kapsam anahtarı seçenek köşesi (dp).
  static const double segScopeRadius = 11.0;

  /// Modern kapsam anahtarı etiket boyutu (dp).
  static const double segScopeLabelSize = 14.0;

  /// Modern kapsam anahtarı iz köşesi (dp).
  static const double segScopeTrackRadius = 14.0;

  /// Modern kapsam anahtarı iz iç boşluğu (dp).
  static const double segScopeTrackPad = 3.0;

  /// Modern kapsam anahtarı seçenekler arası (dp).
  static const double segScopeTrackGap = 2.0;

  /// Modern kapsam anahtarı iz rengi.
  static final Color segScopeTrack = parseCssColor('#E9EFF2');

  /// Modern alt çizgili sekme yüksekliği (dp).
  static const double segUnderlineHeight = 44.0;

  /// Modern kompakt alt çizgili sekme yüksekliği (dp).
  static const double segUnderlineCompactHeight = 36.0;

  /// Modern alt çizgili sekme etiket boyutu (dp).
  static const double segUnderlineLabelSize = 15.0;

  /// Modern kompakt alt çizgili sekme etiket boyutu (dp).
  static const double segUnderlineCompactLabelSize = 13.5;

  /// Modern alt çizgili sekmeler arası (dp).
  static const double segUnderlineGap = 18.0;

  /// Modern alt çizgili sekme yatay iç boşluğu (dp).
  static const double segUnderlinePadX = 2.0;

  /// Modern seçili sekme alt çizgisi kalınlığı (dp).
  static const double segUnderlineThickness = 2.0;

  /// Cam metin alanı etiket rengi.
  static final Color fieldLabelCam = parseCssColor('rgba(226,244,255,0.82)');

  /// Oyun metin alanı yatay iç boşluğu (dp).
  static const double fieldPadXOyun = 14.0;

  /// Modern etiket ile metin alanı arası (dp).
  static const double fieldLabelGapModern = 8.0;

  /// Oyun süre çubuğunda saniye metni sütunu genişliği (dp, sağa yaslı).
  static const double timerSecondsWidthOyun = 34.0;

  /// Cam süre çubuğunda saniye metni sütunu genişliği (dp, sağa yaslı).
  static const double timerSecondsWidthCam = 42.0;

  /// Modern süre çubuğunda saniye metni sütunu genişliği (dp, sağa yaslı).
  static const double timerSecondsWidthModern = 40.0;

  /// Süre çubuğu ile saniye metni (ve saat jetonu) arası (dp).
  static const double timerGap = 10.0;

  /// Oyun süre çubuğunun başındaki sarı saat jetonu çapı (dp).
  static const double timerClockSizeOyun = 38.0;

  /// Oyun saat jetonundaki saat simgesi boyutu (dp).
  static const double timerClockGlyphSizeOyun = 22.0;

  /// Oyun saat simgesi çizgi kalınlığı.
  static const double timerClockStrokeOyun = 2.6;

  /// Oyun saat jetonunun 3B alt kenarı (dp).
  static const double timerClockDepthOyun = 3.0;

  /// Oyun süre çubuğu izinin iç gölgesi (`inset 0 3px 0`).
  static final BoxShadow timerTrackInsetOyun = parseCssShadow(
    '0 3 0 rgba(11,37,69,0.18)',
  );

  /// Süre çubuğu renk geçişi (ms; tuval `transition: background .3s`).
  static const double timerColorMs = 300.0;

  /// Oyun yanlış şık X simgesi boyutu (dp; doğru işareti `answerResultIconSize`).
  static const double answerCrossSizeOyun = 22.0;

  /// Cam doğru şık onay işareti boyutu (dp).
  static const double answerTickSizeCam = 22.0;

  /// Cam yanlış şık X simgesi boyutu (dp).
  static const double answerCrossSizeCam = 20.0;

  /// Modern doğru şık onay işareti boyutu (dp).
  static const double answerTickSizeModern = 20.0;

  /// Modern yanlış şık X simgesi boyutu (dp).
  static const double answerCrossSizeModern = 18.0;

  /// Oyun şık ve geri bildirim simgelerinin çizgi kalınlığı.
  static const double answerIconStrokeOyun = 3.4;

  /// Cam şık ve geri bildirim simgelerinin çizgi kalınlığı.
  static const double answerIconStrokeCam = 2.8;

  /// Modern şık ve geri bildirim simgelerinin çizgi kalınlığı.
  static const double answerIconStrokeModern = 2.6;

  /// Oyun şıkta etiket ile sonuç simgesi arası (dp).
  static const double answerIconGapOyun = 12.0;

  /// Oyun harf rozeti harf boyutu (dp).
  static const double answerKeyLabelSizeOyun = 16.0;

  /// Cam harf rozeti harf boyutu (dp; Sora 700).
  static const double answerKeyLabelSizeCam = 13.5;

  /// Oyun geri bildirim hapı onay işareti boyutu (dp).
  static const double feedbackTickSizeOyun = 24.0;

  /// Oyun geri bildirim hapı X simgesi boyutu (dp).
  static const double feedbackCrossSizeOyun = 22.0;

  /// Cam geri bildirim hapı onay işareti boyutu (dp).
  static const double feedbackTickSizeCam = 20.0;

  /// Cam geri bildirim hapı X simgesi boyutu (dp).
  static const double feedbackCrossSizeCam = 18.0;

  /// Cam "Süre doldu" saat simgesi boyutu (dp).
  static const double feedbackClockSizeCam = 18.0;

  /// Cam saat simgesi çizgi kalınlığı.
  static const double feedbackClockStrokeCam = 2.4;

  /// Modern geri bildirim hapı onay işareti boyutu (dp).
  static const double feedbackTickSizeModern = 18.0;

  /// Modern geri bildirim hapı X simgesi boyutu (dp).
  static const double feedbackCrossSizeModern = 16.0;

  /// Oyun "SÜRE DOLDU" etiket boyutu (dp).
  static const double feedbackLateLabelSizeOyun = 22.0;

  /// Oyun "DOĞRU" hapının yatay iç boşluğu (dp).
  static const double feedbackPadXOyunOk = 20.0;

  /// Oyun "YANLIŞ" ve "SÜRE DOLDU" hapının yatay iç boşluğu (dp).
  static const double feedbackPadXOyun = 22.0;

  /// Modern geri bildirim hapının yatay iç boşluğu (dp).
  static const double feedbackPadXModern = 14.0;

  /// Modern geri bildirim hapı girişi (ms; tuval `.up .22s ease-out`).
  static const double feedbackInModernMs = 220.0;

  /// Cam boştaki şık gölgesi.
  static final BoxShadow tileShadowIdleCam = parseCssShadow(
    '0 8 22 rgba(0,8,20,0.25)',
  );

  /// Cam doğru şık yeşil ışıması.
  static final BoxShadow tileGlowCorrectCam = parseCssShadow(
    '0 0 30 rgba(34,197,94,0.55)',
  );

  /// Cam açığa çıkan doğru şık ışıması.
  static final BoxShadow tileGlowRevealCam = parseCssShadow(
    '0 0 18 rgba(34,197,94,0.35)',
  );

  /// Cam yanlış şık kırmızı ışıması.
  static final BoxShadow tileGlowWrongCam = parseCssShadow(
    '0 0 24 rgba(220,60,70,0.45)',
  );

  /// Cam "Doğru" hapı ışıması.
  static final BoxShadow pillGlowCorrectCam = parseCssShadow(
    '0 0 26 rgba(34,197,94,0.5)',
  );

  /// Cam "Yanlış" hapı ışıması.
  static final BoxShadow pillGlowWrongCam = parseCssShadow(
    '0 0 22 rgba(220,60,70,0.45)',
  );

  /// Cam ve Modern geri bildirim hapı girişinde aşağıdan kayma mesafesi (dp).
  static const double feedbackSlideDistance = 8.0;

  /// Şık dolgu ve saydamlık geçişi (ms; tuval `transition: background .2s, opacity .2s`).
  static const double answerColorMs = 200.0;

  /// Oyun geri sayımında disk, etiket ve alt metin arası (dp).
  static const double countdownGapOyun = 22.0;

  /// Cam geri sayımında disk, etiket, nokta göstergesi ve alt başlık arası (dp).
  static const double countdownGapCam = 20.0;

  /// Modern geri sayımında halka, etiket ve alt satır arası (dp).
  static const double countdownGapModern = 22.0;

  /// Oyun "HAZIR OL!" yazısının gölgesi (`text-shadow`).
  static final BoxShadow countdownLabelShadowOyun = parseCssShadow(
    '0 4 0 rgba(11,37,69,0.35)',
  );

  /// Oyun ve Cam geri sayım alt başlık hapının yatay iç boşluğu (dp).
  static const double countdownSubPillPadX = 14.0;

  /// Oyun alt başlık hapının dikey iç boşluğu (dp).
  static const double countdownSubPillPadYOyun = 6.0;

  /// Cam alt başlık hapının dikey iç boşluğu (dp).
  static const double countdownSubPillPadYCam = 7.0;

  /// Oyun alt başlık yazı boyutu (dp).
  static const double countdownSubSizeOyun = 14.0;

  /// Cam alt başlık yazı boyutu (dp).
  static const double countdownSubSizeCam = 13.5;

  /// Modern alt satır yazı boyutu (dp).
  static const double countdownSubSizeModern = 14.0;

  /// Cam alt başlık yazı rengi.
  static final Color countdownSubCam = parseCssColor('rgba(236,250,255,0.9)');

  /// Cam geri sayımda son rakamın (1) ışıma saydamlığı.
  static const double countdownTextGlowAlphaLast = 0.75;

  /// Cam geri sayım nokta göstergesi nokta çapı (dp).
  static const double countdownDotSize = 8.0;

  /// Cam geri sayım noktaları arası (dp).
  static const double countdownDotGap = 8.0;

  /// Cam geri sayımda sönük noktanın saydamlığı.
  static const double countdownDotOffAlpha = 0.25;

  /// Cam geri sayımda yanan noktanın ışıma bulanıklığı (dp).
  static const double countdownDotGlowBlur = 10.0;

  /// Cam geri sayımda yanan noktanın ışıma saydamlığı.
  static const double countdownDotGlowAlpha = 0.8;

  /// Cam geri sayım diskinin üst iç ışığı (`inset 0 1px 0`).
  static final BoxShadow countdownOrbInset = parseCssShadow(
    '0 1 0 rgba(255,255,255,0.4)',
  );

  /// Cam geri sayımdaki dönen çokgenlerin bir turu (ms; `.turn 24s linear`).
  static const double countdownPolygonTurnMs = 24000.0;

  /// Dönen hatem çokgenlerinin yarıçapı (kutuya oranla; tuvalde 60/200).
  static const double countdownPolygonRadius = 0.3;

  /// İç hatem çokgeninin çizgi kalınlığı (200 birimlik viewBox'ta).
  static const double countdownPolygonStrokeHatem = 1.2;

  /// Dış yıldız çokgeninin çizgi kalınlığı (200 birimlik viewBox'ta).
  static const double countdownPolygonStrokeStar = 1.0;

  /// İkinci çokgenin birinciye göre dönüklüğü (derece).
  static const double countdownPolygonStarTurnDeg = 22.5;

  /// Dönen birinci çokgenin (hatem) çizgi rengi.
  static final Color countdownPolygonHatemColor = parseCssColor(
    'rgba(191,234,255,0.35)',
  );

  /// Dönen ikinci çokgenin (yıldız) çizgi rengi.
  static final Color countdownPolygonStarColor = parseCssColor(
    'rgba(255,244,214,0.22)',
  );

  /// Modern geri sayım rakamının giriş süresi (ms; `.num .4s ease-out`).
  static const double countdownNumMsModern = 400.0;

  /// Modern rakam girişinde ölçek ve saydamlığın tamamlandığı oran.
  static const double countdownNumPopAt = 0.3;

  /// Modern rakamın girişte başladığı ölçek.
  static const double countdownNumFromModern = 0.85;

  /// Oyun geri sayım alt başlık hapının 3B alt kenarı (dp).
  static const double countdownSubDepthOyun = 4.0;

  /// Cam seçili ("açık") cam yüzeyin yumuşak ışıması (`glassOn`).
  static final BoxShadow selectedGlowCam = parseCssShadow(
    '0 0 18 rgba(43,212,199,0.35)',
  );

  /// Avatar seçicide seçili avatarın ölçeği.
  static const double pickerSelectedScale = 1.06;

  /// Oyun avatar seçici hücre gölgesi (3B alt kenar).
  static final BoxShadow pickerShadowOyun = parseCssShadow('0 4 0 #C9DEF0');

  /// Oyun seçili avatar onay rozeti çapı (dp).
  static const double pickerBadgeSizeOyun = 22.0;

  /// Oyun onay rozetinin sağ üst köşeden taşması (dp).
  static const double pickerBadgeOffsetOyun = -6.0;

  /// Oyun onay rozeti çerçevesi (dp).
  static const double pickerBadgeBorderOyun = 3.0;

  /// Oyun onay rozetindeki tik boyutu (dp).
  static const double pickerBadgeGlyphOyun = 11.0;

  /// Oyun onay rozetindeki tik çizgi kalınlığı.
  static const double pickerBadgeStrokeOyun = 4.0;

  /// Cam seçili avatarın dış halka saydamlığı (3 dp).
  static const double pickerRingAlphaCam = 0.25;

  /// Cam seçili avatarın dış halka kalınlığı (dp).
  static const double pickerRingSpreadCam = 3.0;

  /// Cam seçili avatarın ışıma saydamlığı.
  static const double pickerGlowAlphaCam = 0.55;

  /// Cam seçili avatarın ışıma bulanıklığı (dp).
  static const double pickerGlowBlurCam = 22.0;

  /// Modern seçili avatarın zemin renkli boşluk halkası (dp).
  static const double pickerRingGapModern = 3.0;

  /// Modern seçili avatarın vurgu halkası kalınlığı (dp).
  static const double pickerRingWidthModern = 2.0;

  /// Cam avatar seçici hücre zemini.
  static final Color pickerFillCam = parseCssColor('rgba(255,255,255,0.08)');

  /// Avatar seçici başlığı ile sekmeler arası (dp).
  static const double pickerHeadingGap = 10.0;

  /// Avatar seçici başlık satırı ile ızgara arası (dp).
  static const double pickerTabsGap = 14.0;

  /// Cam kompakt segment (avatar sekmeleri) yüksekliği (dp).
  static const double segCompactHeightCam = 32.0;

  /// Cam kompakt segment köşesi (dp).
  static const double segCompactRadiusCam = 9.0;

  /// Cam kompakt segment etiket boyutu (dp).
  static const double segCompactLabelSizeCam = 12.5;

  /// Cam kompakt segment iz köşesi (dp).
  static const double segCompactTrackRadiusCam = 12.0;

  /// Cam kompakt segment iz iç boşluğu (dp).
  static const double segCompactTrackPadCam = 3.0;

  /// Cam kompakt segment seçenekleri arası (dp).
  static const double segCompactTrackGapCam = 2.0;

  /// Cam kompakt segment yatay iç boşluğu (dp).
  static const double segCompactPadXCam = 12.0;

  /// Cam kompakt segment seçili dolgusu.
  static final Color segCompactSelectedFillCam = parseCssColor(
    'rgba(255,255,255,0.9)',
  );

  /// Cam kompakt segment seçili olmayan metin rengi.
  static final Color segCompactUnselectedCam = parseCssColor(
    'rgba(226,244,255,0.85)',
  );

  /// Cam sıralama satırlarında sıra numarası rengi.
  static final Color leaderRankCam = parseCssColor('rgba(226,244,255,0.82)');

  /// Oyun sıralamada "ben" satırı avatar çapı (dp).
  static const double leaderMeAvatarSizeOyun = 40.0;

  /// Cam ve Modern sıralamada "ben" satırı avatar çapı (dp).
  static const double leaderMeAvatarSize = 38.0;

  /// Profil sekmesindeki etkin profil kartının avatar çapı (dp).
  static const double profileCardAvatarSize = 64.0;

  /// Profil sekmesindeki profil satırının avatar çapı (dp).
  static const double profileRowAvatarSize = 40.0;

  /// Profil sekmesindeki satırın baştaki simgesi (Görünüm) (dp).
  static const double profileRowGlyphSize = 22.0;

  /// Ayar ekranlarındaki bilgi notu ve yardım kartı başlığının simgesi (dp,
  /// ölçeksiz; ekranda metin ölçeğiyle büyür).
  static const double noteGlyphSize = 18.0;

  /// "Sesleri kapat" açıkken efekt ve arka plan satırlarının solukluğu
  /// (opaklık; yüksek kontrastta uygulanmaz).
  static const double mutedSettingOpacity = 0.6;

  /// Profil sekmesindeki küçük simgeler: satır oku, "Yeni profil ekle" artısı
  /// (dp).
  static const double profileSmallGlyphSize = 20.0;

  /// Modern "ben" satırı avatarının çerçeve rengi (diğer avatarlar #D5E1E6).
  static final Color leaderMeAvatarBorderModern = parseCssColor('#B9DFE2');

  /// Modern Akıllı Rehber sayfasında metin alanı ile örnek çipleri arası (dp).
  static const double sheetExamplesGapModern = 10.0;

  /// Oyun gönder oku çizgi kalınlığı.
  static const double sendStrokeOyun = 3.0;

  /// Cam gönder oku çizgi kalınlığı.
  static const double sendStrokeCam = 2.4;

  /// Modern gönder oku çizgi kalınlığı.
  static const double sendStrokeModern = 2.2;

  /// Modern yardım kartlarında (anlaşılamadı, dinî hüküm, bilgi sorusu) satırlar arası (dp).
  static const double readyStackGapModern = 10.0;

  /// Modern "Başla" düğmesindeki oynat simgesi boyutu (dp).
  static const double readyPlaySizeModern = 16.0;

  /// Modern "Başla" düğmesinde simge ile etiket arası (dp).
  static const double readyPlayGapModern = 8.0;

  /// Modern "Anladım" düğmesi yüksekliği (dp).
  static const double readyOkHeightModern = 48.0;

  /// Modern "Anladım" ve öneri düğmesi köşesi (dp).
  static const double readyOkRadiusModern = 14.0;

  /// Modern konu önerisi düğmesi yüksekliği (dp).
  static const double readySuggestHeightModern = 50.0;

  /// Oyun uyarı satırı simgesi çizgi kalınlığı.
  static const double noteIconStrokeOyun = 2.6;

  /// Cam ve Modern uyarı satırı simgesi çizgi kalınlığı.
  static const double noteIconStroke = 2.0;

  /// Modern dinî hüküm kartı simgesi boyutu (dp). Tuvalde 16; 30 dp dairede
  /// "i" işareti ~6 dp kalıp okunmadığından 22 (tokens.json `$aciklama` 8).
  static const double rulingGlyphSizeModern = 22.0;

  /// Modern dinî hüküm kartı simgesi çizgi kalınlığı (tuvalde 2.2).
  static const double rulingGlyphStrokeModern = 2.6;

  // ---- A3 ekranları (ana ekran, profil, ayarlar, diyalog) ----

  /// Cam konu çipindeki onay işareti (tuval Cam-Ayarlar: 16 px, çizgi 2.6).
  static const double chipCheckSizeCam = 16.0;

  /// Bkz. [chipCheckSizeCam].
  static const double chipCheckStrokeCam = 2.6;

  /// Başlat düğmesindeki ▶ simgesi (tuval *-Ana: Oyun 46, Cam 38, Modern 30).
  static const double startPlayIconOyun = 46.0;

  /// Bkz. [startPlayIconOyun].
  static const double startPlayIconCam = 38.0;

  /// Bkz. [startPlayIconOyun].
  static const double startPlayIconModern = 30.0;

  /// Ana ekran alt sloganının harf aralığı (tuval *-Ana).
  static const double homeTaglineTracking = 2.4;

  /// Modern ana ekran istatistik değeri yazı boyutu (dp).
  static const double homeStatValueSizeModern = 30.0;

  /// Profil oluşturma karşılama başlığı: Oyun (dp).
  static const double welcomeTitleSizeOyun = 38.0;

  /// Profil oluşturma karşılama başlığı: Cam (dp).
  static const double welcomeTitleSizeCam = 34.0;

  /// Profil oluşturma karşılama başlığı: Modern (dp).
  static const double welcomeTitleSizeModern = 44.0;

  /// Profil oluşturmadaki uygulama adı etiketi (dp).
  static const double brandLabelSize = 16.0;

  /// Seçili avatarın vurgu dolgusu saydamlığı.
  static const double selectedTintAlpha = 0.16;

  /// Yaş grubu rozetinin vurgu dolgusu saydamlığı.
  static const double ageBandTintAlpha = 0.14;

  /// Yaş alanının genişliği (dp).
  static const double ageFieldWidth = 104.0;

  /// Ebeveyn kapısı cevap alanının genişliği (dp).
  static const double parentGateAnswerWidth = 140.0;

  /// Oyun ayar bölümü başlığı yazı boyutu (dp).
  static const double settingsHeadingSizeOyun = 20.0;

  /// Cam ve Modern ayar bölümü başlığının harf aralığı.
  static const double settingsHeadingTracking = 1.2;

  /// Diyalog kutusunun en büyük genişliği (dp).
  static const double dialogMaxWidth = 440.0;

  /// Kaydırıcı izinin kalınlığı: Cam ve Modern (dp; anahtar iziyle aynı renkler).
  static const double sliderTrackHeight = 6.0;

  /// Kaydırıcı izinin kalınlığı: Oyun (dp).
  static const double sliderTrackHeightOyun = 10.0;

  /// Kaydırıcı düğmesinin çapı: Cam ve Modern (dp; anahtar düğmesine yakın).
  static const double sliderThumb = 24.0;

  /// Kaydırıcı düğmesinin çapı: Oyun (dp).
  static const double sliderThumbOyun = 28.0;

  // ==== A4 P5: tur bileşenleri (tuval *-Soru.dc.html) ====

  // ---- Tam ekran geri bildirim parlaması (IyScreenFlash) ----

  /// Cam parlamasının tepe anı (tuval `flash` %18).
  static const double flashPeakCam = 0.18;

  /// Modern parlamasının tepe anı (tuval `fade` %20).
  static const double flashPeakModern = 0.2;

  /// Cam radyal degradesinin dikey merkezi (`circle at 50% 62%`).
  static const double flashCenterYCam = 0.62;

  /// Cam radyal degradesinin saydamlaştığı durak (en uzak köşeye oranla).
  static const double flashStopCam = 0.7;

  /// Cam doğru parlaması.
  static final Color flashCorrectCam = parseCssColor('rgba(34,197,94,0.36)');

  /// Cam yanlış parlaması.
  static final Color flashWrongCam = parseCssColor('rgba(220,60,70,0.34)');

  /// Modern iç halkanın kalınlığı (dp).
  static const double flashRingModern = 4.0;

  /// Modern iç ışımanın bulanıklığı (CSS blur px).
  static const double flashGlowModern = 60.0;

  /// Modern doğru iç halkası.
  static final Color flashRingCorrectModern = parseCssColor(
    'rgba(27,127,83,0.55)',
  );

  /// Modern doğru iç ışıması.
  static final Color flashGlowCorrectModern = parseCssColor(
    'rgba(27,127,83,0.18)',
  );

  /// Modern yanlış iç halkası.
  static final Color flashRingWrongModern = parseCssColor(
    'rgba(192,57,43,0.55)',
  );

  /// Modern yanlış iç ışıması.
  static final Color flashGlowWrongModern = parseCssColor(
    'rgba(192,57,43,0.16)',
  );

  // ---- "+puan" yükselmesi (IyPointsRise) ----

  /// Yükselmede etiketin tam göründüğü an (tuval `rise` %25).
  static const double risePeak = 0.25;

  /// Cam: başlangıç kayması (dp, aşağı).
  static const double riseFromCam = 6.0;

  /// Cam: bitiş kayması (dp, yukarı eksi).
  static const double riseToCam = -30.0;

  /// Oyun: başlangıç kayması (dp).
  static const double riseFromOyun = 6.0;

  /// Oyun: bitiş kayması (dp).
  static const double riseToOyun = -40.0;

  /// Modern: başlangıç kayması (dp).
  static const double riseFromModern = 4.0;

  /// Modern: bitiş kayması (dp).
  static const double riseToModern = -24.0;

  /// Oyun: başlangıç ölçeği.
  static const double riseScaleFromOyun = 0.8;

  /// Oyun: %25'teki ölçek.
  static const double riseScalePeakOyun = 1.15;

  /// Cam etiket boyutu (dp).
  static const double riseSizeCam = 18.0;

  /// Oyun etiket boyutu (dp).
  static const double riseSizeOyun = 26.0;

  /// Modern etiket boyutu (dp).
  static const double riseSizeModern = 15.0;

  /// Cam gece puan vurgusu: "+puan" yükselmesi ve tur sonu puanı (tuvalde
  /// ikisi de aynı renk; tek token).
  static final Color riseColorCamNight = parseCssColor('#B9FFE0');

  /// Oyun etiketinin dış çizgisi (tuval 4 yönlü text-shadow).
  static final Color riseOutlineOyun = parseCssColor('#0B2545');

  /// Oyun dış çizgi kalınlığı (dp).
  static const double riseOutlineWidthOyun = 2.0;

  // ---- Okuma evresi hapı (IyReadingPill; tuvalde yalnız Oyun, ADR 0017) ----

  /// Hap köşesi (dp).
  static const double readingPillRadius = 18.0;

  /// Yatay iç boşluk (dp).
  static const double readingPillPadX = 18.0;

  /// Oyun 3B alt kenar (dp).
  static const double readingPillDepthOyun = 4.0;

  /// Çubuk ile "Hazırım" arası (dp; tuvalde yok).
  static const double readingPillButtonGap = 10.0;

  /// Modern'de hap ile düğmelerin yan yana durması için ölçeğe bölünmüş
  /// en az genişlik (dp); altında hap tam satır olur, düğmeler altına iner
  /// (A6: ×1.6'da hap üç satıra bölünmesin).
  static const double readingPillStackBelow = 240.0;

  /// Başlık boyutu (dp).
  static const double readingTitleSize = 15.0;

  /// Kitap simgesi (dp).
  static const double readingIconSize = 20.0;

  /// Kitap simgesinin çizgi kalınlığı (24 birimlik).
  static const double readingIconStroke = 2.4;

  /// Boşalan çubuğun genişliği (dp).
  static const double readingBarWidth = 140.0;

  /// Boşalan çubuğun kalınlığı (dp).
  static const double readingBarHeight = 6.0;

  // ---- Soru kartı (IyQuestionCard) ----

  /// Oyun en küçük yükseklik (dp).
  static const double questionCardMinHeightOyun = 168.0;

  /// Cam en küçük yükseklik (dp).
  static const double questionCardMinHeightCam = 172.0;

  /// Modern en küçük yükseklik (dp).
  static const double questionCardMinHeightModern = 150.0;

  /// Oyun kart köşesi (dp).
  static const double questionCardRadiusOyun = 28.0;

  /// Cam kart köşesi (dp).
  static const double questionCardRadiusCam = 26.0;

  /// Oyun 3B alt kenar (dp).
  static const double questionCardDepthOyun = 7.0;

  /// Oyun yatay iç boşluk (dp).
  static const double questionCardPadXOyun = 18.0;

  /// Etiket satırı ile soru metni arası (dp).
  static const double questionCardGap = 10.0;

  /// Oyun konu ve zorluk hapı yazı boyutu (dp).
  static const double questionChipSizeOyun = 13.0;

  /// Cam hap yazı boyutu (dp).
  static const double questionChipSizeCam = 12.5;

  /// Modern etiket yazı boyutu (dp).
  static const double questionChipSizeModern = 12.0;

  /// Modern etiket harf aralığı.
  static const double questionChipTrackingModern = 1.4;

  /// Hap yatay iç boşluğu (dp).
  static const double questionChipPadX = 11.0;

  /// Cam hap dikey iç boşluğu (dp).
  static const double questionChipPadYCam = 5.0;

  /// Cam gece hap yazı rengi.
  static final Color questionChipTextCamNight = parseCssColor('#C9F7F1');

  /// Sesli oku düğmesinin görünen çapı (dp; dokunma hedefi 48).
  static const double readAloudSize = 40.0;

  /// Sesli oku simgesi (dp).
  static const double readAloudIconSize = 20.0;

  /// Oyun simge çizgisi.
  static const double readAloudStrokeOyun = 2.4;

  /// Cam simge çizgisi (tuvalde yok; Cam ses düğmesi).
  static const double readAloudStrokeCam = 2.0;

  /// Modern simge çizgisi (tuvalde yok; Modern ses düğmesi).
  static const double readAloudStrokeModern = 1.8;

  /// Oyun 3B alt kenar (dp).
  static const double readAloudDepthOyun = 3.0;

  /// Modern düğme köşesi (dp).
  static const double readAloudRadiusModern = 12.0;

  // ---- Tam ekran tur katmanı (IyRoundOverlay) ----

  /// Cam gece örtüsü (tuval tur sonu).
  static final Color overlayScrimCamNight = parseCssColor('rgba(3,18,32,0.5)');

  /// Cam gündüz örtüsü (tuvalde yok; zemin ortası rengiyle buzlu örtü).
  static final Color overlayScrimCamDay = parseCssColor(
    'rgba(214,238,246,0.6)',
  );

  /// Oyun örtüsü.
  static final Color overlayScrimOyun = parseCssColor('rgba(11,37,69,0.55)');

  /// Modern örtüsü.
  static final Color overlayScrimModern = parseCssColor('rgba(15,36,48,0.35)');

  /// Oyun kart dış boşluğu (dp).
  static const double overlayPadOyun = 22.0;

  /// Oyun kart köşesi (dp).
  static const double overlayCardRadiusOyun = 30.0;

  /// Cam kart köşesi (dp).
  static const double overlayCardRadiusCam = 28.0;

  /// Modern alt sayfa üst köşesi (dp).
  static const double overlaySheetRadiusModern = 28.0;

  /// Oyun 3B alt kenar (dp).
  static const double overlayCardDepthOyun = 8.0;

  /// Modern alt sayfa üst iç boşluğu (dp).
  static const double overlaySheetPadTopModern = 28.0;

  /// Modern alt sayfa alt iç boşluğu (dp).
  static const double overlaySheetPadBottomModern = 30.0;

  /// Oyun ve Cam öğeler arası (dp).
  static const double overlayGap = 10.0;

  /// Oyun başlık boyutu (dp).
  static const double overlayTitleSizeOyun = 32.0;

  /// Oyun ara verildi ve kayıt hatası başlığı (dp; tuvalde yok, uzun başlık
  /// kartın içinde tek satıra sığsın).
  static const double overlayDialogTitleSizeOyun = 26.0;

  /// Cam başlık boyutu (dp).
  static const double overlayTitleSizeCam = 26.0;

  /// Modern başlık boyutu (dp; büyük harf).
  static const double overlayTitleSizeModern = 13.0;

  /// Modern başlık harf aralığı.
  static const double overlayTitleTrackingModern = 1.4;

  /// Sayılar ve açıklama yazı boyutu (dp).
  static const double overlayCountsSize = 15.0;

  /// Cam gece sayılar rengi.
  static final Color overlayCountsCamNight = parseCssColor(
    'rgba(226,244,255,0.85)',
  );

  /// Oyun puan boyutu (dp).
  static const double overlayScoreSizeOyun = 36.0;

  /// Cam puan boyutu (dp).
  static const double overlayScoreSizeCam = 34.0;

  /// Modern puan boyutu (dp).
  static const double overlayScoreSizeModern = 40.0;

  /// Cam puan biriminin boyutu (dp).
  static const double overlayScoreUnitSize = 14.0;

  /// Modern puan biriminin boyutu (dp).
  static const double overlayScoreUnitSizeModern = 15.0;

  /// Cam gece puan birimi rengi.
  static final Color overlayScoreUnitCamNight = parseCssColor(
    'rgba(226,244,255,0.8)',
  );

  /// Oyun tur sonu yıldızı (dp).
  static const double overlayStarSizeOyun = 52.0;

  /// Cam tur sonu yıldızı (dp; tuvalde yok).
  static const double overlayStarSizeCam = 40.0;

  /// Modern tur sonu yıldızı (dp; tuvalde yok).
  static const double overlayStarSizeModern = 32.0;

  /// Oyun yıldız dış çizgisi (24 birimlik).
  static const double overlayStarStroke = 1.2;

  /// Oyun sönük yıldız üst rengi.
  static final Color overlayStarOffTopOyun = parseCssColor('#F2F7FC');

  /// Oyun sönük yıldız alt rengi.
  static final Color overlayStarOffBottomOyun = parseCssColor('#B9CADC');

  // ---- Yarışma ekranı (Oyun/Cam/Modern-Soru) ----

  /// Modern bölümler arası (dp).
  static const double roundGapModern = 14.0;

  /// Modern puan barı ile "Soru sonuçları" satırı arası (dp; tuval
  /// Modern-Soru puan bölümü `gap: 10px`).
  static const double roundDotsGapModern = 10.0;

  /// "Soru sonuçları" şeridinin yüksekliği (dp; tuval 6 px).
  static const double resultDotHeight = 6.0;

  /// Yanlış şeridinin ortasındaki kırık (dp; tuvalde yok, renge ek şekil).
  static const double resultDotBreak = 2.0;

  /// Boş (süre doldu) şeridinin çerçevesi (dp; tuvalde yok, renge ek şekil).
  static const double resultDotStroke = 1.5;

  /// Oyun: geri bildirim / ipucu / okuma yuvası yüksekliği (dp).
  static const double roundSlotHeightOyun = 54.0;

  /// Cam yuva yüksekliği (dp).
  static const double roundSlotHeightCam = 48.0;

  /// Modern yuva yüksekliği (dp).
  static const double roundSlotHeightModern = 44.0;

  /// Şıklar arası (Cam, Modern; dp).
  static const double roundAnswerGap = 10.0;

  /// Cam soru sayacı dikey iç boşluğu (dp).
  static const double roundCounterPadYCam = 7.0;

  /// Oyun soru sayacı yazı boyutu (dp).
  static const double roundCounterSizeOyun = 19.0;

  /// Cam soru sayacı yazı boyutu (dp).
  static const double roundCounterSizeCam = 14.0;

  /// Modern soru sayacı yazı boyutu (dp).
  static const double roundCounterSizeModern = 15.0;

  /// Oyun soru sayacı 3B kalınlığı (dp).
  static const double roundCounterDepthOyun = 4.0;

  // ---- Tur bilgi alanı (IyRoundInfo; tuvalde yok, türetildi) ----

  /// Bilgi satırı yazı boyutu (Cam, Modern; dp; geri sayım alt yazısıyla
  /// aynı ölçek).
  static const double roundInfoTextSize = 13.5;

  /// Oyun bilgi satırı yazı boyutu (dp).
  static const double roundInfoTextSizeOyun = 14.0;

  /// Bilgi satırının simgesi (dp).
  static const double roundInfoIconSize = 16.0;

  /// Bilgi simgesinin çizgi kalınlığı (24 birimlik).
  static const double roundInfoIconStroke = 2.0;

  /// Simge ile metin arası (dp).
  static const double roundInfoIconGap = 10.0;

  /// Satırlar arası (dp).
  static const double roundInfoLineGap = 8.0;

  /// Bilgi yüzeyinin yatay iç boşluğu (Oyun, Cam; dp).
  static const double roundInfoPadX = 16.0;

  /// Bilgi yüzeyinin dikey iç boşluğu (Oyun, Cam; dp).
  static const double roundInfoPadY = 12.0;

  /// Oyun bilgi kartı köşesi (dp).
  static const double roundInfoRadiusOyun = 20.0;

  /// Cam bilgi yüzeyi köşesi (dp).
  static const double roundInfoRadiusCam = 18.0;

  /// Oyun bilgi kartı 3B kalınlığı (dp).
  static const double roundInfoDepthOyun = 4.0;

  /// Modern bilgi bölümünün üst çizgiden boşluğu (dp; puan bölümüyle aynı).
  static const double roundInfoPadTopModern = 14.0;

  /// Oyun puan kartı köşesi (dp).
  static const double roundScoreRadiusOyun = 24.0;

  /// Cam puan kartı köşesi (dp).
  static const double roundScoreRadiusCam = 22.0;

  /// Oyun puan kartı 3B kalınlığı (dp).
  static const double roundScoreDepthOyun = 6.0;

  /// Cam puan kartı üst iç boşluğu (dp).
  static const double roundScorePadTopCam = 14.0;

  /// Puan kartı alt iç boşluğu (dp).
  static const double roundScorePadBottom = 18.0;

  /// Modern puan bölümünün üst çizgiden boşluğu (dp).
  static const double roundScorePadTopModern = 14.0;

  // ---- Sonuç ve inceleme ekranları (A5; `A5-*-Sonuc/Yanlislar.dc.html`) ----

  /// Oyun'da kart başlığı (`Oyun-Ayarlar.dc.html`, "Konular": Baloo 2,
  /// 20 px, 800).
  static const double cardTitleSizeOyun = 20.0;

  /// Oyun'da satır başlığı kalınlığı (gövde metni 800'dür).
  static const FontWeight rowTitleWeightOyun = FontWeight.w900;

  /// Oyun sonuç başlığı.
  static const double resultTitleSizeOyun = 36.0;

  /// Oyun'da geri düğmeli ekran başlığı.
  static const double screenTitleSizeOyun = 30.0;

  /// Cam ekran başlığı.
  static const double screenTitleSizeCam = 22.0;

  /// Modern ekran başlığı.
  static const double screenTitleSizeModern = 21.0;

  /// Başlığın alt satırı ve rozet kartının küçük yazıları.
  static const double screenSubtitleSize = 12.5;

  /// Modern alt satırın harf aralığı.
  static const double screenSubtitleTrackingModern = 1.4;

  /// Oyun başlığının alt gölgesi.
  static final List<Shadow> screenTitleShadowOyun = [
    Shadow(
      color: parseCssColor('rgba(11,37,69,0.35)'),
      offset: const Offset(0, 4),
    ),
  ];

  /// Oyun büyük toplam puanın lacivert dış çizgisi.
  static final List<Shadow> resultHeroOutlineOyun = [
    for (final offset in const [
      Offset(0, 3),
      Offset(3, 0),
      Offset(-3, 0),
      Offset(0, -3),
      Offset(2, 2),
      Offset(-2, 2),
      Offset(2, -2),
      Offset(-2, -2),
    ])
      Shadow(color: parseCssColor('#0B2545'), offset: offset),
  ];

  /// Oyun büyük toplam puan.
  static const double resultHeroSizeOyun = 58.0;

  /// Modern büyük toplam puan.
  static const double resultHeroSizeModern = 96.0;

  /// Modern toplam puanın harf aralığı.
  static const double resultHeroTrackingModern = -2.0;

  /// Oyun yan yıldız (sonuç ekranı).
  static const double resultStarSideOyun = 58.0;

  /// Oyun orta yıldız.
  static const double resultStarMiddleOyun = 76.0;

  /// Cam yan yıldız.
  static const double resultStarSideCam = 38.0;

  /// Cam orta yıldız.
  static const double resultStarMiddleCam = 52.0;

  /// "N sorudan K doğru".
  static const double resultHeadlineSize = 16.0;

  /// Döküm satırı ve kart metni.
  static const double resultLineSize = 14.0;

  /// Döküm satırının en az yüksekliği.
  static const double resultLineHeight = 30.0;

  /// Toplam satırının sayısı.
  static const double resultTotalSize = 28.0;

  /// Renk noktası.
  static const double resultDotSize = 10.0;

  /// Bilgi notunun simgesi.
  static const double resultIconSize = 20.0;

  /// İstatistik hücresinin en az eni.
  static const double statCellMinWidth = 64.0;

  /// İstatistik ve genel puan sayısı.
  static const double statValueSize = 19.0;

  /// Rozet simgesi.
  static const double badgeIconSize = 32.0;

  /// Boş durum simgesi.
  static const double emptyIconSize = 56.0;

  /// İncelemede soru metni.
  static const double reviewQuestionSize = 17.0;

  /// Süre grafiğinin sütun alanı.
  static const double chartHeight = 96.0;

  /// Sütun köşesi.
  static const double chartBarRadius = 4.0;

  /// "Soru soru puan" bölümünde soru numarası sütununun genişliği (metin
  /// ölçeğiyle büyür) ve bölümün kendiliğinden açık kalacağı en çok soru.
  static const double scoreListNumberWidth = 28.0;

  /// Bu sayıdan çok soruda "Soru soru puan" bölümü katlı başlar.
  static const int scoreListOpenLimit = 10;

  /// Bu sayıdan çok soruda numara ve şekil yazılmaz.
  static const int chartLabelLimit = 20;

  /// Eylemlerin altta sabit kalacağı en büyük metin ölçeği.
  static const double pinnedActionsMaxScale = 1.3;

  /// Sabit eylemler için en az yükseklik.
  static const double pinnedActionsMinHeight = 600.0;

  /// Cam perdesinin üst ve alt saydamlığı.
  static const double pageVeilTop = 0.35;

  /// Cam perdesinin alt saydamlığı.
  static const double pageVeilBottom = 0.6;

  /// Rozet satırındaki madalya.
  static const double medalLineSize = 46.0;

  /// Boş durumdaki madalya.
  static const double medalEmptySize = 132.0;

  /// Rozet adı.
  static const double badgeNameSize = 15.0;

  /// Modern rozet zeminindeki altın karışımı.
  static const double badgeTintAlpha = 0.18;

  /// Boş durum iletisi.
  static const double emptyTextSize = 22.0;

  /// Oyun sonuç madalyonunun dış ve iç çapı.
  static const double heroDiscSize = 176.0;

  /// Oyun sonuç madalyonunun iç dairesi.
  static const double heroInnerSize = 148.0;

  /// Oyun yıldız ve madalyon alanının yüksekliği.
  static const double heroAreaHeight = 216.0;

  /// Oyun ışın demetinin çapı.
  static const double heroRaysSize = 320.0;

  /// Oyun ışınlarının saydamlığı.
  static const double heroRaysAlpha = 0.13;

  /// Cam büyük toplam puan.
  static const double resultHeroSizeCam = 88.0;

  /// Cam toplamın arkasındaki halenin saydamlığı.
  static const double heroHaloAlpha = 0.72;

  /// Döküm sütunundaki sayı.
  static const double breakdownValueSize = 21.0;

  /// Döküm ve istatistik etiketi.
  static const double breakdownLabelSize = 11.5;

  /// Bu metin ölçeğinin üstünde yan yana döküm alt alta dizilir.
  static const double breakdownRowMaxScale = 1.3;

  /// İnceleme satırının yuvarlak simgesi.
  static const double reviewDotSize = 30.0;

  /// Geçmiş zaman çizgisinin kalınlığı ve duraklarının çapı.
  static const double historyLineWidth = 3.0;

  /// Zaman çizgisindeki durak noktasının çapı.
  static const double historyDotSize = 12.0;

  /// İnceleme cevap şeridinin en az yüksekliği (dokunma hedefi ölçüsü).
  static const double reviewBandMinHeight = 44.0;

  /// Soru numarası rozetinin çapı.
  static const double reviewBadgeSize = 36.0;

  /// Oyun inceleme yaprağının üst köşesi.
  static const double reviewSheetRadius = 28.0;

  /// Genel ve haftalık puanın büyük sayısı.
  static const double scoreBigSize = 28.0;

  /// Bu enin altında genel ve haftalık puan alt alta dizilir.
  static const double scoreSplitMinWidth = 290.0;

  /// Modern istatistik sayısı.
  static const double statValueSizeModern = 26.0;

  /// İstatistik simgesi.
  static const double statIconSize = 14.0;

  /// İnceleme sorusunun sıra numarası (Cam ve Oyun).
  static const double reviewNumberSize = 15.0;

  /// Modern inceleme sırasının serif numarası.
  static const double reviewNumberSizeModern = 40.0;
}
