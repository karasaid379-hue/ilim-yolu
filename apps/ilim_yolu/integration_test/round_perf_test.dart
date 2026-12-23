/// Tur akışının kare süreleri (yalnızca elle; `tool/kapi.sh` koşturmaz).
///
/// Profil modunda, bağlı cihazda:
///
/// ```bash
/// cd apps/ilim_yolu
/// flutter drive --profile --no-dds \
///   --dart-define=ILIM_KALITE=high \
///   --driver=test_driver/perf_driver.dart \
///   --target=integration_test/round_perf_test.dart
/// ```
///
/// `ILIM_KALITE`: `auto` (varsayılan), `high`, `balanced`, `batterySaver`;
/// yalnız Cam'ı etkiler. Her tema için gerçek uygulama geçici bir klasördeki
/// boş veriyle açılır (cihazdaki kayıtlara dokunulmaz) ve 10 soruluk bir tur
/// oynanır. Ayrı ölçülenler:
///
/// - `soru_gecisi`: yeni sorunun geldiği andan 600 ms
/// - `cevap`: süre çubuğu çalışırken
/// - `geri_bildirim`: cevaptan 900 ms (parlama, hap, puan)
/// - `sonuc`: sonuç ekranının ilk 3 saniyesi
/// - `kaydirma`: sonuç ekranında hızlı kaydırma
///
/// Motorun [FrameTiming] verisi `test_driver/perf_driver.dart` ile özetlenip
/// `build/perf/ozet.json`'a yazılır: build ve raster dağılımı, gerçek kare
/// aralığı ve ekranın yenileme hızına göre aşan kare oranı. Kabul sınırları:
/// `docs/arastirma/a7-performans.md`.
///
/// Not: test bağlaması her kareden sonra yeni kare ister; kare hızı ekranın
/// hızına çıkar. Kare başına maliyet geçerlidir.
library;

import 'dart:developer' show Timeline;
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/audio_services.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:ilim_yolu/data/device_data.dart';
import 'package:ilim_yolu/data/trial_build.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

const String _quality = String.fromEnvironment(
  'ILIM_KALITE',
  defaultValue: 'auto',
);

/// Tema ve onu seçen yaş.
const Map<String, int> _themes = {'oyun': 8, 'cam': 19, 'modern': 38};

/// Sahne adlarına göre zaman aralıkları ve bütün kareler. Aralıklar
/// [Timeline.now] iledir: motorun kare anlarıyla aynı monotonik saat.
final class _Recorder {
  final List<FrameTiming> _frames = [];
  final Map<String, List<(int, int)>> _windows = {};

  void start() => SchedulerBinding.instance.addTimingsCallback(_frames.addAll);

  Future<void> stop() async {
    // Motor kare sürelerini toplu (≈ 1 sn) gönderir; sonuncular beklenir.
    await Future<void>.delayed(const Duration(seconds: 2));
    SchedulerBinding.instance.removeTimingsCallback(_frames.addAll);
  }

  /// [action] süresini [scene]'e yazar.
  Future<void> record(String scene, Future<void> Function() action) async {
    final from = Timeline.now;
    await action();
    (_windows[scene] ??= []).add((from, Timeline.now));
  }

  Map<String, Object> toJson(String scene, double refreshRate) {
    bool inside(FrameTiming t) {
      final at = t.timestampInMicroseconds(FramePhase.vsyncStart);
      return _windows[scene]!.any((w) => at >= w.$1 && at < w.$2);
    }

    final frames = _frames.where(inside).toList();
    return {
      'yenileme_hz': refreshRate,
      'build_us': [for (final t in frames) t.buildDuration.inMicroseconds],
      'raster_us': [for (final t in frames) t.rasterDuration.inMicroseconds],
      'toplam_us': [for (final t in frames) t.totalSpan.inMicroseconds],
      'vsync_us': [
        for (final t in frames)
          t.timestampInMicroseconds(FramePhase.vsyncStart),
      ],
    };
  }

  Iterable<String> get scenes => _windows.keys;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Uygulamanın istediği her kare çizilir.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Finder label(String text) => find
      .byWidgetPredicate(
        (w) => w is Text && (w.data == text || w.data == trUpper(text)),
      )
      .first;

  for (final MapEntry(key: theme, value: age) in _themes.entries) {
    testWidgets('tur: $theme', (tester) async {
      expect(kDebugMode, isFalse, reason: 'ölçüm profile yapısında yapılır');

      final root = await Directory.systemTemp.createTemp('ilim_perf');
      final vault = UserDataVault(root);
      final environment = await OfflineDataEnvironment.open(
        contentDirectory: Directory.fromUri(root.uri.resolve('content/')),
        userDirectory: vault.userDirectory,
        readAsset: readBundledPack,
        allowDev: true,
        allowTrial: kTrialBuild,
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await environment.close();
        await root.delete(recursive: true);
      });
      await environment.profiles.create(
        name: 'Kukla',
        age: age,
        avatarId: 'amblem',
      );
      await environment.deviceSettings.saveVisualQualityPreference(
        VisualQualityPreference.values.byName(_quality),
      );

      await bootstrap(
        modules: const [],
        data: () async => environment,
        vault: () async => vault,
        audio: createDeviceAudio,
      );
      await tester.pump(const Duration(seconds: 3));
      BuildContext context() => tester.element(find.byType(Navigator).first);
      final container = ProviderScope.containerOf(context());
      final refreshRate = tester.view.display.refreshRate;

      container
          .read(pendingRoundProvider.notifier)
          .start(
            RoundConfig(
              topics: TopicSelection.mixed,
              difficulty: Difficulty.mixed,
              requestedCount: 10,
              availableCount: 10,
              timeMode: QuizMode.classic,
              penalty: false,
              level: AgeLevel.fromAge(age),
              agePreset: AgeRules.forAge(age).preset,
            ),
          );
      final recorder = _Recorder()..start();
      GoRouter.of(context()).go(roundPath);

      RoundUiState state() => container.read(roundControllerProvider);
      Future<void> until(bool Function() done, {int seconds = 15}) async {
        final clock = Stopwatch()..start();
        while (!done()) {
          if (clock.elapsed.inSeconds > seconds) fail('beklenen durum gelmedi');
          await tester.pump(const Duration(milliseconds: 16));
        }
      }

      for (var i = 0; i < 10; i++) {
        await until(
          () =>
              state().questionIndex == i &&
              (state().phase == RoundPhase.reading ||
                  state().phase == RoundPhase.asking),
        );
        await recorder.record(
          'soru_gecisi',
          () => tester.pump(const Duration(milliseconds: 600)),
        );
        if (state().phase == RoundPhase.reading) {
          await tester.ensureVisible(label('Hazırım'));
          await tester.tap(label('Hazırım'));
          await until(() => state().phase == RoundPhase.asking);
        }
        await recorder.record(
          'cevap',
          () => tester.pump(const Duration(milliseconds: 1500)),
        );
        // Her üçüncü soru yanlış: iki geri bildirim de ölçülür.
        final answer = state().question!.answerIndex;
        final tile = find.byType(IyAnswerTile).at(i % 3 == 2 ? 0 : answer);
        await tester.ensureVisible(tile);
        await recorder.record('geri_bildirim', () async {
          await tester.tap(tile);
          await tester.pump(const Duration(milliseconds: 900));
        });
      }
      await until(() => state().saveStatus == RoundSaveStatus.saved);
      await tester.tap(label('Sonucu gör'));
      await recorder.record(
        'sonuc',
        () => tester.pump(const Duration(seconds: 3)),
      );
      final scroll = find.byType(SingleChildScrollView).first;
      await recorder.record('kaydirma', () async {
        for (final dy in const [-500.0, -500.0, 500.0, -500.0, 500.0, 500.0]) {
          await tester.fling(scroll, Offset(0, dy), 3000);
          await tester.pump(const Duration(milliseconds: 700));
        }
      });
      await recorder.stop();

      final tier = theme == 'cam'
          ? '_${container.read(visualQualityProvider).name}'
          : '';
      for (final scene in recorder.scenes) {
        binding.reportData ??= {};
        binding.reportData!['frametiming_tur_$theme${tier}_$scene'] = recorder
            .toJson(scene, refreshRate);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
