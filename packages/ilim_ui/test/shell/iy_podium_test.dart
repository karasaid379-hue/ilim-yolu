import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';
import 'shell_samples.dart';

void main() {
  for (final palette in allPalettes) {
    final shown = IyPodium.shownIn(palette);
    group('IyPodium · ${palette.name}', () {
      testWidgets(
        shown
            ? 'sıra: ikinci, birinci, üçüncü; birinci en yüksek'
            : 'Modern\'de kürsü çizilmez ve yer kaplamaz',
        (tester) async {
          await pumpIy(
            tester,
            const Align(
              alignment: Alignment.topCenter,
              child: IyPodium(entries: sampleEntries),
            ),
            palette: palette,
          );
          if (!shown) {
            expect(tester.getSize(find.byType(IyPodium)), Size.zero);
            expect(find.byType(IyAvatar), findsNothing);
            return;
          }
          expect(find.byType(IyAvatar), findsNWidgets(3));
          final x = [
            for (final n in ['Neşeli Güvercin', 'Sabırlı Arı', 'Cesur Kartal'])
              tester.getCenter(find.text(n)).dx,
          ];
          expect(x[0], lessThan(x[1]));
          expect(x[1], lessThan(x[2]));
          // Tabanlar: 1 > 2 > 3.
          final shell = IyShellLook.forPalette(palette);
          expect(shell.podiumBase1, greaterThan(shell.podiumBase2));
          expect(shell.podiumBase2, greaterThan(shell.podiumBase3));
          final first = tester.getSize(find.byType(IyAvatar).at(1));
          final second = tester.getSize(find.byType(IyAvatar).at(0));
          // Oyun halkası content-box: çap = içerik + 2 × kenarlık (68 / 58).
          final extra = palette == IyPalette.oyun
              ? 2 * shell.podiumRingBorder
              : 0;
          expect(first.width, shell.podiumFirstRing + extra);
          expect(second.width, shell.podiumRing + extra);
        },
      );

      if (shown) {
        testWidgets('her sütun sıra, ad ve değeri tek etiketle okur', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await pumpIy(
            tester,
            const Align(
              alignment: Alignment.topCenter,
              child: IyPodium(entries: sampleEntries),
            ),
            palette: palette,
          );
          expect(
            find.bySemanticsLabel('1. sıra, Sabırlı Arı, 4.820'),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel('3. sıra, Cesur Kartal, 4.270'),
            findsOneWidget,
          );
          handle.dispose();
        });

        for (final count in [1, 2]) {
          testWidgets('$count girdi: birinci ortada ve en yüksek', (
            tester,
          ) async {
            await pumpIy(
              tester,
              Align(
                alignment: Alignment.topCenter,
                child: IyPodium(entries: sampleEntries.sublist(0, count)),
              ),
              palette: palette,
            );
            expect(tester.takeException(), isNull);
            expect(find.byType(IyAvatar), findsNWidgets(count));
            expect(
              tester.getCenter(find.byKey(iyPodiumBaseKey(1))).dx,
              closeTo(tester.getCenter(find.byType(IyPodium)).dx, 0.5),
            );
            final heights = [
              for (final rank in [1, 2, 3])
                tester.getRect(find.byKey(iyPodiumBaseKey(rank))).height,
            ];
            expect(heights[0], greaterThan(heights[1]));
            expect(heights[1], greaterThan(heights[2]));
          });
        }

        testWidgets('metin ölçeği 1.6\'da taşma yok', (tester) async {
          await pumpIy(
            tester,
            const Align(
              alignment: Alignment.topCenter,
              child: IyPodium(entries: sampleEntries),
            ),
            palette: palette,
            textScale: 1.6,
          );
          expect(tester.takeException(), isNull);
        });

        for (final scale in [1.0, 1.6, 2.0]) {
          testWidgets(
            'metin ölçeği $scale: sıra rakamları bloğun içinde, kesilmez; '
            'blok farkı korunur',
            (tester) async {
              await pumpIy(
                tester,
                const Align(
                  alignment: Alignment.topCenter,
                  child: IyPodium(entries: sampleEntries),
                ),
                palette: palette,
                textScale: scale,
              );
              expect(tester.takeException(), isNull);
              final shell = IyShellLook.forPalette(palette);
              final heights = <int, double>{};
              for (final rank in [1, 2, 3]) {
                final digit = find.text('$rank');
                final block = tester.getRect(find.byKey(iyPodiumBaseKey(rank)));
                heights[rank] = block.height;
                // Oyun'da rakam avatarın rozetinde, değer kaidededir.
                final inside = palette == IyPalette.oyun
                    ? find.text(sampleEntries[rank - 1].value)
                    : digit;
                expect(
                  tester.getRect(inside).bottom,
                  lessThanOrEqualTo(block.bottom - shell.podiumBaseInset),
                  reason: '$rank. kaidenin içeriği alt kenarın üstünde',
                );
              }
              expect(
                heights[1]! - heights[2]!,
                closeTo(shell.podiumBase1 - shell.podiumBase2, 1e-6),
              );
              expect(
                heights[2]! - heights[3]!,
                closeTo(shell.podiumBase2 - shell.podiumBase3, 1e-6),
              );
              if (scale == 1.0) {
                expect(heights[3], shell.podiumBase3);
              }
            },
          );
        }
      }
    });
  }

  goldenMatrix(
    'iy_podium',
    (context) => const IyScene(children: [IyPodium(entries: sampleEntries)]),
  );
}
