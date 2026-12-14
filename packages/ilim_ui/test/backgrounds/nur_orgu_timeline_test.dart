import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// Tuvaldeki `keyTimes` değerleri dört basamağa yuvarlanmıştır
/// (ör. 0.1667 × 36 = 6.0012); karşılaştırmalar bu payla yapılır.
const double _keyTol = 0.005;

void main() {
  final timeline = NurOrguTimeline();
  const step = 0.05;
  final samples = [
    for (var i = 0; i * step < IyNurOrguTokens.cycle; i++) i * step,
  ];

  group('biçim aralıkları (tuval keyTimes × 36 sn)', () {
    test('halka 0–9,6 ve 22–29,8; yol 7–14,5 ve 28–34,5; süpürme 16–23', () {
      List<(double, double)> w(NurOrguForm f) => [
        for (final x in timeline.windowsOf(f)) (x.start, x.end),
      ];
      expect(w(NurOrguForm.ring), [(0.0, 9.6), (22.0, 29.8)]);
      expect(w(NurOrguForm.path), [(7.0, 14.5), (28.0, 34.5)]);
      expect(w(NurOrguForm.sweep), [(16.0, 23.0)]);
    });

    test('üst üste binme yalnızca 7–9,6, 22–23 ve 28–29,8', () {
      expect(
        [for (final o in timeline.overlaps) (o.start, o.end)],
        [(7.0, 9.6), (22.0, 23.0), (28.0, 29.8)],
      );
    });
  });

  group('50 ms adımla tam döngü', () {
    test('aynı anda en çok iki biçim', () {
      for (final t in samples) {
        final forms = timeline.formsAt(t);
        expect(forms.length, lessThanOrEqualTo(2), reason: 't=$t: $forms');
      }
    });

    test('dört biçimin hepsi görünür ve ana biçimler sırayla gelir', () {
      final seen = <NurOrguForm>{};
      final starts = <NurOrguForm>[];
      var previous = timeline.formsAt(samples.last);
      for (final t in samples) {
        final now = timeline.formsAt(t);
        seen.addAll(now);
        for (final f in now.difference(previous)) {
          if (f != NurOrguForm.sparkle) starts.add(f);
        }
        previous = now;
      }
      expect(seen, NurOrguForm.values.toSet());
      expect(starts, [
        NurOrguForm.ring,
        NurOrguForm.path,
        NurOrguForm.sweep,
        NurOrguForm.ring,
        NurOrguForm.path,
      ]);
    });

    test('yıldız parıltısı boşlukları doldurur: tek biçim varken açık', () {
      for (final t in samples) {
        final main = timeline.formsAt(t).difference({
          NurOrguForm.sparkle,
        }).length;
        if (main == 2) {
          expect(timeline.sparkleAt(t), 0, reason: 't=$t');
        }
      }
      // Işıksız boşluklarda (14,5–16 ve 34,5–36) yalnızca parıltı vardır.
      for (final t in [15.0, 35.0]) {
        expect(timeline.formsAt(t), {NurOrguForm.sparkle});
        expect(timeline.frameAt(t).hasLight, isFalse);
      }
      // Tek biçim varken parıltı tam açık.
      expect(timeline.sparkleAt(4), 1);
      expect(timeline.sparkleAt(19), 1);
    });

    test('parıltı üst üste binmeye yaklaşırken yumuşakça söner', () {
      const fade = IyNurOrguTokens.sparkleFade;
      expect(timeline.sparkleAt(7 - fade / 2), closeTo(0.5, 1e-9));
      expect(timeline.sparkleAt(9.6 + fade / 2), closeTo(0.5, 1e-9));
      expect(timeline.sparkleAt(7 - fade), closeTo(1, 1e-9));
    });

    test('döngü 36 sn sonra yinelenir', () {
      for (final t in [0.3, 8.0, 19.0, 33.3]) {
        expect(timeline.formsAt(t), timeline.formsAt(t + 36));
        expect(timeline.frameAt(t).sparkle, timeline.frameAt(t + 72).sparkle);
      }
    });
  });

  group('ışıklar tuval değerleriyle', () {
    test('halka: 6 sn\'de 0 → 780; 0,15 sn\'de tam parlak, sonra söner', () {
      final f = timeline.frameAt(3);
      // 0, 1,8 sn'de çıkan iki halka görünür (3,6'daki henüz başlamadı).
      expect(f.rings, hasLength(2));
      expect(f.rings.first.radius, closeTo(390, 1e-9));
      expect(f.rings.first.x, 324);
      expect(f.rings.first.y, 180);
      final peak = timeline.frameAt(IyNurOrguTokens.ringRise);
      expect(peak.rings.single.opacity, closeTo(1, 1e-9));
      final late = timeline.frameAt(22 + 6 - 0.001);
      expect(late.rings.first.radius, closeTo(720, 0.2));
      expect(late.rings.first.x, 108);
    });

    test('yol ışığı: (-50,468) → (180,468), 7–10,5 sn, 0,5 sn belirme', () {
      final f = timeline.frameAt(8.75);
      final blob = f.blobs.single;
      expect(blob.x, closeTo(65, 1e-9));
      expect(blob.y, 468);
      expect(blob.radius, 46);
      expect(blob.opacity, 1);
      expect(timeline.frameAt(7.25).blobs.single.opacity, closeTo(0.5, 1e-9));
      // 10,5'te üç dala ayrılır.
      expect(timeline.frameAt(12).blobs, hasLength(3));
    });

    test('süpürme: x -520 → 640, 16–23 sn, 0,8 sn belirme', () {
      expect(timeline.frameAt(19.5).sweep!.x, closeTo(60, 1e-9));
      expect(timeline.frameAt(19.5).sweep!.opacity, 1);
      expect(timeline.frameAt(16.4).sweep!.opacity, closeTo(0.5, 1e-9));
      expect(timeline.frameAt(23.5).sweep, isNull);
    });

    test('Nur yıldızı darbesi her halka çıkışında: başta 0, '
        'pulseRise anında tepe, pulseFall anında biter', () {
      const rise = IyNurOrguTokens.pulseRise;
      const fall = IyNurOrguTokens.pulseFall;
      for (final r in IyNurOrguTokens.rings) {
        final pulse = [
          for (final d in [0.0, rise / 2, rise, fall])
            timeline.frameAt(r.start + d).starPulse[r.star],
        ];
        expect(pulse[0], closeTo(0, 1e-9), reason: 'halka ${r.start}');
        // Eğri simetrik: yükselmenin ortasında yarı yol.
        expect(pulse[1], closeTo(0.5, 1e-3), reason: 'halka ${r.start}');
        expect(pulse[2], closeTo(1, 1e-9), reason: 'halka ${r.start}');
        expect(pulse[3], 0, reason: 'halka ${r.start}');
      }
      // Son halkadan sonra darbe yok.
      expect(timeline.frameAt(3.6 + fall + 0.1).starPulse[0], 0);
      expect(timeline.frameAt(23.8 + fall + 0.1).starPulse[1], 0);
      expect(timeline.frameAt(10).starPulse, [0, 0]);
    });

    test('darbe yumuşak eğriyle: uçlarda yavaş, ani sıçrama yok', () {
      const rise = IyNurOrguTokens.pulseRise;
      const fall = IyNurOrguTokens.pulseFall;
      // Doğrusal eğride rise/10 anında 0,1 olurdu; yumuşak eğri ucta yavaştır.
      expect(timeline.frameAt(rise / 10).starPulse[0], lessThan(0.05));
      expect(
        timeline.frameAt(fall - (fall - rise) / 10).starPulse[0],
        lessThan(0.05),
      );
      expect(
        timeline.frameAt(rise + (fall - rise) / 10).starPulse[0],
        greaterThan(0.95),
      );
    });

    test('kullanıcı kararı 2026-12-14: darbe tuvaldekinin en çok yarısı '
        'genlikte ve daha yavaş', () {
      // Tuval: tepe ölçek 1,09; 0,35 sn'de doğrusal yükselme, 1,2 sn'de biter.
      const canvasScale = 1.09;
      const canvasRise = 0.35;
      const canvasFall = 1.2;
      expect(
        IyNurOrguTokens.pulseScale - 1,
        lessThanOrEqualTo((canvasScale - 1) / 2 + 1e-12),
      );
      expect(IyNurOrguTokens.pulseScale, greaterThan(1));
      expect(IyNurOrguTokens.pulseRise, greaterThan(canvasRise));
      expect(IyNurOrguTokens.pulseFall, greaterThan(canvasFall));
      // Aynı yıldızın art arda halkaları (1,8 sn arayla) ayrı darbe verir.
      expect(IyNurOrguTokens.pulseFall, lessThanOrEqualTo(1.8));
      // 50 ms'de ölçek değişimi tuvalin doğrusal yükselmesinin en çok yarısı.
      const canvasStep = (canvasScale - 1) * step / canvasRise;
      var maxStep = 0.0;
      double grow(double t) =>
          1 +
          (IyNurOrguTokens.pulseScale - 1) * timeline.frameAt(t).starPulse[0];
      for (var i = 1; i < samples.length; i++) {
        final change = (grow(samples[i]) - grow(samples[i - 1])).abs();
        if (change > maxStep) maxStep = change;
      }
      expect(maxStep, greaterThan(0));
      expect(maxStep, lessThanOrEqualTo(canvasStep / 2));
    });

    test('tuvalin yuvarlanmış keyTimes değerleri tokenlarla uyumlu', () {
      expect(0.1667 * 36, closeTo(6, _keyTol));
      expect(0.2167 * 36, closeTo(7.8, _keyTol));
      expect(0.2917 * 36, closeTo(10.5, _keyTol));
      expect(0.4028 * 36, closeTo(14.5, _keyTol));
      expect(0.6389 * 36, closeTo(23, _keyTol));
      expect(0.8278 * 36, closeTo(29.8, _keyTol));
      expect(0.9583 * 36, closeTo(34.5, _keyTol));
    });
  });

  group('semboller', () {
    test('faset yıldız: .45 → .8 → .45 (keyTimes .38/.5/.62), döngü 1,8 kat '
        'uzun, parıltıyla', () {
      const k = IyNurOrguTokens.twinkleSlowdown;
      expect(k, 1.8);
      const s = NurOrguBlinkSpec(x: 0, y: 0, period: 10, offset: 0);
      expect(NurOrguTimeline.twinkleOpacity(s, 2 * k, 1), closeTo(0.45, 1e-9));
      expect(NurOrguTimeline.twinkleOpacity(s, 5 * k, 1), closeTo(0.8, 1e-9));
      expect(
        NurOrguTimeline.twinkleOpacity(s, 4.4 * k, 1),
        closeTo(0.625, 1e-9),
      );
      expect(NurOrguTimeline.twinkleOpacity(s, 5 * k, 0), closeTo(0.45, 1e-9));
      // Tepe artık 5 sn'de değil (tuval), 9 sn'de.
      expect(NurOrguTimeline.twinkleOpacity(s, 5, 1), closeTo(0.45, 1e-9));
      expect(
        NurOrguTimeline.twinkleOpacity(s, 10 * k + 5 * k, 1),
        closeTo(0.8, 1e-9),
      );
      // begin="-offset": öteleme döngüyü öne alır (o da 1,8 kat uzar).
      const o = NurOrguBlinkSpec(x: 0, y: 0, period: 10, offset: 3);
      expect(NurOrguTimeline.twinkleOpacity(o, 2 * k, 1), closeTo(0.8, 1e-9));
    });

    test('kullanıcı kararı 2026-12-14: parıltı en az 1,5 kat yavaş, genliği '
        'azaltılmış; yıldızlar zemine kaynaşık ama görünür', () {
      // Tuval: .3 → 1, yükselme döngünün .08'i, çarpan yok.
      const canvasAmplitude = 1 - 0.3;
      const canvasRamp = 0.5 - 0.42;
      const k = IyNurOrguTokens.twinkleKeyTimes;
      expect(IyNurOrguTokens.twinkleSlowdown, greaterThanOrEqualTo(1.5));
      expect(
        (k[1] - k[0]) * IyNurOrguTokens.twinkleSlowdown,
        greaterThanOrEqualTo(2 * canvasRamp),
      );
      expect(
        (k[2] - k[1]) * IyNurOrguTokens.twinkleSlowdown,
        greaterThanOrEqualTo(2 * canvasRamp),
      );
      expect(
        IyNurOrguTokens.twinklePeak - IyNurOrguTokens.twinkleBase,
        lessThanOrEqualTo(canvasAmplitude / 2 + 1e-12),
      );
      // Genel saydamlık düşük ama yıldız kaybolmaz.
      for (final o in [
        IyNurOrguTokens.nurStarOpacity,
        IyNurOrguTokens.facetStarOpacity,
      ]) {
        expect(o, lessThan(1));
        expect(o, greaterThanOrEqualTo(0.6));
      }
      expect(
        IyNurOrguTokens.facetStarOpacity * IyNurOrguTokens.twinkleBase,
        greaterThanOrEqualTo(0.3),
      );
      expect(IyNurOrguTokens.starBlend, inInclusiveRange(0.3, 0.4));
    });

    test('hatem: .35 → .9 → .35', () {
      const h = NurOrguBlinkSpec(x: 0, y: 0, period: 7, offset: 0);
      expect(NurOrguTimeline.hatemOpacity(h, 0), closeTo(0.35, 1e-9));
      expect(NurOrguTimeline.hatemOpacity(h, 3.5), closeTo(0.9, 1e-9));
    });

    test('Nur yıldızı 300 sn\'de bir tur (tuvalde 120; en az 2 kat yavaş); '
        'küçüğü ters döner', () {
      const turn = IyNurOrguTokens.nurStarTurn;
      expect(turn, 300);
      expect(turn, greaterThanOrEqualTo(2 * 120));
      final big = IyNurOrguTokens.nurStars[0];
      final small = IyNurOrguTokens.nurStars[1];
      expect(
        NurOrguTimeline.starTurn(big, turn / 4),
        closeTo(3.14159265 / 2, 1e-6),
      );
      expect(
        NurOrguTimeline.starTurn(small, turn / 4),
        closeTo(-3.14159265 / 2, 1e-6),
      );
      expect(NurOrguTimeline.starTurn(big, turn), closeTo(0, 1e-9));
    });

    test('aurora: yarım döngüde tam öteleme, başta ve sonda sıfır', () {
      final a = IyNurOrguTokens.aurora[0];
      expect(NurOrguTimeline.auroraOffset(a, 0), (0.0, 0.0));
      final (dx, dy) = NurOrguTimeline.auroraOffset(a, a.period / 2);
      expect(dx, closeTo(40, 1e-4));
      expect(dy, closeTo(30, 1e-4));
      // Eğri simetrik: çeyrekte yarı yol.
      final (qx, _) = NurOrguTimeline.auroraOffset(a, a.period / 4);
      expect(qx, closeTo(20, 1e-3));
    });
  });
}
