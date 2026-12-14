import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

void main() {
  for (final palette in allPalettes) {
    group('IyButton · ${palette.name}', () {
      testWidgets('üç tür de en az 44 dp ve dokununca çağrılır', (
        tester,
      ) async {
        var taps = 0;
        await pumpIy(
          tester,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final v in IyButtonVariant.values)
                IyButton(
                  label: 'Düğme ${v.name}',
                  variant: v,
                  onPressed: () => taps++,
                ),
            ],
          ),
          palette: palette,
        );
        expectMinTarget(tester);
        for (final v in IyButtonVariant.values) {
          await tester.tap(find.byType(IyButton).at(v.index));
        }
        expect(taps, IyButtonVariant.values.length);
      });

      testWidgets('devre dışıyken dokunuş etkisiz, anlamsal olarak kapalı', (
        tester,
      ) async {
        var taps = 0;
        await pumpIy(
          tester,
          Column(
            children: [
              IyButton(label: 'Açık', onPressed: () => taps++),
              const IyButton(label: 'Kapalı', onPressed: null),
            ],
          ),
          palette: palette,
        );
        await tester.tap(find.byType(IyButton).last, warnIfMissed: false);
        expect(taps, 0);
        final handle = tester.ensureSemantics();
        await tester.pump();
        final data = semanticsOf(tester, find.byType(IyButton).last);
        expect(data.flagsCollection.isEnabled, Tristate.isFalse);
        handle.dispose();
      });

      testWidgets('düğme olarak duyurulur ve etiket taşır', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          IyButton(label: 'Kaydet', onPressed: () {}),
          palette: palette,
        );
        final data = semanticsOf(tester, find.byType(IyButton));
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.label, anyOf('Kaydet', 'KAYDET'));
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        handle.dispose();
      });

      testWidgets('metin ölçeği 1.6 ile taşmadan uzar', (tester) async {
        await pumpIy(
          tester,
          const Column(
            children: [
              IyButton(label: 'Yarışmayı hemen başlat', onPressed: _noop),
              IyButton(
                label: 'Daha sonra',
                variant: IyButtonVariant.secondary,
                onPressed: _noop,
              ),
            ],
          ),
          palette: palette,
          textScale: 1.6,
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('Oyun birincil etiketi Türkçe kurallarıyla büyütülür', (
    tester,
  ) async {
    await pumpIy(
      tester,
      const IyButton(label: 'iki ılık', onPressed: _noop),
      palette: IyPalette.oyun,
    );
    expect(find.text('İKİ ILIK'), findsOneWidget);
  });

  testWidgets('Cam ve Modern birincil etiketi olduğu gibi kalır', (
    tester,
  ) async {
    await pumpIy(
      tester,
      const IyButton(label: 'iki ılık', onPressed: _noop),
      palette: IyPalette.modern,
    );
    expect(find.text('iki ılık'), findsOneWidget);
  });

  group('Oyun 3B derinlik ve basınca kayma', () {
    Future<double> faceTopWhile(
      WidgetTester tester,
      IyPalette palette, {
      required bool pressed,
      bool reduceMotion = false,
    }) async {
      await pumpIy(
        tester,
        const Align(
          alignment: Alignment.topCenter,
          child: IyButton(label: 'Kaydet', onPressed: _noop, expand: false),
        ),
        palette: palette,
        reduceMotion: reduceMotion,
      );
      final rest = tester.getTopLeft(find.byType(Text).first).dy;
      if (!pressed) return rest;
      final g = await tester.startGesture(
        tester.getCenter(find.byType(IyButton)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      final shift = tester.getTopLeft(find.byType(Text).first).dy - rest;
      await g.up();
      await tester.pump(const Duration(milliseconds: 200));
      return shift;
    }

    testWidgets('Oyun: basınca yüz aşağı kayar', (tester) async {
      final shift = await faceTopWhile(tester, IyPalette.oyun, pressed: true);
      final depth = IyShadows.forPalette(IyPalette.oyun).depthButtonLarge;
      expect(shift, closeTo(depth * 0.6, 0.01));
    });

    testWidgets('Oyun: hareketi azaltta kayma anlıktır', (tester) async {
      await pumpIy(
        tester,
        const Align(
          alignment: Alignment.topCenter,
          child: IyButton(label: 'Kaydet', onPressed: _noop, expand: false),
        ),
        palette: IyPalette.oyun,
        reduceMotion: true,
      );
      final rest = tester.getTopLeft(find.byType(Text).first).dy;
      final g = await tester.startGesture(
        tester.getCenter(find.byType(IyButton)),
      );
      await tester.pump();
      await tester.pump();
      expect(tester.getTopLeft(find.byType(Text).first).dy, greaterThan(rest));
      await g.up();
    });

    testWidgets('Modern: kayma yok', (tester) async {
      final shift = await faceTopWhile(tester, IyPalette.modern, pressed: true);
      expect(shift, 0);
    });

    test('Oyun derinlikleri tokendan: 7 ve 5; diğerlerinde 0', () {
      expect(IyShadows.forPalette(IyPalette.oyun).depthButtonLarge, 7);
      expect(IyShadows.forPalette(IyPalette.oyun).depthButton, 5);
      expect(IyShadows.forPalette(IyPalette.modern).depthButtonLarge, 0);
    });
  });

  goldenMatrix(
    'iy_button',
    (context) => IyScene(
      children: [
        IyButton(label: 'Kaydet', onPressed: () {}),
        IyButton(
          label: 'Tekrar oynat',
          variant: IyButtonVariant.secondary,
          onPressed: () {},
        ),
        IyButton(
          label: 'Sıfırla',
          variant: IyButtonVariant.text,
          onPressed: () {},
        ),
        const IyButton(label: 'Devre dışı', onPressed: null),
      ],
    ),
  );
}

void _noop() {}
