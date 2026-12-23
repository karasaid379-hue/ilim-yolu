import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../support/frame_probe.dart';
import '../support/round_support.dart';

/// Gerileme kapısı: tur ekranında kare başına yeniden kurulan öğe ve yeniden
/// boyanan çizim nesnesi. Süre çubuğu, sayaç ya da geri bildirim sayfanın
/// kalanını her karede yeniden boyatmamalıdır. Sınırlar bugünkü sayının biraz
/// üstüdür (`docs/arastirma/a7-performans.md`); süreye bakılmaz.
void main() {
  Future<FrameWork> tenFrames(ScreenRig rig) =>
      measureFrames(10, () => rig.elapse(16, step: 16));

  void expectWork(
    FrameWork work, {
    required double builds,
    required double paints,
    required String reason,
  }) {
    expect(
      work.buildsPerFrame,
      lessThanOrEqualTo(builds),
      reason: '$reason\n$work',
    );
    expect(
      work.paintsPerFrame,
      lessThanOrEqualTo(paints),
      reason: '$reason\n$work',
    );
  }

  for (final palette in IyPalette.values) {
    final oyun = palette == IyPalette.oyun;
    testWidgets('kare başına iş sınırlıdır · ${palette.name}', (tester) async {
      final rig = await ScreenRig.open(
        tester,
        palette: palette,
        reduceMotion: false,
        overrides: [
          visualQualityProvider.overrideWithValue(VisualQuality.balanced),
        ],
      );
      await rig.elapse(300, step: 16);
      expect(rig.state.phase, RoundPhase.countdown);
      expectWork(
        await tenFrames(rig),
        builds: 5,
        paints: palette.isCam ? 60 : 35,
        reason: 'geri sayım',
      );

      while (rig.state.phase == RoundPhase.countdown) {
        await rig.elapse(100);
      }
      if (rig.state.phase == RoundPhase.reading) {
        await rig.elapse(300, step: 16);
        expectWork(
          await tenFrames(rig),
          builds: 5,
          paints: 10,
          reason: 'okuma',
        );
      }

      await rig.toAsking();
      await rig.elapse(1000);
      final asking = await tenFrames(rig);
      expect(asking.buildsPerFrame, greaterThan(0), reason: 'süre ilerler');
      expectWork(asking, builds: 15, paints: oyun ? 32 : 12, reason: 'cevap');

      // Parlama (Cam, Modern) ve puan animasyonları sürerken.
      await rig.correctAt(2000);
      await rig.elapse(580, step: 16);
      expectWork(
        await tenFrames(rig),
        builds: 5,
        paints: 12,
        reason: 'geri bildirim',
      );
    });
  }
}
