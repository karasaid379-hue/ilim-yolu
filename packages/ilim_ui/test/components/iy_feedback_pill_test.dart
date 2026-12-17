import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

Widget _pill(IyFeedbackKind kind, {int? points}) => Align(
  alignment: Alignment.topLeft,
  child: IyFeedbackPill(kind: kind, points: points),
);

void main() {
  for (final palette in allPalettes) {
    group('IyFeedbackPill · ${palette.name}', () {
      testWidgets(
        'üç tür de token yüksekliğinden kısa değildir (metin ölçeği 1.0 ve 1.6)',
        (tester) async {
          for (final scale in [1.0, 1.6]) {
            for (final kind in IyFeedbackKind.values) {
              await pumpIy(
                tester,
                _pill(kind, points: 97),
                palette: palette,
                textScale: scale,
                reduceMotion: true,
              );
              expect(
                tester.getSize(find.byType(IyFeedbackPill)).height,
                greaterThanOrEqualTo(
                  IyComponents.forPalette(palette).feedbackHeight,
                ),
                reason: '${kind.name} ×$scale',
              );
              expect(tester.takeException(), isNull);
            }
          }
        },
      );

      if (palette.isCam) {
        testWidgets('üç hap da buzlu cam: yarı saydam degrade ve üst ışık', (
          tester,
        ) async {
          for (final kind in IyFeedbackKind.values) {
            await pumpIy(
              tester,
              _pill(kind, points: 97),
              palette: palette,
              reduceMotion: true,
            );
            final pane = tester.widget<IyGlassPane>(
              find.descendant(
                of: find.byType(IyFeedbackPill),
                matching: find.byType(IyGlassPane),
              ),
            );
            expect(pane.fillTop.a, lessThan(1), reason: kind.name);
            expect(pane.fillBottom.a, lessThan(1), reason: kind.name);
            expect(pane.rim.sheen!.a, greaterThan(0), reason: kind.name);
          }
        });
      }

      testWidgets('anlam renkle değil simge ve metinle de verilir', (
        tester,
      ) async {
        await pumpIy(
          tester,
          Column(
            children: [
              _pill(IyFeedbackKind.correct, points: 97),
              _pill(IyFeedbackKind.wrong),
              _pill(IyFeedbackKind.late),
            ],
          ),
          palette: palette,
          reduceMotion: true,
        );
        Finder glyph(IyGlyph g) =>
            find.byWidgetPredicate((w) => w is IyGlyphIcon && w.glyph == g);
        expect(glyph(IyGlyph.check), findsOneWidget);
        expect(glyph(IyGlyph.close), findsOneWidget);
        // "Süre doldu" saati üç temada da vardır (aynı bilgi aynı biçimde).
        expect(glyph(IyGlyph.clock), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Text && (w.data == 'Süre doldu' || w.data == 'SÜRE DOLDU'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('canlı bölge olarak duyurulur', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          _pill(IyFeedbackKind.wrong),
          palette: palette,
          reduceMotion: true,
        );
        final data = semanticsOf(tester, find.byType(IyFeedbackPill));
        expect(data.flagsCollection.isLiveRegion, isTrue);
        expect(data.label.toLowerCase(), contains('yanl'));
        handle.dispose();
      });

      testWidgets('liveRegion: false iken canlı bölge değildir ama okunur '
          '(sonucu başka yolla duyuran ekran çift okumayı önler)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          const Align(
            alignment: Alignment.topLeft,
            child: IyFeedbackPill(
              kind: IyFeedbackKind.wrong,
              liveRegion: false,
            ),
          ),
          palette: palette,
          reduceMotion: true,
        );
        final data = semanticsOf(tester, find.byType(IyFeedbackPill));
        expect(data.flagsCollection.isLiveRegion, isFalse);
        expect(data.label.toLowerCase(), contains('yanl'));
        handle.dispose();
      });

      testWidgets('giriş hareketi tek seferlik; hareketi azaltta anlık', (
        tester,
      ) async {
        await pumpIy(
          tester,
          _pill(IyFeedbackKind.correct, points: 5),
          palette: palette,
        );
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pump(const Duration(seconds: 1));
        expect(tester.hasRunningAnimations, isFalse);
        await pumpIy(
          tester,
          _pill(IyFeedbackKind.correct, points: 5),
          palette: palette,
          reduceMotion: true,
        );
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
        final opacity = tester
            .widgetList<Opacity>(
              find.descendant(
                of: find.byType(IyFeedbackPill),
                matching: find.byType(Opacity),
              ),
            )
            .first
            .opacity;
        expect(opacity, 1);
      });
    });
  }

  testWidgets('metinler temaya göre: Oyun büyük harf, Modern "puan"', (
    tester,
  ) async {
    await pumpIy(
      tester,
      _pill(IyFeedbackKind.correct, points: 97),
      palette: IyPalette.oyun,
      reduceMotion: true,
    );
    expect(find.text('DOĞRU! +97'), findsOneWidget);
    await pumpIy(
      tester,
      _pill(IyFeedbackKind.late),
      palette: IyPalette.oyun,
      reduceMotion: true,
    );
    expect(find.text('SÜRE DOLDU'), findsOneWidget);
    await pumpIy(
      tester,
      _pill(IyFeedbackKind.correct, points: 97),
      palette: IyPalette.camNight,
      reduceMotion: true,
    );
    expect(find.text('Doğru! +97'), findsOneWidget);
    await pumpIy(
      tester,
      _pill(IyFeedbackKind.correct, points: 97),
      palette: IyPalette.modern,
      reduceMotion: true,
    );
    expect(find.text('Doğru · 97 puan'), findsOneWidget);
  });

  goldenMatrix(
    'iy_feedback_pill',
    (context) => const IyScene(
      children: [
        IyFeedbackPill(kind: IyFeedbackKind.correct, points: 97),
        IyFeedbackPill(kind: IyFeedbackKind.wrong),
        IyFeedbackPill(kind: IyFeedbackKind.late),
      ],
    ),
    size: const Size(390, 360),
  );
}
