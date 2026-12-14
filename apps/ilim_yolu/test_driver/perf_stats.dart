/// Performans sürücülerinin ortak kare istatistikleri.
library;

import 'package:flutter_driver/flutter_driver.dart';

/// 60 Hz kare bütçesi (µs).
const int kFrameBudgetMicros = 16667;

/// Başlangıç anı ve süresi (µs).
typedef Span = ({int start, int duration});

/// Bir kayıttaki UI (build) ve raster kareleri.
class FrameSpans {
  /// Kareleri [origin] başlangıcına göre tutar.
  FrameSpans(this.build, this.raster, this.origin);

  /// Zaman çizelgesindeki `Frame` ve `GPURasterizer::Draw` olaylarından.
  factory FrameSpans.fromTimeline(Timeline timeline) {
    final build = _spans(timeline, 'Frame');
    final raster = _spans(timeline, 'GPURasterizer::Draw');
    return FrameSpans(build, raster, build.isEmpty ? 0 : build.first.start);
  }

  /// `FrameTiming` listelerinden (`build_us`, `raster_us`, `vsync_us`).
  /// Build ve raster aynı kareye aittir; başlangıç olarak vsync alınır.
  factory FrameSpans.fromFrameTimings(Map<String, dynamic> json) {
    List<int> ints(String key) =>
        (json[key] as List<dynamic>).cast<num>().map((n) => n.toInt()).toList();
    final build = ints('build_us');
    final raster = ints('raster_us');
    final vsync = ints('vsync_us');
    final b = <Span>[], r = <Span>[];
    for (var i = 0; i < vsync.length; i++) {
      b.add((start: vsync[i], duration: build[i]));
      r.add((start: vsync[i], duration: raster[i]));
    }
    return FrameSpans(b, r, vsync.isEmpty ? 0 : vsync.first);
  }

  /// UI iş parçacığı kareleri.
  final List<Span> build;

  /// Raster iş parçacığı kareleri.
  final List<Span> raster;

  /// İlk karenin başlangıcı; pencereler buna göredir.
  final int origin;

  /// [fromSec]–[toSec] aralığında başlayan kareler.
  FrameSpans window(double fromSec, double toSec) {
    final from = origin + (fromSec * 1e6).round();
    final to = origin + (toSec * 1e6).round();
    bool inside(Span s) => s.start >= from && s.start < to;
    return FrameSpans(
      build.where(inside).toList(),
      raster.where(inside).toList(),
      from,
    );
  }

  /// Özet: kare sayısı, süre, fps, build/raster dağılımı, kaçan kare.
  Map<String, Object?> toJson() {
    final seconds = build.length < 2
        ? 0.0
        : (build.last.start - build.first.start) / 1e6;
    return {
      'kare_sayisi': build.length,
      'raster_sayisi': raster.length,
      'sure_sn': _round(seconds),
      'fps': seconds == 0 ? null : _round((build.length - 1) / seconds),
      'build_ms': _stats(build),
      'raster_ms': _stats(raster),
      'kacan_kare_build': build
          .where((s) => s.duration > kFrameBudgetMicros)
          .length,
      'kacan_kare_raster': raster
          .where((s) => s.duration > kFrameBudgetMicros)
          .length,
    };
  }
}

Map<String, Object?> _stats(List<Span> spans) {
  if (spans.isEmpty) return const {};
  final ms = spans.map((s) => s.duration / 1000).toList()..sort();
  double p(double q) => _round(ms[((ms.length - 1) * q / 100).round()]);
  return {
    'ort': _round(ms.reduce((a, b) => a + b) / ms.length),
    'p90': p(90),
    'p95': p(95),
    'p99': p(99),
    'en_kotu': _round(ms.last),
  };
}

double _round(double v) => (v * 100).roundToDouble() / 100;

/// `B`/`E` çiftlerini eşler (TimelineSummary ile aynı yöntem).
List<Span> _spans(Timeline timeline, String name) {
  final result = <Span>[];
  TimelineEvent? begin;
  for (final event in timeline.events ?? const <TimelineEvent>[]) {
    if (event.name != name) continue;
    if (event.phase == 'B' || event.phase == 'b') {
      begin = event;
    } else if (begin != null) {
      final start = begin.timestampMicros!;
      result.add((start: start, duration: event.timestampMicros! - start));
      begin = null;
    }
  }
  return result;
}
