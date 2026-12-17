import 'package:material_ui/material_ui.dart';

import '../theme/iy_theme.dart';
import '../tokens/iy_detail.dart';

/// Yoğun yazılı ekranlarda (sonuç, inceleme) hareketli Cam zemininin üstüne
/// serilen perde: zemin görünür kalır, metin okunur. Renk paletin zemin
/// rengidir (gece koyu, gündüz açık). Oyun ve Modern'de hiçbir şey çizmez.
class IyPageVeil extends StatelessWidget {
  /// Perde.
  const IyPageVeil({super.key});

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    if (!iy.palette.isCam) return const SizedBox.shrink();
    final color = iy.colors.bgBottom;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: IyDetail.pageVeilTop),
              color.withValues(alpha: IyDetail.pageVeilBottom),
            ],
          ),
        ),
      ),
    );
  }
}
