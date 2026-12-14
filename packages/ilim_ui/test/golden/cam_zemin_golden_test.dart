import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/scene.dart';

/// Cam zemini v3: gece ve gündüz, halka dalgası (t = 4 sn) ve şerit
/// süpürmesi (t = 19 sn) anlarında; ayrıca "şeffaflığı azalt" düz degradesi.
/// Zemin metin içermez ve yalnızca Cam paletlerinde kullanılır; bu yüzden
/// matris gece/gündüz × an biçimindedir. Karşılaştırma:
/// `design/onizleme/cam-0-hareketli-zemin*.png`.
void main() {
  const palettes = [IyPalette.camNight, IyPalette.camDay];
  for (final palette in palettes) {
    for (final seconds in [4, 19]) {
      testWidgets(
        'CamZemin · ${palette.name} · t=$seconds sn',
        tags: ['golden'],
        (tester) async {
          await pumpIy(
            tester,
            CamZemin.still(at: Duration(seconds: seconds)),
            palette: palette,
          );
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/cam_zemin/${palette.name}_t$seconds.png',
            ),
          );
        },
      );
    }
    testWidgets(
      'CamZemin · ${palette.name} · şeffaflığı azalt',
      tags: ['golden'],
      (tester) async {
        await pumpIy(
          tester,
          const CamZemin(),
          palette: palette,
          reduceTransparency: true,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/cam_zemin/${palette.name}_flat.png'),
        );
      },
    );
  }
}
