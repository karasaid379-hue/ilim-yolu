/// Nur Örgüsü ışık döngüsü (saf Dart): verilen anda hangi ışığın nerede ve ne
/// parlaklıkta olduğunu hesaplar. Çizim `NurOrguPainter` içindedir.
library;

import 'dart:math' as math;

import '../tokens/iy_nur_orgu.dart';

/// Kafeste yayılan dört ışık biçimi.
enum NurOrguForm {
  /// Halka dalgası (Nur yıldızından yayılır).
  ring,

  /// Yol ışığı (kafes çizgileri boyunca ilerler).
  path,

  /// Şerit süpürmesi.
  sweep,

  /// Yıldız parıltısı (kafes düğümlerindeki faset yıldızlar).
  sparkle,
}

/// Bir biçimin döngü içindeki etkin aralığı `(start, end)` (açık aralık).
typedef NurOrguWindow = ({double start, double end});

/// Anlık halka ışığı.
class NurOrguRingLight {
  /// Halka.
  const NurOrguRingLight(this.x, this.y, this.radius, this.opacity);

  /// Merkez, yarıçap ve saydamlık.
  final double x, y, radius, opacity;
}

/// Anlık yol ışığı lekesi.
class NurOrguBlobLight {
  /// Leke.
  const NurOrguBlobLight(this.x, this.y, this.radius, this.opacity);

  /// Merkez, yarıçap ve saydamlık.
  final double x, y, radius, opacity;
}

/// Anlık şerit süpürmesi: döndürülmüş karede sol kenar ve saydamlık.
class NurOrguSweepLight {
  /// Şerit.
  const NurOrguSweepLight(this.x, this.opacity);

  /// Sol kenar ve saydamlık.
  final double x, opacity;
}

/// Bir andaki bütün ışık durumu.
class NurOrguFrame {
  /// Kare.
  const NurOrguFrame({
    required this.time,
    required this.rings,
    required this.blobs,
    required this.sweep,
    required this.starPulse,
    required this.sparkle,
    required this.forms,
  });

  /// Döngü içindeki an (sn, `0 ≤ time < cycle`).
  final double time;

  /// Görünen halkalar (saydamlığı sıfırdan büyük).
  final List<NurOrguRingLight> rings;

  /// Görünen yol ışıkları.
  final List<NurOrguBlobLight> blobs;

  /// Görünen şerit (yoksa `null`).
  final NurOrguSweepLight? sweep;

  /// Her Nur yıldızının darbesi (0 sakin, 1 tepe).
  final List<double> starPulse;

  /// Yıldız parıltısının açıklığı (0 kapalı, 1 tam).
  final double sparkle;

  /// O an etkin biçimler.
  final Set<NurOrguForm> forms;

  /// Kafesi aydınlatan bir ışık var mı.
  bool get hasLight => rings.isNotEmpty || blobs.isNotEmpty || sweep != null;
}

/// 36 saniyelik Nur Örgüsü döngüsü.
///
/// Sıra: halka dalgası (0–9,6) → yol ışığı (7–14,5) → şerit süpürmesi
/// (16–23) → halka dalgası (22–29,8) → yol ışığı (28–34,5). Yıldız parıltısı
/// bu üç biçimden ikisinin üst üste geldiği aralıklarda söner, kalan
/// boşlukları doldurur; böylece aynı anda en çok iki biçim görünür.
class NurOrguTimeline {
  /// Tokenlardaki döngü.
  NurOrguTimeline() {
    _windows = {
      NurOrguForm.ring: _merge([
        for (final r in IyNurOrguTokens.rings)
          (start: r.start, end: r.start + IyNurOrguTokens.ringDuration),
      ]),
      NurOrguForm.path: _merge([
        for (final p in IyNurOrguTokens.paths) (start: p.start, end: p.end),
      ]),
      NurOrguForm.sweep: [
        (start: IyNurOrguTokens.sweep.start, end: IyNurOrguTokens.sweep.end),
      ],
    };
    final main = _windows.values.toList();
    final busy = <NurOrguWindow>[];
    for (var i = 0; i < main.length; i++) {
      for (var j = i + 1; j < main.length; j++) {
        for (final a in main[i]) {
          for (final b in main[j]) {
            final s = math.max(a.start, b.start);
            final e = math.min(a.end, b.end);
            if (s < e) busy.add((start: s, end: e));
          }
        }
      }
    }
    _busy = _merge(busy);
  }

  /// Ortak örnek.
  static final NurOrguTimeline standard = NurOrguTimeline();

  /// Döngü süresi (sn).
  double get cycle => IyNurOrguTokens.cycle;

  late final Map<NurOrguForm, List<NurOrguWindow>> _windows;
  late final List<NurOrguWindow> _busy;

  /// Halka, yol ve süpürmenin birleştirilmiş etkin aralıkları.
  List<NurOrguWindow> windowsOf(NurOrguForm form) {
    assert(form != NurOrguForm.sparkle, 'parıltı aralığı türetilir');
    return List.unmodifiable(_windows[form]!);
  }

  /// Ana biçimlerden ikisinin üst üste geldiği aralıklar.
  List<NurOrguWindow> get overlaps => List.unmodifiable(_busy);

  /// Mutlak süreyi (sn) döngü içine indirger.
  double local(double seconds) {
    final m = seconds % cycle;
    return m < 0 ? m + cycle : m;
  }

  static List<NurOrguWindow> _merge(List<NurOrguWindow> input) {
    final sorted = [...input]..sort((a, b) => a.start.compareTo(b.start));
    final out = <NurOrguWindow>[];
    for (final w in sorted) {
      if (out.isNotEmpty && w.start <= out.last.end) {
        final last = out.removeLast();
        out.add((start: last.start, end: math.max(last.end, w.end)));
      } else {
        out.add(w);
      }
    }
    return out;
  }

  bool _inside(List<NurOrguWindow> windows, double t) =>
      windows.any((w) => w.start < t && t < w.end);

  /// Yıldız parıltısının açıklığı: üst üste binme aralıklarının içinde 0,
  /// onlardan [IyNurOrguTokens.sparkleFade] uzaklaştıkça 1'e çıkar.
  double sparkleAt(double seconds) {
    final t = local(seconds);
    var distance = double.infinity;
    for (final w in _busy) {
      final double d;
      if (t >= w.start && t <= w.end) {
        d = 0;
      } else if (t < w.start) {
        d = math.min(w.start - t, t + cycle - w.end);
      } else {
        d = math.min(t - w.end, w.start + cycle - t);
      }
      distance = math.min(distance, d);
    }
    if (distance.isInfinite) return 1;
    return (distance / IyNurOrguTokens.sparkleFade).clamp(0.0, 1.0);
  }

  /// Verilen anda etkin biçimler.
  Set<NurOrguForm> formsAt(double seconds) {
    final t = local(seconds);
    return {
      for (final e in _windows.entries)
        if (_inside(e.value, t)) e.key,
      if (sparkleAt(t) > 0) NurOrguForm.sparkle,
    };
  }

  /// Halkanın çıktığı andan itibaren geçen süre ([d], sn) için yıldız darbesi:
  /// [IyNurOrguTokens.pulseEase] eğrisiyle yükselir ve söner (iki uçta
  /// yumuşak, ani sıçrama yok).
  static double _pulse(double d) {
    const rise = IyNurOrguTokens.pulseRise;
    const fall = IyNurOrguTokens.pulseFall;
    const ease = IyNurOrguTokens.pulseEase;
    if (d < 0 || d >= fall) return 0;
    if (d < rise) return _cubicEase(d / rise, ease);
    return 1 - _cubicEase((d - rise) / (fall - rise), ease);
  }

  /// Yükselme ve sönmeli saydamlık: [d] başlangıçtan geçen, [length] toplam,
  /// [fade] iki uçtaki geçiş süresi.
  static double _plateau(double d, double length, double fade) {
    if (d <= 0 || d >= length) return 0;
    if (d < fade) return d / fade;
    if (d > length - fade) return (length - d) / fade;
    return 1;
  }

  /// Verilen andaki ışıklar.
  NurOrguFrame frameAt(double seconds) {
    final t = local(seconds);
    final stars = IyNurOrguTokens.nurStars;

    final rings = <NurOrguRingLight>[];
    final pulse = List<double>.filled(stars.length, 0);
    for (final r in IyNurOrguTokens.rings) {
      var d = t - r.start;
      if (d < 0) d += cycle;
      final star = stars[r.star];
      pulse[r.star] = math.max(pulse[r.star], _pulse(d));
      const dur = IyNurOrguTokens.ringDuration;
      const rise = IyNurOrguTokens.ringRise;
      if (d <= 0 || d >= dur) continue;
      final opacity = d < rise ? d / rise : 1 - (d - rise) / (dur - rise);
      if (opacity <= 0) continue;
      rings.add(
        NurOrguRingLight(star.x, star.y, star.ringRadius * d / dur, opacity),
      );
    }

    final blobs = <NurOrguBlobLight>[];
    for (final p in IyNurOrguTokens.paths) {
      final length = p.end - p.start;
      final d = t - p.start;
      final opacity = _plateau(d, length, IyNurOrguTokens.blobFade);
      if (opacity <= 0) continue;
      final u = d / length;
      blobs.add(
        NurOrguBlobLight(
          p.from.$1 + (p.to.$1 - p.from.$1) * u,
          p.from.$2 + (p.to.$2 - p.from.$2) * u,
          p.radius,
          opacity,
        ),
      );
    }

    const s = IyNurOrguTokens.sweep;
    final sd = t - s.start;
    final sweepOpacity = _plateau(sd, s.end - s.start, s.fade);
    final sweep = sweepOpacity > 0
        ? NurOrguSweepLight(
            s.fromX + (s.toX - s.fromX) * sd / (s.end - s.start),
            sweepOpacity,
          )
        : null;

    return NurOrguFrame(
      time: t,
      rings: rings,
      blobs: blobs,
      sweep: sweep,
      starPulse: pulse,
      sparkle: sparkleAt(t),
      forms: formsAt(t),
    );
  }

  /// Faset yıldızın saydamlığı; parıltı [sparkle] ile açılıp kapanır. Döngü
  /// ve öteleme [IyNurOrguTokens.twinkleSlowdown] kadar uzar.
  static double twinkleOpacity(
    NurOrguBlinkSpec star,
    double seconds,
    double sparkle,
  ) {
    const base = IyNurOrguTokens.twinkleBase;
    const peak = IyNurOrguTokens.twinklePeak;
    const k = IyNurOrguTokens.twinkleKeyTimes;
    final slowed = seconds / IyNurOrguTokens.twinkleSlowdown;
    final u = ((slowed + star.offset) % star.period) / star.period;
    final double raw;
    if (u <= k[0] || u >= k[2]) {
      raw = base;
    } else if (u < k[1]) {
      raw = base + (peak - base) * (u - k[0]) / (k[1] - k[0]);
    } else {
      raw = peak - (peak - base) * (u - k[1]) / (k[2] - k[1]);
    }
    return base + (raw - base) * sparkle;
  }

  /// Hatemin saydamlığı (döngü başında ve sonunda en düşük, ortada tepe).
  static double hatemOpacity(NurOrguBlinkSpec hatem, double seconds) {
    final lo = IyNurOrguTokens.hatemOpacity[0];
    final hi = IyNurOrguTokens.hatemOpacity[1];
    final u = ((seconds + hatem.offset) % hatem.period) / hatem.period;
    final tri = 1 - (2 * u - 1).abs();
    return lo + (hi - lo) * tri;
  }

  /// Nur yıldızının dönüş açısı (radyan, saat yönü pozitif).
  static double starTurn(NurOrguStarSpec star, double seconds) {
    const turn = IyNurOrguTokens.nurStarTurn;
    return star.spin * 2 * math.pi * ((seconds % turn) / turn);
  }

  /// Aurora lekesinin ötelemesi: döngünün ilk yarısında gider, ikincisinde
  /// döner; her yarıda `auroraEase` eğrisi.
  static (double, double) auroraOffset(NurOrguAuroraSpec a, double seconds) {
    final u = (seconds % a.period) / a.period;
    final half = u < 0.5 ? u * 2 : 2 - u * 2;
    final e = _cubicEase(half, IyNurOrguTokens.auroraEase);
    return (a.dx * e, a.dy * e);
  }

  /// CSS/SVG `cubic-bezier(x1, y1, x2, y2)` eğrisi; [p] = `[x1, y1, x2, y2]`.
  static double _cubicEase(double x, List<double> p) {
    if (x <= 0) return 0;
    if (x >= 1) return 1;
    double bez(double a, double b, double m) =>
        3 * a * (1 - m) * (1 - m) * m + 3 * b * (1 - m) * m * m + m * m * m;
    var lo = 0.0;
    var hi = 1.0;
    var m = x;
    for (var i = 0; i < 40; i++) {
      m = (lo + hi) / 2;
      final v = bez(p[0], p[2], m);
      if ((v - x).abs() < 1e-7) break;
      if (v < x) {
        lo = m;
      } else {
        hi = m;
      }
    }
    return bez(p[1], p[3], m);
  }
}
