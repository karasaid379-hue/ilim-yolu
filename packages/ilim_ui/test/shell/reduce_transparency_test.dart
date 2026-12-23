import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/scene.dart';
import 'shell_samples.dart';

Iterable<BoxDecoration> _decorations(WidgetTester tester, Finder within) sync* {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: within, matching: find.byType(DecoratedBox)),
  )) {
    final d = box.decoration;
    if (d is BoxDecoration) yield d;
  }
}

List<Color> _fills(BoxDecoration d) => [
  if (d.color != null) d.color!,
  if (d.gradient != null) ...d.gradient!.colors,
];

void main() {
  const camPalettes = [IyPalette.camNight, IyPalette.camDay];

  group('Şeffaflığı azalt · kürsü', () {
    for (final palette in camPalettes) {
      for (final reduce in [false, true]) {
        testWidgets('${palette.name} reduceTransparency=$reduce', (
          tester,
        ) async {
          await pumpIy(
            tester,
            const Align(
              alignment: Alignment.topCenter,
              child: IyPodium(entries: sampleEntries),
            ),
            palette: palette,
            reduceTransparency: reduce,
          );
          // Tabanlar: gradyanlı ve kenarlıklı kutular.
          final bases = _decorations(
            tester,
            find.byType(IyPodium),
          ).where((d) => d.gradient != null && d.border != null).toList();
          expect(bases, hasLength(3));
          for (final d in bases) {
            final border = (d.border! as Border).top.color;
            final colors = [..._fills(d), border];
            for (final color in colors) {
              if (reduce) {
                expect(color.a, 1.0, reason: 'opak olmalı');
              } else if (identical(color, border) &&
                  palette == IyPalette.camDay) {
                // A6: Cam gündüz kürsü kenarı opak koyu madalya kenarıdır
                // (açık blok zeminden ≥ 3:1 ayrışsın); dolgu yarı saydam kalır.
                expect(color.a, 1.0, reason: 'koyu kenar opak');
              } else {
                expect(color.a, lessThan(1.0), reason: 'yarı saydam kalmalı');
              }
            }
          }
        });
      }
    }

    testWidgets('Oyun etkilenmez (zaten opak)', (tester) async {
      await pumpIy(
        tester,
        const Align(
          alignment: Alignment.topCenter,
          child: IyPodium(entries: sampleEntries),
        ),
        palette: IyPalette.oyun,
        reduceTransparency: true,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(IyAvatar), findsNWidgets(3));
    });
  });

  group('Şeffaflığı azalt · alt sayfa', () {
    for (final palette in IyPalette.values) {
      for (final reduce in [false, true]) {
        testWidgets('${palette.name} reduceTransparency=$reduce', (
          tester,
        ) async {
          await pumpIy(
            tester,
            Padding(
              padding: const EdgeInsets.only(top: 100),
              child: IyAssistantSheet(
                onClose: () {},
                onSubmit: (_) {},
                source: IyAssistantSource.onDevice,
                examples: const [],
                child: const SizedBox(height: 40),
              ),
            ),
            palette: palette,
            reduceTransparency: reduce,
          );
          final shell = IyShellLook.forPalette(palette);
          final sheets = _decorations(tester, find.byType(IyAssistantSheet))
              .where(
                (d) =>
                    d.borderRadius ==
                    BorderRadius.vertical(
                      top: Radius.circular(shell.sheetRadius),
                    ),
              )
              .where((d) => d.gradient != null || d.color != null)
              .toList();
          expect(sheets, hasLength(1));
          final fills = _fills(sheets.single);
          // Cam alt sayfası tuvaldeki gibi her zaman opaktır: arkadaki
          // sayfa görünmez (ayar açıkken de kapalıyken de).
          if (palette.isCam) {
            for (final color in fills) {
              expect(color.a, 1.0, reason: 'cam alt sayfası opak');
            }
            final border = sheets.single.border;
            if (border != null) {
              expect((border as Border).top.color.a, 1.0);
            }
          } else {
            // Oyun ve Modern: ayar sonucu değiştirmez.
            expect(fills, [
              if (shell.sheetFill == shell.sheetFillEnd)
                shell.sheetFill
              else ...[
                shell.sheetFill,
                shell.sheetFillEnd,
              ],
            ]);
          }
        });
      }
    }
  });
}
