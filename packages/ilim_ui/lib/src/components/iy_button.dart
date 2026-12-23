import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_composer.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_depth.dart';
import 'iy_pressable.dart';
import 'iy_sheen.dart';
import 'iy_surface.dart';

/// Düğme türü.
enum IyButtonVariant {
  /// Ana eylem (Oyun'da yeşil 3B, Cam'da renkli cam, Modern'de dolu vurgu).
  primary,

  /// İkincil eylem (beyaz 3B, soluk cam, çizgili).
  secondary,

  /// Metin düğmesi (zemin yok).
  text,

  /// Sarı vurgulu ikincil eylem (yalnızca Oyun'da farklı: sarı 3B yüz;
  /// Cam ve Modern'de ikincil düğmeyle aynıdır).
  accent,
}

/// Düğme boyu. [medium] yalnızca Oyun'un birincil düğmesinde etkilidir
/// (tuvalde "Başla", "Sonucu gör": 56 dp, köşe 20, derinlik 6). [compact]
/// her temada ve her türde etkilidir.
enum IyButtonSize {
  /// Varsayılan (60 dp).
  large,

  /// Orta boy (56 dp).
  medium,

  /// Kısa: dokunma hedefinin alt sınırı kadar (48 dp), yatay iç boşluk
  /// dar. Turdaki dar yuvaya sığması gereken eylemler için (okuma
  /// evresinin "Hazırım"ı); metin ölçeği büyüdükçe yine uzar.
  compact,
}

/// Kapalı düğmenin soluklaştırma yerine kullanacağı opak görünüm.
@immutable
class IyButtonOffLook {
  /// Görünüm.
  const IyButtonOffLook({
    required this.fill,
    required this.ink,
    required this.edge,
    this.dashed = false,
  });

  /// Zemin.
  final Color fill;

  /// Yazı.
  final Color ink;

  /// Kenar: Oyun'da 3B alt kenar, ötekilerde çerçeve.
  final Color edge;

  /// Çerçeve kesikli mi.
  final bool dashed;
}

/// İlim Yolu düğmesi. Oyun'da 3B derinlik ve basınca kayma vardır.
///
/// Dokunma hedefi en az 48 × 48 dp'dir; metin ölçeği büyüdükçe düğme uzar.
/// Oyun'un birincil düğmesinde etiket Türkçe kurallarıyla büyük harfe çevrilir.
class IyButton extends StatelessWidget {
  /// Düğme kurar. [onPressed] `null` ise düğme devre dışıdır.
  const IyButton({
    required this.label,
    required this.onPressed,
    this.variant = IyButtonVariant.primary,
    this.size = IyButtonSize.large,
    this.leading,
    this.semanticLabel,
    this.semanticHint,
    this.expand = true,
    this.keepCase = false,
    this.labelSize,
    this.offLook,
    this.onCard = false,
    super.key,
  });

  /// Görünen metin (ARB'den gelir).
  final String label;

  /// Dokunulunca.
  final VoidCallback? onPressed;

  /// Tür.
  final IyButtonVariant variant;

  /// Boy.
  final IyButtonSize size;

  /// Etiketin önündeki simge.
  final Widget? leading;

  /// Ekran okuyucu etiketi; verilmezse [label].
  final String? semanticLabel;

  /// Ekran okuyucu ipucu (ör. devre dışıyken nedeni).
  final String? semanticHint;

  /// Genişliği doldurur.
  final bool expand;

  /// Oyun'un birincil düğmesinde etiket büyük harfe çevrilmez (avatar
  /// oluşturucunun uzun etiketli düğmeleri, onaylı taslak).
  final bool keepCase;

  /// Etiket boyu; verilmezse temanınki (dar yuvadaki düğmeler için).
  final double? labelSize;

  /// Devre dışıyken soluklaştırma yerine bu görünüm (avatar oluşturucu).
  final IyButtonOffLook? offLook;

  /// Beyaz kart üstündeki ikincil ya da metin düğmesi: Oyun'da kartın düğme
  /// rengi ve kenarı (metin düğmesinde yazı rengi); öteki temalarda
  /// değişiklik yok.
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final c = iy.colors;
    final comp = iy.components;
    final primary = variant == IyButtonVariant.primary;
    final text = variant == IyButtonVariant.text;
    final accent = variant == IyButtonVariant.accent;
    final medium =
        primary && palette == IyPalette.oyun && size == IyButtonSize.medium;

    final compact = size == IyButtonSize.compact;
    final height = compact
        ? iy.spacing.minTarget
        : medium
        ? IyDetail.buttonMediumHeight
        : (primary ? comp.buttonHeight : comp.secondaryHeight);
    final radius = medium
        ? IyDetail.buttonMediumRadius
        : (primary ? comp.buttonRadius : comp.secondaryRadius);

    final Color foreground;
    if (text) {
      foreground = switch (palette) {
        // Beyaz kart üstünde sayfa rengi (beyaz) okunmaz.
        IyPalette.oyun => onCard ? c.text : c.onBackground,
        IyPalette.camNight => IyDetail.textButtonCamNight,
        IyPalette.camDay => c.accentStrong,
        IyPalette.modern => c.accent,
      };
    } else if (palette == IyPalette.oyun && accent) {
      foreground = c.text;
    } else if (palette == IyPalette.modern && primary) {
      foreground = c.onAccent;
    } else {
      foreground = c.text;
    }

    var style = (primary ? iy.type.display : iy.type.label).copyWith(
      color: foreground,
      fontSize: medium
          ? IyDetail.buttonMediumLabelSizeOyun
          : (primary ? comp.buttonLabelSize : iy.type.body.fontSize),
      // Cam ikincil düğme tuvalde 700.
      fontWeight: palette.isCam && !primary ? FontWeight.w700 : null,
      height: 1.15,
      letterSpacing: palette.isCam && primary ? 0.3 : null,
    );
    if (primary && palette == IyPalette.modern) {
      style = iy.type.title.copyWith(
        color: foreground,
        fontSize: comp.buttonLabelSize,
        fontWeight: FontWeight.w700,
        height: 1.15,
      );
    } else if (palette == IyPalette.oyun && !primary) {
      style = style.copyWith(fontWeight: FontWeight.w900);
    }
    if (palette == IyPalette.oyun && accent) {
      style = style.copyWith(fontSize: IyDetail.textButtonLabelSizeOyun);
    }
    if (text) {
      style = iy.type.label.copyWith(
        color: foreground,
        fontSize: palette == IyPalette.oyun
            ? IyDetail.textButtonLabelSizeOyun
            : IyDetail.textButtonLabelSize,
        fontWeight: palette == IyPalette.oyun
            ? FontWeight.w900
            : FontWeight.w700,
        decoration: palette == IyPalette.oyun ? TextDecoration.underline : null,
        decorationColor: foreground,
      );
    }

    if (labelSize != null) style = style.copyWith(fontSize: labelSize);
    final off = onPressed == null ? offLook : null;
    if (off != null) style = style.copyWith(color: off.ink);
    final card = onCard ? IyComposerLook.of(iy) : null;

    final shown = palette == IyPalette.oyun && primary && !keepCase
        ? trUpper(label)
        : label;

    Widget face(IyPressState state) {
      final labelRow = Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[leading!, SizedBox(width: iy.spacing.s)],
          Flexible(
            child: Text(shown, textAlign: TextAlign.center, style: style),
          ),
        ],
      );
      final content = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: text ? iy.spacing.minTarget : height,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: text
                ? iy.spacing.m
                : (compact ? iy.spacing.l : iy.spacing.xl),
            vertical: iy.spacing.s,
          ),
          child: Center(widthFactor: expand ? null : 1, child: labelRow),
        ),
      );
      if (text) return content;

      final borderRadius = BorderRadius.circular(radius);
      if (off != null) {
        if (palette == IyPalette.oyun) {
          return IyDepth(
            decoration: BoxDecoration(
              color: off.fill,
              borderRadius: borderRadius,
            ),
            edge: off.edge,
            depth: medium
                ? IyDetail.buttonMediumDepthOyun
                : (primary
                      ? iy.shadows.depthButtonLarge
                      : iy.shadows.depthButton),
            pressed: false,
            child: content,
          );
        }
        final filled = DecoratedBox(
          decoration: BoxDecoration(
            color: off.fill,
            borderRadius: borderRadius,
            border: off.dashed ? null : Border.all(color: off.edge),
          ),
          child: content,
        );
        return off.dashed
            ? CustomPaint(
                foregroundPainter: _DashedBorder(off.edge, radius),
                child: filled,
              )
            : filled;
      }
      switch (palette) {
        case IyPalette.oyun:
          final o = c.oyun!;
          final fill = primary
              ? o.green
              : (accent ? o.yellow : card?.cardButtonFill ?? c.surface);
          final edge = primary
              ? o.greenShadow
              : (accent
                    ? o.yellowShadow
                    : card?.cardButtonEdge ?? o.surfaceShadow);
          return IyDepth(
            decoration: BoxDecoration(color: fill, borderRadius: borderRadius),
            edge: edge,
            depth: medium
                ? IyDetail.buttonMediumDepthOyun
                : (primary
                      ? iy.shadows.depthButtonLarge
                      : iy.shadows.depthButton),
            pressed: state.pressed,
            child: content,
          );
        case IyPalette.camNight:
        case IyPalette.camDay:
          return _PressScale(
            pressed: state.pressed,
            child: IySurface(
              kind: primary ? IySurfaceKind.tinted : IySurfaceKind.soft,
              radius: borderRadius,
              // Birincil düğme tuvalde `.gt` (renkli cam); ikincil düğmenin
              // kendi bulanıklığı vardır.
              backdrop: primary ? null : IyGlassBackdrop.control,
              child: primary
                  ? IySheen(radius: borderRadius, child: content)
                  : content,
            ),
          );
        case IyPalette.modern:
          return DecoratedBox(
            decoration: BoxDecoration(
              color: primary
                  ? (state.pressed ? c.accentStrong : c.accent)
                  : c.surface,
              borderRadius: borderRadius,
              border: primary && !iy.highContrast
                  ? null
                  : Border.all(color: c.border, width: iy.hairline),
            ),
            child: content,
          );
      }
    }

    return IyPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? shown,
      semanticHint: semanticHint,
      focusRadius: BorderRadius.circular(text ? IyDetail.focusRadius : radius),
      builder: (context, state) {
        final body = face(state);
        final sized = expand ? body : IntrinsicWidth(child: body);
        return Opacity(
          opacity: state.enabled || off != null ? 1 : IyDetail.disabledOpacity,
          child: sized,
        );
      },
    );
  }
}

/// Cam düğmelerinin basınca hafifçe küçülmesi (hareketi azaltta anlık).
class _PressScale extends StatelessWidget {
  const _PressScale({required this.pressed, required this.child});

  final bool pressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = IyVisualSettings.of(context).reduceMotion;
    return AnimatedScale(
      scale: pressed ? IyDetail.pressScale : 1,
      duration: reduce ? Duration.zero : IyTheme.of(context).motion.pressSlide,
      child: child,
    );
  }
}

/// Kapalı Cam düğmesinin kesikli çerçevesi.
class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color, this.radius);

  final Color color;
  final double radius;

  static const double _dash = 6;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        canvas.drawPath(metric.extractPath(at, at + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) =>
      old.color != color || old.radius != radius;
}
