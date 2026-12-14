/// `test_driver/zemin_app.dart` sürücüsü: CamZemin'in tam ışık döngüsünü
/// ([_cycleSeconds] = 36 sn) kaydeder.
///
/// Uygulama açılınca zeminin saati 0'dan başlar; kayıt ilk karenin
/// çizilmesinden hemen sonra başlar ve bir döngü sürer. Çıktı:
/// `build/perf/zemin_uygulama.timeline_summary.json` ve `ozet_zemin_uygulama.json`
/// (tümü ile ışık pencereleri: kare sayısı, fps, build/raster dağılımı).
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';

import 'perf_stats.dart';

const String _outDir = 'build/perf';

/// Nur Örgüsü ışık döngüsü (sn). `IyNurOrguTokens.cycle` ile aynıdır;
/// sürücü ana bilgisayarda çalıştığından Flutter'a bağlı `ilim_ui`
/// içe aktarılamaz.
const double _cycleSeconds = 36;

/// Zemin saatine göre pencereler (sn). Kayıt ilk kareden biraz sonra
/// başladığından pencereler kaydın başına göre en çok birkaç yüz ms kayar.
const Map<String, (double, double)> _windows = {
  'tumu_0-36': (0, _cycleSeconds),
  'isikli_halka_0-9.6': (0, 9.6),
  'isiksiz_14.5-16': (14.5, 16),
  'isikli_supurme_16-23': (16, 23),
  'isikli_halka2_yol_22-34.5': (22, 34.5),
};

Future<void> main() async {
  final driver = await FlutterDriver.connect();
  try {
    await driver.waitUntilFirstFrameRasterized();
    final timeline = await driver.traceAction(
      () => Future<void>.delayed(
        Duration(microseconds: (_cycleSeconds * 1e6).round()),
      ),
      streams: const [TimelineStream.dart, TimelineStream.embedder],
    );
    await Directory(_outDir).create(recursive: true);
    await TimelineSummary.summarize(timeline).writeTimelineToFile(
      'zemin_uygulama',
      destinationDirectory: _outDir,
      pretty: true,
    );
    final frames = FrameSpans.fromTimeline(timeline);
    final report = {
      for (final w in _windows.entries)
        w.key: frames.window(w.value.$1, w.value.$2).toJson(),
    };
    final text = const JsonEncoder.withIndent('  ').convert(report);
    await File('$_outDir/ozet_zemin_uygulama.json').writeAsString(text);
    stdout.writeln(text);
  } finally {
    await driver.close();
  }
}
