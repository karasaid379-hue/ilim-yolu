/// Sonuç görünümünün renkleri: metin mürekkepleri dört palette de zemin
/// üstünde okunur (en az 4,5:1); madalya her simgeyle çizilir.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final palette in IyPalette.values) {
    test('${palette.name}: mürekkepler okunur', () {
      final colors = IyColors.forPalette(palette);
      final look = IyResultLook.of(palette);
      // Oyun'da bu metinler beyaz karttadır; diğerlerinde sayfa zemininde.
      final ground = palette == IyPalette.oyun ? colors.surface : colors.bgMid;
      for (final ink in [
        look.correctInk,
        look.wrongInk,
        look.lateInk,
        look.bonusInk,
      ]) {
        expect(contrastRatio(ink, ground), greaterThanOrEqualTo(4.5));
      }
    });
  }

  for (final (name, theme) in [
    ('oyun', buildIyTheme(AppTheme.oyun)),
    ('cam', buildIyTheme(AppTheme.cam)),
    ('cam gündüz', buildIyTheme(AppTheme.cam, camBrightness: Brightness.light)),
    ('modern', buildIyTheme(AppTheme.modern)),
  ]) {
    testWidgets('$name: madalya her simgeyle, kazanılmış ve kilitli çizilir', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Wrap(
            children: [
              for (final icon in IyMedalIcon.values)
                for (final earned in const [true, false])
                  IyMedal(icon: icon, size: 48, earned: earned),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
