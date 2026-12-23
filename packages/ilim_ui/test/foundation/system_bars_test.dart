import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Sistem simgeleri her paletin zemininde okunur (≥ 3:1).
void main() {
  Color icons(Brightness brightness) => brightness == Brightness.light
      ? const Color(0xFFFFFFFF)
      : const Color(0xFF000000);

  for (final palette in IyPalette.values) {
    for (final highContrast in [false, true]) {
      test('${palette.name}${highContrast ? ' yüksek kontrast' : ''}', () {
        final colors = IyColors.forPalette(palette, highContrast: highContrast);
        final style = iySystemOverlayStyle(colors);

        expect(style.statusBarColor!.a, 0);
        expect(
          contrastRatio(icons(style.statusBarIconBrightness!), colors.bgTop),
          greaterThanOrEqualTo(3),
        );
        expect(style.systemNavigationBarColor, colors.bgBottom);
        expect(
          contrastRatio(
            icons(style.systemNavigationBarIconBrightness!),
            colors.bgBottom,
          ),
          greaterThanOrEqualTo(3),
        );
      });
    }
  }
}
