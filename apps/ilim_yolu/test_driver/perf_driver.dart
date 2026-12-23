/// `integration_test/gallery_perf_test.dart` ve `round_perf_test.dart` için
/// sürücü.
///
/// Her zaman çizelgesini [TimelineSummary] ile özetler ve `build/perf/`
/// altına `<anahtar>.timeline_summary.json` (Flutter özeti) ile
/// `<anahtar>.timeline.json` olarak yazar. `ozet.json` her kayıt için kare
/// build/raster ortalama, p90, p95, p99, en kötü, kaçan kare, toplam kare ve
/// saniyedeki kareyi içerir. `frametiming_` ile başlayan kayıtlar motorun
/// `FrameTiming` verisidir; CamZemin için ışık pencerelerine bölünür.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';
import 'package:integration_test/integration_test_driver.dart';

import 'perf_stats.dart';

/// Çıktı klasörü (uygulama klasörüne göre).
const String _outDir = 'build/perf';

/// CamZemin zaman pencereleri (sn): Nur Örgüsü zaman çizelgesi.
const Map<String, (double, double)> _zeminWindows = {
  'tumu_0-30': (0, 30),
  'isikli_halka_0-9.6': (0, 9.6),
  'isiksiz_14.5-16': (14.5, 16),
  'isikli_supurme_16-23': (16, 23),
};

Future<void> main() => integrationDriver(
  timeout: const Duration(minutes: 15),
  responseDataCallback: _write,
);

Future<void> _write(Map<String, dynamic>? data) async {
  if (data == null) return;
  await Directory(_outDir).create(recursive: true);
  final report = <String, Object?>{};
  for (final entry in data.entries) {
    final json = entry.value;
    if (json is! Map<String, dynamic>) continue;
    if (json.containsKey('traceEvents')) {
      final timeline = Timeline.fromJson(json);
      await TimelineSummary.summarize(timeline).writeTimelineToFile(
        entry.key,
        destinationDirectory: _outDir,
        pretty: true,
      );
      report[entry.key] = FrameSpans.fromTimeline(timeline).toJson();
    } else if (entry.key.startsWith('frametiming_')) {
      final frames = FrameSpans.fromFrameTimings(json);
      report[entry.key] = entry.key.contains('zemin')
          ? {
              for (final w in _zeminWindows.entries)
                w.key: frames.window(w.value.$1, w.value.$2).toJson(),
            }
          : frames.toJson();
    }
  }
  final text = const JsonEncoder.withIndent('  ').convert(report);
  await File('$_outDir/ozet.json').writeAsString(text);
  stdout.writeln(text);
}
