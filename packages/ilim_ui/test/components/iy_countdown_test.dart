import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

void main() {
  test('adım süresi tokendan 1000 ms', () {
    expect(const IyMotion().countdownStep, const Duration(milliseconds: 1000));
  });

  for (final palette in allPalettes) {
    group('IyCountdown · ${palette.name}', () {
      testWidgets('3, 2, 1 her 1000 ms; sonda onFinished bir kez', (
        tester,
      ) async {
        var finished = 0;
        await pumpIy(
          tester,
          Center(
            child: IyCountdown(
              subtitle: 'Karışık · Orta · 10 soru',
              onFinished: () => finished++,
            ),
          ),
          palette: palette,
          reduceMotion: true,
        );
        expect(find.text('3'), findsOneWidget);
        // Oyun'da metin büyük harfle ve ünlemle çizilir (tuval).
        expect(
          find.text(palette == IyPalette.oyun ? 'HAZIR OL!' : 'Hazır ol'),
          findsOneWidget,
        );
        await tester.pump(const Duration(milliseconds: 999));
        expect(find.text('3'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1));
        expect(find.text('2'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1000));
        expect(find.text('1'), findsOneWidget);
        expect(finished, 0);
        await tester.pump(const Duration(milliseconds: 1000));
        expect(finished, 1);
        await tester.pump(const Duration(seconds: 5));
        expect(finished, 1);
      });

      testWidgets('her adım canlı bölgede duyurulur', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          const Center(child: IyCountdown()),
          palette: palette,
          reduceMotion: true,
        );
        var data = semanticsOf(tester, find.byType(IyCountdown));
        expect(data.flagsCollection.isLiveRegion, isTrue);
        final ready = palette == IyPalette.oyun ? 'Hazır ol!' : 'Hazır ol';
        expect(data.label, '3, $ready');
        await tester.pump(const Duration(seconds: 1));
        data = semanticsOf(tester, find.byType(IyCountdown));
        expect(data.label, '2, $ready');
        handle.dispose();
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets(
        'hareketi azaltta halka/yıldız animasyonu yok, sayı yine akar',
        (tester) async {
          await pumpIy(
            tester,
            const Center(child: IyCountdown()),
            palette: palette,
            reduceMotion: true,
          );
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.hasRunningAnimations, isFalse);
          await tester.pump(const Duration(milliseconds: 600));
          expect(find.text('2'), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
        },
      );

      testWidgets('hareket açıkken halka adım boyunca boşalır', (tester) async {
        await pumpIy(
          tester,
          const Center(child: IyCountdown()),
          palette: palette,
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('running: false iken sayaç ilerlemez', (tester) async {
        await pumpIy(
          tester,
          const Center(child: IyCountdown(running: false)),
          palette: palette,
          reduceMotion: true,
        );
        await tester.pump(const Duration(seconds: 5));
        expect(find.text('3'), findsOneWidget);
      });

      testWidgets(
        'running: false iken (hareket açık) ilk sayı halkanın içinde görünür',
        (tester) async {
          await pumpIy(
            tester,
            const Center(child: IyCountdown(running: false)),
            palette: palette,
          );
          await tester.pump(const Duration(milliseconds: 500));
          final number = find.text('3');
          expect(number, findsOneWidget);
          final opacity = tester.widget<Opacity>(
            find.ancestor(of: number, matching: find.byType(Opacity)).first,
          );
          expect(opacity.opacity, 1);
          expect(tester.getSize(number).height, greaterThan(0));
          final scale = tester
              .widget<Transform>(
                find
                    .ancestor(of: number, matching: find.byType(Transform))
                    .first,
              )
              .transform
              .getMaxScaleOnAxis();
          expect(scale, closeTo(1, 1e-9));
          await tester.pumpWidget(const SizedBox());
        },
      );

      for (final reduce in [true, false]) {
        testWidgets(
          'running true→false→true: kalan adımdan sürer, onFinished çağrılır '
          '(hareketi azalt: $reduce)',
          (tester) async {
            final running = ValueNotifier<bool>(true);
            addTearDown(running.dispose);
            var finished = 0;
            await pumpIy(
              tester,
              Center(
                child: ValueListenableBuilder<bool>(
                  valueListenable: running,
                  builder: (context, value, _) =>
                      IyCountdown(running: value, onFinished: () => finished++),
                ),
              ),
              palette: palette,
              reduceMotion: reduce,
            );
            await tester.pump(); // halka denetleyicisinin ilk karesi
            // 3. adımın 400 ms'i geçer, sonra duraklar.
            await tester.pump(const Duration(milliseconds: 400));
            running.value = false;
            await tester.pump();
            await tester.pump(const Duration(seconds: 10));
            expect(find.text('3'), findsOneWidget);
            expect(finished, 0);

            running.value = true;
            await tester.pump();
            if (!reduce) {
              // Kalan 600 ms: 590 ms sonra hâlâ 3.
              await tester.pump(const Duration(milliseconds: 590));
              expect(find.text('3'), findsOneWidget);
              await tester.pump(const Duration(milliseconds: 10));
              expect(find.text('2'), findsOneWidget);
            } else {
              // Hareketi azalt: geçen süre Stopwatch ile (gerçek saat) ölçülür;
              // sahte zamanda 0 geçmiş sayılır, adım en geç tam süre sonunda biter.
              await tester.pump(const Duration(milliseconds: 1000));
              expect(find.text('2'), findsOneWidget);
            }
            await tester.pump(const Duration(milliseconds: 1000));
            expect(find.text('1'), findsOneWidget);
            expect(finished, 0);
            await tester.pump(const Duration(milliseconds: 1000));
            expect(finished, 1);
            await tester.pump(const Duration(seconds: 5));
            expect(finished, 1);
          },
        );
      }

      testWidgets(
        palette.isCam
            ? '"Hazır ol" Cam zemin okunurluk katmanı üstünde'
            : '"Hazır ol" doğrudan çizilir (okunurluk katmanı yalnız Cam)',
        (tester) async {
          await pumpIy(
            tester,
            const Center(child: IyCountdown(running: false)),
            palette: palette,
            reduceMotion: true,
          );
          final onScrim = find.descendant(
            of: find.byType(CamZeminTextScrim),
            matching: find.byType(Text),
          );
          expect(onScrim, palette.isCam ? findsOneWidget : findsNothing);
        },
      );

      testWidgets('metin ölçeği 1.6 taşmaz', (tester) async {
        await pumpIy(
          tester,
          const Center(
            child: IyCountdown(
              running: false,
              subtitle: 'Karışık · Orta · 10 soru',
            ),
          ),
          palette: palette,
          textScale: 1.6,
          reduceMotion: true,
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('kaldırılınca bekleyen zamanlayıcı kalmaz', (tester) async {
    await pumpIy(tester, const Center(child: IyCountdown()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  goldenMatrix(
    'iy_countdown',
    (context) => const IyScene(
      children: [
        Center(
          child: IyCountdown(
            running: false,
            subtitle: 'Karışık · Orta · 10 soru',
          ),
        ),
      ],
    ),
    size: const Size(390, 600),
  );
}
