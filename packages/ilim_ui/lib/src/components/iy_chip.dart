import 'package:material_ui/material_ui.dart';

import '../foundation/iy_glyph.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_depth.dart';
import 'iy_pressable.dart';
import 'iy_surface.dart';

/// Konu ve seçenek hapı. Seçiliyken dolgulu (Oyun'da onay işaretli) görünür.
///
/// Yükseklik en az 48 dp'dir; metin ölçeği büyüdükçe uzar. Seçili durum
/// yalnızca renkle değil, Oyun'da onay işaretiyle, diğerlerinde dolgu/metin
/// zıtlığıyla da bildirilir ve ekran okuyucuya `selected` olarak iletilir.
class IyChip extends StatelessWidget {
  /// Hap kurar. [onChanged] `null` ise devre dışıdır.
  const IyChip({
    required this.label,
    required this.selected,
    required this.onChanged,
    this.leading,
    this.showChevron = false,
    this.alwaysCheck = false,
    this.centered = false,
    super.key,
  });

  /// Görünen metin.
  final String label;

  /// Seçili mi.
  final bool selected;

  /// Seçim değişince; yeni değer verilir.
  final ValueChanged<bool>? onChanged;

  /// Etiketin önündeki simge (seçiliyken Oyun'da onay işareti ile değişir).
  final Widget? leading;

  /// Sonda aşağı ok gösterir (açılır filtre hapı; tuvalde Modern sıralama
  /// filtreleri: 14 dp ok, 13,5 dp etiket).
  final bool showChevron;

  /// Seçiliyken her temada onay işareti çizilir ve [leading] (ör. renk
  /// noktası) işaretin yanında kalır (avatar oluşturucunun öneri hapları).
  final bool alwaysCheck;

  /// Dışarıdan sabit genişlik verildiğinde (eşit sütunlar) içeriği ortalar.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final c = iy.colors;
    final comp = iy.components;
    final radius = BorderRadius.circular(iy.radii.chip);

    final Color textColor;
    if (palette == IyPalette.modern && selected) {
      textColor = c.onAccent;
    } else {
      textColor = c.text;
    }
    final style = iy.type.label.copyWith(
      color: textColor,
      fontSize: showChevron ? IyDetail.chipFilterLabelSize : comp.chipLabelSize,
      // Modern hap etiketi tuvalde 600 (Oyun 800'dür ve temadan gelir).
      fontWeight: palette == IyPalette.modern ? FontWeight.w600 : null,
    );

    final Widget? check = selected && palette == IyPalette.oyun
        ? IyGlyphIcon(
            IyGlyph.check,
            size: IyDetail.chipCheckSizeOyun,
            color: textColor,
            strokeWidth: IyDetail.chipCheckStrokeOyun,
          )
        : (selected &&
                  (palette == IyPalette.modern ||
                      // Cam'da seçili durum ışıma ve dolguyla anlatılır;
                      // yüksek kontrastta ışıma kapalı olduğundan onay
                      // işareti de çizilir (Oyun ve Modern'deki gibi).
                      (palette.isCam && iy.highContrast))
              ? IyGlyphIcon(
                  IyGlyph.check,
                  size: IyDetail.chipCheckSizeModern,
                  color: textColor,
                  strokeWidth: IyDetail.chipCheckStrokeModern,
                )
              : leading);
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: comp.chipHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: iy.spacing.l - 2,
          vertical: iy.spacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: centered
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            if (alwaysCheck && selected) ...[
              IyGlyphIcon(
                IyGlyph.check,
                size: IyDetail.chipCheckSizeModern,
                color: textColor,
                strokeWidth: IyDetail.chipCheckStrokeModern,
              ),
              SizedBox(width: iy.spacing.xs),
              if (leading != null) ...[
                leading!,
                SizedBox(width: iy.spacing.xs),
              ],
            ] else if (check != null) ...[
              check,
              SizedBox(width: iy.spacing.xs),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: centered ? TextAlign.center : null,
                style: style,
              ),
            ),
            if (showChevron) ...[
              SizedBox(width: iy.spacing.xs),
              IyGlyphIcon(
                IyGlyph.chevronDown,
                size: IyDetail.chipChevronSize,
                color: textColor,
              ),
            ],
          ],
        ),
      ),
    );

    return IyPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!selected),
      selected: selected,
      semanticLabel: label,
      focusRadius: radius,
      builder: (context, state) {
        final Widget body;
        switch (palette) {
          case IyPalette.oyun:
            final o = c.oyun!;
            body = IyDepth(
              decoration: BoxDecoration(
                color: selected ? o.turquoise : c.surfaceSoft,
                borderRadius: radius,
              ),
              edge: selected ? o.turquoiseShadow : o.surfaceSoftShadow,
              depth: comp.chipDepth,
              pressed: state.pressed,
              child: content,
            );
          case IyPalette.camNight:
          case IyPalette.camDay:
            body = IySurface(
              kind: selected ? IySurfaceKind.selected : IySurfaceKind.soft,
              radius: radius,
              backdrop: IyGlassBackdrop.control,
              child: content,
            );
          case IyPalette.modern:
            body = DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? c.accent : c.surface,
                borderRadius: radius,
                border: Border.all(
                  color: selected ? c.accent : c.border,
                  width: iy.hairline,
                ),
              ),
              child: content,
            );
        }
        return Opacity(opacity: state.enabled ? 1 : 0.5, child: body);
      },
    );
  }
}
