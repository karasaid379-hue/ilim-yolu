/// Avatar oluşturucunun ölçüleri, renkleri ve karo kırpmaları (B6-C3).
///
/// Değerler onaylı taslaktan (`design/canvas-kaynak/B6-olustur.dc.html`)
/// alınmıştır. Cam gündüz paleti tuvalde yoktur; temanın renklerinden
/// türetilir. Yüksek kontrastta kenarlar ve metinler temanın yüksek kontrast
/// renklerine döner.
library;

import 'package:flutter/painting.dart';

import '../theme/iy_theme.dart';
import 'iy_colors.dart';
import 'iy_palette.dart';

/// Ölçüler (dp; metin boyutları metin ölçeğiyle büyür).
abstract final class IyComposerSizes {
  /// Metin ölçeği bunun üstündeyken yapışkan başlık kapanır, düzen tek
  /// sütuna yaklaşır.
  static const double bigTextThreshold = 1.3;

  /// Bundan dar ekranda başlık üst üste dizilir.
  static const double narrowWidth = 360;

  /// Büyük önizleme.
  static const double previewLarge = 166;

  /// Büyük önizlemenin halkası ve gölgesi için pay.
  static const double previewHalo = 6;

  /// Yapışkan küçük önizleme.
  static const double previewSticky = 84;

  /// Yapışkan başlığın yüksekliği.
  static const double stickyHeight = 104;

  /// Yapışkan başlığa geçiş: başlığın bu oranı kayınca.
  static const double stickySwitch = 0.7;

  /// Başlık satırının en küçük yüksekliği.
  static const double titleRowMin = 52;

  /// Başlık satırı yüksekliği / ölçekli yazı boyu.
  static const double titleLineFactor = 1.7;

  /// Yatay şeritte karo genişliği: [stripTileBase] + [stripTilePerScale] × ölçek.
  static const double stripTileBase = 66;

  /// Bkz. [stripTileBase].
  static const double stripTilePerScale = 24;

  /// Büyük metinde şerit karosu.
  static const double stripTileBig = 122;

  /// Şerit karoları arası.
  static const double stripGap = 10;

  /// Onay rozetinin taşabilmesi için şeridin üst payı.
  static const double stripTopPad = 8;

  /// Karo gölgesi için şeridin alt payı.
  static const double stripBottomPad = 6;

  /// Izgarada sütun aralığı.
  static const double gridGap = 10;

  /// Izgarada satır aralığı.
  static const double gridRowGap = 14;

  /// Ten karoları arası (6 karo yan yana 48 dp kalsın).
  static const double sixGap = 6;

  /// Karo ile adı arası.
  static const double labelGap = 6;

  /// Karo adının yazı boyu.
  static const double labelSize = 12.5;

  /// Karo adının satır yüksekliği.
  static const double labelHeight = 1.2;

  /// Uyumsuzluk nedeninin yazı boyu.
  static const double whySize = 11.5;

  /// Onay / yasak rozeti.
  static const double badge = 24;

  /// Rozetin taşması.
  static const double badgeOffset = -6;

  /// Rozet simgesi.
  static const double badgeGlyph = 13;

  /// "Yok" karosunun simgesi.
  static const double noneGlyph = 26;

  /// Seçilemeyen karonun saydamlığı.
  static const double disabledTileOpacity = 0.38;

  /// Büyük kart iç boşluğu.
  static const double cardPad = 16;

  /// Bölüm başlığının yazı boyu.
  static const double sectionTitleSize = 17;

  /// Serif (Modern) başlığın harf aralığı.
  static const double serifTracking = -0.3;

  /// Serif (Modern) başlığın satır yüksekliği.
  static const double serifHeight = 1.15;

  /// Kaydırma alanının önbelleği: uyarı kutusu seçimin uzağında da kurulu
  /// olsun, görünür alana kaydırılabilsin.
  static const double cacheExtent = 1600;

  /// Bölüm başlığı (Modern, serif).
  static const double sectionTitleSizeModern = 24;

  /// Seçili adın yazı boyu.
  static const double valueSize = 13.5;

  /// Kişi kartındaki resmin yüksekliği.
  static const double figureImageHeight = 142;

  /// Kişi kartları arası.
  static const double figureGap = 14;

  /// Seçim halkası.
  static const double radio = 22;

  /// Büyük metinde resmin köşesindeki seçim halkası.
  static const double radioBig = 28;

  /// Seçim halkasının köşeden payı.
  static const double radioInset = 8;

  /// Kişi adının yazı boyu.
  static const double figureNameSize = 17;

  /// Oyun'da Nur.
  static const double mascot = 56;

  /// Öneri kartları arası.
  static const double suggestionGap = 10;

  /// Öneri panelinin simge kutusu.
  static const double panelIconBox = 40;

  /// Kart sekmesindeki küçük önizleme.
  static const double cardPreview = 84;

  /// Geçiş süresi (hareketi azalt açıkken sıfır).
  static const Duration crossFade = Duration(milliseconds: 180);

  /// Oyun'da alt çubuğun birincil düğmesinin yazı boyu.
  static const double barLabelSizeOyun = 17;

  /// Oyun'da öneri kartının "Uygula" yazı boyu.
  static const double applyLabelSizeOyun = 15;

  /// Alt çubukta birincil düğmenin payı (ikincil: 10).
  static const int barPrimaryFlex = 17;

  /// Alt çubukta ikincil düğmenin payı.
  static const int barSecondaryFlex = 10;
}

/// Karo ve kart kırpmaları (280 birimlik çizim uzayında). Çocuk kişi
/// türlerinde baş daha aşağıdadır.
abstract final class IyAvatarCrops {
  /// [figureId] çocuk kişi türü mü.
  static bool isChild(String figureId) =>
      figureId == 'figure.kiz' || figureId == 'figure.erkek_cocuk';

  static Rect _square(double x, double y, double side) =>
      Rect.fromLTWH(x, y, side, side);

  /// Ten ve yüz.
  static Rect face(String figure) =>
      isChild(figure) ? _square(72, 60, 136) : _square(72, 46, 136);

  /// Saç ve saç rengi.
  static Rect hair(String figure) =>
      isChild(figure) ? _square(38, 12, 204) : _square(38, 2, 204);

  /// Başlık ve kulaklık.
  static Rect head(String figure) =>
      isChild(figure) ? _square(44, 14, 192) : _square(44, 4, 192);

  /// Sakal.
  static Rect beard(String figure) => _square(76, 78, 128);

  /// Kıyafet ve renk.
  static Rect outfit(String figure) =>
      isChild(figure) ? _square(79, 163, 122) : _square(66, 166, 146);

  /// Başörtüsü kıyafeti kapattığında tek başına kıyafet.
  static Rect garment(String figure) =>
      isChild(figure) ? _square(80, 161, 122) : _square(67, 164, 146);

  /// Gözlük.
  static Rect glasses(String figure) => face(figure);

  /// Güneş gözlüğü.
  static Rect sunglasses(String figure) =>
      isChild(figure) ? _square(78, 74, 124) : _square(78, 60, 124);

  /// Boyun ve el aksesuarları.
  static Rect hand(String figure) =>
      isChild(figure) ? _square(76, 160, 126) : _square(72, 162, 136);

  /// Kişi seçimi kartı.
  static Rect figureCard(String figure) => isChild(figure)
      ? const Rect.fromLTWH(20, 23, 240, 216)
      : const Rect.fromLTWH(10, 14, 260, 234);
}

/// Palet başına renkler ve köşeler.
class IyComposerLook {
  const IyComposerLook._({
    required this.gutter,
    required this.titleSize,
    required this.sheet,
    required this.divider,
    required this.dividerWidth,
    required this.stickyFill,
    required this.stickyEdge,
    required this.tileBorder,
    required this.tileBorderWidth,
    required this.tileRadius,
    required this.smallTileRadius,
    required this.tileShadow,
    required this.selectedBorder,
    required this.selectedBorderWidth,
    required this.selectedShadow,
    required this.tileFill,
    required this.badgeFill,
    required this.badgeGlyph,
    required this.badgeBorder,
    required this.banFill,
    required this.banGlyph,
    required this.banBorder,
    required this.why,
    required this.link,
    required this.muted,
    required this.boxFill,
    required this.boxBorder,
    required this.warnFill,
    required this.warnEdge,
    required this.warnIcon,
    required this.infoEdge,
    required this.infoIcon,
    required this.actionOffFill,
    required this.actionOffText,
    required this.actionIcon,
    required this.barFill,
    required this.barEdge,
    required this.onBar,
    required this.figureBorder,
    required this.figureRadius,
    required this.radioBorder,
    required this.radioFill,
    required this.radioGlyph,
    required this.radioOffFill,
    required this.primaryOffFill,
    required this.primaryOffInk,
    required this.primaryOffEdge,
    required this.primaryOffDashed,
    required this.cardButtonFill,
    required this.cardButtonEdge,
  });

  /// Taslaktan gelen sabit renkler (`design/tokens` `composer.*`; eşleşme
  /// testiyle kilitlidir). Temadan türeyenler burada yoktur.
  static const Map<IyPalette, Map<String, Color>> tokenColors = {
    IyPalette.oyun: {
      'stickyEdge': Color(0x590B2545),
      'tileShadow': Color(0xFFC9DEF0),
      'tileRing': Color(0xFFDCE9F4),
      'selectedShadow': Color(0xFF061730),
      'why': Color(0xFF8A3A00),
      'link': Color(0xFF1467B8),
      'warnIcon': Color(0xFF8A5A00),
      'infoIcon': Color(0xFF0B5C57),
      'actionOffFill': Color(0xFFCFE2F3),
      'actionOffText': Color(0xFF35506E),
      'actionIcon': Color(0xFF1467B8),
      'barEdge': Color(0x4D0B2545),
      'radioBorder': Color(0xFF6F8DAB),
      'primaryOffFill': Color(0xFFBFD6EA),
      'primaryOffInk': Color(0xFF2C4766),
      'primaryOffEdge': Color(0xFF9DBAD3),
      'cardButtonFill': Color(0xFFEEF6FD),
      'cardButtonEdge': Color(0xFFD5E6F3),
      'radioOffFill': Color(0xFFFFFFFF),
    },
    IyPalette.camNight: {
      'night': Color(0xFF05223B),
      'sheetTop': Color(0xFF314250),
      'sheetBottom': Color(0xFF112535),
      'sheetMid': Color(0xFF1B3145),
      'tileBorder': Color(0x8CFFFFFF),
      'selectedRing': Color(0x427FE7DC),
      'selectedGlow': Color(0x8C2BD4C7),
      'tileFill': Color(0x1FFFFFFF),
      'onAccent': Color(0xFF04201C),
      'banGlyph': Color(0xFFFFFFFF),
      'banBorder': Color(0x99FFFFFF),
      'why': Color(0xFFFFE2A6),
      'link': Color(0xFF9FF3E9),
      'muted': Color(0xEBE2F4FF),
      'boxFill': Color(0x14FFFFFF),
      'warnEdge': Color(0xBFFACC15),
      'warnIcon': Color(0xFFF6D27E),
      'actionOffText': Color(0xC7E2F4FF),
      'barFill': Color(0xF703131F),
      'figureBorder': Color(0x4DFFFFFF),
      'radioBorder': Color(0xCCE2F4FF),
      'primaryOffFill': Color(0x0FFFFFFF),
      'primaryOffInk': Color(0xD9E2F4FF),
      'primaryOffEdge': Color(0x66FFFFFF),
    },
    IyPalette.camDay: {
      'sheet': Color(0xFFF2FAFD),
      'surface': Color(0xFFFFFFFF),
      'why': Color(0xFF7A4200),
      'warnFill': Color(0xFFFDF2D3),
      'warnEdge': Color(0xFFE0A100),
      'primaryOffFill': Color(0x0F0B2545),
    },
    IyPalette.modern: {
      'why': Color(0xFF8A4B00),
      'actionOffText': Color(0xFF5B717C),
      'radioBorder': Color(0xFF6F858F),
      'primaryOffFill': Color(0xFFE3ECEF),
      'primaryOffInk': Color(0xFF4A616D),
    },
  };

  /// Temanın görünümü.
  factory IyComposerLook.of(IyTheme iy) {
    final c = iy.colors;
    final hc = iy.highContrast;
    return switch (iy.palette) {
      IyPalette.oyun => _oyun(c, hc),
      IyPalette.camNight => _camNight(c, hc),
      IyPalette.camDay => _camDay(c, hc),
      IyPalette.modern => _modern(c, hc),
    };
  }

  static IyComposerLook _oyun(IyColors c, bool hc) {
    final t = tokenColors[IyPalette.oyun]!;
    return IyComposerLook._(
      gutter: 20,
      titleSize: 30,
      sheet: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.all(Radius.circular(28)),
        border: hc ? Border.all(color: c.border, width: 2) : null,
        boxShadow: [
          BoxShadow(color: c.oyun!.surfaceShadow, offset: const Offset(0, 7)),
        ],
      ),
      divider: c.surfaceSoft,
      dividerWidth: 3,
      stickyFill: c.bgMid,
      stickyEdge: BorderSide(color: t['stickyEdge']!, width: 4),
      tileBorder: hc ? c.border : c.surface,
      tileBorderWidth: 3,
      tileRadius: 20,
      smallTileRadius: 14,
      tileShadow: [
        BoxShadow(color: t['tileShadow']!, offset: const Offset(0, 4)),
        BoxShadow(color: t['tileRing']!, spreadRadius: 2),
      ],
      selectedBorder: c.text,
      selectedBorderWidth: 4,
      selectedShadow: [
        BoxShadow(color: t['selectedShadow']!, offset: const Offset(0, 4)),
      ],
      tileFill: c.surfaceSoft,
      badgeFill: c.oyun!.green,
      badgeGlyph: c.text,
      badgeBorder: c.surface,
      banFill: c.text,
      banGlyph: c.surface,
      banBorder: c.surface,
      why: hc ? c.text : t['why']!,
      link: hc ? c.text : t['link']!,
      muted: c.textMuted,
      boxFill: c.surfaceSoft,
      boxBorder: hc ? c.border : const Color(0x00000000),
      warnFill: c.surfaceSoft,
      warnEdge: c.oyun!.yellow,
      warnIcon: t['warnIcon']!,
      infoEdge: c.accent,
      infoIcon: t['infoIcon']!,
      actionOffFill: t['actionOffFill']!,
      actionOffText: t['actionOffText']!,
      actionIcon: t['actionIcon']!,
      barFill: c.bgMid,
      barEdge: BorderSide(color: t['barEdge']!, width: 2),
      onBar: c.onBackground,
      figureBorder: c.surface,
      figureRadius: 26,
      radioBorder: t['radioBorder']!,
      radioFill: c.oyun!.green,
      radioGlyph: c.text,
      primaryOffFill: t['primaryOffFill']!,
      primaryOffInk: t['primaryOffInk']!,
      primaryOffEdge: t['primaryOffEdge']!,
      primaryOffDashed: false,
      cardButtonFill: t['cardButtonFill']!,
      cardButtonEdge: t['cardButtonEdge']!,
      radioOffFill: t['radioOffFill']!,
    );
  }

  static IyComposerLook _camNight(IyColors c, bool hc) {
    final t = tokenColors[IyPalette.camNight]!;
    final night = t['night']!;
    // Taslağın kart dolgusu: saydam beyaz geçiş + koyu katman; alttaki
    // zeminle birleştirilmiş (opak) hâli şeffaflığı azaltta da okunur.
    return IyComposerLook._(
      gutter: 20,
      titleSize: 22,
      sheet: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: hc
              ? [c.surface, c.surface]
              : [t['sheetTop']!, t['sheetMid']!, t['sheetBottom']!],
        ),
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        border: Border.all(color: c.border, width: hc ? 2 : 1),
      ),
      divider: c.border,
      dividerWidth: 1,
      stickyFill: night,
      stickyEdge: BorderSide(color: c.border),
      tileBorder: hc ? c.border : t['tileBorder']!,
      tileBorderWidth: 1,
      tileRadius: 18,
      smallTileRadius: 14,
      tileShadow: const [],
      selectedBorder: c.accent,
      selectedBorderWidth: 3,
      selectedShadow: hc
          ? const []
          : [
              BoxShadow(color: t['selectedRing']!, spreadRadius: 3),
              BoxShadow(color: t['selectedGlow']!, blurRadius: 20),
            ],
      tileFill: t['tileFill']!,
      badgeFill: c.accent,
      badgeGlyph: t['onAccent']!,
      badgeBorder: night,
      banFill: night,
      banGlyph: t['banGlyph']!,
      banBorder: t['banBorder']!,
      why: hc ? c.text : t['why']!,
      link: hc ? c.text : t['link']!,
      muted: hc ? c.text : t['muted']!,
      boxFill: t['boxFill']!,
      boxBorder: c.border,
      warnFill: t['boxFill']!,
      warnEdge: t['warnEdge']!,
      warnIcon: t['warnIcon']!,
      infoEdge: c.accent,
      infoIcon: c.accent,
      actionOffFill: const Color(0x00000000),
      actionOffText: t['actionOffText']!,
      actionIcon: c.accent,
      barFill: t['barFill']!,
      barEdge: BorderSide(color: c.border),
      onBar: c.text,
      figureBorder: t['figureBorder']!,
      figureRadius: 24,
      radioBorder: t['radioBorder']!,
      radioFill: c.accent,
      radioGlyph: t['onAccent']!,
      primaryOffFill: t['primaryOffFill']!,
      primaryOffInk: hc ? c.text : t['primaryOffInk']!,
      primaryOffEdge: hc ? c.text : t['primaryOffEdge']!,
      primaryOffDashed: true,
      cardButtonFill: null,
      cardButtonEdge: null,
      radioOffFill: night,
    );
  }

  static IyComposerLook _camDay(IyColors c, bool hc) {
    final t = tokenColors[IyPalette.camDay]!;
    final sheet = t['sheet']!;
    return IyComposerLook._(
      gutter: 20,
      titleSize: 22,
      sheet: BoxDecoration(
        color: hc ? c.surface : sheet,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        border: Border.all(color: c.border, width: hc ? 2 : 1),
      ),
      divider: c.border,
      dividerWidth: 1,
      stickyFill: c.bgTop,
      stickyEdge: BorderSide(color: c.border),
      tileBorder: c.border,
      tileBorderWidth: 1,
      tileRadius: 18,
      smallTileRadius: 14,
      tileShadow: const [],
      selectedBorder: c.accent,
      selectedBorderWidth: 3,
      selectedShadow: const [],
      tileFill: t['surface']!,
      badgeFill: c.accent,
      badgeGlyph: c.onAccent,
      badgeBorder: t['surface']!,
      banFill: c.text,
      banGlyph: t['surface']!,
      banBorder: t['surface']!,
      why: hc ? c.text : t['why']!,
      link: c.accentStrong,
      muted: c.textMuted,
      boxFill: t['surface']!,
      boxBorder: c.border,
      warnFill: t['warnFill']!,
      warnEdge: t['warnEdge']!,
      warnIcon: t['why']!,
      infoEdge: c.accent,
      infoIcon: c.accentStrong,
      actionOffFill: const Color(0x00000000),
      actionOffText: c.textMuted,
      actionIcon: c.accent,
      barFill: c.bgBottom,
      barEdge: BorderSide(color: c.border),
      onBar: c.text,
      figureBorder: c.border,
      figureRadius: 24,
      radioBorder: c.textMuted,
      radioFill: c.accent,
      radioGlyph: c.onAccent,
      primaryOffFill: t['primaryOffFill']!,
      primaryOffInk: hc ? c.text : c.textMuted,
      primaryOffEdge: c.textMuted,
      primaryOffDashed: true,
      cardButtonFill: null,
      cardButtonEdge: null,
      radioOffFill: t['surface']!,
    );
  }

  static IyComposerLook _modern(IyColors c, bool hc) {
    final t = tokenColors[IyPalette.modern]!;
    return IyComposerLook._(
      gutter: 24,
      titleSize: 30,
      // Modern'de bölümler kartsızdır: ince çizgilerle ayrılır.
      sheet: const BoxDecoration(),
      divider: c.modern!.hairline,
      dividerWidth: 1,
      stickyFill: c.bgMid,
      stickyEdge: BorderSide(color: c.modern!.hairline),
      tileBorder: c.border,
      tileBorderWidth: 1,
      tileRadius: 16,
      smallTileRadius: 12,
      tileShadow: const [],
      selectedBorder: c.accent,
      selectedBorderWidth: 2,
      selectedShadow: const [],
      tileFill: c.surface,
      badgeFill: c.accent,
      badgeGlyph: c.onAccent,
      badgeBorder: c.bgMid,
      banFill: c.text,
      banGlyph: c.surface,
      banBorder: c.bgMid,
      why: hc ? c.text : t['why']!,
      link: c.accentStrong,
      muted: c.textMuted,
      boxFill: c.surface,
      boxBorder: c.border,
      warnFill: c.modern!.warningSoft,
      warnEdge: c.modern!.warningSoft,
      warnIcon: t['why']!,
      infoEdge: c.accent,
      infoIcon: c.accentStrong,
      actionOffFill: const Color(0x00000000),
      actionOffText: t['actionOffText']!,
      actionIcon: c.accent,
      barFill: c.bgMid,
      barEdge: BorderSide(color: c.modern!.hairline),
      onBar: c.text,
      figureBorder: c.border,
      figureRadius: 18,
      radioBorder: t['radioBorder']!,
      radioFill: c.accent,
      radioGlyph: c.onAccent,
      primaryOffFill: t['primaryOffFill']!,
      primaryOffInk: hc ? c.text : t['primaryOffInk']!,
      primaryOffEdge: hc ? c.border : t['primaryOffFill']!,
      primaryOffDashed: false,
      cardButtonFill: null,
      cardButtonEdge: null,
      radioOffFill: c.surface,
    );
  }

  /// Sayfanın yatay boşluğu.
  final double gutter;

  /// Ekran başlığının yazı boyu.
  final double titleSize;

  /// Bölümleri saran kart (Modern'de boş).
  final BoxDecoration sheet;

  /// Bölüm ayırıcı.
  final Color divider;

  /// Bölüm ayırıcının kalınlığı.
  final double dividerWidth;

  /// Yapışkan başlığın zemini.
  final Color stickyFill;

  /// Yapışkan başlığın alt çizgisi.
  final BorderSide stickyEdge;

  /// Karo çerçevesi.
  final Color tileBorder;

  /// Karo çerçevesinin kalınlığı.
  final double tileBorderWidth;

  /// Karo köşesi.
  final double tileRadius;

  /// Küçük (ten) karosunun köşesi.
  final double smallTileRadius;

  /// Karo gölgesi.
  final List<BoxShadow> tileShadow;

  /// Seçili çerçeve.
  final Color selectedBorder;

  /// Seçili çerçevenin kalınlığı.
  final double selectedBorderWidth;

  /// Seçili gölge / ışıma.
  final List<BoxShadow> selectedShadow;

  /// Karo zemini.
  final Color tileFill;

  /// Onay rozeti.
  final Color badgeFill, badgeGlyph, badgeBorder;

  /// Yasak rozeti.
  final Color banFill, banGlyph, banBorder;

  /// Uyumsuzluk nedeni.
  final Color why;

  /// "Tümünü göster" bağlantısı.
  final Color link;

  /// Kart üstündeki soluk metin.
  final Color muted;

  /// Bilgi ve uyarı kutuları.
  final Color boxFill, boxBorder, warnFill, warnEdge, warnIcon;

  /// Bilgi kutusu.
  final Color infoEdge, infoIcon;

  /// Kapalı "Geri al".
  final Color actionOffFill, actionOffText;

  /// Eylem simgesi.
  final Color actionIcon;

  /// Alt çubuk.
  final Color barFill;

  /// Alt çubuğun üst çizgisi.
  final BorderSide barEdge;

  /// Alt çubuktaki metin.
  final Color onBar;

  /// Kişi kartı çerçevesi.
  final Color figureBorder;

  /// Kişi kartı köşesi.
  final double figureRadius;

  /// Seçim halkası.
  final Color radioBorder, radioFill, radioGlyph;

  /// İşaretsiz seçim halkasının opak dolgusu (resmin üstünde de okunur).
  final Color radioOffFill;

  /// Kapalı birincil düğme: zemin, yazı ve kenar.
  final Color primaryOffFill, primaryOffInk, primaryOffEdge;

  /// Kapalı birincil düğmenin kenarı kesikli mi (Cam).
  final bool primaryOffDashed;

  /// Kart üstündeki ikincil düğmenin zemini ve 3B kenarı (yalnız Oyun;
  /// ötekilerde `null`: temanın düğmesi).
  final Color? cardButtonFill, cardButtonEdge;
}
