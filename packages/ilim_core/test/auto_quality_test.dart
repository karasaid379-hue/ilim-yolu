import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

/// "Otomatik" görsel kalite: kare süresi istatistiğinden kademe seçimi.
void main() {
  const policy = AutoQualityPolicy();
  final b60 = AutoQualityPolicy.frameBudgetMicros(60);
  final b120 = AutoQualityPolicy.frameBudgetMicros(120);

  /// [n] kare: maliyet bütçenin [fraction] katı; [jank] oranı bütçeyi aşar.
  List<FrameSample> frames(
    int budget, {
    required double fraction,
    double jank = 0,
    int n = 240,
    bool rasterOnly = true,
  }) {
    final slow = (n * jank).round();
    return [
      for (var i = 0; i < n; i++)
        if (i < slow)
          FrameSample(buildMicros: 1000, rasterMicros: budget * 2)
        else
          FrameSample(
            buildMicros: rasterOnly ? 1000 : (budget * fraction).round(),
            rasterMicros: (budget * fraction).round(),
          ),
    ];
  }

  group('kare bütçesi', () {
    test('60 ve 120 Hz', () {
      expect(b60, 16667);
      expect(b120, 8333);
      expect(AutoQualityPolicy.frameBudgetMicros(90), 11111);
    });

    test('geçersiz tazeleme hızında 60 Hz; uçlar sınırlanır', () {
      for (final hz in [0.0, -1.0, double.nan, double.infinity]) {
        expect(AutoQualityPolicy.frameBudgetMicros(hz), b60, reason: '$hz');
      }
      expect(AutoQualityPolicy.frameBudgetMicros(10), 33333);
      expect(AutoQualityPolicy.frameBudgetMicros(1000), 4167);
    });

    test('hareket bütçesi en az 60 Hz bütçesidir', () {
      expect(AutoQualityPolicy.motionBudgetMicros(b120), b60);
      expect(AutoQualityPolicy.motionBudgetMicros(b60), b60);
      expect(AutoQualityPolicy.motionBudgetMicros(33333), 33333);
    });
  });

  group('FrameStats', () {
    test('boş pencere', () {
      final s = FrameStats.of(const [], b60);
      expect(s.count, 0);
      expect(s.jankRatio, 0);
    });

    test('p90 ve takılma oranı', () {
      final samples = [
        for (var i = 1; i <= 10; i++)
          FrameSample(buildMicros: i * 1000, rasterMicros: i * 500),
      ];
      final s = FrameStats.of(samples, 8000);
      expect(s.count, 10);
      expect(s.p90CostMicros, 9000);
      expect(s.p90RasterMicros, 4500);
      expect(s.jankRatio, closeTo(0.2, 1e-9)); // 9000 ve 10000 > 8000
    });

    test('kare maliyeti build ile rasterin büyüğüdür', () {
      expect(const FrameSample(buildMicros: 3, rasterMicros: 7).costMicros, 7);
      expect(const FrameSample(buildMicros: 9, rasterMicros: 7).costMicros, 9);
      expect(
        const FrameSample(buildMicros: 1, rasterMicros: 2),
        const FrameSample(buildMicros: 1, rasterMicros: 2),
      );
    });
  });

  group('karar tablosu', () {
    VisualQuality? decide(
      List<FrameSample> s,
      VisualQuality current, {
      double hz = 60,
      VisualQuality ceiling = VisualQuality.high,
    }) => policy.decide(
      samples: s,
      refreshRate: hz,
      current: current,
      ceiling: ceiling,
    );

    test('az örnekte karar yok', () {
      final few = frames(b60, fraction: 0.1, n: policy.minSamples - 1);
      expect(decide(few, VisualQuality.balanced), isNull);
      final slowFew = frames(b60, fraction: 2, n: policy.minSamples - 1);
      expect(decide(slowFew, VisualQuality.high), isNull);
    });

    test('hızlı cihaz Dengeli\'den Yüksek\'e çıkar', () {
      expect(
        decide(frames(b60, fraction: 0.3), VisualQuality.balanced),
        VisualQuality.high,
      );
    });

    test('Pil dostu\'ndan Dengeli\'ye çıkar (tek kademe)', () {
      expect(
        decide(frames(b60, fraction: 0.3), VisualQuality.batterySaver),
        VisualQuality.balanced,
      );
    });

    test('Yüksek\'te kalır: çıkacak üst kademe yok', () {
      expect(decide(frames(b60, fraction: 0.3), VisualQuality.high), isNull);
    });

    test('orta hızda kademe değişmez (ölü bölge)', () {
      // p90 bütçenin %60'ı: çıkmak için fazla, inmek için az.
      for (final q in VisualQuality.values) {
        expect(decide(frames(b60, fraction: 0.6), q), isNull, reason: q.name);
      }
    });

    test('raster payı yoksa Yüksek\'e çıkılmaz', () {
      // UI hızlı ama raster bütçenin %45'i (> %40).
      final s = [
        for (var i = 0; i < 240; i++)
          FrameSample(buildMicros: 1000, rasterMicros: (b60 * 0.45).round()),
      ];
      expect(decide(s, VisualQuality.balanced), isNull);
    });

    test('takılma oranı aşılınca Yüksek\'ten Dengeli\'ye iner', () {
      expect(
        decide(frames(b60, fraction: 0.3, jank: 0.08), VisualQuality.high),
        VisualQuality.balanced,
      );
    });

    test('raster p90 eşiği aşılınca Yüksek\'ten iner', () {
      expect(
        decide(frames(b60, fraction: 0.9), VisualQuality.high),
        VisualQuality.balanced,
      );
    });

    test('Dengeli\'de de ağırsa Pil dostu\'na iner', () {
      expect(
        decide(frames(b60, fraction: 0.3, jank: 0.2), VisualQuality.balanced),
        VisualQuality.batterySaver,
      );
    });

    test('Pil dostu en alttır', () {
      expect(
        decide(frames(b60, fraction: 2), VisualQuality.batterySaver),
        isNull,
      );
    });

    test('tavan: inilen kademeye çıkılmaz', () {
      expect(
        decide(
          frames(b60, fraction: 0.3),
          VisualQuality.balanced,
          ceiling: VisualQuality.balanced,
        ),
        isNull,
      );
      expect(
        decide(
          frames(b60, fraction: 0.3),
          VisualQuality.batterySaver,
          ceiling: VisualQuality.batterySaver,
        ),
        isNull,
      );
    });

    group('120 Hz', () {
      test('bütçe yarıdır: 60 Hz\'de hızlı sayılan kare 120 Hz\'de değil', () {
        // 6 ms raster: 60 Hz'de %36 (çıkar), 120 Hz'de %72 (ölü bölge).
        final s = [
          for (var i = 0; i < 240; i++)
            const FrameSample(buildMicros: 1000, rasterMicros: 6000),
        ];
        expect(decide(s, VisualQuality.balanced), VisualQuality.high);
        expect(decide(s, VisualQuality.balanced, hz: 120), isNull);
      });

      test('Yüksek 120 Hz bütçesini tutturamazsa iner', () {
        final s = [
          for (var i = 0; i < 240; i++)
            const FrameSample(buildMicros: 1000, rasterMicros: 10000),
        ];
        expect(decide(s, VisualQuality.high), isNull);
        expect(decide(s, VisualQuality.high, hz: 120), VisualQuality.balanced);
      });

      test('Dengeli 60 kare/sn tutuyorsa hareket kesilmez', () {
        // 10 ms: 120 Hz bütçesini aşar, 60 Hz bütçesini aşmaz.
        final s = [
          for (var i = 0; i < 240; i++)
            const FrameSample(buildMicros: 1000, rasterMicros: 10000),
        ];
        expect(decide(s, VisualQuality.balanced, hz: 120), isNull);
        final slow = [
          for (var i = 0; i < 240; i++)
            const FrameSample(buildMicros: 1000, rasterMicros: 20000),
        ];
        expect(
          decide(slow, VisualQuality.balanced, hz: 120),
          VisualQuality.batterySaver,
        );
      });
    });
  });

  group('AutoQualityTracker', () {
    const hz = 60.0;
    const frame = Duration(microseconds: 16667);
    final fast = FrameSample(
      buildMicros: 1000,
      rasterMicros: (b60 * 0.2).round(),
    );
    final slow = FrameSample(buildMicros: 1000, rasterMicros: b60 * 2);

    /// [n] kare ekler; ilk değişikliği döner.
    VisualQuality? feed(
      AutoQualityTracker t,
      FrameSample s,
      int n, {
      required List<Duration> clock,
    }) {
      VisualQuality? changed;
      for (var i = 0; i < n; i++) {
        clock[0] += frame;
        changed ??= t.add(s, elapsed: clock[0], refreshRate: hz);
      }
      return changed;
    }

    test('öğrenilmiş kademe yoksa Dengeli\'den başlar', () {
      expect(AutoQualityTracker().current, VisualQuality.balanced);
      expect(
        AutoQualityTracker(start: VisualQuality.high).current,
        VisualQuality.high,
      );
    });

    test('açılıştaki ısınma süresi sayılmaz', () {
      final t = AutoQualityTracker();
      final clock = [Duration.zero];
      // 3 sn ≈ 180 kare: hepsi ısınmada.
      feed(t, slow, 170, clock: clock);
      expect(t.sampleCount, 0);
      feed(t, slow, 20, clock: clock);
      expect(t.sampleCount, greaterThan(0));
    });

    test('karar seyrek verilir: en az örnek dolmadan değişiklik yok', () {
      final t = AutoQualityTracker();
      final clock = [Duration.zero];
      feed(t, fast, 180, clock: clock); // ısınma
      expect(feed(t, fast, policy.minSamples - 1, clock: clock), isNull);
      expect(t.current, VisualQuality.balanced);
      expect(feed(t, fast, 1, clock: clock), VisualQuality.high);
      expect(t.current, VisualQuality.high);
      expect(t.sampleCount, 0, reason: 'kademe değişince tampon boşalır');
    });

    test('halka tampon pencere boyunu aşmaz', () {
      final t = AutoQualityTracker(start: VisualQuality.high);
      final clock = [Duration.zero];
      feed(t, fast, 180 + 1000, clock: clock);
      expect(t.sampleCount, policy.windowSize);
    });

    test('histerezis: Yüksek\'ten inince oturum boyunca geri çıkmaz', () {
      final t = AutoQualityTracker(start: VisualQuality.high);
      final clock = [Duration.zero];
      feed(t, fast, 180, clock: clock);
      expect(feed(t, slow, 400, clock: clock), VisualQuality.balanced);
      expect(t.ceiling, VisualQuality.balanced);
      // Cihaz yeniden hızlansa da Yüksek'e dönülmez.
      expect(feed(t, fast, 2000, clock: clock), isNull);
      expect(t.current, VisualQuality.balanced);
    });

    test('Dengeli\'de de ağırsa Pil dostu; sonra Dengeli\'ye de dönmez', () {
      final t = AutoQualityTracker();
      final clock = [Duration.zero];
      feed(t, fast, 180, clock: clock);
      expect(feed(t, slow, 400, clock: clock), VisualQuality.batterySaver);
      expect(feed(t, fast, 2000, clock: clock), isNull);
      expect(t.current, VisualQuality.batterySaver);
    });

    test('kademe değişince yerleşme süresi sayılmaz', () {
      final t = AutoQualityTracker();
      final clock = [Duration.zero];
      feed(t, fast, 180, clock: clock);
      expect(feed(t, fast, policy.minSamples, clock: clock), isNotNull);
      // Yerleşme (2 sn ≈ 120 kare) boyunca örnek alınmaz.
      feed(t, slow, 100, clock: clock);
      expect(t.sampleCount, 0);
    });

    test('kalıcı tavan: başlangıç tavanı aşmaz, tavanın üstüne çıkılmaz', () {
      // Kapanırken Yüksek kaydedilmiş, sonra inilmiş: tavan geçerli.
      final t = AutoQualityTracker(
        start: VisualQuality.high,
        ceiling: VisualQuality.balanced,
      );
      expect(t.current, VisualQuality.balanced);
      expect(t.ceiling, VisualQuality.balanced);
      final clock = [Duration.zero];
      feed(t, fast, 180, clock: clock);
      expect(feed(t, fast, 2000, clock: clock), isNull);
      expect(t.current, VisualQuality.balanced);

      final low = AutoQualityTracker(ceiling: VisualQuality.batterySaver);
      expect(low.current, VisualQuality.batterySaver);
    });

    test('resume: tampon boşalır, ilk karenin anından yerleşme sayılmaz', () {
      final t = AutoQualityTracker();
      final clock = [Duration.zero];
      feed(t, fast, 180 + 50, clock: clock);
      expect(t.sampleCount, greaterThan(0));
      t.resume();
      expect(t.sampleCount, 0);
      // Ölçüm bir süre durmuştu: saat ilerledi.
      clock[0] += const Duration(seconds: 30);
      feed(t, fast, 100, clock: clock); // < 2 sn
      expect(t.sampleCount, 0);
      feed(t, fast, 40, clock: clock);
      expect(t.sampleCount, greaterThan(0));
    });

    test('resume ölçüm hiç başlamadıysa ısınmayı değiştirmez', () {
      final t = AutoQualityTracker()..resume();
      final clock = [Duration.zero];
      feed(t, fast, 170, clock: clock);
      expect(t.sampleCount, 0, reason: 'ısınma (3 sn)');
      feed(t, fast, 20, clock: clock);
      expect(t.sampleCount, greaterThan(0));
    });

    test('her kare kendi anıyla: toplu gelen karelerin ısınmadakileri '
        'atılır', () {
      final t = AutoQualityTracker();
      // Tek toplu bildirim: ilk kare 0 sn, sonraki kareler 1/60 sn arayla.
      for (var i = 0; i < 300; i++) {
        t.add(fast, elapsed: frame * i, refreshRate: hz);
      }
      // 3 sn ≈ 180 kare ısınma; geri kalanı sayılır.
      expect(t.sampleCount, inInclusiveRange(119, 121));
    });
  });

  group('kalıcı tavan', () {
    final since = DateTime.utc(2026, 12, 15, 12);
    final stored = AutoQualityCeiling(
      tier: VisualQuality.balanced,
      since: since,
    );

    test('bekleme süresi 7 gündür', () {
      expect(policy.ceilingRetry, const Duration(days: 7));
    });

    for (final (name, ceiling, now, expected) in [
      ('kayıt yok', null, since, VisualQuality.high),
      ('hemen sonra', stored, since, VisualQuality.balanced),
      (
        '6 gün 23 sa sonra',
        stored,
        since.add(const Duration(days: 6, hours: 23)),
        VisualQuality.balanced,
      ),
      (
        '7 gün sonra yeniden denenir',
        stored,
        since.add(const Duration(days: 7)),
        VisualQuality.high,
      ),
      (
        'saat geri alındı',
        stored,
        since.subtract(const Duration(hours: 1)),
        VisualQuality.high,
      ),
    ]) {
      test(name, () {
        expect(policy.activeCeiling(ceiling, now), expected);
      });
    }

    test('Pil dostu tavanı', () {
      expect(
        policy.activeCeiling(
          AutoQualityCeiling(tier: VisualQuality.batterySaver, since: since),
          since.add(const Duration(days: 1)),
        ),
        VisualQuality.batterySaver,
      );
    });

    test('capped', () {
      expect(
        AutoQualityPolicy.capped(VisualQuality.high, VisualQuality.balanced),
        VisualQuality.balanced,
      );
      expect(
        AutoQualityPolicy.capped(
          VisualQuality.batterySaver,
          VisualQuality.balanced,
        ),
        VisualQuality.batterySaver,
      );
    });

    test('eşitlik', () {
      expect(
        stored,
        AutoQualityCeiling(
          tier: VisualQuality.balanced,
          since: since.toLocal(),
        ),
      );
      expect(stored.hashCode, isA<int>());
      expect(stored.toString(), contains('balanced'));
    });
  });

  group('VisualQualityPreference', () {
    test('Otomatik dışındakiler bir kademeye karşılık gelir', () {
      expect(VisualQualityPreference.auto.fixed, isNull);
      for (final q in VisualQuality.values) {
        final p = VisualQualityPreference.of(q);
        expect(p.fixed, q);
        expect(p.name, q.name, reason: 'kayıtlı adlar önceki sürümle aynı');
      }
    });

    test('saklanan addan okunur', () {
      for (final p in VisualQualityPreference.values) {
        expect(VisualQualityPreference.tryParse(p.name), p);
      }
      expect(VisualQualityPreference.tryParse('yok'), isNull);
      expect(VisualQualityPreference.tryParse(null), isNull);
    });
  });
}
