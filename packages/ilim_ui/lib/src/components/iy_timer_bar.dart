import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_glyph.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import 'iy_glass_rim.dart';
import 'iy_inset_shadow.dart';
import 'iy_surface.dart';

/// Ekran okuyucuya duyuru gönderen işlev (ör. `SemanticsService`).
typedef IyAnnouncer = void Function(String message);

/// Kalan süre çubuğu. Yükseklik temaya göre 18 (Oyun), 12 (Cam), 8 (Modern)
/// dp'dir; kalan oran %30'un altına inince renk uyarı rengine döner.
///
/// Ekran okuyucu süre çubuğunu her saniye okumaz: yalnızca [announceAt]
/// saniyelerinde (varsayılan 5 ve 3) kısa bir duyuru yapar. Duyuru
/// [announce] ile verilir; verilmezse platformun duyuru servisi kullanılır.
class IyTimerBar extends StatefulWidget {
  /// Çubuğu kurar. [fraction] 0–1 arasıdır; [secondsLeft] kalan tam saniye.
  const IyTimerBar({
    required this.fraction,
    required this.secondsLeft,
    this.showSeconds = true,
    this.showClock = true,
    this.announceAt = const {5, 3},
    this.announce,
    super.key,
  });

  /// Kalan süre oranı (1 = dolu).
  final double fraction;

  /// Kalan süre, yukarı yuvarlanmış tam saniye.
  final int secondsLeft;

  /// Çubuğun yanında kalan saniyeyi göster.
  final bool showSeconds;

  /// Oyun'da çubuğun başında sarı saat jetonunu göster (diğer temalarda
  /// etkisiz).
  final bool showClock;

  /// Duyurulacak saniyeler.
  final Set<int> announceAt;

  /// Duyuru işlevi; test ve özel durumlar için.
  final IyAnnouncer? announce;

  @override
  State<IyTimerBar> createState() => _IyTimerBarState();
}

class _IyTimerBarState extends State<IyTimerBar> {
  @override
  void didUpdateWidget(IyTimerBar old) {
    super.didUpdateWidget(old);
    final now = widget.secondsLeft;
    if (now != old.secondsLeft && widget.announceAt.contains(now)) {
      final message = AppLocalizations.of(context).timerAnnouncement(now);
      final announce = widget.announce;
      if (announce != null) {
        announce(message);
      } else {
        final view = View.maybeOf(context);
        if (view != null) {
          SemanticsService.sendAnnouncement(
            view,
            message,
            Directionality.of(context),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final comp = iy.components;
    final palette = iy.palette;
    final fraction = widget.fraction.clamp(0.0, 1.0);
    final low = fraction <= comp.timerLowThreshold;
    final fill = low ? comp.timerLowFill : comp.timerFill;
    final fillEnd = low ? comp.timerLowFillEnd : comp.timerFillEnd;
    final glow = low ? comp.timerLowGlow : comp.timerGlow;
    final radius = iy.radii.chipRadius;

    final reduce = IyVisualSettings.of(context).reduceMotion;
    final colorDuration = reduce
        ? Duration.zero
        : const Duration(milliseconds: IyDetail.timerColorMs ~/ 1);
    final oyun = palette == IyPalette.oyun;

    // İz `overflow: hidden`: dolgunun ışıması iz içinde kırpılır. Dolgu her
    // karede değişir; kendi boyama sınırındadır, iz ve kenarı yeniden
    // çizilmez.
    final fillBar = RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: fill),
            duration: colorDuration,
            builder: (context, fillColor, _) => TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: fillEnd),
              duration: colorDuration,
              builder: (context, endColor, _) => Container(
                width: constraints.maxWidth * fraction,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    colors: [fillColor ?? fill, endColor ?? fillEnd],
                  ),
                  boxShadow: glow.a == 0
                      ? null
                      : [
                          BoxShadow(
                            color: glow,
                            blurRadius: IyDetail.timerGlowBlur,
                          ),
                        ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final inner = Container(
      height: comp.timerHeight,
      padding: EdgeInsets.all(comp.timerPadding),
      child: ClipRRect(borderRadius: radius, child: fillBar),
    );
    final Widget bar;
    if (palette.isCam) {
      // İz soluk cam yüzeydir: öteki cam yüzeylerle aynı kenar ve üst iç ışık
      // ([IyGlassRim], `glass.subtle`).
      final subtle = iy.glass.subtle;
      bar = IyGlassPane(
        fillTop: comp.timerTrack,
        fillBottom: comp.timerTrack,
        rim: IyGlassRim.of(subtle),
        radius: radius,
        child: inner,
      );
    } else {
      bar = ClipRRect(
        borderRadius: radius,
        child: IyInsetShadow(
          shadows: [if (oyun) IyDetail.timerTrackInsetOyun],
          radius: radius,
          child: Container(
            decoration: BoxDecoration(
              color: comp.timerTrack,
              borderRadius: radius,
              // Yüksek kontrast: iz kenarı 2 dp (dolgu/iz çifti ve iz/zemin
              // sınırı ≥ 3:1). Oyun'da çubuk koyu lacivert zeminde durur;
              // yüzey kenarı (#061A33) zeminden ayrışmaz (≈1.4:1), bu yüzden
              // kenar zemin üstü beyazdır (onBackground).
              border: iy.highContrast
                  ? Border.all(
                      color: oyun ? iy.colors.onBackground : iy.colors.border,
                      width: iy.hairline,
                    )
                  : null,
            ),
            child: inner,
          ),
        ),
      );
    }

    final secondsStyle =
        switch (palette) {
          IyPalette.oyun => iy.type.display,
          IyPalette.modern => iy.type.label,
          _ => iy.type.display,
        }.copyWith(
          color: iy.colors.onBackground,
          fontSize: oyun ? 24 : 14,
          fontWeight: switch (palette) {
            IyPalette.modern => FontWeight.w800,
            IyPalette.oyun => null,
            _ => FontWeight.w600,
          },
          // Modern: `font-variant-numeric: tabular-nums`.
          fontFeatures: palette == IyPalette.modern
              ? const [FontFeature.tabularFigures()]
              : null,
          height: 1.1,
          letterSpacing: 0,
        );
    final secondsText = oyun
        ? '${widget.secondsLeft}'
        : l10n.timerSecondsShort(widget.secondsLeft);
    final secondsWidth = switch (palette) {
      IyPalette.oyun => IyDetail.timerSecondsWidthOyun,
      IyPalette.modern => IyDetail.timerSecondsWidthModern,
      _ => IyDetail.timerSecondsWidthCam,
    };

    // Oyun: çubuğun başında sarı saat jetonu.
    final clock = oyun && widget.showClock
        ? Padding(
            padding: const EdgeInsets.only(right: IyDetail.timerGap),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: iy.colors.oyun!.yellow,
                boxShadow: [
                  BoxShadow(
                    color: iy.colors.oyun!.yellowShadow,
                    offset: const Offset(0, IyDetail.timerClockDepthOyun),
                  ),
                ],
              ),
              child: SizedBox.square(
                dimension: IyDetail.timerClockSizeOyun,
                child: Center(
                  child: IyGlyphIcon(
                    IyGlyph.clock,
                    size: IyDetail.timerClockGlyphSizeOyun,
                    color: iy.colors.text,
                    strokeWidth: IyDetail.timerClockStrokeOyun,
                  ),
                ),
              ),
            ),
          )
        : null;

    // Çubuk ve sayı tek anlamsal düğümdür; sayı ayrıca okunmaz. Satır yalnızca
    // gösterimdir (etkileşimsiz), bu yüzden 48 dp hedef şartı aranmaz.
    return Semantics(
      container: true,
      label: l10n.timerRemainingLabel,
      value: l10n.timerRemainingValue(widget.secondsLeft),
      child: ExcludeSemantics(
        child: Row(
          children: [
            ?clock,
            Expanded(child: bar),
            if (widget.showSeconds) ...[
              const SizedBox(width: IyDetail.timerGap),
              // Sabit (en az) genişlik: bar genişliği basamak sayısından
              // bağımsızdır; büyük metin ölçeğinde sütun metne göre uzar.
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: secondsWidth),
                child: Text(
                  secondsText,
                  style: secondsStyle,
                  textAlign: TextAlign.end,
                  softWrap: false,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
