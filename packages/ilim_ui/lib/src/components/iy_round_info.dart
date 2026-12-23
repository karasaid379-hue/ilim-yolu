import 'package:material_ui/material_ui.dart';

import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import 'iy_surface.dart';

/// Tur bilgi alanının bir satırı: küçük simge ve kısa metin (ARB'den).
@immutable
final class IyRoundInfoLine {
  /// Satır kurar.
  const IyRoundInfoLine({required this.glyph, required this.text});

  /// Satırın simgesi (yalnız süs; ekran okuyucu metni okur).
  final IyGlyph glyph;

  /// Satırın metni.
  final String text;
}

/// Geri sayımda (3, 2, 1) puan barının yerinde duran sade bilgi alanı:
/// turun ayarına göre en çok üç kısa satır (süre ve puan kuralı, okuma
/// evresi, eksi puan ya da seri bonusu).
///
/// Tuvalde yoktur; tuvalin yüzey ve tokenlarıyla türetildi
/// (`docs/06-tasarim-sistemi.md` §Tur ekranı bileşenleri):
/// - Oyun: beyaz 3B kart (puan kartının küçük kardeşi), sayfa mavisi simge.
/// - Cam: soluk cam yüzey (`IySurfaceKind.soft`), turkuaz simge.
/// - Modern: kartsız; üstte ince çizgi (puan bölümüyle aynı), vurgu rengi
///   simge.
///
/// Metin kırpılmaz; büyük metin ölçeğinde satırlar sarar ve alan büyür.
/// Ekran okuyucu alanı tek bir anlamlı blok olarak okur (satırlar sırayla).
/// Animasyonu yoktur (hareketi azalt ayarından bağımsız olarak durağandır).
class IyRoundInfo extends StatelessWidget {
  /// Bilgi alanı kurar. [lines] 1–3 satırdır.
  const IyRoundInfo({required this.lines, super.key})
    : assert(
        lines.length >= 1 && lines.length <= 3,
        'bilgi alanı 1–3 satırdır',
      );

  /// Satırlar, öncelik sırasıyla.
  final List<IyRoundInfoLine> lines;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final c = iy.colors;
    final oyun = palette == IyPalette.oyun;

    final fontSize = oyun
        ? IyDetail.roundInfoTextSizeOyun
        : IyDetail.roundInfoTextSize;
    const lineHeight = 1.35;
    final style = iy.type.body.copyWith(
      fontSize: fontSize,
      fontWeight: oyun ? FontWeight.w800 : FontWeight.w600,
      // Modern'de metin doğrudan sayfa zeminindedir.
      color: palette == IyPalette.modern ? c.onBackground : c.text,
      height: lineHeight,
      letterSpacing: 0,
    );
    final iconColor = switch (palette) {
      IyPalette.oyun => c.bgMid,
      IyPalette.camNight => c.accent,
      IyPalette.camDay => c.accentStrong,
      IyPalette.modern => c.accent,
    };
    // Simge ilk satırın ortasına hizalanır (metin ölçeğiyle birlikte).
    final firstLine =
        MediaQuery.textScalerOf(context).scale(fontSize) * lineHeight;
    final iconTop = ((firstLine - IyDetail.roundInfoIconSize) / 2).clamp(
      0.0,
      double.infinity,
    );

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IyDetail.roundInfoLineGap,
      children: [
        for (final line in lines)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: iconTop),
                child: IyGlyphIcon(
                  line.glyph,
                  size: IyDetail.roundInfoIconSize,
                  color: iconColor,
                  strokeWidth: IyDetail.roundInfoIconStroke,
                ),
              ),
              const SizedBox(width: IyDetail.roundInfoIconGap),
              Expanded(child: Text(line.text, style: style)),
            ],
          ),
      ],
    );

    const padding = EdgeInsets.symmetric(
      horizontal: IyDetail.roundInfoPadX,
      vertical: IyDetail.roundInfoPadY,
    );
    final Widget area = switch (palette) {
      IyPalette.oyun => IySurface(
        radius: BorderRadius.circular(IyDetail.roundInfoRadiusOyun),
        depth: IyDetail.roundInfoDepthOyun,
        padding: padding,
        child: column,
      ),
      IyPalette.camNight || IyPalette.camDay => IySurface(
        kind: IySurfaceKind.soft,
        radius: BorderRadius.circular(IyDetail.roundInfoRadiusCam),
        padding: padding,
        child: column,
      ),
      IyPalette.modern => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: c.border, width: iy.hairline),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: IyDetail.roundInfoPadTopModern),
          child: column,
        ),
      ),
    };

    return Semantics(
      container: true,
      label: [for (final line in lines) line.text].join('\n'),
      child: ExcludeSemantics(child: area),
    );
  }
}
