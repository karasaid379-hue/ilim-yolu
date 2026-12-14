import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

/// Kök render ağacında gerçek bulanıklık geçişi (RenderBackdropFilter) sayısı.
int blurPasses(WidgetTester tester) {
  var count = 0;
  void visit(RenderObject node) {
    if (node is RenderBackdropFilter) count++;
    node.visitChildren(visit);
  }

  visit(tester.binding.renderViews.first);
  return count;
}

Widget tenSurfaces({ImageProvider? backdrop}) => IyGlassScope(
  blurredBackdrop: backdrop,
  child: ListView(
    children: [
      for (var i = 0; i < 10; i++)
        Padding(
          padding: const EdgeInsets.all(4),
          child: IySurface(
            kind: IySurfaceKind.values[i % 3],
            padding: const EdgeInsets.all(8),
            child: Text('Yüzey $i'),
          ),
        ),
    ],
  ),
);

void main() {
  group('yüzey genişliği kalite ayarından bağımsız', () {
    for (final q in VisualQuality.values) {
      for (final reduce in [false, true]) {
        testWidgets('${q.name} reduceTransparency=$reduce: tam genişlik', (
          tester,
        ) async {
          await pumpIy(
            tester,
            const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IySurface(child: Text('Yüzey')),
                IySurface(kind: IySurfaceKind.tinted, child: Text('Yüzey')),
              ],
            ),
            quality: q,
            reduceTransparency: reduce,
          );
          for (final f in find.byType(IySurface).evaluate()) {
            expect(tester.getSize(find.byWidget(f.widget)).width, 390);
          }
        });
      }
    }
  });

  group('cam bulanıklık bütçesi', () {
    testWidgets('Yüksek kalite, 10 cam yüzey: gerçek bulanıklık en çok 2', (
      tester,
    ) async {
      await pumpIy(
        tester,
        tenSurfaces(),
        quality: VisualQuality.high,
        size: const Size(390, 1400),
      );
      expect(find.byType(IySurface), findsNWidgets(10));
      final passes = blurPasses(tester);
      expect(passes, greaterThan(0), reason: 'Yüksek kalitede gerçek cam var');
      expect(passes, lessThanOrEqualTo(kMaxRealBlurs));
      expect(kMaxRealBlurs, 2);
    });

    testWidgets('Yüksek kalite: BackdropGroup içinde ve aynı kapsamda', (
      tester,
    ) async {
      await pumpIy(
        tester,
        tenSurfaces(),
        quality: VisualQuality.high,
        size: const Size(390, 1400),
      );
      expect(find.byType(BackdropGroup), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNWidgets(blurPasses(tester)));
    });

    testWidgets('Dengeli kalite: çalışma zamanı bulanıklığı yok (taklit)', (
      tester,
    ) async {
      await pumpIy(
        tester,
        tenSurfaces(),
        quality: VisualQuality.balanced,
        size: const Size(390, 1400),
      );
      expect(blurPasses(tester), 0);
    });

    testWidgets('Pil dostu: bulanıklık yok', (tester) async {
      await pumpIy(
        tester,
        tenSurfaces(),
        quality: VisualQuality.batterySaver,
        size: const Size(390, 1400),
      );
      expect(blurPasses(tester), 0);
    });

    testWidgets('Şeffaflığı azalt: opak, bulanıklık yok', (tester) async {
      await pumpIy(
        tester,
        tenSurfaces(),
        quality: VisualQuality.high,
        reduceTransparency: true,
        size: const Size(390, 1400),
      );
      expect(blurPasses(tester), 0);
    });

    testWidgets('platformun yüksek karşıtlığı da bulanıklığı kapatır', (
      tester,
    ) async {
      await pumpIy(
        tester,
        tenSurfaces(),
        quality: VisualQuality.high,
        highContrast: true,
        size: const Size(390, 1400),
      );
      expect(blurPasses(tester), 0);
    });

    testWidgets('kapsam yoksa gerçek bulanıklık da yok', (tester) async {
      await pumpIy(
        tester,
        const Column(
          children: [
            IySurface(child: Text('a')),
            IySurface(child: Text('b')),
          ],
        ),
        quality: VisualQuality.high,
      );
      expect(blurPasses(tester), 0);
    });

    testWidgets('Oyun ve Modern: Yüksek kalitede bile bulanıklık yok', (
      tester,
    ) async {
      for (final p in [IyPalette.oyun, IyPalette.modern]) {
        await pumpIy(
          tester,
          tenSurfaces(),
          palette: p,
          quality: VisualQuality.high,
          size: const Size(390, 1400),
        );
        expect(blurPasses(tester), 0, reason: p.name);
      }
    });

    testWidgets('yüzey kaldırılınca bütçe geri verilir', (tester) async {
      Widget scene(int n) => IyGlassScope(
        child: Column(
          children: [for (var i = 0; i < n; i++) IySurface(child: Text('s$i'))],
        ),
      );
      await pumpIy(tester, scene(5), quality: VisualQuality.high);
      expect(blurPasses(tester), 2);
      await pumpIy(tester, scene(1), quality: VisualQuality.high);
      expect(blurPasses(tester), 1);
      await pumpIy(tester, scene(4), quality: VisualQuality.high);
      expect(blurPasses(tester), 2);
    });

    testWidgets('kaldırılan yüzeyin bütçesini bekleyen yüzey devralır', (
      tester,
    ) async {
      // Aynı ağaçta (sıfırlamadan) bir yüzey kaldırılır: taklite düşmüş yüzey
      // yeniden çizilip gerçek bulanıklığı almalıdır.
      final shown = ValueNotifier<bool>(true);
      addTearDown(shown.dispose);
      await pumpIy(
        tester,
        IyGlassScope(
          maxRealBlurs: 1,
          child: ValueListenableBuilder<bool>(
            valueListenable: shown,
            builder: (context, first, _) => Column(
              children: [
                if (first)
                  const IySurface(key: ValueKey('a'), child: Text('a')),
                const IySurface(key: ValueKey('b'), child: Text('b')),
              ],
            ),
          ),
        ),
        quality: VisualQuality.high,
      );
      int blursIn(Key key) {
        var count = 0;
        void visit(Element e) {
          if (e.renderObject is RenderBackdropFilter) count++;
          e.visitChildren(visit);
        }

        tester.element(find.byKey(key)).visitChildren(visit);
        return count;
      }

      expect(blurPasses(tester), 1);
      expect(blursIn(const ValueKey('a')), 1);
      expect(blursIn(const ValueKey('b')), 0);

      shown.value = false;
      await tester.pump(); // kaldırır; bekleyen yüzey kare sonunda bildirilir
      await tester.pump(); // yeniden çizer
      expect(blurPasses(tester), 1);
      expect(blursIn(const ValueKey('b')), 1);
    });

    testWidgets('maxRealBlurs sınırı ayarlanabilir', (tester) async {
      await pumpIy(
        tester,
        IyGlassScope(
          maxRealBlurs: 1,
          child: Column(
            children: [
              for (var i = 0; i < 4; i++) IySurface(child: Text('s$i')),
            ],
          ),
        ),
        quality: VisualQuality.high,
      );
      expect(blurPasses(tester), 1);
    });
  });

  group('taklit: önceden bulanık zemin kırpma', () {
    // 1×1 saydam PNG.
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
    );

    testWidgets('görüntü verilince yüzeyde Image kurulur, bulanıklık yok', (
      tester,
    ) async {
      await pumpIy(
        tester,
        tenSurfaces(backdrop: MemoryImage(png)),
        quality: VisualQuality.balanced,
        size: const Size(390, 1400),
      );
      expect(find.byType(Image), findsWidgets);
      expect(blurPasses(tester), 0);
    });

    testWidgets('görüntü yoksa yalnızca yarı saydam dolgu', (tester) async {
      await pumpIy(tester, tenSurfaces(), quality: VisualQuality.balanced);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('opak modda zemin görüntüsü çizilmez', (tester) async {
      await pumpIy(
        tester,
        tenSurfaces(backdrop: MemoryImage(png)),
        reduceTransparency: true,
        size: const Size(390, 1400),
      );
      expect(find.byType(Image), findsNothing);
    });
  });

  group('taklit camın koyu alt katmanı', () {
    List<Color> fillColors(WidgetTester tester) {
      final box = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(IySurface),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((d) => d.gradient != null || d.color != null);
      return box.gradient is LinearGradient
          ? (box.gradient! as LinearGradient).colors
          : [box.color!];
    }

    final glass = IyGlass.forPalette(IyPalette.camNight);
    final under = glass.imitationUnderlay;
    final withUnder = [
      Color.alphaBlend(glass.surface.fillTop, under),
      Color.alphaBlend(glass.surface.fillBottom, under),
    ];
    const surface = IySurface(child: SizedBox(width: 80, height: 40));

    test('gecede var, gündüz ve düz temalarda saydam', () {
      expect(under.a, greaterThan(0));
      for (final p in [IyPalette.camDay, IyPalette.oyun, IyPalette.modern]) {
        expect(IyGlass.forPalette(p).imitationUnderlay.a, 0, reason: p.name);
      }
    });

    testWidgets('taklitte (Dengeli, zemin görüntüsü yok) dolgunun altında', (
      tester,
    ) async {
      await pumpIy(tester, surface, quality: VisualQuality.balanced);
      expect(fillColors(tester), withUnder);
    });

    testWidgets('gerçek bulanıklıkta yok', (tester) async {
      await pumpIy(
        tester,
        const IyGlassScope(child: surface),
        quality: VisualQuality.high,
      );
      expect(blurPasses(tester), 1);
      expect(fillColors(tester), [
        glass.surface.fillTop,
        glass.surface.fillBottom,
      ]);
    });

    testWidgets('önceden bulanık zemin görüntüsü varsa yok', (tester) async {
      final png = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
      );
      await pumpIy(
        tester,
        IyGlassScope(blurredBackdrop: MemoryImage(png), child: surface),
        quality: VisualQuality.balanced,
      );
      expect(fillColors(tester), [
        glass.surface.fillTop,
        glass.surface.fillBottom,
      ]);
    });
  });

  group('opak mod', () {
    testWidgets('cam dolgusu opaktır (alfa 1)', (tester) async {
      await pumpIy(
        tester,
        const IySurface(child: SizedBox(width: 80, height: 40)),
        reduceTransparency: true,
      );
      final box = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(IySurface),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((d) => d.gradient != null || d.color != null);
      final colors = box.gradient is LinearGradient
          ? (box.gradient! as LinearGradient).colors
          : [box.color!];
      for (final c in colors) {
        expect(c.a, 1.0);
      }
    });
  });

  group('Oyun ve Modern yüzeyi', () {
    testWidgets('Oyun: 3B alt kenar için yer ayrılır', (tester) async {
      await pumpIy(
        tester,
        const Align(
          alignment: Alignment.topLeft,
          child: IySurface(child: SizedBox(width: 100, height: 40)),
        ),
        palette: IyPalette.oyun,
      );
      final size = tester.getSize(find.byType(IySurface));
      expect(size.height, 40 + IyShadows.forPalette(IyPalette.oyun).depthCard);
    });

    testWidgets('Modern: çerçeveli kart', (tester) async {
      await pumpIy(
        tester,
        const Align(
          alignment: Alignment.topLeft,
          child: IySurface(child: SizedBox(width: 100, height: 40)),
        ),
        palette: IyPalette.modern,
      );
      final deco =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(IySurface),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(deco.border, isNotNull);
    });
  });

  goldenMatrix('iy_surface', (context) {
    return IyGlassScope(
      child: IyScene(
        children: [
          for (final kind in IySurfaceKind.values)
            IySurface(
              kind: kind,
              padding: const EdgeInsets.all(16),
              child: Text(
                'Yüzey · ${kind.name}',
                style: IyTheme.of(context).type.body
                    .copyWith(color: IyTheme.of(context).colors.text),
              ),
            ),
        ],
      ),
    );
  });
}
