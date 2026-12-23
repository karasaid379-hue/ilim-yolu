/// Galeri performans ölçümü (yalnızca elle; `tool/kapi.sh` koşturmaz).
///
/// Profil modunda, bağlı cihazda çalıştırılır:
///
/// ```bash
/// cd apps/ilim_yolu
/// flutter drive --profile --no-dds --endless-trace-buffer \
///   --dart-define=ILIM_GALERI=true \
///   --driver=test_driver/perf_driver.dart \
///   --target=integration_test/gallery_perf_test.dart
/// ```
///
/// Zaman çizelgeleri ve kare zamanlamaları (`FrameTiming`)
/// `test_driver/perf_driver.dart` ile özetlenir ve `build/perf/` altına
/// yazılır. Bkz. `docs/arastirma/a2-performans.md`.
///
/// Not: test bağlaması (`LiveTestWidgetsFlutterBinding`) her kareden sonra
/// yeni kare ister; bu düzenekte kare hızı ekran yenileme hızına çıkar.
/// Kare başına build/raster maliyeti geçerlidir; CamZemin'in 30 fps sınırı
/// `test_driver/zemin_app.dart` ile ayrıca ölçülür.
library;

import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/dev/gallery_screen.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Kare olaylarının akışları: `Frame` (Dart) ve `GPURasterizer::Draw`
/// (Embedder). Diğer akışlar arabelleği doldurur.
const List<String> _streams = ['Dart', 'Embedder'];

/// Galeride palet başına aşağı kaydırma sayısı.
const int _scrollSteps = 6;

Widget _app(Widget home, {ThemeData? theme}) => MaterialApp(
  theme: theme,
  debugShowCheckedModeBanner: false,
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Future<void> _wait(Duration duration) => Future<void>.delayed(duration);

/// Kayıt süresince motorun bildirdiği kare zamanlamaları.
class _Timings {
  final List<FrameTiming> _all = [];

  void _add(List<FrameTiming> timings) => _all.addAll(timings);

  Future<T> record<T>(Future<T> Function() action) async {
    SchedulerBinding.instance.addTimingsCallback(_add);
    try {
      return await action();
    } finally {
      // Motor zamanlamaları toplu (≈ 1 sn) gönderir; sonuncular beklenir.
      await _wait(const Duration(seconds: 2));
      SchedulerBinding.instance.removeTimingsCallback(_add);
    }
  }

  Map<String, Object> toJson() => {
    'build_us': [for (final t in _all) t.buildDuration.inMicroseconds],
    'raster_us': [for (final t in _all) t.rasterDuration.inMicroseconds],
    'vsync_us': [
      for (final t in _all) t.timestampInMicroseconds(FramePhase.vsyncStart),
    ],
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Uygulamanın istediği her kare çizilir.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('Cam gece: CamZemin üzerinde 30 sn', (tester) async {
    await tester.pumpWidget(_app(const SizedBox.shrink()));
    await _wait(const Duration(seconds: 1));

    final clock = Stopwatch();
    // Zeminin saati ilk karede 0'dan başlar; pencereler bu saate göredir.
    Future<void> until(double seconds) async {
      final left =
          Duration(microseconds: (seconds * 1e6).round()) - clock.elapsed;
      if (left > Duration.zero) await _wait(left);
    }

    final timings = _Timings();
    await timings.record(() async {
      // Işıklı an: halka (0–9,6 sn).
      await binding.traceAction(
        () async {
          clock.start();
          await tester.pumpWidget(
            _app(
              const IyVisualSettings(child: CamZemin()),
              theme: buildIyTheme(AppTheme.cam),
            ),
          );
          await until(9.6);
        },
        streams: _streams,
        reportKey: 'zemin_isikli_halka_0-9.6',
      );
      await until(14.5);
      // Işıksız boşluk (14,5–16 sn).
      await binding.traceAction(
        () => until(16),
        streams: _streams,
        reportKey: 'zemin_isiksiz_14.5-16',
      );
      // Işıklı an: süpürme (16–23 sn).
      await binding.traceAction(
        () => until(23),
        streams: _streams,
        reportKey: 'zemin_isikli_supurme_16-23',
      );
      await until(30);
    });
    binding.reportData!['frametiming_zemin_cam_gece_0-30'] = timings.toJson();

    expect(find.byType(CamZemin), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final palette in IyPalette.values) {
    testWidgets('galeri ${palette.name}: aşağı kaydırma', (tester) async {
      await tester.pumpWidget(
        _app(GalleryScreen(key: ValueKey(palette), initialPalette: palette)),
      );
      await _wait(const Duration(seconds: 2));
      final scroll = find.byType(SingleChildScrollView).first;

      final timings = _Timings();
      await timings.record(
        () => binding.traceAction(
          () async {
            for (var i = 0; i < _scrollSteps; i++) {
              await tester.timedDrag(
                scroll,
                const Offset(0, -600),
                const Duration(milliseconds: 300),
              );
              await _wait(const Duration(milliseconds: 900));
            }
          },
          streams: _streams,
          reportKey: 'galeri_kaydirma_${palette.name}',
        ),
      );
      binding.reportData!['frametiming_galeri_kaydirma_${palette.name}'] =
          timings.toJson();

      expect(find.text('Bileşen galerisi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
