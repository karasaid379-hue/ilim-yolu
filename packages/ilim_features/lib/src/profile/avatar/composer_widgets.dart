/// Avatar oluşturucunun küçük bileşenleri: karo, şerit, ızgara satırı, bölüm
/// başlığı, bilgi kutusu ve eylem düğmeleri.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart' show SemanticsService;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Ekran okuyucuya [message]'ı duyurur; duyuru hatası ekranı etkilemez.
void announce(BuildContext context, String message) {
  unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    ).catchError((Object error) {
      debugPrint('Duyuru gönderilemedi (${error.runtimeType})');
    }),
  );
}

/// Metin ölçeği büyük mü (yapışkan başlık kapanır, sütunlar azalır).
bool isBigText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) >
    10 * IyComposerSizes.bigTextThreshold;

/// Bundan dar ekranda önizlemenin yanına eylem sığmaz: başlık büyük metindeki
/// gibi üst üste dizilir ve yapışmaz.
bool isNarrow(BuildContext context) =>
    MediaQuery.sizeOf(context).width < IyComposerSizes.narrowWidth;

/// [text]'in [width] genişliğinde, bulunulan metin ölçeğiyle yüksekliği.
double measureText(
  BuildContext context,
  String text,
  TextStyle style,
  double width,
) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    textAlign: TextAlign.center,
  )..layout(maxWidth: width);
  final height = painter.height;
  painter.dispose();
  return height.ceilToDouble();
}

/// Ekran ve bölüm başlığının stili: Modern'de serif (display), ötekilerde
/// [fallback].
TextStyle composerHeadingStyle(
  IyTheme iy,
  TextStyle fallback, {
  required double size,
  required Color color,
}) => iy.palette == IyPalette.modern
    ? iy.type.display.copyWith(
        color: color,
        fontSize: size,
        letterSpacing: IyComposerSizes.serifTracking,
        height: IyComposerSizes.serifHeight,
      )
    : fallback.copyWith(color: color, fontSize: size);

/// Karo adının stili.
TextStyle tileLabelStyle(IyTheme iy, {required bool selected}) =>
    iy.type.caption.copyWith(
      color: iy.colors.text,
      fontSize: IyComposerSizes.labelSize,
      height: IyComposerSizes.labelHeight,
      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
    );

/// Uyumsuzluk nedeninin stili.
TextStyle tileWhyStyle(IyTheme iy) => iy.type.caption.copyWith(
  color: IyComposerLook.of(iy).why,
  fontSize: IyComposerSizes.whySize,
  height: IyComposerSizes.labelHeight,
  fontWeight: FontWeight.w800,
);

/// Bir seçenek karosunun verisi.
@immutable
class ComposerOption {
  /// Seçenek.
  const ComposerOption({
    required this.id,
    required this.name,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
    required this.art,
    this.why,
  });

  /// Parça kimliği.
  final String id;

  /// Karonun altındaki ad; `null` ise ad yazılmaz (ten karoları).
  final String? name;

  /// Ekran okuyucu etiketi (seçilemiyorsa nedeni de içerir).
  final String semanticLabel;

  /// Seçili mi.
  final bool selected;

  /// Seçilemiyorsa nedeni.
  final String? why;

  /// Dokununca.
  final VoidCallback onTap;

  /// Karonun resmi (karoyu doldurur).
  final Widget art;
}

/// Seçilemeyen karonun soluk, grileştirilmiş resmi.
const ColorFilter _greyed = ColorFilter.matrix(<double>[
  0.449, 0.501, 0.050, 0, 0, //
  0.149, 0.801, 0.050, 0, 0, //
  0.149, 0.501, 0.350, 0, 0, //
  0, 0, 0, 1, 0, //
]);

/// Seçenek karosu: tek düğme olarak okunur (ad, seçili, neden seçilemez).
class ComposerTile extends StatelessWidget {
  /// Karo.
  const ComposerTile({
    required this.option,
    required this.size,
    required this.radius,
    super.key,
  });

  /// Seçenek.
  final ComposerOption option;

  /// Resmin kenarı.
  final double size;

  /// Köşe.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final look = IyComposerLook.of(iy);
    final selected = option.selected;
    final disabled = option.why != null;
    final border = selected ? look.selectedBorderWidth : look.tileBorderWidth;
    final corner = BorderRadius.circular(radius);
    var art = option.art;
    if (disabled) {
      art = Opacity(
        opacity: IyComposerSizes.disabledTileOpacity,
        child: ColorFiltered(colorFilter: _greyed, child: art),
      );
    }
    final name = option.name;
    final why = option.why;

    return IyPressable(
      onPressed: disabled ? null : option.onTap,
      selected: selected,
      semanticLabel: option.semanticLabel,
      focusRadius: corner,
      builder: (context, state) => SizedBox(
        width: size,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: size,
              child: Stack(
                clipBehavior: Clip.none,
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: look.tileFill,
                      borderRadius: corner,
                      boxShadow: selected
                          ? look.selectedShadow
                          : look.tileShadow,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(border),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        math.max(0, radius - border),
                      ),
                      child: RepaintBoundary(child: art),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: corner,
                      border: Border.all(
                        color: selected ? look.selectedBorder : look.tileBorder,
                        width: border,
                      ),
                    ),
                  ),
                  if (selected || disabled)
                    Positioned(
                      top: IyComposerSizes.badgeOffset,
                      right: IyComposerSizes.badgeOffset,
                      width: IyComposerSizes.badge,
                      height: IyComposerSizes.badge,
                      child: _Badge(ban: disabled),
                    ),
                ],
              ),
            ),
            if (name != null) ...[
              const SizedBox(height: IyComposerSizes.labelGap),
              _UnbrokenText(
                name,
                width: size,
                style: tileLabelStyle(iy, selected: selected),
              ),
            ],
            if (why != null) ...[
              SizedBox(height: iy.spacing.xxs),
              _UnbrokenText(why, width: size, style: tileWhyStyle(iy)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Karonun altındaki metin: en uzun sözcük karoya sığmıyorsa sözcük ortadan
/// bölünmez, metin bütünüyle küçülür.
class _UnbrokenText extends StatelessWidget {
  const _UnbrokenText(this.text, {required this.width, required this.style});

  final String text;
  final double width;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final longest = painter.minIntrinsicWidth.ceilToDouble() + 1;
    painter.dispose();
    final label = Text(text, textAlign: TextAlign.center, style: style);
    if (longest <= width) return label;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(width: longest, child: label),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.ban});

  final bool ban;

  @override
  Widget build(BuildContext context) {
    final look = IyComposerLook.of(IyTheme.of(context));
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ban ? look.banFill : look.badgeFill,
        border: Border.all(
          color: ban ? look.banBorder : look.badgeBorder,
          width: 2,
        ),
      ),
      child: Center(
        child: IyGlyphIcon(
          ban ? IyGlyph.ban : IyGlyph.check,
          size: IyComposerSizes.badgeGlyph,
          color: ban ? look.banGlyph : look.badgeGlyph,
          strokeWidth: 3,
        ),
      ),
    );
  }
}

/// Yatay, tembel seçenek şeridi. Açılışta seçili karo görünür.
class ComposerStrip extends StatefulWidget {
  /// Şerit.
  const ComposerStrip({
    required this.options,
    required this.pad,
    required this.radius,
    super.key,
  });

  /// Seçenekler.
  final List<ComposerOption> options;

  /// Yatay iç boşluk.
  final double pad;

  /// Karo köşesi.
  final double radius;

  @override
  State<ComposerStrip> createState() => _ComposerStripState();
}

class _ComposerStripState extends State<ComposerStrip> {
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final width = isBigText(context)
        ? IyComposerSizes.stripTileBig
        : IyComposerSizes.stripTileBase +
              IyComposerSizes.stripTilePerScale * scale;

    // Şeridin yüksekliği en uzun ada ve nedene göre ölçülür: büyük metinde
    // hiçbir ad kırpılmaz.
    var nameHeight = 0.0;
    var whyHeight = 0.0;
    for (final option in widget.options) {
      final name = option.name;
      if (name != null) {
        nameHeight = math.max(
          nameHeight,
          measureText(context, name, tileLabelStyle(iy, selected: true), width),
        );
      }
      final why = option.why;
      if (why != null) {
        whyHeight = math.max(
          whyHeight,
          measureText(context, why, tileWhyStyle(iy), width),
        );
      }
    }
    final height =
        IyComposerSizes.stripTopPad +
        width +
        (nameHeight == 0 ? 0 : IyComposerSizes.labelGap + nameHeight) +
        (whyHeight == 0 ? 0 : iy.spacing.xxs + whyHeight) +
        IyComposerSizes.stripBottomPad;

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _controller ??= ScrollController(
            initialScrollOffset: _initialOffset(width, constraints.maxWidth),
          );
          return ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(
              widget.pad,
              IyComposerSizes.stripTopPad,
              widget.pad,
              IyComposerSizes.stripBottomPad,
            ),
            itemCount: widget.options.length,
            itemBuilder: (context, index) {
              final option = widget.options[index];
              return Padding(
                padding: EdgeInsets.only(
                  right: index == widget.options.length - 1
                      ? 0
                      : IyComposerSizes.stripGap,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  widthFactor: 1,
                  child: ComposerTile(
                    key: ValueKey(option.id),
                    option: option,
                    size: width,
                    radius: widget.radius,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Seçili karo, solunda bir karo görünecek biçimde.
  double _initialOffset(double width, double viewport) {
    final index = widget.options.indexWhere((o) => o.selected);
    if (index < 1) return 0;
    final step = width + IyComposerSizes.stripGap;
    final content =
        widget.options.length * step -
        IyComposerSizes.stripGap +
        2 * widget.pad;
    final max = math.max(0, content - viewport).toDouble();
    return math.min(max, (index - 1) * step);
  }
}

/// Açık ızgaranın (ya da ten sırasının) bir satırı.
class ComposerGridRow extends StatelessWidget {
  /// Satır.
  const ComposerGridRow({
    required this.options,
    required this.columns,
    required this.gap,
    required this.pad,
    required this.radius,
    super.key,
  });

  /// Satırdaki seçenekler (en çok [columns]).
  final List<ComposerOption> options;

  /// Sütun sayısı.
  final int columns;

  /// Sütun aralığı.
  final double gap;

  /// Yatay iç boşluk.
  final double pad;

  /// Karo köşesi.
  final double radius;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      pad,
      IyComposerSizes.stripTopPad,
      pad,
      IyComposerSizes.stripBottomPad,
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final size = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            for (var i = 0; i < columns; i++)
              SizedBox(
                width: size,
                child: i < options.length
                    ? ComposerTile(
                        key: ValueKey(options[i].id),
                        option: options[i],
                        size: size,
                        radius: radius,
                      )
                    : null,
              ),
          ],
        );
      },
    ),
  );
}

/// Alt çizgili metin bağlantısı ("Tümünü göster (15)"); en az 48 dp.
class ComposerLink extends StatelessWidget {
  /// Bağlantı.
  const ComposerLink({
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    super.key,
  });

  /// Metin.
  final String label;

  /// Dokununca.
  final VoidCallback onPressed;

  /// Ekran okuyucu etiketi.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final color = IyComposerLook.of(iy).link;
    return IyPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? label,
      builder: (context, state) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: iy.type.label.copyWith(
              color: color,
              fontSize: IyComposerSizes.valueSize,
              fontWeight: FontWeight.w800,
              decoration: TextDecoration.underline,
              decorationColor: color,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bölüm başlığı: ad, seçili değer ve (varsa) sağda bağlantı.
class ComposerSectionHeader extends StatelessWidget {
  /// Başlık.
  const ComposerSectionHeader({
    required this.title,
    required this.pad,
    this.value,
    this.valueSemantics,
    this.trailing,
    super.key,
  });

  /// Bölüm adı.
  final String title;

  /// Seçili parçanın adı ya da sayaç.
  final String? value;

  /// [value]'nun ekran okuyucu biçimi.
  final String? valueSemantics;

  /// Sağdaki bağlantı.
  final Widget? trailing;

  /// Yatay iç boşluk.
  final double pad;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final look = IyComposerLook.of(iy);
    final modern = iy.palette == IyPalette.modern;
    final value = this.value;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pad),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: iy.spacing.s,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: iy.spacing.s,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: composerHeadingStyle(
                        iy,
                        iy.type.display,
                        color: iy.colors.text,
                        size: modern
                            ? IyComposerSizes.sectionTitleSizeModern
                            : IyComposerSizes.sectionTitleSize,
                      ),
                    ),
                  ),
                  if (value != null)
                    Text(
                      value,
                      semanticsLabel: valueSemantics,
                      style: iy.type.label.copyWith(
                        color: look.muted,
                        fontSize: IyComposerSizes.valueSize,
                      ),
                    ),
                ],
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Simgeli kısa not ("Bu seçimler cihazında kalır.").
class ComposerNote extends StatelessWidget {
  /// Not.
  const ComposerNote({
    required this.text,
    required this.color,
    this.glyph,
    this.center = false,
    super.key,
  });

  /// Metin.
  final String text;

  /// Renk.
  final Color color;

  /// Baştaki simge.
  final IyGlyph? glyph;

  /// Ortalı mı.
  final bool center;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final glyph = this.glyph;
    return Row(
      mainAxisAlignment: center
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      spacing: iy.spacing.xs,
      children: [
        if (glyph != null) IyGlyphIcon(glyph, size: 15, color: color),
        Flexible(
          child: Text(
            text,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: iy.type.caption.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Bilgi ya da uyarı kutusu; belirdiğinde ekran okuyucu duyurur.
class ComposerBox extends StatelessWidget {
  /// Kutu.
  const ComposerBox({
    required this.glyph,
    required this.body,
    this.title,
    this.actions = const [],
    this.warning = false,
    this.announced = false,
    super.key,
  });

  /// Simge.
  final IyGlyph glyph;

  /// Başlık.
  final String? title;

  /// Metin.
  final String body;

  /// Düğmeler.
  final List<Widget> actions;

  /// Uyarı rengi.
  final bool warning;

  /// Ekran duyurusunu kendisi yapıyorsa canlı bölge değildir (çift okunmaz).
  final bool announced;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final look = IyComposerLook.of(iy);
    final c = iy.colors;
    final title = this.title;
    final radius = BorderRadius.circular(look.smallTileRadius);
    return Semantics(
      container: true,
      liveRegion: !announced,
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: warning ? look.warnFill : look.boxFill,
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: warning ? look.warnEdge : look.infoEdge,
                  width: 4,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(iy.spacing.m),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: iy.spacing.s,
                children: [
                  IyGlyphIcon(
                    glyph,
                    size: 20,
                    color: warning ? look.warnIcon : look.infoIcon,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: iy.spacing.xs,
                      children: [
                        if (title != null)
                          Text(
                            title,
                            style: iy.type.label.copyWith(
                              color: c.text,
                              fontSize: IyComposerSizes.valueSize,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        Text(
                          body,
                          style: iy.type.caption.copyWith(color: c.text),
                        ),
                        if (actions.isNotEmpty)
                          Wrap(
                            spacing: iy.spacing.s,
                            runSpacing: iy.spacing.s,
                            children: actions,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Önizlemenin yanındaki (ya da yapışkan başlıktaki) eylem.
class ComposerAction extends StatelessWidget {
  /// Eylem.
  const ComposerAction({
    required this.glyph,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    this.stacked = false,
    super.key,
  });

  /// Simge.
  final IyGlyph glyph;

  /// Metin.
  final String label;

  /// Dokununca; `null` ise kapalı.
  final VoidCallback? onPressed;

  /// Ekran okuyucu etiketi.
  final String? semanticLabel;

  /// Simge üstte, metin altta (yapışkan başlık).
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final look = IyComposerLook.of(iy);
    final c = iy.colors;
    final modern = iy.palette == IyPalette.modern;
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(look.smallTileRadius);
    final oyun = iy.palette == IyPalette.oyun;
    // Yapışkan başlık sayfa zemininde durur. Kapalı hâl soluklaştırılmaz:
    // kendi opak rengini alır.
    final onSky = stacked && oyun;
    final ink = !enabled
        ? look.actionOffText
        : (onSky ? c.onBackground : c.text);
    final icon = IyGlyphIcon(
      glyph,
      size: stacked ? 20 : 18,
      color: !enabled
          ? look.actionOffText
          : (onSky ? c.onBackground : look.actionIcon),
    );
    final text = Text(
      label,
      textAlign: stacked ? TextAlign.center : TextAlign.start,
      style: iy.type.label.copyWith(
        color: ink,
        fontSize: stacked
            ? IyComposerSizes.labelSize
            : IyComposerSizes.valueSize,
        fontWeight: FontWeight.w800,
        height: IyComposerSizes.labelHeight,
      ),
    );

    return IyPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? label,
      focusRadius: radius,
      builder: (context, state) {
        final content = ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: iy.spacing.minTarget,
            minWidth: iy.spacing.minTarget,
          ),
          child: stacked
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  spacing: iy.spacing.xxs,
                  // Dar yuvada sözcük ortadan bölünmez, küçülür.
                  children: [
                    icon,
                    FittedBox(fit: BoxFit.scaleDown, child: text),
                  ],
                )
              : Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: iy.spacing.m,
                    vertical: iy.spacing.s,
                  ),
                  child: Row(
                    spacing: iy.spacing.s,
                    children: [
                      icon,
                      Flexible(child: text),
                    ],
                  ),
                ),
        );
        final Widget body;
        if (stacked) {
          // Oyun'da mavi başlıkta kapalı eylem açık zeminle ayrılır.
          body = enabled || !oyun
              ? content
              : DecoratedBox(
                  decoration: BoxDecoration(
                    color: look.actionOffFill,
                    borderRadius: radius,
                  ),
                  child: content,
                );
        } else if (modern) {
          body = DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: look.divider)),
            ),
            child: content,
          );
        } else if (enabled) {
          body = IySurface(
            radius: radius,
            depth: iy.palette == IyPalette.oyun ? iy.shadows.depthButton : null,
            child: content,
          );
        } else {
          body = DecoratedBox(
            decoration: BoxDecoration(
              color: look.actionOffFill,
              borderRadius: radius,
              border: iy.palette.isCam ? Border.all(color: c.border) : null,
            ),
            child: content,
          );
        }
        return body;
      },
    );
  }
}

/// [spec]'in [crop] bölgesini gösteren karo resmi.
class ComposerPartArt extends StatelessWidget {
  /// Resim.
  const ComposerPartArt({
    required this.spec,
    this.crop,
    this.outfitOnly = false,
    super.key,
  });

  /// Çizilecek avatar.
  final AvatarSpec spec;

  /// Yakın kırpma (280 uzayında).
  final Rect? crop;

  /// Yalnız zemin ve kıyafet.
  final bool outfitOnly;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: IyComposedAvatar(spec: spec, viewBox: crop, outfitOnly: outfitOnly),
  );
}
