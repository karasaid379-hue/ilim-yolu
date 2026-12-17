import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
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
        IyPalette.oyun => c.onBackground,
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

    final shown = palette == IyPalette.oyun && primary ? trUpper(label) : label;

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
      switch (palette) {
        case IyPalette.oyun:
          final o = c.oyun!;
          final fill = primary ? o.green : (accent ? o.yellow : c.surface);
          final edge = primary
              ? o.greenShadow
              : (accent ? o.yellowShadow : o.surfaceShadow);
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
          opacity: state.enabled ? 1 : IyDetail.disabledOpacity,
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
