import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';
import 'score_test_helpers.dart';

Widget _drop({VoidCallback? onLanded, VoidCallback? onFinished, Key? key}) =>
    Stack(
      children: [
        Positioned.fill(
          child: IyBonusDrop(
            key: key,
            from: const Offset(311, 24),
            to: const Offset(160, 62),
            onLanded: onLanded,
            onFinished: onFinished,
          ),
        ),
      ],
    );

void main() {
  for (final palette in allPalettes) {
    group('IyBonusDrop · ${palette.name}', () {
      testWidgets('700 ms düşüş, 300 ms sıçrama, sonra geri çağrı', (
        tester,
      ) async {
        var landed = 0;
        var finished = 0;
        await pumpIy(
          tester,
          _drop(onLanded: () => landed++, onFinished: () => finished++),
          palette: palette,
        );
        await tester.pump(const Duration(milliseconds: 690));
        expect((landed, finished), (0, 0));
        await tester.pump(const Duration(milliseconds: 20));
        expect((landed, finished), (1, 0));
        await tester.pump(const Duration(milliseconds: 280));
        expect(finished, 0);
        await tester.pump(const Duration(milliseconds: 20));
        expect((landed, finished), (1, 1));
        expect(tester.hasRunningAnimations, isFalse);
        await tester.pump(const Duration(seconds: 1));
        expect((landed, finished), (1, 1));
      });

      testWidgets('hareketi azalt: hemen iner ve biter, animasyon yok', (
        tester,
      ) async {
        var landed = 0;
        var finished = 0;
        await pumpIy(
          tester,
          _drop(onLanded: () => landed++, onFinished: () => finished++),
          palette: palette,
          reduceMotion: true,
        );
        await tester.pump();
        expect((landed, finished), (1, 1));
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('yarıda hareketi azalt açılırsa hemen biter', (tester) async {
        var landed = 0;
        var finished = 0;
        final reduce = ValueNotifier<bool>(false);
        addTearDown(reduce.dispose);
        await pumpIy(
          tester,
          ValueListenableBuilder<bool>(
            valueListenable: reduce,
            builder: (context, value, _) => IyVisualSettings(
              reduceMotion: value,
              child: _drop(
                onLanded: () => landed++,
                onFinished: () => finished++,
              ),
            ),
          ),
          palette: palette,
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect((landed, finished), (0, 0));
        reduce.value = true;
        await tester.pump();
        expect((landed, finished), (1, 1));
        expect(tester.hasRunningAnimations, isFalse);
        await tester.pump(const Duration(seconds: 1));
        expect((landed, finished), (1, 1));
      });

      testWidgets('dokunmayı engellemez, ekran okuyucuya görünmez', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpIy(
          tester,
          Stack(
            children: [
              Positioned.fill(child: GestureDetector(onTap: () => taps++)),
              _drop(),
            ],
          ),
          palette: palette,
        );
        await tester.tapAt(const Offset(200, 40));
        expect(taps, 1);
        expectNoPercentOrMax(tester);
        expect(find.byType(Text), findsNothing);
        handle.dispose();
        await tester.pumpWidget(const SizedBox());
      });
    });
  }

  // Damla ortası (350 ms): yatayda yarı yol, dikeyde düşüş eğrisi.
  goldenMatrix(
    'iy_bonus_drop/mid_fall',
    (context) => const IyScene(
      children: [
        SizedBox(
          height: 90,
          child: Stack(
            children: [
              Positioned.fill(
                child: IyBonusDrop(from: Offset(311, 10), to: Offset(150, 70)),
              ),
            ],
          ),
        ),
      ],
    ),
    size: const Size(390, 160),
    reduceMotion: false,
    beforeCapture: (tester) async {
      await tester.pump(const Duration(milliseconds: 350));
    },
  );
}
