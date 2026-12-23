import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';
import 'iy_depth.dart';
import 'iy_pressable.dart';
import 'iy_surface.dart';

/// Sayı ayarlayıcı: eksilt, değer, artır (soru sayısı gibi).
///
/// Düğmeler 48 × 48 dp'dir. Sınırda ilgili düğme devre dışı kalır. Değer,
/// [min] ile [max] arasında [step] kadar değişir.
class IyStepper extends StatelessWidget {
  /// Ayarlayıcı kurar.
  const IyStepper({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.decreaseLabel,
    this.increaseLabel,
    super.key,
  }) : assert(min <= max, 'min, max değerinden büyük olamaz');

  /// Geçerli değer.
  final int value;

  /// Değişince yeni değer verilir.
  final ValueChanged<int>? onChanged;

  /// En küçük ve en büyük değer.
  final int min, max;

  /// Her dokunuşta değişim.
  final int step;

  /// Eksilt düğmesinin ekran okuyucu etiketi (ör. "Soru sayısını azalt");
  /// verilmezse genel "Azalt".
  final String? decreaseLabel;

  /// Artır düğmesinin etiketi; verilmezse genel "Artır".
  final String? increaseLabel;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final comp = iy.components;
    final palette = iy.palette;
    final canDec = onChanged != null && value - step >= min;
    final canInc = onChanged != null && value + step <= max;

    Widget button({
      required String glyphChar,
      required String label,
      required bool enabled,
      required int next,
    }) {
      final size = comp.stepperButton;
      final radius = BorderRadius.circular(
        palette == IyPalette.modern ? iy.radii.field : size,
      );
      return IyPressable(
        onPressed: enabled ? () => onChanged!(next.clamp(min, max)) : null,
        semanticLabel: label,
        minSize: size,
        focusRadius: radius,
        builder: (context, state) {
          // Tuvalde düğme glifleri metin karakteridir ("−", "+").
          final glyph = Text(
            glyphChar,
            style: iy.type.body.copyWith(
              fontSize: switch (palette) {
                IyPalette.oyun => IyDetail.stepperGlyphSizeOyun,
                IyPalette.modern => IyDetail.stepperGlyphSizeModern,
                _ => IyDetail.stepperGlyphSizeCam,
              },
              fontWeight: palette == IyPalette.oyun
                  ? FontWeight.w900
                  : FontWeight.w400,
              height: 1,
              // Beyaz glif tuvalde yalnızca gece camındadır.
              color: palette == IyPalette.camNight
                  ? IyDetail.stepperGlyphCam
                  : iy.colors.text,
            ),
          );
          final face = SizedBox(
            width: size,
            height: size,
            child: Center(child: glyph),
          );
          final Widget body;
          switch (palette) {
            case IyPalette.oyun:
              final o = iy.colors.oyun!;
              body = IyDepth(
                decoration: BoxDecoration(
                  color: o.yellow,
                  shape: BoxShape.circle,
                ),
                edge: o.yellowShadow,
                depth: comp.chipDepth,
                pressed: state.pressed,
                child: face,
              );
            case IyPalette.camNight:
            case IyPalette.camDay:
              body = IySurface(
                kind: IySurfaceKind.soft,
                radius: radius,
                child: face,
              );
            case IyPalette.modern:
              body = face;
          }
          return Opacity(opacity: state.enabled ? 1 : 0.4, child: body);
        },
      );
    }

    final valueText = ConstrainedBox(
      constraints: BoxConstraints(minWidth: comp.stepperValueWidth),
      child: Text(
        '$value',
        textAlign: TextAlign.center,
        softWrap: false,
        style: (palette == IyPalette.modern ? iy.type.title : iy.type.display)
            .copyWith(
              fontSize: comp.stepperValueSize,
              color: iy.colors.text,
              height: 1.1,
              letterSpacing: 0,
              fontWeight: palette == IyPalette.modern ? FontWeight.w800 : null,
            ),
      ),
    );

    // Tuvalde düğme ile değer arası: Oyun 8, Cam 6.
    final gap = palette == IyPalette.oyun
        ? iy.spacing.s
        : IyDetail.stepperGapCam;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(
          glyphChar: '\u2212',
          label: decreaseLabel ?? l10n.stepperDecrease,
          enabled: canDec,
          next: value - step,
        ),
        if (palette == IyPalette.oyun || palette.isCam) SizedBox(width: gap),
        Semantics(value: '$value', child: valueText),
        if (palette == IyPalette.oyun || palette.isCam) SizedBox(width: gap),
        button(
          glyphChar: '+',
          label: increaseLabel ?? l10n.stepperIncrease,
          enabled: canInc,
          next: value + step,
        ),
      ],
    );
    if (palette != IyPalette.modern) return row;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: iy.colors.border, width: iy.hairline),
        borderRadius: BorderRadius.circular(comp.segmentedTrackRadius),
      ),
      child: row,
    );
  }
}
