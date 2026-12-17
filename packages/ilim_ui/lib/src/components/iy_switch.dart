import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../foundation/iy_glyph.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_glass.dart';
import '../tokens/iy_palette.dart';
import 'iy_pressable.dart';
import 'iy_surface.dart';

/// Açma/kapama anahtarı.
///
/// Yol 56 × 34 (Oyun), 54 × 32 (Cam) ya da 50 × 30 (Modern) boyutundadır;
/// dokunma alanı en az 48 dp yüksekliğe tamamlanır. Durum yalnızca renkle
/// değil, düğmenin konumuyla da anlaşılır ve `toggled` olarak duyurulur.
///
/// [locked] cihaz ayarının anahtarı kilitlediğini söyler ([onChanged] `null`
/// ile birlikte kullanılır). Normalde devre dışı gibi %50 solukta çizilir;
/// yüksek kontrastta soluk çizim 2 dp kenarı ve 3:1 oranı bozacağından tam
/// opaklıkta kalır ve düğmenin üstünde küçük bir kilit durumu bildirir.
class IySwitch extends StatelessWidget {
  /// Anahtar kurar. [onChanged] `null` ise devre dışıdır.
  const IySwitch({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.locked = false,
    super.key,
  });

  /// Cihaz ayarı yüzünden kilitli mi (yüksek kontrastta kilit simgesi).
  final bool locked;

  /// Açık mı.
  final bool value;

  /// Değişince yeni değer verilir.
  final ValueChanged<bool>? onChanged;

  /// Ekran okuyucu etiketi (ör. "Bu ayarları hatırla").
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final comp = iy.components;
    final palette = iy.palette;
    final reduce = IyVisualSettings.of(context).reduceMotion;
    final duration = reduce ? Duration.zero : iy.motion.switchSlide;
    final w = comp.switchWidth;
    final h = comp.switchHeight;
    final knob = comp.switchKnob;
    final gap = (h - knob) / 2;
    final hit = math.max(h, iy.spacing.minTarget);
    final radius = BorderRadius.circular(h / 2);

    return IyPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      toggled: value,
      semanticLabel: semanticLabel,
      focusRadius: radius,
      builder: (context, state) {
        final track = value ? comp.switchOnTrack : comp.switchOffTrack;
        final edge = value ? comp.switchOnEdge : comp.switchOffEdge;
        final Widget trackWidget;
        if (palette == IyPalette.oyun) {
          // Alt kenarda 3 dp'lik iç gölge: önce kenar rengi, üstüne yol.
          // Tuvalde iz renginde geçiş yoktur (yalnızca düğme kayar).
          trackWidget = DecoratedBox(
            decoration: BoxDecoration(color: edge, borderRadius: radius),
            child: Padding(
              padding: EdgeInsets.only(bottom: comp.segmentedDepth),
              child: DecoratedBox(
                decoration: BoxDecoration(color: track, borderRadius: radius),
              ),
            ),
          );
        } else {
          final border = palette == IyPalette.modern && !iy.highContrast
              ? null
              : Border.all(color: edge, width: iy.hairline);
          final fill = DecoratedBox(
            decoration: BoxDecoration(
              color: track,
              borderRadius: radius,
              border: border,
              boxShadow: value ? [comp.switchOnGlow] : null,
            ),
          );
          // Cam: Yüksek'te tuvaldeki yol bulanıklığı (üst düzeydeyse; bir
          // kartın içinde ikinci bulanıklık çizilmez).
          trackWidget = palette.isCam
              ? IyBackdropBlur(
                  blur: IyGlassBackdrop.switchTrack,
                  radius: radius,
                  child: fill,
                )
              : fill;
        }
        final lockedHc = locked && iy.highContrast;
        return Opacity(
          opacity: state.enabled || lockedHc ? 1 : 0.5,
          child: SizedBox(
            height: hit,
            width: math.max(w, iy.spacing.minTarget),
            child: Center(
              child: SizedBox(
                width: w,
                height: h,
                child: Stack(
                  children: [
                    Positioned.fill(child: trackWidget),
                    AnimatedPositioned(
                      duration: duration,
                      // CSS `transition: left .2s` varsayılan `ease` eğrisidir.
                      curve: Curves.ease,
                      top: gap,
                      left: value ? w - knob - gap : gap,
                      width: knob,
                      height: knob,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [comp.switchKnobColor, comp.switchKnobEnd],
                          ),
                          boxShadow: [comp.switchKnobShadow],
                        ),
                        child: lockedHc
                            ? Center(
                                child: IyGlyphIcon(
                                  IyGlyph.lock,
                                  size: knob * 0.62,
                                  color: iy.colors.text,
                                  strokeWidth: 2.6,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
