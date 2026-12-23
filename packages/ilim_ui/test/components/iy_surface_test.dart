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

Widget tenSurfaces({ImageProvider? backdrop, int? maxRealBlurs}) =>
    IyGlassScope(
      blurredBackdrop: backdrop,
      maxRealBlurs: maxRealBlurs,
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
    // Kullanıcı kararı 2026-12-15: Yüksek azami kalitedir, bütçe yoktur.
    testWidgets(
      'Yüksek kalite, 10 cam yüzey: her biri gerçek bulanıklık alır',
      (tester) async {
        await pumpIy(
          tester,
          tenSurfaces(),
          quality: VisualQuality.high,
          size: const Size(390, 1400),
        );
        expect(find.byType(IySurface), findsNWidgets(10));
        expect(kMaxRealBlurs, isNull);
        expect(blurPasses(tester), 10);
      },
    );

    testWidgets('verilirse maxRealBlurs sınırı yine uygulanır', (tester) async {
      await pumpIy(
        tester,
        tenSurfaces(maxRealBlurs: 2),
        quality: VisualQuality.high,
        size: const Size(390, 1400),
      );
      expect(blurPasses(tester), 2);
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

    // Yüksek kontrast "şeffaflığı azalt"tan ayrıdır: platformun yüksek
    // kontrast bayrağı camı opak kipe geçirmez, bulanıklık kaliteye göre
    // sürer. Cam yüzeylerin opaklığı yüksek kontrast paletinin değeridir
    // (`high_contrast_test`).
    testWidgets('platformun yüksek kontrastı şeffaflığı azaltmaz', (
      tester,
    ) async {
      await pumpIy(
        tester,
        tenSurfaces(),
        quality: VisualQuality.high,
        size: const Size(390, 1400),
      );
      final normal = blurPasses(tester);
      expect(normal, greaterThan(0));
      await pumpIy(
        tester,
        tenSurfaces(),
        quality: VisualQuality.high,
        platformHighContrast: true,
        size: const Size(390, 1400),
      );
      expect(blurPasses(tester), normal);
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
        maxRealBlurs: 2,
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
      // Benzersiz bulanıklık geçişleri: bileşen olmayan öğeler (ör.
      // `Positioned`) altlarındaki render nesnesini gösterir; aynı geçiş iki
      // kez sayılmasın.
      int blursIn(Key key) {
        final found = <RenderObject>{};
        void visit(Element e) {
          final render = e.renderObject;
          if (render is RenderBackdropFilter) found.add(render);
          e.visitChildren(visit);
        }

        tester.element(find.byKey(key)).visitChildren(visit);
        return found.length;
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

    // Kullanıcı kararı 2026-12-15: bütçe yalnız üst düzey cam yüzeylere;
    // gerçek camın içindeki cam ikinci bulanıklık çizmez.
    group('iç içe cam bütçe almaz', () {
      Finder blurOf(Key key) => find.descendant(
        of: find.byKey(key),
        matching: find.byType(BackdropFilter),
      );

      Widget card(int i, {int nested = 2}) => IySurface(
        key: ValueKey('kart$i'),
        child: Column(
          children: [
            Text('k$i'),
            for (var j = 0; j < nested; j++)
              IySurface(
                key: ValueKey('ic$i-$j'),
                kind: IySurfaceKind.soft,
                child: Text('i$i-$j'),
              ),
          ],
        ),
      );

      testWidgets('bütçe çizim sırasında önce gelen iç yüzeye değil, '
          'ikinci karta gider', (tester) async {
        await pumpIy(
          tester,
          IyGlassScope(
            maxRealBlurs: 2,
            child: Column(children: [card(0), card(1), card(2)]),
          ),
          quality: VisualQuality.high,
          size: const Size(390, 900),
        );
        expect(blurPasses(tester), 2);
        // Kartın kendi BackdropFilter'ı (içindekiler dahil tek).
        expect(blurOf(const ValueKey('kart0')), findsOneWidget);
        expect(blurOf(const ValueKey('kart1')), findsOneWidget);
        expect(blurOf(const ValueKey('kart2')), findsNothing);
        for (var i = 0; i < 3; i++) {
          for (var j = 0; j < 2; j++) {
            expect(blurOf(ValueKey('ic$i-$j')), findsNothing, reason: '$i-$j');
          }
        }
      });

      testWidgets('kapsamda yalnız iç içe cam varsa bulanıklık yok', (
        tester,
      ) async {
        await pumpIy(
          tester,
          IyGlassScope(child: IyOnSurface(child: card(0))),
          quality: VisualQuality.high,
        );
        expect(blurPasses(tester), 0);
      });

      IyGlassPane paneOf(WidgetTester tester, Key key) =>
          tester.widget<IyGlassPane>(
            find
                .descendant(
                  of: find.byKey(key),
                  matching: find.byType(IyGlassPane),
                )
                .first,
          );

      testWidgets('Yüksek: iç yüzey gerçek camın üstüne dolgu ve koyu katmanla '
          'çizilir (ikinci bulanıklık ve taklit zemin yok)', (tester) async {
        final png = base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
        );
        await pumpIy(
          tester,
          IyGlassScope(
            blurredBackdrop: MemoryImage(png),
            child: card(0, nested: 1),
          ),
          quality: VisualQuality.high,
        );
        final glass = IyTheme.of(
          tester.element(find.byKey(const ValueKey('ic0-0'))),
        ).glass;
        expect(
          paneOf(tester, const ValueKey('ic0-0')).fillTop,
          Color.alphaBlend(glass.subtle.fillTop, glass.imitationUnderlay),
        );
        expect(
          paneOf(tester, const ValueKey('kart0')).fillTop,
          Color.alphaBlend(glass.surface.fillTop, glass.realUnderlay),
        );
        expect(blurPasses(tester), 1);
        expect(blurOf(const ValueKey('ic0-0')), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('ic0-0')),
            matching: find.byType(Image),
          ),
          findsNothing,
        );
      });

      testWidgets('Dengeli: iç yüzey taklit, koyu alt katmanlı (değişmedi)', (
        tester,
      ) async {
        await pumpIy(
          tester,
          IyGlassScope(child: card(0, nested: 1)),
          quality: VisualQuality.balanced,
        );
        final glass = IyTheme.of(
          tester.element(find.byKey(const ValueKey('ic0-0'))),
        ).glass;
        expect(
          paneOf(tester, const ValueKey('ic0-0')).fillTop,
          Color.alphaBlend(glass.subtle.fillTop, glass.imitationUnderlay),
        );
        expect(blurPasses(tester), 0);
      });

      testWidgets('bütçe dolu (taklit) kartın içindeki yüzey taklit kalır', (
        tester,
      ) async {
        await pumpIy(
          tester,
          IyGlassScope(maxRealBlurs: 0, child: card(0, nested: 1)),
          quality: VisualQuality.high,
        );
        final glass = IyTheme.of(
          tester.element(find.byKey(const ValueKey('ic0-0'))),
        ).glass;
        expect(
          paneOf(tester, const ValueKey('ic0-0')).fillTop,
          Color.alphaBlend(glass.subtle.fillTop, glass.imitationUnderlay),
        );
        expect(blurPasses(tester), 0);
      });
    });
  });

  group('Yüksek: bileşenlerin kendi bulanıklığı', () {
    String filterOf(WidgetTester tester, Finder within) => tester
        .widget<BackdropFilter>(
          find.descendant(of: within, matching: find.byType(BackdropFilter)),
        )
        .filter
        .toString();

    Widget pane({GlassBlur? backdrop}) => IyGlassPane(
      fillTop: const Color(0x33FFFFFF),
      fillBottom: const Color(0x11FFFFFF),
      rim: const IyGlassRim(border: Color(0x44FFFFFF)),
      radius: BorderRadius.circular(12),
      backdrop: backdrop,
      child: const SizedBox(width: 80, height: 40),
    );

    testWidgets('IyGlassPane backdrop: Yüksek ve kapsamda gerçek bulanıklık', (
      tester,
    ) async {
      await pumpIy(
        tester,
        IyGlassScope(
          child: Center(child: pane(backdrop: IyGlassBackdrop.answer)),
        ),
        quality: VisualQuality.high,
      );
      expect(blurPasses(tester), 1);
      expect(filterOf(tester, find.byType(IyGlassPane)), contains('18.0'));
    });

    testWidgets('IyGlassPane backdrop: Dengeli, Pil dostu, şeffaflığı azalt, '
        'kapsamsız ve backdrop yoksa bulanıklık yok', (tester) async {
      for (final (quality, reduce, scoped, b) in [
        (VisualQuality.balanced, false, true, IyGlassBackdrop.answer),
        (VisualQuality.batterySaver, false, true, IyGlassBackdrop.answer),
        (VisualQuality.high, true, true, IyGlassBackdrop.answer),
        (VisualQuality.high, false, false, IyGlassBackdrop.answer),
        (VisualQuality.high, false, true, null),
      ]) {
        final child = Center(child: pane(backdrop: b));
        await pumpIy(
          tester,
          scoped ? IyGlassScope(child: child) : child,
          quality: quality,
          reduceTransparency: reduce,
        );
        expect(blurPasses(tester), 0, reason: '$quality $reduce $scoped $b');
      }
    });

    testWidgets('IySurface backdrop tarifi türün tarifini geçersiz kılar', (
      tester,
    ) async {
      await pumpIy(
        tester,
        const IyGlassScope(
          child: Column(
            children: [
              IySurface(key: ValueKey('a'), child: Text('a')),
              IySurface(
                key: ValueKey('b'),
                backdrop: IyGlassBackdrop.control,
                child: Text('b'),
              ),
            ],
          ),
        ),
        quality: VisualQuality.high,
      );
      expect(
        filterOf(tester, find.byKey(const ValueKey('a'))),
        contains('22.0'),
      );
      expect(
        filterOf(tester, find.byKey(const ValueKey('b'))),
        contains('14.0'),
      );
    });

    testWidgets('IyBackdropBlur: bulanıklık ayrı katmandır, içerik kırpılmaz', (
      tester,
    ) async {
      await pumpIy(
        tester,
        const IyGlassScope(
          child: Center(
            child: IyBackdropBlur(
              blur: IyGlassBackdrop.orb,
              circle: true,
              child: SizedBox(key: ValueKey('ic'), width: 60, height: 60),
            ),
          ),
        ),
        quality: VisualQuality.high,
      );
      expect(blurPasses(tester), 1);
      expect(find.byType(ClipOval), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byKey(const ValueKey('ic')),
          matching: find.byType(ClipOval),
        ),
        findsNothing,
      );
      expect(filterOf(tester, find.byType(IyBackdropBlur)), contains('14.0'));
    });

    testWidgets('IyBackdropBlur gerçek camın içinde ve Dengeli\'de çizilmez', (
      tester,
    ) async {
      await pumpIy(
        tester,
        const IyGlassScope(
          child: IySurface(
            child: IyBackdropBlur(
              blur: IyGlassBackdrop.switchTrack,
              child: SizedBox(width: 54, height: 32),
            ),
          ),
        ),
        quality: VisualQuality.high,
      );
      expect(blurPasses(tester), 1, reason: 'yalnızca kart');
      await pumpIy(
        tester,
        const IyGlassScope(
          child: IyBackdropBlur(
            blur: IyGlassBackdrop.switchTrack,
            child: SizedBox(width: 54, height: 32),
          ),
        ),
      );
      expect(blurPasses(tester), 0);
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

    testWidgets('gerçek bulanıklıkta yerine realUnderlay', (tester) async {
      await pumpIy(
        tester,
        const IyGlassScope(child: surface),
        quality: VisualQuality.high,
      );
      expect(blurPasses(tester), 1);
      expect(fillColors(tester), [
        Color.alphaBlend(glass.surface.fillTop, glass.realUnderlay),
        Color.alphaBlend(glass.surface.fillBottom, glass.realUnderlay),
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
