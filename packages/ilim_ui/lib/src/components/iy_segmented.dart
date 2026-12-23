import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import 'iy_pressable.dart';
import 'iy_surface.dart';

/// [IySegmented] seçeneği.
@immutable
class IySegment<T> {
  /// Seçenek.
  const IySegment({
    required this.value,
    required this.label,
    this.face,
    this.key,
  });

  /// Seçilince verilen değer.
  final T value;

  /// Görünen metin.
  final String label;

  /// Yalnızca Oyun'da seçiliyken kullanılan renk çifti (üst yüz ve 3B alt
  /// kenar). Verilmezse temanın turkuazı kullanılır.
  final ({Color face, Color edge})? face;

  /// Seçeneğin dokunma alanına verilen anahtar (testler).
  final Key? key;
}

/// [IySegmented] görünümü. Her palette yalnızca ilgili görünümler etkilidir;
/// diğer paletlerde [standard] çizilir.
enum IySegmentedStyle {
  /// Varsayılan: Oyun'da renkli 3B yüz, Cam'da açık cam, Modern'de beyaz hap.
  standard,

  /// Oyun: koyu lacivert seçili dolgu, beyaz metin, 3B kenar yok; beyaz kart
  /// izinde (sıralama kapsamı: 42 dp, köşe 14, 15/900).
  dark,

  /// Oyun: kompakt koyu segment açık mavi izde (profil avatar sekmeleri:
  /// 36 dp, köşe 10, 13,5/900).
  darkCompact,

  /// Modern: sıralama kapsam anahtarı (gri iz, beyaz seçili hap, koyu metin).
  scope,

  /// Modern: alt çizgili sekmeler (seçili renk vurgu + 2 dp alt çizgi).
  underline,

  /// Modern: kompakt alt çizgili sekmeler (36 dp, 13,5/700).
  underlineCompact,

  /// Cam: kompakt cam sekmeler (avatar sekmeleri: 32 dp, köşe 9, 12,5/700).
  compact,
}

/// Birkaç seçenekten birini seçtiren segmentli kontrol (zorluk, süre).
///
/// Her seçeneğin dokunma alanı kabın iç boşluğunu da kapsar; yükseklik en az
/// 48 dp'dir. Seçili seçenek `selected` olarak duyurulur.
class IySegmented<T> extends StatelessWidget {
  /// Kontrol kurar.
  const IySegmented({
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.expand = false,
    this.style = IySegmentedStyle.standard,
    this.dense = false,
    this.columns,
    super.key,
  });

  /// Seçenekler.
  final List<IySegment<T>> segments;

  /// Seçili değer.
  final T selected;

  /// Seçim değişince.
  final ValueChanged<T>? onChanged;

  /// Genişliği doldurur ve seçenekleri eşit paylaştırır.
  final bool expand;

  /// Görünüm.
  final IySegmentedStyle style;

  /// Küçük etiket ve dar iç boşluk (filtrelerle aynı satırdaki dönem seçimi).
  final bool dense;

  /// Verilirse seçenekler bu kadar sütunlu, eşit hücreli bir ızgaraya dizilir
  /// (sıra satır satır korunur). En geniş etiket hücreye tek satırda
  /// sığmıyorsa tek sütuna düşer. Sınırsız genişlikte etkisizdir.
  final int? columns;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final comp = iy.components;
    final c = iy.colors;
    final oyun = palette == IyPalette.oyun;
    final modern = palette == IyPalette.modern;
    final dark =
        oyun &&
        (style == IySegmentedStyle.dark ||
            style == IySegmentedStyle.darkCompact);
    final compactDark = oyun && style == IySegmentedStyle.darkCompact;
    final scope = modern && style == IySegmentedStyle.scope;
    final underline =
        modern &&
        (style == IySegmentedStyle.underline ||
            style == IySegmentedStyle.underlineCompact);
    final compactUnderline =
        modern && style == IySegmentedStyle.underlineCompact;
    final camCompact = palette.isCam && style == IySegmentedStyle.compact;
    // Yüksek kontrast: seçili seçenek renkle birlikte 2 dp kenarla da ayrılır;
    // iz de 2 dp kenarlıdır.
    final hc = iy.highContrast;
    final selectedBorder = hc
        ? Border.all(
            color: comp.segmentedSelectedEdge.a > 0
                ? comp.segmentedSelectedEdge
                : c.border,
            width: iy.hairline,
          )
        : null;
    final trackBorder = hc
        ? Border.all(color: c.border, width: iy.hairline)
        : null;

    // Görünüme göre ölçüler (tuvalden; tokenlar IyDetail içinde).
    final double segHeight;
    final double segRadiusValue;
    final double trackRadiusValue;
    final double pad;
    final double gap;
    double labelSize;
    double padX;
    if (dark) {
      segHeight = compactDark
          ? IyDetail.segDarkCompactHeight
          : IyDetail.segDarkHeight;
      segRadiusValue = compactDark
          ? IyDetail.segDarkCompactRadius
          : IyDetail.segDarkRadius;
      trackRadiusValue = compactDark
          ? IyDetail.segDarkCompactTrackRadius
          : IyDetail.segDarkTrackRadius;
      pad = IyDetail.segDarkTrackPad;
      gap = IyDetail.segDarkTrackPad;
      labelSize = compactDark
          ? IyDetail.segDarkCompactLabelSize
          : IyDetail.segDarkLabelSize;
      padX = compactDark ? IyDetail.segDarkCompactPadX : iy.spacing.s;
    } else if (camCompact) {
      segHeight = IyDetail.segCompactHeightCam;
      segRadiusValue = IyDetail.segCompactRadiusCam;
      trackRadiusValue = IyDetail.segCompactTrackRadiusCam;
      pad = IyDetail.segCompactTrackPadCam;
      gap = IyDetail.segCompactTrackGapCam;
      labelSize = IyDetail.segCompactLabelSizeCam;
      padX = IyDetail.segCompactPadXCam;
    } else if (scope) {
      segHeight = IyDetail.segScopeHeight;
      segRadiusValue = IyDetail.segScopeRadius;
      trackRadiusValue = IyDetail.segScopeTrackRadius;
      pad = IyDetail.segScopeTrackPad;
      gap = IyDetail.segScopeTrackGap;
      labelSize = IyDetail.segScopeLabelSize;
      padX = iy.spacing.s;
    } else if (underline) {
      segHeight = compactUnderline
          ? IyDetail.segUnderlineCompactHeight
          : IyDetail.segUnderlineHeight;
      segRadiusValue = 0;
      trackRadiusValue = 0;
      pad = 0;
      gap = IyDetail.segUnderlineGap;
      labelSize = compactUnderline
          ? IyDetail.segUnderlineCompactLabelSize
          : IyDetail.segUnderlineLabelSize;
      padX = IyDetail.segUnderlinePadX;
    } else {
      segHeight = comp.segmentedHeight;
      segRadiusValue = comp.segmentedRadius;
      trackRadiusValue = comp.segmentedTrackRadius;
      pad = comp.segmentedPadding;
      gap = comp.segmentedGap;
      labelSize = comp.segmentedLabelSize;
      padX = expand ? IyDetail.segmentedPadXFill : IyDetail.segmentedPadX;
    }
    if (dense) {
      labelSize = IyDetail.segDenseLabelSize;
      padX = IyDetail.segDensePadX;
    }
    // Izgarada hücre genişliği sabittir: dar yatay iç boşluk, uzun etiketin
    // kart içinde büyük metinde de iki sütunda kalmasını sağlar.
    if (columns != null) padX = math.min(padX, iy.spacing.xs);
    final trackRadius = BorderRadius.circular(trackRadiusValue);
    final segRadius = BorderRadius.circular(segRadiusValue);
    // Tuvaldaki sıkı sekmeler (32-36 dp) 48 dp'nin altındadır; dokunma hedefi
    // erişilebilirlik için en az `minTarget` olur, görünür yüzey tuval
    // boyutunda ortada kalır.
    final designHit = segHeight + 2 * pad;
    final hit = math.max(designHit, iy.spacing.minTarget);
    final baseStyle = iy.type.label.copyWith(
      fontSize: labelSize,
      fontWeight: oyun ? FontWeight.w900 : FontWeight.w700,
    );

    Widget segment(IySegment<T> seg) {
      final isSel = seg.value == selected;
      return IyPressable(
        key: seg.key,
        onPressed: onChanged == null ? null : () => onChanged!(seg.value),
        selected: isSel,
        semanticLabel: seg.label,
        minSize: hit,
        focusRadius: trackRadius,
        builder: (context, state) {
          final Color text;
          if (dark) {
            text = isSel ? c.onBackground : c.textMuted;
          } else if (camCompact) {
            // Kompakt renkler tuvalde yalnızca gece içindir (açık metin, beyaz
            // seçili dolgu); gündüzde paletin segment renkleri kullanılır.
            text = isSel
                ? comp.segmentedSelectedText
                : (palette == IyPalette.camNight && !hc
                      ? IyDetail.segCompactUnselectedCam
                      : comp.segmentedUnselectedText);
          } else if (scope) {
            text = isSel ? c.text : c.textMuted;
          } else if (underline) {
            text = isSel ? c.accent : c.textMuted;
          } else {
            text = isSel
                ? comp.segmentedSelectedText
                : comp.segmentedUnselectedText;
          }
          final style = baseStyle.copyWith(color: text);
          final BoxDecoration? deco;
          if (!isSel) {
            deco = null;
          } else if (dark) {
            deco = BoxDecoration(
              color: c.text,
              borderRadius: segRadius,
              border: selectedBorder,
            );
          } else if (camCompact) {
            deco = BoxDecoration(
              color: palette == IyPalette.camNight && !hc
                  ? IyDetail.segCompactSelectedFillCam
                  : comp.segmentedSelectedFill,
              borderRadius: segRadius,
              border: selectedBorder,
            );
          } else if (underline) {
            deco = BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: c.accent,
                  width: IyDetail.segUnderlineThickness,
                ),
              ),
            );
          } else if (oyun) {
            final face = seg.face;
            deco = BoxDecoration(
              color: face?.face ?? comp.segmentedSelectedFill,
              borderRadius: segRadius,
              border: selectedBorder,
              boxShadow: [
                BoxShadow(
                  color: face?.edge ?? comp.segmentedSelectedEdge,
                  offset: Offset(0, comp.segmentedDepth),
                ),
              ],
            );
          } else {
            deco = BoxDecoration(
              color: comp.segmentedSelectedFill,
              borderRadius: segRadius,
              border: selectedBorder,
              boxShadow: [comp.segmentedSelectedShadow],
            );
          }
          // Izgarada tek iz çizgisi iki satırı ayıramaz: her hücre kendi ince
          // alt çizgisini taşır.
          final unselectedUnderline = underline && !isSel
              ? BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: columns == null
                          ? const Color(0x00000000)
                          : c.modern!.hairline,
                      width: IyDetail.segUnderlineThickness,
                    ),
                  ),
                )
              : null;
          final label = ConstrainedBox(
            constraints: BoxConstraints(
              // Izgarada görünen yüz hücreyi doldurur: satır arası boşluk,
              // sütun arası boşluğa eşit kalır.
              minHeight: columns != null && !underline
                  ? math.max(segHeight, hit - gap)
                  : segHeight,
              minWidth: underline ? 0 : IyDetail.segmentedMinWidth,
            ),
            child: DecoratedBox(
              decoration: deco ?? unselectedUnderline ?? const BoxDecoration(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: padX,
                  vertical: underline ? 0 : iy.spacing.xxs,
                ),
                child: Center(
                  widthFactor: expand ? null : 1,
                  // Metin ölçeği büyüdükçe etiket küçültülmez, satıra sarılır.
                  child: Text(
                    seg.label,
                    style: style,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
          return Opacity(
            opacity: state.enabled ? 1 : IyDetail.disabledOpacity,
            child: Center(
              widthFactor: expand ? null : 1,
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: designHit < hit ? 0 : pad,
                ),
                child: label,
              ),
            ),
          );
        },
      );
    }

    // Etiketlerin tek satırda gereken toplam genişliği (iç boşluklar, aralıklar
    // ve kabın kenar boşluğu dahil). Metin ölçeği büyüdükçe büyür.
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    // Gerçek `Text` ortamdaki varsayılan stili miras alır; ölçüm de öyle.
    final measureStyle = DefaultTextStyle.of(context).style.merge(baseStyle);
    // Her seçeneğin tek satırdaki doğal genişliği.
    List<double> naturalWidths() => [
      for (final seg in segments)
        () {
          final painter = TextPainter(
            text: TextSpan(text: seg.label, style: measureStyle),
            textDirection: direction,
            textScaler: textScaler,
            maxLines: 1,
          )..layout();
          final width = math.max(
            math.max(
              painter.width.ceilToDouble() + 2 * padX,
              underline ? 0.0 : IyDetail.segmentedMinWidth,
            ),
            hit,
          );
          painter.dispose();
          return width;
        }(),
    ];

    // Sığıyorsa tek sıra; sığmıyorsa metin küçültülmez, seçenekler alt satıra
    // geçer (Genişleyen kipte her seçenek tam genişlikte alt alta dizilir).
    // Genişleyen kipte seçenekler önce eşit paylaşır; en geniş etiket eşit
    // payı aşıyorsa ama toplam sığıyorsa genişlikler etiketle orantılıdır.
    final inner = LayoutBuilder(
      builder: (context, constraints) {
        final widths = naturalWidths();
        final grid = columns;
        if (grid != null && constraints.hasBoundedWidth) {
          final cell =
              (constraints.maxWidth - 2 * pad - (grid - 1) * gap) / grid;
          final count = widths.fold<double>(0, math.max) <= cell ? grid : 1;
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: pad,
              vertical: math.max(0, pad - gap / 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var start = 0; start < segments.length; start += count)
                  Row(
                    children: [
                      for (var i = start; i < start + count; i++) ...[
                        if (i > start) SizedBox(width: gap),
                        Expanded(
                          child: i < segments.length
                              ? segment(segments[i])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          );
        }
        final chrome = 2 * pad + (segments.length - 1) * gap;
        final total = chrome + widths.fold<double>(0, (a, b) => a + b);
        final equal = chrome + widths.fold<double>(0, math.max) * widths.length;
        final bounded = constraints.hasBoundedWidth;
        final fits = !bounded || total <= constraints.maxWidth;
        final proportional =
            expand && bounded && fits && equal > constraints.maxWidth;
        final Widget content = fits
            ? Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  for (var i = 0; i < segments.length; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    if (expand)
                      Expanded(
                        flex: proportional ? widths[i].round() : 1,
                        child: segment(segments[i]),
                      )
                    else
                      segment(segments[i]),
                  ],
                ],
              )
            : Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [for (final seg in segments) segment(seg)],
              );
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: content,
        );
      },
    );

    final Widget track;
    if (palette.isCam) {
      track = IySurface(
        kind: IySurfaceKind.soft,
        radius: trackRadius,
        child: inner,
      );
    } else if (underline && columns != null) {
      track = inner;
    } else if (underline) {
      track = DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: iy.colors.modern!.hairline,
              width: iy.hairline,
            ),
          ),
        ),
        child: inner,
      );
    } else if (dark && !compactDark) {
      // Beyaz kart izi (tuval: 0 5px 0 #c9def0).
      track = IySurface(radius: trackRadius, child: inner);
    } else if (dark) {
      track = DecoratedBox(
        decoration: BoxDecoration(
          color: c.surfaceSoft,
          borderRadius: trackRadius,
          border: trackBorder,
        ),
        child: inner,
      );
    } else if (scope) {
      track = DecoratedBox(
        decoration: BoxDecoration(
          color: hc ? comp.segmentedTrack : IyDetail.segScopeTrack,
          borderRadius: trackRadius,
          border: trackBorder,
        ),
        child: inner,
      );
    } else {
      track = DecoratedBox(
        decoration: BoxDecoration(
          color: comp.segmentedTrack,
          borderRadius: trackRadius,
          border: trackBorder,
        ),
        child: inner,
      );
    }
    return Semantics(container: true, child: track);
  }
}
