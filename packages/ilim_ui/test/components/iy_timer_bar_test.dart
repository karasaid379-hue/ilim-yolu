import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

Widget _bar(double fraction, int secs, {IyAnnouncer? announce}) =>
    IyTimerBar(fraction: fraction, secondsLeft: secs, announce: announce);

/// Çubuğun kendisi (kap): yüksekliği [height] olan Container.
Finder _track(double height) => find.byWidgetPredicate(
  (w) => w is Container && w.constraints?.maxHeight == height,
);

void main() {
  const heights = {
    IyPalette.oyun: 18.0,
    IyPalette.camNight: 12.0,
    IyPalette.camDay: 12.0,
    IyPalette.modern: 8.0,
  };

  for (final palette in allPalettes) {
    group('IyTimerBar · ${palette.name}', () {
      testWidgets('çubuk yüksekliği ${heights[palette]} dp', (tester) async {
        await pumpIy(tester, _bar(0.7, 7), palette: palette);
        final h = heights[palette]!;
        expect(IyComponents.forPalette(palette).timerHeight, h);
        expect(_track(h), findsOneWidget);
        expect(tester.getSize(_track(h)).height, h);
      });

      testWidgets('%30 ve altında uyarı rengi', (tester) async {
        final comp = IyComponents.forPalette(palette);
        Color? fillOf(double f) {
          final inner = tester
              .widgetList<Container>(
                find.descendant(
                  of: find.byType(LayoutBuilder),
                  matching: find.byType(Container),
                ),
              )
              .first;
          final g =
              (inner.decoration! as BoxDecoration).gradient! as LinearGradient;
          return g.colors.first;
        }

        await pumpIy(tester, _bar(0.31, 4), palette: palette);
        expect(fillOf(0.31), comp.timerFill);
        await pumpIy(tester, _bar(0.30, 3), palette: palette);
        expect(fillOf(0.30), comp.timerLowFill);
        await pumpIy(tester, _bar(0.05, 1), palette: palette);
        expect(fillOf(0.05), comp.timerLowFill);
        expect(comp.timerFill, isNot(comp.timerLowFill));
      });

      testWidgets('genişlik kalan orana göre', (tester) async {
        await pumpIy(
          tester,
          SizedBox(width: 300, child: _bar(0.5, 5)),
          palette: palette,
        );
        final inner = find.descendant(
          of: find.byType(LayoutBuilder),
          matching: find.byType(Container),
        );
        final outer = tester.getSize(find.byType(LayoutBuilder)).width;
        expect(tester.getSize(inner.first).width, closeTo(outer * 0.5, 0.01));
      });

      testWidgets('ekran okuyucu: etiket ve değer, canlı bölge değil', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(tester, _bar(0.7, 7), palette: palette);
        final data = semanticsOf(tester, find.byType(IyTimerBar));
        expect(data.label, 'Kalan süre');
        expect(data.value, '7 saniye');
        expect(data.flagsCollection.isLiveRegion, isFalse);
        handle.dispose();
      });

      testWidgets('yalnızca 5. ve 3. saniyede duyuru yapılır', (tester) async {
        final said = <String>[];
        final secs = ValueNotifier<int>(10);
        addTearDown(secs.dispose);
        await pumpIy(
          tester,
          ValueListenableBuilder<int>(
            valueListenable: secs,
            builder: (context, s, _) => _bar(s / 10, s, announce: said.add),
          ),
          palette: palette,
        );
        for (var s = 9; s >= 0; s--) {
          secs.value = s;
          await tester.pump();
        }
        expect(said, ['5 saniye kaldı', '3 saniye kaldı']);
      });

      testWidgets('yan yazı: Oyun yalnız sayı, diğerleri "N sn"', (
        tester,
      ) async {
        await pumpIy(tester, _bar(0.7, 7), palette: palette);
        expect(
          find.text(palette == IyPalette.oyun ? '7' : '7 sn'),
          findsOneWidget,
        );
      });

      testWidgets(
        'showSeconds: false iken yan yazı yok; hedef ≥ 48 yükseklik',
        (tester) async {
          await pumpIy(
            tester,
            const IyTimerBar(fraction: 0.5, secondsLeft: 5, showSeconds: false),
            palette: palette,
          );
          expect(find.textContaining('sn'), findsNothing);
          expect(
            tester.getSize(find.byType(IyTimerBar)).height,
            greaterThanOrEqualTo(48),
          );
        },
      );
    });
  }

  goldenMatrix(
    'iy_timer_bar',
    (context) => IyScene(
      children: [_bar(1, 10), _bar(0.62, 6), _bar(0.28, 3), _bar(0.05, 1)],
    ),
    size: const Size(390, 360),
  );
}
