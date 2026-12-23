import 'package:material_ui/material_ui.dart';

import '../foundation/css_values.dart';
import 'iy_palette.dart';

// Bu dosya tuvaldeki değerlerden türetilmiştir (design/canvas-kaynak/
// *-Siralama, *-Ana, *-Hazir, *-Profil). Cam gündüz değerlerinin tuvalde
// karşılığı yoktur; gece paletiyle aynı ailede türetilmiştir.

Color _c(String css) => parseCssColor(css);

/// Kutunun nasıl çizileceği.
enum IyBoxKind {
  /// Düz dolgu, çerçeve ve (Oyun'da) 3B alt kenar.
  plain,

  /// Cam kart (`IySurfaceKind.card`).
  glassCard,

  /// Soluk cam (`IySurfaceKind.soft`).
  glassSoft,

  /// Renkli cam (`IySurfaceKind.tinted`).
  glassTinted,
}

/// Bir kutunun görünümü (tokens.json `themes.*.shell.*Box`).
@immutable
class IyBoxLook {
  /// Görünüm.
  const IyBoxLook({
    required this.kind,
    required this.fill,
    required this.fillEnd,
    required this.border,
    required this.borderWidth,
    required this.edge,
    required this.edgeDepth,
    required this.radius,
  });

  /// Çizim türü; cam türlerinde diğer alanlar `radius` dışında yok sayılır.
  final IyBoxKind kind;

  /// Üst ve alt dolgu (aynıysa düz renk).
  final Color fill, fillEnd;

  /// Çerçeve rengi ve kalınlığı.
  final Color border;

  /// Çerçeve kalınlığı.
  final double borderWidth;

  /// Oyun'daki 3B alt kenar rengi ve kalınlığı.
  final Color edge;

  /// Alt kenar kalınlığı (dp); 0 ise yok.
  final double edgeDepth;

  /// Köşe yarıçapı.
  final double radius;

  /// Cam türü mü.
  bool get isGlass => kind != IyBoxKind.plain;

  /// Köşe.
  BorderRadius get borderRadius => BorderRadius.circular(radius);

  /// Köşe yarıçapı değiştirilmiş kopya.
  /// Dolgusu ve çerçevesi değiştirilmiş kopya (yüksek kontrast türevleri).
  IyBoxLook withColors({
    Color? fill,
    Color? fillEnd,
    Color? border,
    double? borderWidth,
  }) => IyBoxLook(
    kind: kind,
    fill: fill ?? this.fill,
    fillEnd: fillEnd ?? fill ?? this.fillEnd,
    border: border ?? this.border,
    borderWidth: borderWidth ?? this.borderWidth,
    edge: edge,
    edgeDepth: edgeDepth,
    radius: radius,
  );

  IyBoxLook withRadius(double value) => IyBoxLook(
    kind: kind,
    fill: fill,
    fillEnd: fillEnd,
    border: border,
    borderWidth: borderWidth,
    edge: edge,
    edgeDepth: edgeDepth,
    radius: value,
  );
}

/// Kabuk bileşenlerinin (avatar, alt gezinme, sıralama, Akıllı Rehber) ölçü ve
/// renkleri (tokens.json `themes.*.shell`).
@immutable
class IyShellLook {
  /// Tüm alanlarla oluşturur; hazır paletler için [IyShellLook.forPalette].
  const IyShellLook({
    required this.avatarFill,
    required this.avatarBorder,
    required this.avatarBorderWidth,
    required this.avatarSelectedRingWidth,
    required this.pickerAvatarSize,
    required this.pickerGap,
    required this.pickerColumns,
    required this.navBox,
    required this.navSelectedBox,
    required this.navTopBorder,
    required this.navTopBorderWidth,
    required this.navPadding,
    required this.navPaddingTop,
    required this.navItemPadH,
    required this.navItemPadV,
    required this.navItemGap,
    required this.navSelectedText,
    required this.navUnselectedText,
    required this.navLabelSize,
    required this.navSelectedWeight,
    required this.navUnselectedWeight,
    required this.navIconSize,
    required this.navIconStroke,
    required this.podiumFirstRing,
    required this.podiumRing,
    required this.podiumRingBorder,
    required this.podiumRingShadow,
    required this.podiumGlowBlurFirst,
    required this.podiumGlowBlur,
    required this.podiumGlowAlphaFirst,
    required this.podiumGlowAlpha,
    required this.podiumRingFillAlpha,
    required this.podiumBase1,
    required this.podiumBase2,
    required this.podiumBase3,
    required this.podiumBaseRadiusTop,
    required this.podiumBaseRadiusBottom,
    required this.podiumBasePadTop,
    required this.podiumBaseInset,
    required this.podiumFillAlphaTop,
    required this.podiumFillAlphaBottom,
    required this.podiumBorderAlpha,
    required this.podiumHighlight,
    required this.podiumValuePill,
    required this.podiumRankSize,
    required this.podiumNameSize,
    required this.podiumNameWeight,
    required this.podiumNameMinHeight,
    required this.podiumValueSize,
    required this.podiumValueWeight,
    required this.podiumGap,
    required this.podiumValuePadH,
    required this.podiumValuePadV,
    required this.medal1Face,
    required this.medal1Edge,
    required this.medal2Face,
    required this.medal2Edge,
    required this.medal3Face,
    required this.medal3Edge,
    required this.rowMinHeight,
    required this.rowGap,
    required this.rowDivider,
    required this.rowDividerWidth,
    required this.rowRankWidth,
    required this.rowRankSize,
    required this.rowRankWeight,
    required this.rowRankBadge,
    required this.rowAvatarSize,
    required this.rowNameSize,
    required this.rowNameWeight,
    required this.rowSubSize,
    required this.rowSubWeight,
    required this.rowValueSize,
    required this.rowValueWeight,
    required this.meBox,
    required this.meMinHeight,
    required this.mePadH,
    required this.meRankSize,
    required this.meRankMinWidth,
    required this.meNameWeight,
    required this.meValueSize,
    required this.meRankText,
    required this.meSubText,
    required this.sheetScrim,
    required this.sheetFill,
    required this.sheetFillEnd,
    required this.sheetBorderTop,
    required this.sheetBorderTopWidth,
    required this.sheetShadow,
    required this.sheetRadius,
    required this.sheetPadTop,
    required this.sheetPadH,
    required this.sheetPadBottom,
    required this.sheetGap,
    required this.sheetItemGap,
    required this.sheetTitleGap,
    required this.sheetHandleWidth,
    required this.sheetHandleHeight,
    required this.sheetHandle,
    required this.sheetTitleSize,
    required this.sheetTitleWeight,
    required this.sourceSize,
    required this.sourceWeight,
    required this.sourcePadH,
    required this.sourcePadV,
    required this.sourceDeviceText,
    required this.sourceDeviceFill,
    required this.sourceDeviceBorder,
    required this.sourceOnlineText,
    required this.sourceOnlineFill,
    required this.sourceOnlineBorder,
    required this.iconButtonBox,
    required this.iconButtonSize,
    required this.iconButtonGlyph,
    required this.iconButtonStroke,
    required this.headIconBox,
    required this.headIconSize,
    required this.headIconGlyph,
    required this.headIconColor,
    required this.headIconStroke,
    required this.nurBox,
    required this.nurSize,
    required this.nurGlyph,
    required this.nurStroke,
    required this.nurFlame,
    required this.balloonFill,
    required this.balloonRadius,
    required this.balloonTail,
    required this.balloonPadH,
    required this.balloonPadV,
    required this.balloonTextSize,
    required this.balloonTextWeight,
    required this.panelBox,
    required this.panelPad,
    required this.panelGap,
    required this.quoteSize,
    required this.quoteWeight,
    required this.inputBox,
    required this.inputHeight,
    required this.inputPadStart,
    required this.inputPadEnd,
    required this.inputInset,
    required this.inputInsetColor,
    required this.inputTextSize,
    required this.inputTextWeight,
    required this.sendBox,
    required this.sendSize,
    required this.sendGlyph,
    required this.sendIcon,
    required this.chipBox,
    required this.chipPadH,
    required this.chipTextSize,
    required this.chipTextWeight,
    required this.chipsFadeStart,
    required this.rowsBox,
    required this.rowsPadH,
    required this.rowsPadV,
    required this.rowsRowMinHeight,
    required this.rowsRowPadV,
    required this.rowsDivider,
    required this.rowsDividerWidth,
    required this.rowsLabelText,
    required this.rowsLabelSize,
    required this.rowsLabelWeight,
    required this.rowsValueSize,
    required this.rowsValueWeight,
    required this.savedText,
    required this.savedFill,
    required this.savedBorder,
    required this.savedSize,
    required this.savedWeight,
    required this.savedPadH,
    required this.savedPadV,
    required this.noteFill,
    required this.noteText,
    required this.noteIcon,
    required this.noteRadius,
    required this.notePadH,
    required this.notePadV,
    required this.noteSize,
    required this.noteIconSize,
    required this.noteIconTop,
    required this.noteGap,
    required this.noteWeight,
    required this.readyStartBox,
    required this.readyChangeBox,
    required this.readyButtonHeight,
    required this.readyStartScrim,
    required this.readyStartSize,
    required this.readyStartWeight,
    required this.readyStartText,
    required this.readyChangeSize,
    required this.readyChangeWeight,
    required this.readyChangeText,
    required this.readyTitleSize,
    required this.readyTitleWeight,
    required this.reviewTitleSize,
    required this.readyBadgeBox,
    required this.readyBadgeSize,
    required this.readyBadgeIcon,
    required this.helpTitleSize,
    required this.helpTitleWeight,
    required this.helpBodySize,
    required this.helpBodyWeight,
    required this.helpBodyHeight,
    required this.triesBox,
    required this.triesMinHeight,
    required this.triesSize,
    required this.triesWeight,
    required this.rulingIconBox,
    required this.rulingIconSize,
    required this.rulingIconColor,
    required this.reportSize,
    required this.reportWeight,
    required this.reportLink,
    required this.thanksText,
  });

  /// Palete göre kabuk tokenları.
  factory IyShellLook.forPalette(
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

  // ---- Yüksek kontrast (tokens.json `highContrast.shell`) ----
  //
  // Yalnızca metin ve simge renkleri, ince çizgiler, kürsü dolguları ve alt
  // sayfa dolgusu değişir; ölçüler aynıdır. Kutuların dolgu ve kenarı cam
  // için [IyGlass] yüksek kontrast tarifinden, düz kutular için [IyBox]
  // içinde 2 dp kenarla gelir.

  static final _oyunHc = _oyun._with(
    navSelectedText: _c('#061A33'),
    navUnselectedText: _c('#2B4766'),
    sourceDeviceText: _c('#064340'),
    sourceDeviceFill: _c('#D6F6F3'),
    sourceOnlineText: _c('#4A3000'),
    savedText: _c('#5A3C00'),
    meSubText: _c('#3F2E00'),
    meRankText: _c('#061A33'),
    noteText: _c('#4A3000'),
    noteIcon: _c('#7A4C00'),
    reportLink: _c('#0A3A78'),
    rowsLabelText: _c('#2B4766'),
    thanksText: _c('#0A5A2C'),
    readyStartText: _c('#061A33'),
    readyChangeText: _c('#061A33'),
    rowDivider: _c('#8AA0B8'),
    rowsDivider: _c('#8AA0B8'),
    sheetHandle: _c('#5B7391'),
  );

  static final _camNightHc = _camNight._with(
    navSelectedText: _c('#FFFFFF'),
    navUnselectedText: _c('#D6EAF8'),
    sourceDeviceText: _c('#FFFFFF'),
    sourceDeviceFill: _c('#0B4A55'),
    sourceDeviceBorder: _c('#8FF0E6'),
    sourceOnlineText: _c('#FFE7A3'),
    sourceOnlineFill: _c('#4A3A00'),
    sourceOnlineBorder: _c('#FFD84A'),
    savedText: _c('#FFE7A3'),
    savedBorder: _c('#FFD84A'),
    meSubText: _c('#FFFFFF'),
    meRankText: _c('#FFFFFF'),
    noteText: _c('#FFE7A3'),
    noteIcon: _c('#FFE08A'),
    reportLink: _c('#BFEAFF'),
    rowsLabelText: _c('#E6F2FB'),
    thanksText: _c('#B5F7EF'),
    readyStartText: _c('#FFFFFF'),
    readyChangeText: _c('#FFFFFF'),
    readyStartScrim: const Color(0x00000000),
    rowDivider: _c('#7FA3C0'),
    rowsDivider: _c('#7FA3C0'),
    sheetBorderTop: _c('#FFFFFF'),
    avatarBorder: _c('#FFFFFF'),
    headIconColor: _c('#FFE08A'),
    rulingIconColor: _c('#FFE08A'),
    sheetFill: _c('rgba(16,56,96,0.98)'),
    sheetFillEnd: _c('rgba(8,36,64,0.98)'),
    sheetScrim: _c('rgba(2,12,24,0.72)'),
    sheetHandle: _c('#FFFFFF'),
    podiumFillAlphaTop: 1,
    podiumFillAlphaBottom: 1,
    podiumBorderAlpha: 1,
    medal1Face: _c('#8A6A00'),
    medal2Face: _c('#4F6A82'),
    medal3Face: _c('#8A4B1F'),
  );

  static final _camDayHc = _camDay._with(
    navSelectedText: _c('#031420'),
    navUnselectedText: _c('#243D4F'),
    sourceDeviceText: _c('#043E45'),
    sourceDeviceFill: _c('#D4F1EE'),
    sourceDeviceBorder: _c('#055560'),
    sourceOnlineText: _c('#4A3500'),
    sourceOnlineFill: _c('#FFF0C4'),
    sourceOnlineBorder: _c('#8A6100'),
    savedText: _c('#5A4200'),
    savedBorder: _c('#8A6100'),
    meSubText: _c('#031420'),
    meRankText: _c('#031420'),
    noteText: _c('#5A4200'),
    noteIcon: _c('#5A4200'),
    reportLink: _c('#043E45'),
    rowsLabelText: _c('#243D4F'),
    thanksText: _c('#043E45'),
    readyStartText: _c('#031420'),
    readyChangeText: _c('#031420'),
    rowDivider: _c('#6A8497'),
    rowsDivider: _c('#6A8497'),
    sheetBorderTop: _c('#0B3C5D'),
    avatarBorder: _c('#0B3C5D'),
    headIconColor: _c('#5A4200'),
    rulingIconColor: _c('#5A4200'),
    sheetFill: _c('rgba(255,255,255,0.98)'),
    sheetFillEnd: _c('rgba(240,249,253,0.98)'),
    sheetScrim: _c('rgba(11,37,69,0.55)'),
    sheetHandle: _c('#0B3C5D'),
    podiumFillAlphaTop: 1,
    podiumFillAlphaBottom: 1,
    podiumBorderAlpha: 1,
    medal1Face: _c('#F6D27E'),
    medal2Face: _c('#B9CCDD'),
    medal3Face: _c('#E8B98F'),
  );

  static final _modernHc = _modern._with(
    readyStartBox: _modern.readyStartBox.withColors(fill: _c('#075A62')),
    navSelectedText: _c('#075A62'),
    navUnselectedText: _c('#30495A'),
    sourceDeviceText: _c('#04464C'),
    sourceDeviceFill: _c('#E4F1F3'),
    sourceOnlineText: _c('#5A4200'),
    sourceOnlineFill: _c('#FDF3D2'),
    savedText: _c('#04464C'),
    meSubText: _c('#30495A'),
    meRankText: _c('#04464C'),
    noteText: _c('#5A4200'),
    noteIcon: _c('#8A6100'),
    reportLink: _c('#075A62'),
    rowsLabelText: _c('#30495A'),
    thanksText: _c('#0A6038'),
    readyChangeText: _c('#08161D'),
    rowDivider: _c('#8AA0AB'),
    rowsDivider: _c('#8AA0AB'),
    navTopBorder: _c('#3F5864'),
    avatarBorder: _c('#3F5864'),
    headIconColor: _c('#075A62'),
    rulingIconColor: _c('#8A6100'),
    sheetHandle: _c('#8AA0AB'),
  );

  /// `avatarFill`.
  final Color avatarFill;

  /// `avatarBorder`.
  final Color avatarBorder;

  /// `avatarBorderWidth`.
  final double avatarBorderWidth;

  /// `avatarSelectedRingWidth`.
  final double avatarSelectedRingWidth;

  /// `pickerAvatarSize`.
  final double pickerAvatarSize;

  /// `pickerGap`.
  final double pickerGap;

  /// `pickerColumns`.
  final double pickerColumns;

  /// `navBox`.
  final IyBoxLook navBox;

  /// `navSelectedBox`.
  final IyBoxLook navSelectedBox;

  /// `navTopBorder`.
  final Color navTopBorder;

  /// `navTopBorderWidth`.
  final double navTopBorderWidth;

  /// `navPadding`.
  final double navPadding;

  /// `navPaddingTop`.
  final double navPaddingTop;

  /// `navItemPadH`.
  final double navItemPadH;

  /// `navItemPadV`.
  final double navItemPadV;

  /// `navItemGap`.
  final double navItemGap;

  /// `navSelectedText`.
  final Color navSelectedText;

  /// `navUnselectedText`.
  final Color navUnselectedText;

  /// `navLabelSize`.
  final double navLabelSize;

  /// `navSelectedWeight`.
  final double navSelectedWeight;

  /// `navUnselectedWeight`.
  final double navUnselectedWeight;

  /// `navIconSize`.
  final double navIconSize;

  /// `navIconStroke`.
  final double navIconStroke;

  /// `podiumFirstRing`.
  final double podiumFirstRing;

  /// `podiumRing`.
  final double podiumRing;

  /// `podiumRingBorder`.
  final double podiumRingBorder;

  /// `podiumRingShadow`.
  final BoxShadow podiumRingShadow;

  /// `podiumGlowBlurFirst`.
  final double podiumGlowBlurFirst;

  /// `podiumGlowBlur`.
  final double podiumGlowBlur;

  /// `podiumGlowAlphaFirst`.
  final double podiumGlowAlphaFirst;

  /// `podiumGlowAlpha`.
  final double podiumGlowAlpha;

  /// `podiumRingFillAlpha`.
  final double podiumRingFillAlpha;

  /// `podiumBase1`.
  final double podiumBase1;

  /// `podiumBase2`.
  final double podiumBase2;

  /// `podiumBase3`.
  final double podiumBase3;

  /// `podiumBaseRadiusTop`.
  final double podiumBaseRadiusTop;

  /// `podiumBaseRadiusBottom`.
  final double podiumBaseRadiusBottom;

  /// `podiumBasePadTop`.
  final double podiumBasePadTop;

  /// `podiumBaseInset`.
  final double podiumBaseInset;

  /// `podiumFillAlphaTop`.
  final double podiumFillAlphaTop;

  /// `podiumFillAlphaBottom`.
  final double podiumFillAlphaBottom;

  /// `podiumBorderAlpha`.
  final double podiumBorderAlpha;

  /// `podiumHighlight`.
  final Color podiumHighlight;

  /// `podiumValuePill`.
  final Color podiumValuePill;

  /// `podiumRankSize`.
  final double podiumRankSize;

  /// `podiumNameSize`.
  final double podiumNameSize;

  /// `podiumNameWeight`.
  final double podiumNameWeight;

  /// `podiumNameMinHeight`.
  final double podiumNameMinHeight;

  /// `podiumValueSize`.
  final double podiumValueSize;

  /// `podiumValueWeight`.
  final double podiumValueWeight;

  /// `podiumGap`.
  final double podiumGap;

  /// `podiumValuePadH`.
  final double podiumValuePadH;

  /// `podiumValuePadV`.
  final double podiumValuePadV;

  /// `medal1Face`.
  final Color medal1Face;

  /// `medal1Edge`.
  final Color medal1Edge;

  /// `medal2Face`.
  final Color medal2Face;

  /// `medal2Edge`.
  final Color medal2Edge;

  /// `medal3Face`.
  final Color medal3Face;

  /// `medal3Edge`.
  final Color medal3Edge;

  /// `rowMinHeight`.
  final double rowMinHeight;

  /// `rowGap`.
  final double rowGap;

  /// `rowDivider`.
  final Color rowDivider;

  /// `rowDividerWidth`.
  final double rowDividerWidth;

  /// `rowRankWidth`.
  final double rowRankWidth;

  /// `rowRankSize`.
  final double rowRankSize;

  /// `rowRankWeight`.
  final double rowRankWeight;

  /// `rowRankBadge`.
  final double rowRankBadge;

  /// `rowAvatarSize`.
  final double rowAvatarSize;

  /// `rowNameSize`.
  final double rowNameSize;

  /// `rowNameWeight`.
  final double rowNameWeight;

  /// `rowSubSize`.
  final double rowSubSize;

  /// `rowSubWeight`.
  final double rowSubWeight;

  /// `rowValueSize`.
  final double rowValueSize;

  /// `rowValueWeight`.
  final double rowValueWeight;

  /// `meBox`.
  final IyBoxLook meBox;

  /// `meMinHeight`.
  final double meMinHeight;

  /// `mePadH`.
  final double mePadH;

  /// `meRankSize`.
  final double meRankSize;

  /// `meRankMinWidth`.
  final double meRankMinWidth;

  /// `meNameWeight`.
  final double meNameWeight;

  /// `meValueSize`.
  final double meValueSize;

  /// `meRankText`.
  final Color meRankText;

  /// `meSubText`.
  final Color meSubText;

  /// `sheetScrim`.
  final Color sheetScrim;

  /// `sheetFill`.
  final Color sheetFill;

  /// `sheetFillEnd`.
  final Color sheetFillEnd;

  /// `sheetBorderTop`.
  final Color sheetBorderTop;

  /// `sheetBorderTopWidth`.
  final double sheetBorderTopWidth;

  /// `sheetShadow`.
  final BoxShadow sheetShadow;

  /// `sheetRadius`.
  final double sheetRadius;

  /// `sheetPadTop`.
  final double sheetPadTop;

  /// `sheetPadH`.
  final double sheetPadH;

  /// `sheetPadBottom`.
  final double sheetPadBottom;

  /// `sheetGap`.
  final double sheetGap;

  /// `sheetItemGap`.
  final double sheetItemGap;

  /// `sheetTitleGap`.
  final double sheetTitleGap;

  /// `sheetHandleWidth`.
  final double sheetHandleWidth;

  /// `sheetHandleHeight`.
  final double sheetHandleHeight;

  /// `sheetHandle`.
  final Color sheetHandle;

  /// `sheetTitleSize`.
  final double sheetTitleSize;

  /// `sheetTitleWeight`.
  final double sheetTitleWeight;

  /// `sourceSize`.
  final double sourceSize;

  /// `sourceWeight`.
  final double sourceWeight;

  /// `sourcePadH`.
  final double sourcePadH;

  /// `sourcePadV`.
  final double sourcePadV;

  /// `sourceDeviceText`.
  final Color sourceDeviceText;

  /// `sourceDeviceFill`.
  final Color sourceDeviceFill;

  /// `sourceDeviceBorder`.
  final Color sourceDeviceBorder;

  /// `sourceOnlineText`.
  final Color sourceOnlineText;

  /// `sourceOnlineFill`.
  final Color sourceOnlineFill;

  /// `sourceOnlineBorder`.
  final Color sourceOnlineBorder;

  /// `iconButtonBox`.
  final IyBoxLook iconButtonBox;

  /// `iconButtonSize`.
  final double iconButtonSize;

  /// `iconButtonGlyph`.
  final double iconButtonGlyph;

  /// `iconButtonStroke`.
  final double iconButtonStroke;

  /// `headIconBox`.
  final IyBoxLook headIconBox;

  /// `headIconSize`.
  final double headIconSize;

  /// `headIconGlyph`.
  final double headIconGlyph;

  /// `headIconColor`.
  final Color headIconColor;

  /// `headIconStroke`.
  final double headIconStroke;

  /// `nurBox`.
  final IyBoxLook nurBox;

  /// `nurSize`.
  final double nurSize;

  /// `nurGlyph`.
  final double nurGlyph;

  /// `nurStroke`.
  final double nurStroke;

  /// `nurFlame`.
  final Color nurFlame;

  /// `balloonFill`.
  final Color balloonFill;

  /// `balloonRadius`.
  final double balloonRadius;

  /// `balloonTail`.
  final double balloonTail;

  /// `balloonPadH`.
  final double balloonPadH;

  /// `balloonPadV`.
  final double balloonPadV;

  /// `balloonTextSize`.
  final double balloonTextSize;

  /// `balloonTextWeight`.
  final double balloonTextWeight;

  /// `panelBox`.
  final IyBoxLook panelBox;

  /// `panelPad`.
  final double panelPad;

  /// `panelGap`.
  final double panelGap;

  /// `quoteSize`.
  final double quoteSize;

  /// `quoteWeight`.
  final double quoteWeight;

  /// `inputBox`.
  final IyBoxLook inputBox;

  /// `inputHeight`.
  final double inputHeight;

  /// `inputPadStart`.
  final double inputPadStart;

  /// `inputPadEnd`.
  final double inputPadEnd;

  /// `inputInset`.
  final double inputInset;

  /// `inputInsetColor`.
  final Color inputInsetColor;

  /// `inputTextSize`.
  final double inputTextSize;

  /// `inputTextWeight`.
  final double inputTextWeight;

  /// `sendBox`.
  final IyBoxLook sendBox;

  /// `sendSize`.
  final double sendSize;

  /// `sendGlyph`.
  final double sendGlyph;

  /// `sendIcon`.
  final Color sendIcon;

  /// `chipBox`.
  final IyBoxLook chipBox;

  /// `chipPadH`.
  final double chipPadH;

  /// `chipTextSize`.
  final double chipTextSize;

  /// `chipTextWeight`.
  final double chipTextWeight;

  /// `chipsFadeStart`.
  final double chipsFadeStart;

  /// `rowsBox`.
  final IyBoxLook rowsBox;

  /// `rowsPadH`.
  final double rowsPadH;

  /// `rowsPadV`.
  final double rowsPadV;

  /// `rowsRowMinHeight`.
  final double rowsRowMinHeight;

  /// `rowsRowPadV`.
  final double rowsRowPadV;

  /// `rowsDivider`.
  final Color rowsDivider;

  /// `rowsDividerWidth`.
  final double rowsDividerWidth;

  /// `rowsLabelText`.
  final Color rowsLabelText;

  /// `rowsLabelSize`.
  final double rowsLabelSize;

  /// `rowsLabelWeight`.
  final double rowsLabelWeight;

  /// `rowsValueSize`.
  final double rowsValueSize;

  /// `rowsValueWeight`.
  final double rowsValueWeight;

  /// `savedText`.
  final Color savedText;

  /// `savedFill`.
  final Color savedFill;

  /// `savedBorder`.
  final Color savedBorder;

  /// `savedSize`.
  final double savedSize;

  /// `savedWeight`.
  final double savedWeight;

  /// `savedPadH`.
  final double savedPadH;

  /// `savedPadV`.
  final double savedPadV;

  /// `noteFill`.
  final Color noteFill;

  /// `noteText`.
  final Color noteText;

  /// `noteIcon`.
  final Color noteIcon;

  /// `noteRadius`.
  final double noteRadius;

  /// `notePadH`.
  final double notePadH;

  /// `notePadV`.
  final double notePadV;

  /// `noteSize`.
  final double noteSize;

  /// `noteIconSize`.
  final double noteIconSize;

  /// `noteIconTop`.
  final double noteIconTop;

  /// `noteGap`.
  final double noteGap;

  /// `noteWeight`.
  final double noteWeight;

  /// `readyStartBox`.
  final IyBoxLook readyStartBox;

  /// `readyChangeBox`.
  final IyBoxLook readyChangeBox;

  /// `readyButtonHeight`.
  final double readyButtonHeight;

  /// `readyStartScrim`.
  final Color readyStartScrim;

  /// `readyStartSize`.
  final double readyStartSize;

  /// `readyStartWeight`.
  final double readyStartWeight;

  /// `readyStartText`.
  final Color readyStartText;

  /// `readyChangeSize`.
  final double readyChangeSize;

  /// `readyChangeWeight`.
  final double readyChangeWeight;

  /// `readyChangeText`.
  final Color readyChangeText;

  /// `readyTitleSize`.
  final double readyTitleSize;

  /// `readyTitleWeight`.
  final double readyTitleWeight;

  /// `reviewTitleSize`.
  final double reviewTitleSize;

  /// `readyBadgeBox`.
  final IyBoxLook readyBadgeBox;

  /// `readyBadgeSize`.
  final double readyBadgeSize;

  /// `readyBadgeIcon`.
  final Color readyBadgeIcon;

  /// `helpTitleSize`.
  final double helpTitleSize;

  /// `helpTitleWeight`.
  final double helpTitleWeight;

  /// `helpBodySize`.
  final double helpBodySize;

  /// `helpBodyWeight`.
  final double helpBodyWeight;

  /// `helpBodyHeight`.
  final double helpBodyHeight;

  /// `triesBox`.
  final IyBoxLook triesBox;

  /// `triesMinHeight`.
  final double triesMinHeight;

  /// `triesSize`.
  final double triesSize;

  /// `triesWeight`.
  final double triesWeight;

  /// `rulingIconBox`.
  final IyBoxLook rulingIconBox;

  /// `rulingIconSize`.
  final double rulingIconSize;

  /// `rulingIconColor`.
  final Color rulingIconColor;

  /// `reportSize`.
  final double reportSize;

  /// `reportWeight`.
  final double reportWeight;

  /// `reportLink`.
  final Color reportLink;

  /// `thanksText`.
  final Color thanksText;

  static final _oyun = IyShellLook(
    avatarFill: _c('#C7F2EE'),
    avatarBorder: _c('#FFFFFF'),
    avatarBorderWidth: 3,
    avatarSelectedRingWidth: 4,
    pickerAvatarSize: 64,
    pickerGap: 10,
    pickerColumns: 5,
    navBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('#C9DEF0'),
      edgeDepth: 6,
      radius: 24,
    ),
    navSelectedBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#DCEFFF'),
      fillEnd: _c('#DCEFFF'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 16,
    ),
    navTopBorder: _c('rgba(0,0,0,0)'),
    navTopBorderWidth: 0,
    navPadding: 6,
    navPaddingTop: 6,
    navItemPadH: 16,
    navItemPadV: 6,
    navItemGap: 2,
    navSelectedText: _c('#0B2545'),
    navUnselectedText: _c('#4A6584'),
    navLabelSize: 12,
    navSelectedWeight: 900,
    navUnselectedWeight: 800,
    navIconSize: 24,
    navIconStroke: 2.2,
    podiumFirstRing: 54,
    podiumRing: 42,
    podiumRingBorder: 4,
    podiumRingShadow: parseCssShadow('0 4 0 rgba(11,37,69,0.25)'),
    podiumGlowBlurFirst: 0,
    podiumGlowBlur: 0,
    podiumGlowAlphaFirst: 0,
    podiumGlowAlpha: 0,
    podiumRingFillAlpha: 1,
    podiumBase1: 102,
    podiumBase2: 84,
    podiumBase3: 72,
    podiumBaseRadiusTop: 18,
    podiumBaseRadiusBottom: 0,
    podiumBasePadTop: 12,
    podiumBaseInset: 7,
    podiumFillAlphaTop: 1,
    podiumFillAlphaBottom: 1,
    podiumBorderAlpha: 0,
    podiumHighlight: _c('rgba(0,0,0,0)'),
    podiumValuePill: _c('#FFFFFF'),
    podiumRankSize: 26,
    podiumNameSize: 14,
    podiumNameWeight: 900,
    podiumNameMinHeight: 0,
    podiumValueSize: 22,
    podiumValueWeight: 800,
    podiumGap: 4,
    podiumValuePadH: 8,
    podiumValuePadV: 2,
    medal1Face: _c('#FFCF3D'),
    medal1Edge: _c('#D9A514'),
    medal2Face: _c('#DFE8F2'),
    medal2Edge: _c('#B6C6D8'),
    medal3Face: _c('#F0A868'),
    medal3Edge: _c('#C97D3C'),
    rowMinHeight: 56,
    rowGap: 12,
    rowDivider: _c('#EEF6FD'),
    rowDividerWidth: 2,
    rowRankWidth: 24,
    rowRankSize: 19,
    rowRankWeight: 800,
    rowRankBadge: 0,
    rowAvatarSize: 38,
    rowNameSize: 15,
    rowNameWeight: 900,
    rowSubSize: 12,
    rowSubWeight: 700,
    rowValueSize: 19,
    rowValueWeight: 800,
    meBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFCF3D'),
      fillEnd: _c('#FFCF3D'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('#D9A514'),
      edgeDepth: 6,
      radius: 22,
    ),
    meMinHeight: 62,
    mePadH: 14,
    meRankSize: 19,
    meRankMinWidth: 0,
    meNameWeight: 900,
    meValueSize: 20,
    meRankText: _c('#0B2545'),
    meSubText: _c('#5A4300'),
    sheetScrim: _c('rgba(11,37,69,0.50)'),
    sheetFill: _c('#FFFFFF'),
    sheetFillEnd: _c('#FFFFFF'),
    sheetBorderTop: _c('rgba(0,0,0,0)'),
    sheetBorderTopWidth: 0,
    sheetShadow: parseCssShadow('0 -6 0 rgba(201,222,240,1.00)'),
    sheetRadius: 32,
    sheetPadTop: 10,
    sheetPadH: 18,
    sheetPadBottom: 22,
    sheetGap: 10,
    sheetItemGap: 10,
    sheetTitleGap: 5,
    sheetHandleWidth: 44,
    sheetHandleHeight: 6,
    sheetHandle: _c('#C9DEF0'),
    sheetTitleSize: 24,
    sheetTitleWeight: 800,
    sourceSize: 11.5,
    sourceWeight: 900,
    sourcePadH: 10,
    sourcePadV: 4,
    sourceDeviceText: _c('#0B5C57'),
    sourceDeviceFill: _c('#D6F6F3'),
    sourceDeviceBorder: _c('rgba(0,0,0,0)'),
    sourceOnlineText: _c('#6B4600'),
    sourceOnlineFill: _c('#FFF3C4'),
    sourceOnlineBorder: _c('rgba(0,0,0,0)'),
    iconButtonBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#EEF6FD'),
      fillEnd: _c('#EEF6FD'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('#D5E6F3'),
      edgeDepth: 4,
      radius: 14,
    ),
    iconButtonSize: 48,
    iconButtonGlyph: 18,
    iconButtonStroke: 3,
    headIconBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 0,
    ),
    headIconSize: 0,
    headIconGlyph: 0,
    headIconColor: _c('#0B2545'),
    headIconStroke: 1.8,
    nurBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFCF3D'),
      fillEnd: _c('#FFCF3D'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('#D9A514'),
      edgeDepth: 4,
      radius: 26,
    ),
    nurSize: 52,
    nurGlyph: 34,
    nurStroke: 2,
    nurFlame: _c('#E8505B'),
    balloonFill: _c('#FFF3C4'),
    balloonRadius: 18,
    balloonTail: 14,
    balloonPadH: 13,
    balloonPadV: 9,
    balloonTextSize: 14.5,
    balloonTextWeight: 800,
    panelBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#EEF6FD'),
      fillEnd: _c('#EEF6FD'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 24,
    ),
    panelPad: 14,
    panelGap: 10,
    quoteSize: 13,
    quoteWeight: 800,
    inputBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#EEF6FD'),
      fillEnd: _c('#EEF6FD'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 20,
    ),
    inputHeight: 56,
    inputPadStart: 16,
    inputPadEnd: 6,
    inputInset: 3,
    inputInsetColor: _c('#D5E6F3'),
    inputTextSize: 15.5,
    inputTextWeight: 800,
    sendBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#3CCF6E'),
      fillEnd: _c('#3CCF6E'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('#24A052'),
      edgeDepth: 4,
      radius: 15,
    ),
    sendSize: 48,
    sendGlyph: 20,
    sendIcon: _c('#0B2545'),
    chipBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('#DCEFFF'),
      borderWidth: 2,
      edge: _c('#C9DEF0'),
      edgeDepth: 3,
      radius: 999,
    ),
    chipPadH: 14,
    chipTextSize: 14,
    chipTextWeight: 900,
    chipsFadeStart: 0.86,
    rowsBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('#D5E6F3'),
      edgeDepth: 4,
      radius: 18,
    ),
    rowsPadH: 14,
    rowsPadV: 2,
    rowsRowMinHeight: 42,
    rowsRowPadV: 5,
    rowsDivider: _c('#EEF6FD'),
    rowsDividerWidth: 2,
    rowsLabelText: _c('#4A6584'),
    rowsLabelSize: 13,
    rowsLabelWeight: 800,
    rowsValueSize: 16,
    rowsValueWeight: 900,
    savedText: _c('#8A5A00'),
    savedFill: _c('#FFF3C4'),
    savedBorder: _c('rgba(0,0,0,0)'),
    savedSize: 11,
    savedWeight: 900,
    savedPadH: 8,
    savedPadV: 1,
    noteFill: _c('#FFF3C4'),
    noteText: _c('#6B4600'),
    noteIcon: _c('#A06800'),
    noteRadius: 14,
    notePadH: 10,
    notePadV: 8,
    noteSize: 13,
    noteIconSize: 16,
    noteIconTop: 1,
    noteGap: 8,
    noteWeight: 800,
    readyStartBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#3CCF6E'),
      fillEnd: _c('#3CCF6E'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('#24A052'),
      edgeDepth: 6,
      radius: 20,
    ),
    readyChangeBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFCF3D'),
      fillEnd: _c('#FFCF3D'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('#D9A514'),
      edgeDepth: 6,
      radius: 20,
    ),
    readyButtonHeight: 56,
    readyStartScrim: _c('rgba(0,0,0,0)'),
    readyStartSize: 21,
    readyStartWeight: 800,
    readyStartText: _c('#0B2545'),
    readyChangeSize: 15,
    readyChangeWeight: 900,
    readyChangeText: _c('#0B2545'),
    readyTitleSize: 30,
    readyTitleWeight: 800,
    reviewTitleSize: 28,
    readyBadgeBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 0,
    ),
    readyBadgeSize: 0,
    readyBadgeIcon: _c('#FFFFFF'),
    helpTitleSize: 24,
    helpTitleWeight: 800,
    helpBodySize: 14.5,
    helpBodyWeight: 800,
    helpBodyHeight: 1.4,
    triesBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('#D5E6F3'),
      edgeDepth: 4,
      radius: 16,
    ),
    triesMinHeight: 48,
    triesSize: 14.5,
    triesWeight: 800,
    rulingIconBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 0,
    ),
    rulingIconSize: 0,
    rulingIconColor: _c('#0B2545'),
    reportSize: 12.5,
    reportWeight: 800,
    reportLink: _c('#1467B8'),
    thanksText: _c('#12703A'),
  );

  static final _camNight = IyShellLook(
    avatarFill: _c('rgba(255,255,255,0.12)'),
    avatarBorder: _c('rgba(255,255,255,0.50)'),
    avatarBorderWidth: 1,
    avatarSelectedRingWidth: 2,
    pickerAvatarSize: 64,
    pickerGap: 10,
    pickerColumns: 5,
    navBox: IyBoxLook(
      kind: IyBoxKind.glassCard,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 26,
    ),
    navSelectedBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    navTopBorder: _c('rgba(0,0,0,0)'),
    navTopBorderWidth: 0,
    navPadding: 7,
    navPaddingTop: 7,
    navItemPadH: 16,
    navItemPadV: 6,
    navItemGap: 3,
    navSelectedText: _c('#FFFFFF'),
    navUnselectedText: _c('rgba(226,244,255,0.78)'),
    navLabelSize: 11.5,
    navSelectedWeight: 700,
    navUnselectedWeight: 600,
    navIconSize: 22,
    navIconStroke: 1.9,
    podiumFirstRing: 60,
    podiumRing: 50,
    podiumRingBorder: 2,
    podiumRingShadow: parseCssShadow('0 0 0 rgba(0,0,0,0.00)'),
    podiumGlowBlurFirst: 26,
    podiumGlowBlur: 14,
    podiumGlowAlphaFirst: 0.65,
    podiumGlowAlpha: 0.35,
    podiumRingFillAlpha: 0.22,
    podiumBase1: 74,
    podiumBase2: 54,
    podiumBase3: 42,
    podiumBaseRadiusTop: 16,
    podiumBaseRadiusBottom: 8,
    podiumBasePadTop: 8,
    podiumBaseInset: 0,
    podiumFillAlphaTop: 0.55,
    podiumFillAlphaBottom: 0.12,
    podiumBorderAlpha: 0.8,
    podiumHighlight: _c('rgba(255,255,255,0.55)'),
    podiumValuePill: _c('rgba(0,0,0,0)'),
    podiumRankSize: 20,
    podiumNameSize: 13,
    podiumNameWeight: 700,
    podiumNameMinHeight: 31,
    podiumValueSize: 13,
    podiumValueWeight: 600,
    podiumGap: 5,
    podiumValuePadH: 0,
    podiumValuePadV: 0,
    medal1Face: _c('#F6D27E'),
    medal1Edge: _c('#F6D27E'),
    medal2Face: _c('#C9D6E3'),
    medal2Edge: _c('#DFE8F2'),
    medal3Face: _c('#D9A37A'),
    medal3Edge: _c('#E3B08A'),
    rowMinHeight: 56,
    rowGap: 12,
    rowDivider: _c('rgba(255,255,255,0.10)'),
    rowDividerWidth: 1,
    rowRankWidth: 22,
    rowRankSize: 14,
    rowRankWeight: 600,
    rowRankBadge: 0,
    rowAvatarSize: 36,
    rowNameSize: 14.5,
    rowNameWeight: 700,
    rowSubSize: 12,
    rowSubWeight: 400,
    rowValueSize: 15,
    rowValueWeight: 600,
    meBox: IyBoxLook(
      kind: IyBoxKind.glassTinted,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 20,
    ),
    meMinHeight: 60,
    mePadH: 14,
    meRankSize: 14,
    meRankMinWidth: 0,
    meNameWeight: 800,
    meValueSize: 15,
    meRankText: _c('#F2FBFF'),
    meSubText: _c('rgba(236,250,255,1.0)'),
    sheetScrim: _c('rgba(2,12,24,0.56)'),
    sheetFill: _c('rgba(26,74,108,0.62)'),
    sheetFillEnd: _c('rgba(5,28,48,0.86)'),
    sheetBorderTop: _c('rgba(255,255,255,0.30)'),
    sheetBorderTopWidth: 1,
    sheetShadow: parseCssShadow('0 -18 40 rgba(0,8,20,0.45)'),
    sheetRadius: 30,
    sheetPadTop: 10,
    sheetPadH: 18,
    sheetPadBottom: 22,
    sheetGap: 12,
    sheetItemGap: 10,
    sheetTitleGap: 5,
    sheetHandleWidth: 40,
    sheetHandleHeight: 5,
    sheetHandle: _c('rgba(255,255,255,0.35)'),
    sheetTitleSize: 19,
    sheetTitleWeight: 600,
    sourceSize: 11.5,
    sourceWeight: 700,
    sourcePadH: 10,
    sourcePadV: 4,
    sourceDeviceText: _c('#9FF2E8'),
    sourceDeviceFill: _c('rgba(43,212,199,0.12)'),
    sourceDeviceBorder: _c('rgba(127,231,220,0.50)'),
    sourceOnlineText: _c('#FFE7A3'),
    sourceOnlineFill: _c('rgba(246,210,126,0.12)'),
    sourceOnlineBorder: _c('rgba(246,210,126,0.60)'),
    iconButtonBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 22,
    ),
    iconButtonSize: 48,
    iconButtonGlyph: 16,
    iconButtonStroke: 2.2,
    headIconBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 21,
    ),
    headIconSize: 42,
    headIconGlyph: 22,
    headIconColor: _c('#F6D27E'),
    headIconStroke: 1.8,
    nurBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 0,
    ),
    nurSize: 0,
    nurGlyph: 0,
    nurStroke: 0,
    nurFlame: _c('rgba(0,0,0,0)'),
    balloonFill: _c('rgba(0,0,0,0)'),
    balloonRadius: 0,
    balloonTail: 0,
    balloonPadH: 0,
    balloonPadV: 0,
    balloonTextSize: 0,
    balloonTextWeight: 0,
    panelBox: IyBoxLook(
      kind: IyBoxKind.glassCard,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 24,
    ),
    panelPad: 16,
    panelGap: 12,
    quoteSize: 13,
    quoteWeight: 400,
    inputBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    inputHeight: 54,
    inputPadStart: 16,
    inputPadEnd: 6,
    inputInset: 0,
    inputInsetColor: _c('rgba(0,0,0,0)'),
    inputTextSize: 14.5,
    inputTextWeight: 500,
    sendBox: IyBoxLook(
      kind: IyBoxKind.glassTinted,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 21,
    ),
    sendSize: 48,
    sendGlyph: 18,
    sendIcon: _c('#FFFFFF'),
    chipBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 999,
    ),
    chipPadH: 14,
    chipTextSize: 13.5,
    chipTextWeight: 600,
    chipsFadeStart: 0.86,
    rowsBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    rowsPadH: 14,
    rowsPadV: 2,
    rowsRowMinHeight: 44,
    rowsRowPadV: 6,
    rowsDivider: _c('rgba(255,255,255,0.12)'),
    rowsDividerWidth: 1,
    rowsLabelText: _c('rgba(242,251,255,0.92)'),
    rowsLabelSize: 13,
    rowsLabelWeight: 400,
    rowsValueSize: 15,
    rowsValueWeight: 700,
    savedText: _c('#FFE7A3'),
    savedFill: _c('rgba(0,0,0,0)'),
    savedBorder: _c('rgba(246,210,126,0.55)'),
    savedSize: 10.5,
    savedWeight: 700,
    savedPadH: 7,
    savedPadV: 1,
    noteFill: _c('rgba(0,0,0,0)'),
    noteText: _c('#FFE7A3'),
    noteIcon: _c('#F6D27E'),
    noteRadius: 0,
    notePadH: 0,
    notePadV: 0,
    noteSize: 13,
    noteIconSize: 16,
    noteIconTop: 1,
    noteGap: 8,
    noteWeight: 400,
    readyStartBox: IyBoxLook(
      kind: IyBoxKind.glassTinted,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    readyChangeBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    readyButtonHeight: 54,
    readyStartScrim: _c('rgba(3,19,31,0.22)'),
    readyStartSize: 17,
    readyStartWeight: 600,
    readyStartText: _c('#FFFFFF'),
    readyChangeSize: 15,
    readyChangeWeight: 700,
    readyChangeText: _c('#F2FBFF'),
    readyTitleSize: 22,
    readyTitleWeight: 600,
    reviewTitleSize: 22,
    readyBadgeBox: IyBoxLook(
      kind: IyBoxKind.glassTinted,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    readyBadgeSize: 36,
    readyBadgeIcon: _c('#FFFFFF'),
    helpTitleSize: 20,
    helpTitleWeight: 600,
    helpBodySize: 14,
    helpBodyWeight: 400,
    helpBodyHeight: 1.45,
    triesBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 14,
    ),
    triesMinHeight: 48,
    triesSize: 14,
    triesWeight: 600,
    rulingIconBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    rulingIconSize: 36,
    rulingIconColor: _c('#F6D27E'),
    reportSize: 12.5,
    reportWeight: 400,
    reportLink: _c('#BFEAFF'),
    thanksText: _c('#9FF2E8'),
  );

  static final _camDay = IyShellLook(
    avatarFill: _c('rgba(255,255,255,0.38)'),
    avatarBorder: _c('rgba(11,60,93,0.30)'),
    avatarBorderWidth: 1,
    avatarSelectedRingWidth: 2,
    pickerAvatarSize: 64,
    pickerGap: 10,
    pickerColumns: 5,
    navBox: IyBoxLook(
      kind: IyBoxKind.glassCard,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 26,
    ),
    navSelectedBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    navTopBorder: _c('rgba(0,0,0,0)'),
    navTopBorderWidth: 0,
    navPadding: 7,
    navPaddingTop: 7,
    navItemPadH: 16,
    navItemPadV: 6,
    navItemGap: 3,
    navSelectedText: _c('#0B2545'),
    navUnselectedText: _c('rgba(11,37,69,0.72)'),
    navLabelSize: 11.5,
    navSelectedWeight: 700,
    navUnselectedWeight: 600,
    navIconSize: 22,
    navIconStroke: 1.9,
    podiumFirstRing: 60,
    podiumRing: 50,
    podiumRingBorder: 2,
    podiumRingShadow: parseCssShadow('0 0 0 rgba(0,0,0,0.00)'),
    podiumGlowBlurFirst: 26,
    podiumGlowBlur: 14,
    podiumGlowAlphaFirst: 0.65,
    podiumGlowAlpha: 0.35,
    podiumRingFillAlpha: 0.22,
    podiumBase1: 74,
    podiumBase2: 54,
    podiumBase3: 42,
    podiumBaseRadiusTop: 16,
    podiumBaseRadiusBottom: 8,
    podiumBasePadTop: 8,
    podiumBaseInset: 0,
    podiumFillAlphaTop: 0.55,
    podiumFillAlphaBottom: 0.12,
    podiumBorderAlpha: 0.8,
    podiumHighlight: _c('rgba(255,255,255,0.55)'),
    podiumValuePill: _c('rgba(0,0,0,0)'),
    podiumRankSize: 20,
    podiumNameSize: 13,
    podiumNameWeight: 700,
    podiumNameMinHeight: 31,
    podiumValueSize: 13,
    podiumValueWeight: 600,
    podiumGap: 5,
    podiumValuePadH: 0,
    podiumValuePadV: 0,
    medal1Face: _c('#F6D27E'),
    // Tuvalde #F6D27E / #DFE8F2 / #E3B08A (blok/zemin ≈1.29:1); A6: koyu
    // kenar (#627C90), çerçeve gradyanın en koyu yerinde de ≥ 3:1.
    medal1Edge: _c('#627C90'),
    medal2Face: _c('#C9D6E3'),
    medal2Edge: _c('#627C90'),
    medal3Face: _c('#D9A37A'),
    medal3Edge: _c('#627C90'),
    rowMinHeight: 56,
    rowGap: 12,
    rowDivider: _c('rgba(11,60,93,0.10)'),
    rowDividerWidth: 1,
    rowRankWidth: 22,
    rowRankSize: 14,
    rowRankWeight: 600,
    rowRankBadge: 0,
    rowAvatarSize: 36,
    rowNameSize: 14.5,
    rowNameWeight: 700,
    rowSubSize: 12,
    rowSubWeight: 400,
    rowValueSize: 15,
    rowValueWeight: 600,
    meBox: IyBoxLook(
      kind: IyBoxKind.glassTinted,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 20,
    ),
    meMinHeight: 60,
    mePadH: 14,
    meRankSize: 14,
    meRankMinWidth: 0,
    meNameWeight: 800,
    meValueSize: 15,
    meRankText: _c('#0B2545'),
    meSubText: _c('rgba(11,37,69,0.80)'),
    sheetScrim: _c('rgba(11,37,69,0.40)'),
    sheetFill: _c('rgba(255,255,255,0.78)'),
    sheetFillEnd: _c('rgba(236,247,251,0.94)'),
    sheetBorderTop: _c('rgba(11,60,93,0.14)'),
    sheetBorderTopWidth: 1,
    sheetShadow: parseCssShadow('0 -18 40 rgba(11,37,69,0.18)'),
    sheetRadius: 30,
    sheetPadTop: 10,
    sheetPadH: 18,
    sheetPadBottom: 22,
    sheetGap: 12,
    sheetItemGap: 10,
    sheetTitleGap: 5,
    sheetHandleWidth: 40,
    sheetHandleHeight: 5,
    sheetHandle: _c('rgba(11,60,93,0.25)'),
    sheetTitleSize: 19,
    sheetTitleWeight: 600,
    sourceSize: 11.5,
    sourceWeight: 700,
    sourcePadH: 10,
    sourcePadV: 4,
    sourceDeviceText: _c('#0A5A61'),
    sourceDeviceFill: _c('rgba(31,181,176,0.14)'),
    sourceDeviceBorder: _c('rgba(10,90,97,0.40)'),
    sourceOnlineText: _c('#6B4F00'),
    sourceOnlineFill: _c('rgba(224,161,0,0.16)'),
    sourceOnlineBorder: _c('rgba(107,79,0,0.40)'),
    iconButtonBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 22,
    ),
    iconButtonSize: 48,
    iconButtonGlyph: 16,
    iconButtonStroke: 2.2,
    headIconBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 21,
    ),
    headIconSize: 42,
    headIconGlyph: 22,
    headIconColor: _c('#6B4F00'),
    headIconStroke: 1.8,
    nurBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 0,
    ),
    nurSize: 0,
    nurGlyph: 0,
    nurStroke: 0,
    nurFlame: _c('rgba(0,0,0,0)'),
    balloonFill: _c('rgba(0,0,0,0)'),
    balloonRadius: 0,
    balloonTail: 0,
    balloonPadH: 0,
    balloonPadV: 0,
    balloonTextSize: 0,
    balloonTextWeight: 0,
    panelBox: IyBoxLook(
      kind: IyBoxKind.glassCard,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 24,
    ),
    panelPad: 16,
    panelGap: 12,
    quoteSize: 13,
    quoteWeight: 400,
    inputBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    inputHeight: 54,
    inputPadStart: 16,
    inputPadEnd: 6,
    inputInset: 0,
    inputInsetColor: _c('rgba(0,0,0,0)'),
    inputTextSize: 14.5,
    inputTextWeight: 500,
    sendBox: IyBoxLook(
      kind: IyBoxKind.glassTinted,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 21,
    ),
    sendSize: 48,
    sendGlyph: 18,
    sendIcon: _c('#0B2545'),
    chipBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 999,
    ),
    chipPadH: 14,
    chipTextSize: 13.5,
    chipTextWeight: 600,
    chipsFadeStart: 0.86,
    rowsBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    rowsPadH: 14,
    rowsPadV: 2,
    rowsRowMinHeight: 44,
    rowsRowPadV: 6,
    rowsDivider: _c('rgba(11,60,93,0.12)'),
    rowsDividerWidth: 1,
    rowsLabelText: _c('rgba(11,37,69,0.72)'),
    rowsLabelSize: 13,
    rowsLabelWeight: 400,
    rowsValueSize: 15,
    rowsValueWeight: 700,
    savedText: _c('#6B4F00'),
    savedFill: _c('rgba(0,0,0,0)'),
    savedBorder: _c('rgba(107,79,0,0.45)'),
    savedSize: 10.5,
    savedWeight: 700,
    savedPadH: 7,
    savedPadV: 1,
    noteFill: _c('rgba(0,0,0,0)'),
    noteText: _c('#6B4F00'),
    noteIcon: _c('#6B4F00'),
    noteRadius: 0,
    notePadH: 0,
    notePadV: 0,
    noteSize: 13,
    noteIconSize: 16,
    noteIconTop: 1,
    noteGap: 8,
    noteWeight: 400,
    readyStartBox: IyBoxLook(
      kind: IyBoxKind.glassTinted,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    readyChangeBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    readyButtonHeight: 54,
    readyStartScrim: _c('rgba(0,0,0,0)'),
    readyStartSize: 17,
    readyStartWeight: 600,
    readyStartText: _c('#0B2545'),
    readyChangeSize: 15,
    readyChangeWeight: 700,
    readyChangeText: _c('#0B2545'),
    readyTitleSize: 22,
    readyTitleWeight: 600,
    reviewTitleSize: 22,
    readyBadgeBox: IyBoxLook(
      kind: IyBoxKind.glassTinted,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    readyBadgeSize: 36,
    readyBadgeIcon: _c('#0B2545'),
    helpTitleSize: 20,
    helpTitleWeight: 600,
    helpBodySize: 14,
    helpBodyWeight: 400,
    helpBodyHeight: 1.45,
    triesBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 14,
    ),
    triesMinHeight: 48,
    triesSize: 14,
    triesWeight: 600,
    rulingIconBox: IyBoxLook(
      kind: IyBoxKind.glassSoft,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    rulingIconSize: 36,
    rulingIconColor: _c('#6B4F00'),
    reportSize: 12.5,
    reportWeight: 400,
    reportLink: _c('#0A5A61'),
    thanksText: _c('#0A5A61'),
  );

  static final _modern = IyShellLook(
    avatarFill: _c('#FFFFFF'),
    avatarBorder: _c('#D5E1E6'),
    avatarBorderWidth: 1,
    avatarSelectedRingWidth: 3,
    pickerAvatarSize: 64,
    pickerGap: 10,
    pickerColumns: 5,
    navBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 0,
    ),
    navSelectedBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 0,
    ),
    navTopBorder: _c('#E3ECEF'),
    navTopBorderWidth: 1,
    navPadding: 0,
    navPaddingTop: 8,
    navItemPadH: 14,
    navItemPadV: 6,
    navItemGap: 3,
    navSelectedText: _c('#0E7C86'),
    navUnselectedText: _c('#546B77'),
    navLabelSize: 12,
    navSelectedWeight: 700,
    navUnselectedWeight: 600,
    navIconSize: 22,
    navIconStroke: 1.7,
    podiumFirstRing: 0,
    podiumRing: 0,
    podiumRingBorder: 0,
    podiumRingShadow: parseCssShadow('0 0 0 rgba(0,0,0,0.00)'),
    podiumGlowBlurFirst: 0,
    podiumGlowBlur: 0,
    podiumGlowAlphaFirst: 0,
    podiumGlowAlpha: 0,
    podiumRingFillAlpha: 0,
    podiumBase1: 0,
    podiumBase2: 0,
    podiumBase3: 0,
    podiumBaseRadiusTop: 0,
    podiumBaseRadiusBottom: 0,
    podiumBasePadTop: 0,
    podiumBaseInset: 0,
    podiumFillAlphaTop: 0,
    podiumFillAlphaBottom: 0,
    podiumBorderAlpha: 0,
    podiumHighlight: _c('rgba(0,0,0,0)'),
    podiumValuePill: _c('rgba(0,0,0,0)'),
    podiumRankSize: 0,
    podiumNameSize: 0,
    podiumNameWeight: 0,
    podiumNameMinHeight: 0,
    podiumValueSize: 0,
    podiumValueWeight: 0,
    podiumGap: 0,
    podiumValuePadH: 0,
    podiumValuePadV: 0,
    medal1Face: _c('#F2C76E'),
    medal1Edge: _c('#F2C76E'),
    medal2Face: _c('#C9D6E3'),
    medal2Edge: _c('#C9D6E3'),
    medal3Face: _c('#E0A77A'),
    medal3Edge: _c('#E0A77A'),
    rowMinHeight: 58,
    rowGap: 12,
    rowDivider: _c('#EEF3F5'),
    rowDividerWidth: 1,
    rowRankWidth: 28,
    rowRankSize: 13,
    rowRankWeight: 800,
    rowRankBadge: 28,
    rowAvatarSize: 36,
    rowNameSize: 14.5,
    rowNameWeight: 700,
    rowSubSize: 12,
    rowSubWeight: 400,
    rowValueSize: 15,
    rowValueWeight: 800,
    meBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#E6F4F5'),
      fillEnd: _c('#E6F4F5'),
      border: _c('#0E7C86'),
      borderWidth: 1.5,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 18,
    ),
    meMinHeight: 62,
    mePadH: 16,
    meRankSize: 14,
    meRankMinWidth: 30,
    meNameWeight: 800,
    meValueSize: 15,
    meRankText: _c('#0A5A61'),
    meSubText: _c('#3F5A66'),
    sheetScrim: _c('rgba(15,36,48,0.40)'),
    sheetFill: _c('#FFFFFF'),
    sheetFillEnd: _c('#FFFFFF'),
    sheetBorderTop: _c('rgba(0,0,0,0)'),
    sheetBorderTopWidth: 0,
    sheetShadow: parseCssShadow('0 -12 32 rgba(15,36,48,0.14)'),
    sheetRadius: 26,
    sheetPadTop: 10,
    sheetPadH: 20,
    sheetPadBottom: 22,
    sheetGap: 14,
    sheetItemGap: 10,
    sheetTitleGap: 5,
    sheetHandleWidth: 38,
    sheetHandleHeight: 4,
    sheetHandle: _c('#D5E1E6'),
    sheetTitleSize: 19,
    sheetTitleWeight: 800,
    sourceSize: 11.5,
    sourceWeight: 700,
    sourcePadH: 10,
    sourcePadV: 4,
    sourceDeviceText: _c('#0A5A61'),
    sourceDeviceFill: _c('#E6F4F5'),
    sourceDeviceBorder: _c('rgba(0,0,0,0)'),
    sourceOnlineText: _c('#6D5200'),
    sourceOnlineFill: _c('#FDF3D8'),
    sourceOnlineBorder: _c('rgba(0,0,0,0)'),
    iconButtonBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('#D5E1E6'),
      borderWidth: 1,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 14,
    ),
    iconButtonSize: 48,
    iconButtonGlyph: 16,
    iconButtonStroke: 1.9,
    headIconBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#E6F4F5'),
      fillEnd: _c('#E6F4F5'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 12,
    ),
    headIconSize: 40,
    headIconGlyph: 20,
    headIconColor: _c('#0E7C86'),
    headIconStroke: 1.7,
    nurBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('rgba(0,0,0,0)'),
      fillEnd: _c('rgba(0,0,0,0)'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 0,
    ),
    nurSize: 0,
    nurGlyph: 0,
    nurStroke: 0,
    nurFlame: _c('rgba(0,0,0,0)'),
    balloonFill: _c('rgba(0,0,0,0)'),
    balloonRadius: 0,
    balloonTail: 0,
    balloonPadH: 0,
    balloonPadV: 0,
    balloonTextSize: 0,
    balloonTextWeight: 0,
    panelBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#F6FAFB'),
      fillEnd: _c('#F6FAFB'),
      border: _c('#E3ECEF'),
      borderWidth: 1,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 20,
    ),
    panelPad: 16,
    panelGap: 12,
    quoteSize: 13,
    quoteWeight: 400,
    inputBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('#D5E1E6'),
      borderWidth: 1,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 999,
    ),
    inputHeight: 54,
    inputPadStart: 18,
    inputPadEnd: 6,
    inputInset: 0,
    inputInsetColor: _c('rgba(0,0,0,0)'),
    inputTextSize: 14.5,
    inputTextWeight: 500,
    sendBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#0E7C86'),
      fillEnd: _c('#0E7C86'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 21,
    ),
    sendSize: 48,
    sendGlyph: 18,
    sendIcon: _c('#FFFFFF'),
    chipBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('#D5E1E6'),
      borderWidth: 1,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 999,
    ),
    chipPadH: 14,
    chipTextSize: 13.5,
    chipTextWeight: 600,
    chipsFadeStart: 0.86,
    rowsBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('#E3ECEF'),
      borderWidth: 1,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 14,
    ),
    rowsPadH: 14,
    rowsPadV: 2,
    rowsRowMinHeight: 44,
    rowsRowPadV: 6,
    rowsDivider: _c('#EEF3F5'),
    rowsDividerWidth: 1,
    rowsLabelText: _c('#546B77'),
    rowsLabelSize: 13,
    rowsLabelWeight: 400,
    rowsValueSize: 15,
    rowsValueWeight: 700,
    savedText: _c('#0A5A61'),
    savedFill: _c('#E6F4F5'),
    savedBorder: _c('rgba(0,0,0,0)'),
    savedSize: 10.5,
    savedWeight: 700,
    savedPadH: 8,
    savedPadV: 2,
    noteFill: _c('rgba(0,0,0,0)'),
    noteText: _c('#6D5200'),
    noteIcon: _c('#B07F00'),
    noteRadius: 0,
    notePadH: 0,
    notePadV: 0,
    noteSize: 13,
    noteIconSize: 16,
    noteIconTop: 1,
    noteGap: 8,
    noteWeight: 400,
    readyStartBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#0E7C86'),
      fillEnd: _c('#0E7C86'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 14,
    ),
    readyChangeBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('#D5E1E6'),
      borderWidth: 1,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 14,
    ),
    readyButtonHeight: 52,
    readyStartScrim: _c('rgba(0,0,0,0)'),
    readyStartSize: 16,
    readyStartWeight: 700,
    readyStartText: _c('#FFFFFF'),
    readyChangeSize: 15,
    readyChangeWeight: 700,
    readyChangeText: _c('#0F2430'),
    readyTitleSize: 21,
    readyTitleWeight: 800,
    reviewTitleSize: 21,
    readyBadgeBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#0E7C86'),
      fillEnd: _c('#0E7C86'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 15,
    ),
    readyBadgeSize: 30,
    readyBadgeIcon: _c('#FFFFFF'),
    helpTitleSize: 20,
    helpTitleWeight: 800,
    helpBodySize: 14,
    helpBodyWeight: 400,
    helpBodyHeight: 1.5,
    triesBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FFFFFF'),
      fillEnd: _c('#FFFFFF'),
      border: _c('#D5E1E6'),
      borderWidth: 1,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 12,
    ),
    triesMinHeight: 48,
    triesSize: 14,
    triesWeight: 600,
    rulingIconBox: IyBoxLook(
      kind: IyBoxKind.plain,
      fill: _c('#FDF3D8'),
      fillEnd: _c('#FDF3D8'),
      border: _c('rgba(0,0,0,0)'),
      borderWidth: 0,
      edge: _c('rgba(0,0,0,0)'),
      edgeDepth: 0,
      radius: 15,
    ),
    rulingIconSize: 30,
    rulingIconColor: _c('#B07F00'),
    reportSize: 12.5,
    reportWeight: 400,
    reportLink: _c('#0E7C86'),
    thanksText: _c('#1B7F53'),
  );

  /// Yüksek kontrast türevi için verilen alanları değiştirilmiş kopya.
  IyShellLook _with({
    IyBoxLook? readyStartBox,
    Color? navSelectedText,
    Color? navUnselectedText,
    Color? sourceDeviceText,
    Color? sourceDeviceFill,
    Color? sourceDeviceBorder,
    Color? sourceOnlineText,
    Color? sourceOnlineFill,
    Color? sourceOnlineBorder,
    Color? savedText,
    Color? savedFill,
    Color? savedBorder,
    Color? meSubText,
    Color? meRankText,
    Color? noteText,
    Color? noteFill,
    Color? noteIcon,
    Color? reportLink,
    Color? rowsLabelText,
    Color? thanksText,
    Color? readyStartText,
    Color? readyChangeText,
    Color? readyStartScrim,
    Color? rowDivider,
    Color? rowsDivider,
    Color? navTopBorder,
    Color? sheetBorderTop,
    Color? avatarBorder,
    double? podiumFillAlphaTop,
    double? podiumFillAlphaBottom,
    double? podiumBorderAlpha,
    Color? medal1Face,
    Color? medal2Face,
    Color? medal3Face,
    Color? headIconColor,
    Color? rulingIconColor,
    Color? readyBadgeIcon,
    Color? sendIcon,
    double? iconButtonGlyph,
    double? headIconGlyph,
    double? nurGlyph,
    double? sendGlyph,
    Color? sheetFill,
    Color? sheetFillEnd,
    Color? sheetScrim,
    Color? balloonFill,
    Color? inputInsetColor,
    Color? sheetHandle,
  }) => IyShellLook(
    avatarFill: avatarFill,
    avatarBorder: avatarBorder ?? this.avatarBorder,
    avatarBorderWidth: avatarBorderWidth,
    avatarSelectedRingWidth: avatarSelectedRingWidth,
    pickerAvatarSize: pickerAvatarSize,
    pickerGap: pickerGap,
    pickerColumns: pickerColumns,
    navBox: navBox,
    navSelectedBox: navSelectedBox,
    navTopBorder: navTopBorder ?? this.navTopBorder,
    navTopBorderWidth: navTopBorderWidth,
    navPadding: navPadding,
    navPaddingTop: navPaddingTop,
    navItemPadH: navItemPadH,
    navItemPadV: navItemPadV,
    navItemGap: navItemGap,
    navSelectedText: navSelectedText ?? this.navSelectedText,
    navUnselectedText: navUnselectedText ?? this.navUnselectedText,
    navLabelSize: navLabelSize,
    navSelectedWeight: navSelectedWeight,
    navUnselectedWeight: navUnselectedWeight,
    navIconSize: navIconSize,
    navIconStroke: navIconStroke,
    podiumFirstRing: podiumFirstRing,
    podiumRing: podiumRing,
    podiumRingBorder: podiumRingBorder,
    podiumRingShadow: podiumRingShadow,
    podiumGlowBlurFirst: podiumGlowBlurFirst,
    podiumGlowBlur: podiumGlowBlur,
    podiumGlowAlphaFirst: podiumGlowAlphaFirst,
    podiumGlowAlpha: podiumGlowAlpha,
    podiumRingFillAlpha: podiumRingFillAlpha,
    podiumBase1: podiumBase1,
    podiumBase2: podiumBase2,
    podiumBase3: podiumBase3,
    podiumBaseRadiusTop: podiumBaseRadiusTop,
    podiumBaseRadiusBottom: podiumBaseRadiusBottom,
    podiumBasePadTop: podiumBasePadTop,
    podiumBaseInset: podiumBaseInset,
    podiumFillAlphaTop: podiumFillAlphaTop ?? this.podiumFillAlphaTop,
    podiumFillAlphaBottom: podiumFillAlphaBottom ?? this.podiumFillAlphaBottom,
    podiumBorderAlpha: podiumBorderAlpha ?? this.podiumBorderAlpha,
    podiumHighlight: podiumHighlight,
    podiumValuePill: podiumValuePill,
    podiumRankSize: podiumRankSize,
    podiumNameSize: podiumNameSize,
    podiumNameWeight: podiumNameWeight,
    podiumNameMinHeight: podiumNameMinHeight,
    podiumValueSize: podiumValueSize,
    podiumValueWeight: podiumValueWeight,
    podiumGap: podiumGap,
    podiumValuePadH: podiumValuePadH,
    podiumValuePadV: podiumValuePadV,
    medal1Face: medal1Face ?? this.medal1Face,
    medal1Edge: medal1Edge,
    medal2Face: medal2Face ?? this.medal2Face,
    medal2Edge: medal2Edge,
    medal3Face: medal3Face ?? this.medal3Face,
    medal3Edge: medal3Edge,
    rowMinHeight: rowMinHeight,
    rowGap: rowGap,
    rowDivider: rowDivider ?? this.rowDivider,
    rowDividerWidth: rowDividerWidth,
    rowRankWidth: rowRankWidth,
    rowRankSize: rowRankSize,
    rowRankWeight: rowRankWeight,
    rowRankBadge: rowRankBadge,
    rowAvatarSize: rowAvatarSize,
    rowNameSize: rowNameSize,
    rowNameWeight: rowNameWeight,
    rowSubSize: rowSubSize,
    rowSubWeight: rowSubWeight,
    rowValueSize: rowValueSize,
    rowValueWeight: rowValueWeight,
    meBox: meBox,
    meMinHeight: meMinHeight,
    mePadH: mePadH,
    meRankSize: meRankSize,
    meRankMinWidth: meRankMinWidth,
    meNameWeight: meNameWeight,
    meValueSize: meValueSize,
    meRankText: meRankText ?? this.meRankText,
    meSubText: meSubText ?? this.meSubText,
    sheetScrim: sheetScrim ?? this.sheetScrim,
    sheetFill: sheetFill ?? this.sheetFill,
    sheetFillEnd: sheetFillEnd ?? this.sheetFillEnd,
    sheetBorderTop: sheetBorderTop ?? this.sheetBorderTop,
    sheetBorderTopWidth: sheetBorderTopWidth,
    sheetShadow: sheetShadow,
    sheetRadius: sheetRadius,
    sheetPadTop: sheetPadTop,
    sheetPadH: sheetPadH,
    sheetPadBottom: sheetPadBottom,
    sheetGap: sheetGap,
    sheetItemGap: sheetItemGap,
    sheetTitleGap: sheetTitleGap,
    sheetHandleWidth: sheetHandleWidth,
    sheetHandleHeight: sheetHandleHeight,
    sheetHandle: sheetHandle ?? this.sheetHandle,
    sheetTitleSize: sheetTitleSize,
    sheetTitleWeight: sheetTitleWeight,
    sourceSize: sourceSize,
    sourceWeight: sourceWeight,
    sourcePadH: sourcePadH,
    sourcePadV: sourcePadV,
    sourceDeviceText: sourceDeviceText ?? this.sourceDeviceText,
    sourceDeviceFill: sourceDeviceFill ?? this.sourceDeviceFill,
    sourceDeviceBorder: sourceDeviceBorder ?? this.sourceDeviceBorder,
    sourceOnlineText: sourceOnlineText ?? this.sourceOnlineText,
    sourceOnlineFill: sourceOnlineFill ?? this.sourceOnlineFill,
    sourceOnlineBorder: sourceOnlineBorder ?? this.sourceOnlineBorder,
    iconButtonBox: iconButtonBox,
    iconButtonSize: iconButtonSize,
    iconButtonGlyph: iconButtonGlyph ?? this.iconButtonGlyph,
    iconButtonStroke: iconButtonStroke,
    headIconBox: headIconBox,
    headIconSize: headIconSize,
    headIconGlyph: headIconGlyph ?? this.headIconGlyph,
    headIconColor: headIconColor ?? this.headIconColor,
    headIconStroke: headIconStroke,
    nurBox: nurBox,
    nurSize: nurSize,
    nurGlyph: nurGlyph ?? this.nurGlyph,
    nurStroke: nurStroke,
    nurFlame: nurFlame,
    balloonFill: balloonFill ?? this.balloonFill,
    balloonRadius: balloonRadius,
    balloonTail: balloonTail,
    balloonPadH: balloonPadH,
    balloonPadV: balloonPadV,
    balloonTextSize: balloonTextSize,
    balloonTextWeight: balloonTextWeight,
    panelBox: panelBox,
    panelPad: panelPad,
    panelGap: panelGap,
    quoteSize: quoteSize,
    quoteWeight: quoteWeight,
    inputBox: inputBox,
    inputHeight: inputHeight,
    inputPadStart: inputPadStart,
    inputPadEnd: inputPadEnd,
    inputInset: inputInset,
    inputInsetColor: inputInsetColor ?? this.inputInsetColor,
    inputTextSize: inputTextSize,
    inputTextWeight: inputTextWeight,
    sendBox: sendBox,
    sendSize: sendSize,
    sendGlyph: sendGlyph ?? this.sendGlyph,
    sendIcon: sendIcon ?? this.sendIcon,
    chipBox: chipBox,
    chipPadH: chipPadH,
    chipTextSize: chipTextSize,
    chipTextWeight: chipTextWeight,
    chipsFadeStart: chipsFadeStart,
    rowsBox: rowsBox,
    rowsPadH: rowsPadH,
    rowsPadV: rowsPadV,
    rowsRowMinHeight: rowsRowMinHeight,
    rowsRowPadV: rowsRowPadV,
    rowsDivider: rowsDivider ?? this.rowsDivider,
    rowsDividerWidth: rowsDividerWidth,
    rowsLabelText: rowsLabelText ?? this.rowsLabelText,
    rowsLabelSize: rowsLabelSize,
    rowsLabelWeight: rowsLabelWeight,
    rowsValueSize: rowsValueSize,
    rowsValueWeight: rowsValueWeight,
    savedText: savedText ?? this.savedText,
    savedFill: savedFill ?? this.savedFill,
    savedBorder: savedBorder ?? this.savedBorder,
    savedSize: savedSize,
    savedWeight: savedWeight,
    savedPadH: savedPadH,
    savedPadV: savedPadV,
    noteFill: noteFill ?? this.noteFill,
    noteText: noteText ?? this.noteText,
    noteIcon: noteIcon ?? this.noteIcon,
    noteRadius: noteRadius,
    notePadH: notePadH,
    notePadV: notePadV,
    noteSize: noteSize,
    noteIconSize: noteIconSize,
    noteIconTop: noteIconTop,
    noteGap: noteGap,
    noteWeight: noteWeight,
    readyStartBox: readyStartBox ?? this.readyStartBox,
    readyChangeBox: readyChangeBox,
    readyButtonHeight: readyButtonHeight,
    readyStartScrim: readyStartScrim ?? this.readyStartScrim,
    readyStartSize: readyStartSize,
    readyStartWeight: readyStartWeight,
    readyStartText: readyStartText ?? this.readyStartText,
    readyChangeSize: readyChangeSize,
    readyChangeWeight: readyChangeWeight,
    readyChangeText: readyChangeText ?? this.readyChangeText,
    readyTitleSize: readyTitleSize,
    readyTitleWeight: readyTitleWeight,
    reviewTitleSize: reviewTitleSize,
    readyBadgeBox: readyBadgeBox,
    readyBadgeSize: readyBadgeSize,
    readyBadgeIcon: readyBadgeIcon ?? this.readyBadgeIcon,
    helpTitleSize: helpTitleSize,
    helpTitleWeight: helpTitleWeight,
    helpBodySize: helpBodySize,
    helpBodyWeight: helpBodyWeight,
    helpBodyHeight: helpBodyHeight,
    triesBox: triesBox,
    triesMinHeight: triesMinHeight,
    triesSize: triesSize,
    triesWeight: triesWeight,
    rulingIconBox: rulingIconBox,
    rulingIconSize: rulingIconSize,
    rulingIconColor: rulingIconColor ?? this.rulingIconColor,
    reportSize: reportSize,
    reportWeight: reportWeight,
    reportLink: reportLink ?? this.reportLink,
    thanksText: thanksText ?? this.thanksText,
  );
}
