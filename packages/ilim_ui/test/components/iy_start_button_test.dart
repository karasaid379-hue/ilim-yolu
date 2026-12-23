import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

Widget _button({VoidCallback? onPressed, double? progress}) => Center(
  child: IyStartButton(
    label: 'Başlat',
    subtitle: '10 soru · yaklaşık 2 dk',
    progress: progress,
    onPressed: onPressed ?? () {},
  ),
);

void main() {
  for (final palette in allPalettes) {
    group('IyStartButton · ${palette.name}', () {
      testWidgets('çap 184–200 dp aralığında ve dokunulabilir', (tester) async {
        var taps = 0;
        await pumpIy(
          tester,
          _button(onPressed: () => taps++),
          palette: palette,
          reduceMotion: true,
        );
        final size = IyComponents.forPalette(palette).startSize;
        expect(size, inInclusiveRange(184, 200));
        expect(
          tester.getSize(find.byType(IyPressable)).shortestSide,
          greaterThanOrEqualTo(size),
        );
        await tester.tap(find.byType(IyStartButton));
        expect(taps, 1);
      });

      testWidgets('hareketi azaltta hiçbir döngü çalışmaz', (tester) async {
        await pumpIy(tester, _button(), palette: palette, reduceMotion: true);
        await tester.pump(const Duration(seconds: 3));
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('platformun hareketi azalt bayrağında da durur', (
        tester,
      ) async {
        await pumpIy(
          tester,
          _button(),
          palette: palette,
          disableAnimations: true,
        );
        await tester.pump(const Duration(seconds: 3));
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('hareket açıkken nefes/zıplama döngüsü çalışır', (
        tester,
      ) async {
        await pumpIy(tester, _button(), palette: palette);
        await tester.pump(const Duration(seconds: 1));
        expect(tester.hasRunningAnimations, isTrue);
        // Kaldırınca denetleyici temizlenir (bekleyen ticker kalmaz).
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('döngü karesinde durağan gövde yeniden kurulmaz', (
        tester,
      ) async {
        await pumpIy(tester, _button(), palette: palette);
        Finder inButton(Type type) => find.descendant(
          of: find.byType(IyStartButton),
          matching: find.byType(type),
        );
        // Etiket, altyazı ve gövde degradesi her karede yeni widget olarak
        // kurulsaydı örnekler değişirdi; aynı örnek = alt ağaç kurulmadı.
        List<Widget> statics() => [
          ...tester.widgetList<Text>(inButton(Text)),
          ...tester.widgetList<DecoratedBox>(inButton(DecoratedBox)),
        ];
        Matrix4 transform() =>
            tester.widgetList<Transform>(inButton(Transform)).last.transform;
        final before = statics();
        final t0 = transform().clone();
        expect(before, isNotEmpty);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final after = statics();
        expect(after.length, before.length);
        for (var i = 0; i < before.length; i++) {
          expect(identical(after[i], before[i]), isTrue, reason: '$i');
        }
        // Dönüşüm yine de canlanır.
        expect(transform(), isNot(t0));
        expect(inButton(RepaintBoundary), findsWidgets);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('ekran okuyucu etiketi etiket ve altyazıyı birleştirir', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(tester, _button(), palette: palette, reduceMotion: true);
        final data = semanticsOf(tester, find.byType(IyPressable));
        expect(data.label, 'Başlat, 10 soru · yaklaşık 2 dk');
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        handle.dispose();
      });

      for (final scale in [1.0, 1.6, 2.0]) {
        testWidgets(
          'metin ölçeği $scale: etiket ve alt yazı tek satır, taşmaz, '
          'köşeleri kürenin içinde',
          (tester) async {
            await pumpIy(
              tester,
              _button(),
              palette: palette,
              textScale: scale,
              reduceMotion: true,
            );
            expect(tester.takeException(), isNull);
            final caps = palette != IyPalette.modern;
            final label = find.text(caps ? 'BAŞLAT' : 'Başlat');
            final subtitle = find.text('10 soru · yaklaşık 2 dk');
            final size = IyComponents.forPalette(palette).startSize;
            final center = tester.getCenter(find.byType(IyStartButton));
            for (final f in [label, subtitle]) {
              final paragraph = tester.renderObject<RenderParagraph>(f);
              // Tek satır: yükseklik bir satır kadar (sözcük bölünmez).
              expect(
                paragraph.getMaxIntrinsicHeight(double.infinity),
                paragraph.size.height,
              );
              final rect = tester.getRect(f);
              for (final corner in [
                rect.topLeft,
                rect.topRight,
                rect.bottomLeft,
                rect.bottomRight,
              ]) {
                expect(
                  (corner - center).distance,
                  lessThanOrEqualTo(size / 2),
                  reason: '$f köşesi $corner',
                );
              }
            }
            if (scale == 1.0) {
              // Sığdığı sürece küçültülmez: çizilen boy, yerleşim boyudur.
              final paragraph = tester.renderObject<RenderParagraph>(label);
              expect(tester.getSize(label).height, paragraph.size.height);
            }
          },
        );
      }
    });
  }

  testWidgets('Oyun: 2,4 sn döngüde 6 dp zıplar; hareketi azaltta sabit', (
    tester,
  ) async {
    await pumpIy(tester, _button(), palette: IyPalette.oyun);
    final rest = tester.getTopLeft(find.text('BAŞLAT')).dy;
    await tester.pump(const Duration(milliseconds: 1200));
    expect(tester.getTopLeft(find.text('BAŞLAT')).dy, closeTo(rest - 6, 0.5));
    await tester.pumpWidget(const SizedBox());

    await pumpIy(
      tester,
      _button(),
      palette: IyPalette.oyun,
      reduceMotion: true,
    );
    final a = tester.getTopLeft(find.text('BAŞLAT')).dy;
    await tester.pump(const Duration(milliseconds: 1200));
    expect(tester.getTopLeft(find.text('BAŞLAT')).dy, a);
  });

  testWidgets('Modern: hedef halkası yalnızca progress verilince çizilir', (
    tester,
  ) async {
    await pumpIy(
      tester,
      _button(progress: 0.6),
      palette: IyPalette.modern,
      reduceMotion: true,
    );
    expect(
      find.descendant(
        of: find.byType(IyStartButton),
        matching: find.byType(CustomPaint),
      ),
      findsWidgets,
    );
    final withRing = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(IyStartButton),
            matching: find.byType(CustomPaint),
          ),
        )
        .length;
    await pumpIy(
      tester,
      _button(),
      palette: IyPalette.modern,
      reduceMotion: true,
    );
    final without = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(IyStartButton),
            matching: find.byType(CustomPaint),
          ),
        )
        .length;
    expect(withRing, greaterThan(without));
  });

  testWidgets('Oyun ve Cam etiketi Türkçe büyük harfle', (tester) async {
    await pumpIy(
      tester,
      const Center(
        child: IyStartButton(label: 'ilk adım', onPressed: _noop),
      ),
      palette: IyPalette.oyun,
      reduceMotion: true,
    );
    expect(find.text('İLK ADIM'), findsOneWidget);
  });

  goldenMatrix(
    'iy_start_button',
    (context) => IyScene(
      children: [
        Center(
          child: IyStartButton(
            label: 'Başlat',
            subtitle: '10 soru · yaklaşık 2 dk',
            progress: 0.6,
            onPressed: () {},
          ),
        ),
      ],
    ),
    size: const Size(390, 520),
  );
}

void _noop() {}
