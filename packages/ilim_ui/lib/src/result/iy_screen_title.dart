import 'package:ilim_core/ilim_core.dart' show trUpper;
import 'package:material_ui/material_ui.dart';

import '../backgrounds/cam_zemin_text_scrim.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';
import '../tokens/iy_palette.dart';

/// Zemine yazılan ekran başlığı: baştaki düğme, başlık, alt satır (ayar
/// özeti) ve sondaki düğme.
///
/// Oyun'da büyük beyaz başlık (tuval "TUR BİTTİ!"), Cam'da Sora, Modern'de
/// koyu gövde başlığı; Modern'de alt satır büyük harfli üst etikettir.
class IyScreenTitle extends StatelessWidget {
  /// Başlık satırı. [prominent] kutlama boyudur (sonuç ekranı).
  const IyScreenTitle({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.prominent = false,
    super.key,
  });

  /// Başlık.
  final String title;

  /// Alt satır.
  final String? subtitle;

  /// Baştaki düğme (geri).
  final Widget? leading;

  /// Sondaki düğme (kapat).
  final Widget? trailing;

  /// Büyük başlık.
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final palette = iy.palette;
    final c = iy.colors;
    final color = c.onBackground;
    final titleStyle = switch (palette) {
      IyPalette.oyun => iy.type.display.copyWith(
        fontSize: prominent
            ? IyDetail.resultTitleSizeOyun
            : IyDetail.screenTitleSizeOyun,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: 0,
        color: color,
        shadows: IyDetail.screenTitleShadowOyun,
      ),
      IyPalette.camNight || IyPalette.camDay => iy.type.title.copyWith(
        fontSize: IyDetail.screenTitleSizeCam,
        height: 1.2,
        color: color,
      ),
      IyPalette.modern => iy.type.body.copyWith(
        fontSize: IyDetail.screenTitleSizeModern,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: 0,
        color: color,
      ),
    };
    final modern = palette == IyPalette.modern;
    final subtitleStyle = iy.type.caption.copyWith(
      fontSize: IyDetail.screenSubtitleSize,
      fontWeight: modern ? FontWeight.w800 : FontWeight.w700,
      letterSpacing: modern ? IyDetail.screenSubtitleTrackingModern : 0,
      height: 1.3,
      color: modern ? c.accentStrong : color,
    );
    final sub = subtitle;
    return Row(
      spacing: iy.spacing.m,
      children: [
        ?leading,
        Expanded(
          child: CamZeminTextScrim(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: iy.spacing.xxs,
              children: [
                Semantics(header: true, child: Text(title, style: titleStyle)),
                if (sub != null)
                  Text(
                    modern ? trUpper(sub) : sub,
                    semanticsLabel: sub.replaceAll(' · ', ', '),
                    style: subtitleStyle,
                  ),
              ],
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
