import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_glyph.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import 'iy_button.dart';
import 'iy_surface.dart';

/// Okuma evresi hapı: "Önce soruyu oku", boşalan çubuk ve "Hazırım".
///
/// Tuvalde yalnızca Oyun'da vardır (Oyun-Soru `isRead`: beyaz hap, kitap
/// simgesi, `drain` çubuğu). Cam ve Modern görünümü Oyun'dan türetilmiştir
/// (ADR 0017): aynı düzen o temanın yüzeyi ve vurgu rengiyle çizilir;
/// "Hazırım" okuma evresinin tek ana eylemi olduğu için Cam ve Modern'de
/// birincil düğmedir (Oyun'da tuvaldeki sarı vurgu düğmesi).
///
/// Hap kendi saatini tutmaz: çubuğun dolgusu [remaining]'den (motorun
/// okuma evresindeki kalan süre oranı, 1 → 0; `RoundEngine.phaseTimer`)
/// gelir. Böylece ara verme, çıkış onayı, donma ve sesli okumanın 20 sn'lik
/// uzatması çubukta da birebir görünür. Süre dolunca [onReady] çağrılmaz
/// (cevap evresine geçişi motor yapar); "Hazırım" [onReady]'yi çağırır.
/// Hareketi azalt açıkken tuvaldeki gibi çubuk ilerlemez (dolu durur); Pil
/// dostu kalitede çubuk yine boşalır (tek seferlik).
///
/// Modern'de hap ve "Hazırım" verilen genişliği doldurur (hap genişler,
/// çubuk hapın içini kaplar; düğme sağda): şıklarla aynı genişlik çizgisinde
/// ortalı ve orantılı durur (kullanıcı kararı 2026-12-16). Bu yüzden Modern'de
/// genişliği sınırlı bir üst öğe gerekir. Büyük metinde başlık hapın içinde
/// sarar. Oyun ve Cam'da hap içeriği kadardır, dar yerde düğme alt satıra
/// sarılır.
class IyReadingPill extends StatelessWidget {
  /// Hap kurar.
  const IyReadingPill({
    required this.remaining,
    required this.onReady,
    this.aside,
    super.key,
  });

  /// Çubuğun izi (testler için).
  static const Key trackKey = ValueKey('iy-reading-pill-track');

  /// Çubuğun dolgusu (testler için).
  static const Key fillKey = ValueKey('iy-reading-pill-fill');

  /// Okuma evresinin kalan süre oranı (1 = dolu, 0 = bitti); 0–1 dışı
  /// değerler kırpılır.
  final ValueListenable<double> remaining;

  /// "Hazırım"a dokunulunca.
  final VoidCallback onReady;

  /// "Hazırım"ın yanında, aynı satırda duran ek eylem (turda sesli okuma
  /// düğmesi); `null` ise yoktur. 48 dp'lik hedefi kendisi taşır. Dar yerde
  /// ve büyük metinde hap ve düğmeyle birlikte alt satıra sarılır.
  final Widget? aside;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final c = iy.colors;
    final l10n = AppLocalizations.of(context);
    final reduce = IyVisualSettings.of(context).reduceMotion;
    final stretch = palette == IyPalette.modern;

    // Oyun: iz yumuşak kart rengi, dolgu ve simge sayfa mavisi (tuval).
    final (Color track, Color fill) = switch (palette) {
      IyPalette.oyun => (c.surfaceSoft, c.bgMid),
      // Yüksek kontrastta çerçeve rengi (iz) dolgudan ayrışmaz; süre
      // çubuğunun iz/dolgu çifti kullanılır (≥ 3:1).
      _ when iy.highContrast => (
        iy.components.timerTrack,
        iy.components.timerFill,
      ),
      _ => (c.border, c.accent),
    };
    final Color iconColor = switch (palette) {
      IyPalette.oyun => c.bgMid,
      IyPalette.camNight => c.accent,
      _ => c.accentStrong,
    };

    final titleStyle = iy.type.body.copyWith(
      fontSize: IyDetail.readingTitleSize,
      fontWeight: palette == IyPalette.oyun ? FontWeight.w900 : FontWeight.w700,
      color: c.text,
      height: 1.2,
      letterSpacing: 0,
    );

    // Çubuk en çok `readingBarWidth`; dar yerde (büyük metin) daralır.
    // Modern'de hapın içini kaplar.
    final bar = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: stretch ? double.infinity : IyDetail.readingBarWidth,
      ),
      child: SizedBox(
        key: IyReadingPill.trackKey,
        width: double.infinity,
        height: IyDetail.readingBarHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: track,
            borderRadius: BorderRadius.circular(IyDetail.readingBarHeight / 2),
          ),
          // Her karede yalnız dolgu yeniden boyanır.
          child: RepaintBoundary(
            child: ValueListenableBuilder<double>(
              valueListenable: remaining,
              builder: (context, value, _) {
                final left = reduce ? 1.0 : value;
                return FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: left.clamp(0.0, 1.0),
                  child: DecoratedBox(
                    key: IyReadingPill.fillKey,
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(
                        IyDetail.readingBarHeight / 2,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    // Tuval Oyun-Soru: hap 8 × 18 iç boşluk, başlık ile çubuk arası 6.
    final pill = IySurface(
      radius: BorderRadius.circular(IyDetail.readingPillRadius),
      depth: palette == IyPalette.oyun ? IyDetail.readingPillDepthOyun : null,
      padding: EdgeInsets.symmetric(
        horizontal: IyDetail.readingPillPadX,
        vertical: iy.spacing.s,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IyGlyphIcon(
                IyGlyph.book,
                size: IyDetail.readingIconSize,
                color: iconColor,
                strokeWidth: IyDetail.readingIconStroke,
              ),
              SizedBox(width: iy.spacing.s),
              Flexible(
                child: Text(
                  l10n.roundReadingTitle,
                  style: titleStyle,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          SizedBox(height: iy.spacing.xs),
          ExcludeSemantics(child: bar),
        ],
      ),
    );

    // "Hazırım" hapın yanında, kısa düğme: hap ile düğme turun yuvasına
    // (Oyun 54 dp) sığar; geri bildirimden okumaya geçerken şıklar aşağı
    // itilmez. Büyük metinde düğme alt satıra sarılır (Modern'de başlık
    // hapın içinde sarar).
    final button = IyButton(
      label: l10n.roundReadyButton,
      onPressed: onReady,
      variant: palette == IyPalette.oyun
          ? IyButtonVariant.accent
          : IyButtonVariant.primary,
      size: IyButtonSize.compact,
      expand: false,
    );
    if (stretch) {
      return LayoutBuilder(
        builder: (context, box) {
          // Çok dar yerde ve ×2.0 metinde (ölçeğe bölünmüş genişlik < 240)
          // hap ile düğmeler yan yana sığmaz: hap tam satır, düğmeler altında.
          final scale = MediaQuery.textScalerOf(context).scale(1);
          if (box.maxWidth.isFinite &&
              box.maxWidth / scale < IyDetail.readingPillStackBelow) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: IyDetail.readingPillButtonGap,
              children: [
                pill,
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: IyDetail.readingPillButtonGap,
                  runSpacing: IyDetail.readingPillButtonGap,
                  children: [button, ?aside],
                ),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: pill),
              const SizedBox(width: IyDetail.readingPillButtonGap),
              // Düğmenin dokunma alanı sınırlı yükseklikte büyümesin
              // (Wrap'teki gibi içeriği kadar).
              UnconstrainedBox(child: button),
              if (aside != null) ...[
                const SizedBox(width: IyDetail.readingPillButtonGap),
                UnconstrainedBox(child: aside),
              ],
            ],
          );
        },
      );
    }
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: IyDetail.readingPillButtonGap,
      runSpacing: IyDetail.readingPillButtonGap,
      children: [
        pill,
        // "Hazırım" ve yanındaki düğme birlikte sarılır (düğme tek başına
        // alt satırda kalmaz).
        if (aside == null)
          button
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: IyDetail.readingPillButtonGap,
            children: [button, aside!],
          ),
      ],
    );
  }
}
