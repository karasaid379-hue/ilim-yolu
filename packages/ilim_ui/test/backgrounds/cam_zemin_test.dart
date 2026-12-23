import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/scene.dart';

NurOrguPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(CamZemin),
      matching: find.byType(CustomPaint),
    ),
  );
  return paint.painter! as NurOrguPainter;
}

/// [seconds] boyunca [hz] sıklıkta kare üretir; ticker her karede çalışır.
Future<void> _run(WidgetTester tester, double seconds, {double hz = 60}) async {
  final frame = Duration(microseconds: (1e6 / hz).round());
  final count = (seconds * hz).round();
  for (var i = 0; i < count; i++) {
    await tester.pump(frame);
  }
}

/// Gerçek bir vsync döngüsünü taklit eder: [hz] sıklıkta zaman ilerler, ama
/// kare yalnızca biri kare istemişse (`hasScheduledFrame`) üretilir. Üretilen
/// kare sayısını döndürür. `Ticker` her vsync'te kare isterdi (60/120).
Future<int> _vsync(
  WidgetTester tester,
  double seconds, {
  double hz = 60,
}) async {
  final frame = Duration(microseconds: (1e6 / hz).round());
  final count = (seconds * hz).round();
  var frames = 0;
  for (var i = 0; i < count; i++) {
    await tester.binding.delayed(frame);
    if (tester.binding.hasScheduledFrame) {
      frames++;
      await tester.pump();
    }
  }
  return frames;
}

Future<void> _lifecycle(WidgetTester tester, List<AppLifecycleState> s) async {
  for (final state in s) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pump();
}

void main() {
  group('hareket', () {
    testWidgets('tek zamanlayıcıyla döner, Ticker yok; zaman ilerler', (
      tester,
    ) async {
      await pumpIy(tester, const CamZemin());
      expect(debugCamZeminActiveTimers, 1);
      expect(tester.binding.transientCallbackCount, 0);
      final painter = _painter(tester);
      await _run(tester, 1);
      expect(painter.time.value, closeTo(1, 0.05));
      expect(tester.binding.transientCallbackCount, 0);
      expect(debugCamZeminActiveTimers, 1);
      // Kaldırınca zamanlayıcı iptal edilir.
      await tester.pumpWidget(const SizedBox());
      expect(debugCamZeminActiveTimers, 0);
    });

    testWidgets('saniyede en çok 30 kare üretir ve çizer (60 ve 120 Hz)', (
      tester,
    ) async {
      for (final hz in [60.0, 120.0]) {
        await pumpIy(tester, const CamZemin());
        await tester.pump();
        // Kareler arası boşta kare istenmez (vsync başına sahne üretilmez).
        expect(tester.binding.hasScheduledFrame, isFalse, reason: '$hz Hz');
        final paintsBefore = debugNurOrguPaints;
        final frames = await _vsync(tester, 1, hz: hz);
        final paints = debugNurOrguPaints - paintsBefore;
        expect(frames, lessThanOrEqualTo(30), reason: '$hz Hz kare');
        expect(frames, greaterThanOrEqualTo(28), reason: '$hz Hz kare');
        expect(paints, lessThanOrEqualTo(30), reason: '$hz Hz boyama');
        expect(paints, greaterThanOrEqualTo(28), reason: '$hz Hz boyama');
      }
    });

    testWidgets('her pump karesinde de en çok 30 kez boyar', (tester) async {
      await pumpIy(tester, const CamZemin());
      final paintsBefore = debugNurOrguPaints;
      await _run(tester, 1, hz: 120);
      expect(debugNurOrguPaints - paintsBefore, lessThanOrEqualTo(30));
    });

    testWidgets('speed zamanı ölçekler (soru ekranında 0,5)', (tester) async {
      await pumpIy(tester, const CamZemin(speed: 0.5));
      final painter = _painter(tester);
      await _run(tester, 2);
      expect(painter.time.value, closeTo(1, 0.05));
    });

    testWidgets('hareketi azalt: transient callback ve zamanlayıcı yok', (
      tester,
    ) async {
      await pumpIy(tester, const CamZemin(), reduceMotion: true);
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(debugCamZeminActiveTimers, 0);
      expect(_painter(tester).time.value, IyNurOrguTokens.stillAt);
      expect(_painter(tester).layers, NurOrguLayers.full);
      final paintsBefore = debugNurOrguPaints;
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
      expect(debugCamZeminActiveTimers, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(debugNurOrguPaints, paintsBefore);
    });

    testWidgets('platform "animasyonları kapat" da durağan kare verir', (
      tester,
    ) async {
      await pumpIy(tester, const CamZemin(), disableAnimations: true);
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(debugCamZeminActiveTimers, 0);
      expect(_painter(tester).time.value, IyNurOrguTokens.stillAt);
    });

    testWidgets('CamZemin.still(at:) verilen anı çizer, zamanlayıcı yok', (
      tester,
    ) async {
      await pumpIy(
        tester,
        const CamZemin.still(at: Duration(milliseconds: 19500)),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
      expect(debugCamZeminActiveTimers, 0);
      expect(_painter(tester).time.value, 19.5);
    });
  });

  group('arka plan ve TickerMode', () {
    testWidgets('uygulama arka plandayken zamanlayıcı durur, dönünce sürer', (
      tester,
    ) async {
      await pumpIy(tester, const CamZemin());
      final painter = _painter(tester);
      await _run(tester, 0.5);
      expect(debugCamZeminActiveTimers, 1);

      await _lifecycle(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]);
      expect(debugCamZeminActiveTimers, 0);
      expect(tester.binding.transientCallbackCount, 0);
      final frozen = painter.time.value;
      await tester.pump(const Duration(seconds: 2));
      expect(painter.time.value, frozen);

      await _lifecycle(tester, [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      expect(debugCamZeminActiveTimers, 1);
      await _run(tester, 0.5);
      // Arka planda geçen süre zemine eklenmez.
      expect(painter.time.value, closeTo(frozen + 0.5, 0.05));
    });

    testWidgets('TickerMode kapalıyken durur, açılınca zaman sıçramaz', (
      tester,
    ) async {
      final enabled = ValueNotifier<bool>(true);
      addTearDown(enabled.dispose);
      await pumpIy(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: enabled,
          builder: (context, on, _) =>
              TickerMode(enabled: on, child: const CamZemin()),
        ),
      );
      final painter = _painter(tester);
      await _run(tester, 0.5);
      expect(debugCamZeminActiveTimers, 1);
      enabled.value = false;
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(debugCamZeminActiveTimers, 0);
      final frozen = painter.time.value;
      await tester.pump(const Duration(seconds: 3));
      expect(painter.time.value, frozen);
      enabled.value = true;
      await tester.pump();
      expect(debugCamZeminActiveTimers, 1);
      await _run(tester, 0.5);
      expect(painter.time.value, closeTo(frozen + 0.5, 0.1));
    });
  });

  group('erişilebilirlik ve kalite', () {
    testWidgets('şeffaflığı azalt: düz degrade, ticker yok', (tester) async {
      await pumpIy(tester, const CamZemin(), reduceTransparency: true);
      await tester.pump();
      expect(_painter(tester).layers, NurOrguLayers.gradientOnly);
      expect(tester.binding.transientCallbackCount, 0);
      expect(debugCamZeminActiveTimers, 0);
    });

    // Yüksek kontrast "şeffaflığı azalt"tan ayrı bir özelliktir; ama sade
    // zemin yüksek kontrast paletinin parçasıdır (metin, desenli zeminin
    // üstünde değil düz renkte durur). Platform ve uygulama bayrağı aynı
    // sonucu verir.
    testWidgets('platform yüksek kontrast sade zemin çizer', (tester) async {
      await pumpIy(tester, const CamZemin(), platformHighContrast: true);
      expect(_painter(tester).layers, NurOrguLayers.gradientOnly);
      expect(debugCamZeminActiveTimers, 0);
    });

    testWidgets('uygulamanın yüksek kontrast ayarı sade zemin çizer', (
      tester,
    ) async {
      await pumpIy(tester, const CamZemin(), highContrast: true);
      expect(_painter(tester).layers, NurOrguLayers.gradientOnly);
      expect(debugCamZeminActiveTimers, 0);
    });

    for (final (palette, asset) in [
      (IyPalette.camNight, kNurGeceAsset),
      (IyPalette.camDay, kNurGunduzAsset),
    ]) {
      testWidgets('Pil dostu: statik resim (${palette.name})', (tester) async {
        await pumpIy(
          tester,
          const CamZemin(),
          palette: palette,
          quality: VisualQuality.batterySaver,
        );
        await tester.pump();
        final image = tester.widget<Image>(find.byType(Image));
        final provider = image.image as AssetImage;
        expect(provider.assetName, asset);
        expect(provider.package, 'ilim_ui');
        expect(image.fit, BoxFit.cover);
        expect(
          find.byType(CustomPaint).evaluate().where((e) {
            final w = e.widget as CustomPaint;
            return w.painter is NurOrguPainter;
          }),
          isEmpty,
        );
        expect(tester.binding.transientCallbackCount, 0);
        expect(debugCamZeminActiveTimers, 0);
      });
    }

    testWidgets('ayar değişince biçim değişir (hareket → durağan)', (
      tester,
    ) async {
      final reduce = ValueNotifier<bool>(false);
      addTearDown(reduce.dispose);
      await pumpIy(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: reduce,
          builder: (context, on, _) =>
              IyVisualSettings(reduceMotion: on, child: const CamZemin()),
        ),
      );
      expect(debugCamZeminActiveTimers, 1);
      reduce.value = true;
      await tester.pump();
      expect(debugCamZeminActiveTimers, 0);
      expect(tester.binding.transientCallbackCount, 0);
      expect(_painter(tester).time.value, IyNurOrguTokens.stillAt);
    });

    testWidgets('hareketi azalt kapatılınca durağan kareden sürer, sıçramaz', (
      tester,
    ) async {
      final reduce = ValueNotifier<bool>(false);
      addTearDown(reduce.dispose);
      await pumpIy(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: reduce,
          builder: (context, on, _) =>
              IyVisualSettings(reduceMotion: on, child: const CamZemin()),
        ),
      );
      // Saat 1 sn ilerler, sonra durağan kareye (15 sn) geçilir.
      await _run(tester, 1);
      reduce.value = true;
      await tester.pump();
      final painter = _painter(tester);
      expect(painter.time.value, IyNurOrguTokens.stillAt);

      final seen = <double>[];
      painter.time.addListener(() => seen.add(painter.time.value));
      reduce.value = false;
      await tester.pump();
      expect(debugCamZeminActiveTimers, 1);
      await _run(tester, 0.5);
      expect(seen, isNotEmpty);
      // Zaman 15 sn'den geri (saatin eski değeri ≈ 1 sn) sıçramaz.
      expect(seen.first, greaterThan(IyNurOrguTokens.stillAt));
      expect(
        seen.first - IyNurOrguTokens.stillAt,
        lessThanOrEqualTo(2 / IyNurOrguTokens.frameRate + 1e-9),
      );
      expect(painter.time.value, closeTo(IyNurOrguTokens.stillAt + 0.5, 0.05));
    });

    testWidgets('süsleme: erişilebilirlik ağacına girmez', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpIy(tester, const CamZemin.still(at: Duration(seconds: 4)));
      expect(
        find.descendant(
          of: find.byType(CamZemin),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('gece/gündüz paletten; brightness ile zorlanabilir', (
      tester,
    ) async {
      await pumpIy(tester, const CamZemin.still(at: Duration.zero));
      expect(_painter(tester).look, same(IyCamZeminLook.night));
      await pumpIy(
        tester,
        const CamZemin.still(at: Duration.zero),
        palette: IyPalette.camDay,
      );
      expect(_painter(tester).look, same(IyCamZeminLook.day));
      await pumpIy(
        tester,
        const CamZemin.still(at: Duration.zero, brightness: Brightness.light),
      );
      expect(_painter(tester).look, same(IyCamZeminLook.day));
    });
  });

  group('kare maliyeti (saveLayer)', () {
    const frameRect = Rect.fromLTWH(0, 0, 390, 844);

    /// Bir döngü (36 sn) boyunca 0,1 sn arayla her kareyi sayan tuvale çizer.
    List<(double, _CountingCanvas)> paintCycle(IyCamZeminLook look) {
      final time = ValueNotifier<double>(0);
      addTearDown(time.dispose);
      final painter = NurOrguPainter(time: time, look: look);
      final steps = (IyNurOrguTokens.cycle * 10).round();
      return [
        for (var i = 0; i <= steps; i++)
          () {
            time.value = i / 10;
            final canvas = _CountingCanvas();
            painter.paint(canvas, frameRect.size);
            return (time.value, canvas);
          }(),
      ];
    }

    for (final look in [IyCamZeminLook.night, IyCamZeminLook.day]) {
      test('kare başına en çok $kNurOrguMaxSaveLayers saveLayer '
          '(${look.brightness.name})', () {
        // Sınır kilitlidir: faset yıldızlar ve ışık parıltısı katman açmaz;
        // yalnızca ışıklı anlarda parlak kafes maskesi için iki katman açılır.
        expect(kNurOrguMaxSaveLayers, 2);
        final frames = paintCycle(look);
        var lit = 0;
        var partial = 0;
        for (final (t, c) in frames) {
          expect(
            c.saveLayers,
            lessThanOrEqualTo(kNurOrguMaxSaveLayers),
            reason: 't=$t',
          );
          expect(c.depth, 0, reason: 't=$t: save/restore dengesiz');
          final hasLight = NurOrguTimeline.standard.frameAt(t).hasLight;
          if (!hasLight) {
            expect(c.saveLayers, 0, reason: 't=$t: ışıksız anda katman yok');
          }
          if (c.saveLayers > 0) lit++;
          for (final b in c.layerBounds) {
            expect(b, isNotNull, reason: 't=$t: katman sınırsız açılmaz');
            expect(
              frameRect.inflate(0.001).expandToInclude(b!),
              frameRect.inflate(0.001),
              reason: 't=$t: katman tuval karesini aşmaz',
            );
            if (b.width * b.height < frameRect.width * frameRect.height) {
              partial++;
            }
          }
        }
        expect(lit, greaterThan(0));
        // Işıkların dikdörtgeniyle sınırlanır: çoğu katman tam ekran değildir.
        expect(partial, greaterThan(0));
        // Işıksız boşlukta (14,5–16 sn) hiç katman açılmaz.
        final gap = frames.firstWhere((f) => (f.$1 - 15).abs() < 1e-9);
        expect(gap.$2.saveLayers, 0);
      });
    }

    test('zemin ve vinyet gradyanları görünüm başına bir kez kurulur', () {
      for (final look in [IyCamZeminLook.night, IyCamZeminLook.day]) {
        final time = ValueNotifier<double>(0);
        addTearDown(time.dispose);
        NurOrguPainter(
          time: time,
          look: look,
        ).paint(_CountingCanvas(), frameRect.size);
      }
      final built = debugNurOrguScenePaintBuilds;
      paintCycle(IyCamZeminLook.night);
      paintCycle(IyCamZeminLook.day);
      expect(debugNurOrguScenePaintBuilds, built);
    });
  });

  group('kafes resmi', () {
    testWidgets('parlaklık başına bir kez kaydedilir', (tester) async {
      for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
        await pumpIy(tester, const CamZemin(), palette: palette);
        await _run(tester, 0.5);
      }
      expect(debugNurOrguLatticeCacheSize, 2);
      await pumpIy(tester, const CamZemin());
      await _run(tester, 0.5);
      expect(debugNurOrguLatticeCacheSize, 2);
    });

    testWidgets('resim her karede yeniden kaydedilmez, önbellekten çizilir', (
      tester,
    ) async {
      await pumpIy(tester, const CamZemin());
      await _run(tester, 0.2);
      final recorded = debugNurOrguLatticeRecordings;
      expect(recorded, greaterThan(0));

      // Birkaç yüz karede zaman akar, çizici sürekli boyar; yeni kayıt olmaz.
      final painter = _painter(tester);
      var repaints = 0;
      painter.time.addListener(() => repaints++);
      await _run(tester, 3);
      expect(repaints, greaterThan(60));
      expect(debugNurOrguLatticeRecordings, recorded);
    });

    test('kafes karosu tuvaldeki desenle aynı noktalardan geçer', () {
      final path = nurOrguLatticePath(const Rect.fromLTWH(0, 0, 72, 72));
      // Düğüm karoları (±7) karonun dışına taşar: tuvaldeki desen gibi.
      expect(path.getBounds(), const Rect.fromLTRB(-7, -7, 79, 79));
      final metrics = path.computeMetrics().toList();
      // 2 kapalı şekil + 8 çizgi + 4 düğüm karosu.
      expect(metrics, hasLength(14));
    });

    test('tuval karesi ve 21.86 = 36 − 20/√2', () {
      expect(kNurOrguFrame, const Size(390, 844));
      expect(
        36 - IyNurOrguTokens.latticeStarRadius / 1.4142135623730951,
        closeTo(21.86, 0.005),
      );
    });
  });
}

/// Çizim yapmayan, yalnızca `save`/`saveLayer`/`restore` çağrılarını sayan
/// tuval. Diğer çağrılar yok sayılır.
class _CountingCanvas implements Canvas {
  int saveLayers = 0;
  int depth = 0;
  final List<Rect?> layerBounds = [];

  @override
  void save() => depth++;

  @override
  void saveLayer(Rect? bounds, Paint paint) {
    saveLayers++;
    layerBounds.add(bounds);
    depth++;
  }

  @override
  void restore() => depth--;

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}
