import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Başlat küresindeki etiket ve alt yazının kontrastı, çizilen küre
/// piksellerinden ölçülür (degrade, iç gölge ve ışıma dahil).
///
/// Önce metinli düğme çizilip metin kutuları bulunur; sonra aynı düğme metinsiz
// çizilir ve bu kutuların altındaki her küre pikseli (alt yazıda üstüne
/// [IyComponents.startSubtitleScrim] bindirilerek) metin rengiyle
/// karşılaştırılır. Yarı saydam Cam küresi sayfa zemininin üç rengi (üst, orta,
/// alt) üstünde denenir. Alt yazı gövde metnidir (11,5 dp): ≥ 4.5:1;
/// etiket büyük metindir: ≥ 3:1.
const String _subtitle = '10 soru · yaklaşık 2 dk';

/// [rect] içindeki piksellerle [text] arasındaki en düşük kontrast. [scrim]
/// verilirse her pikselin üstüne bindirilir (metin altı katmanı).
double _worst(
  ByteData data,
  int width,
  Rect rect,
  Color text, {
  Color scrim = const Color(0x00000000),
}) {
  var worst = double.infinity;
  for (var y = rect.top.ceil(); y < rect.bottom.floor(); y++) {
    for (var x = rect.left.ceil(); x < rect.right.floor(); x++) {
      final i = (y * width + x) * 4;
      final p = Color.alphaBlend(
        scrim,
        Color.fromARGB(
          255,
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
        ),
      );
      worst = math.min(worst, contrastRatio(text, p));
    }
  }
  return worst;
}

Widget _onBase(Color base, Widget child) => ColoredBox(
  color: base,
  child: Center(child: child),
);

void main() {
  for (final palette in allPalettes) {
    final c = IyColors.forPalette(palette);
    final bases = {'üst': c.bgTop, 'orta': c.bgMid, 'alt': c.bgBottom};
    bases.forEach((name, base) {
      testWidgets('başlat küresi metin kontrastı · ${palette.name} · '
          'zemin $name', (tester) async {
        await pumpIy(
          tester,
          _onBase(
            base,
            IyStartButton(
              label: 'Başlat',
              subtitle: _subtitle,
              onPressed: () {},
            ),
          ),
          palette: palette,
          reduceMotion: true,
        );
        final caps = palette != IyPalette.modern;
        final labelFinder = find.text(caps ? 'BAŞLAT' : 'Başlat');
        final subFinder = find.text(_subtitle);
        final labelRect = tester.getRect(labelFinder);
        final subRect = tester.getRect(subFinder);
        final labelColor = tester.widget<Text>(labelFinder).style!.color!;
        final subColor = tester.widget<Text>(subFinder).style!.color!;

        // Aynı küre, metinsiz: yalnızca metnin altındaki zemin kalır.
        await pumpIy(
          tester,
          _onBase(base, IyStartButton(label: '', onPressed: () {})),
          palette: palette,
          reduceMotion: true,
        );
        final data = await captureScreen(tester);
        final width = tester.view.physicalSize.width.round();
        final sub = _worst(
          data,
          width,
          subRect,
          subColor,
          scrim: IyComponents.startSubtitleScrim(palette),
        );
        final label = _worst(data, width, labelRect, labelColor);
        expect(
          sub,
          greaterThanOrEqualTo(kBodyContrast),
          reason: 'alt yazı ${sub.toStringAsFixed(2)}',
        );
        expect(
          label,
          greaterThanOrEqualTo(kLargeContrast),
          reason: 'etiket ${label.toStringAsFixed(2)}',
        );
      });
    });
  }
}
