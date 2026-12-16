import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/round_expectations.dart';
import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Modern yarışma ekranının "Soru sonuçları" satırı (tuval Modern-Soru).
///
/// Renk tek başına bilgi taşımaz (WCAG 1.4.1): doğru dolu, yanlış ortasından
/// kırık, boş içi boş çerçeveli şerittir. Ekran okuyucu satırı tek görsel
/// olarak etiketiyle okur.
const _label = 'Soru sonuçları: 1 doğru, 1 yanlış, 1 boş';

const _sample = [
  IyResultDot.correct,
  IyResultDot.wrong,
  IyResultDot.empty,
  IyResultDot.current,
  IyResultDot.upcoming,
];

Widget _row(List<IyResultDot> dots, {double width = 300}) => Center(
  child: SizedBox(
    width: width,
    child: IyResultDots(dots: dots, semanticLabel: _label),
  ),
);

void main() {
  testWidgets('ekran okuyucu satırı tek görsel olarak okur', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIy(tester, _row(_sample), palette: IyPalette.modern);
    final data = semanticsOf(tester, find.byType(IyResultDots));
    expect(data.label, _label);
    expect(
      tester.getSemantics(find.byType(IyResultDots)),
      isSemantics(label: _label, isImage: true),
    );
    expect(
      semanticsLabels(tester).where((l) => l == _label),
      hasLength(1),
      reason: 'şeritler ayrı ayrı okunmaz',
    );
    handle.dispose();
  });

  testWidgets('yükseklik tokendan; animasyon yok', (tester) async {
    await pumpIy(tester, _row(_sample), palette: IyPalette.modern);
    expect(
      tester.getSize(find.byType(IyResultDots)).height,
      IyDetail.resultDotHeight,
    );
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('şekil yedeği: doğru dolu, yanlış kırık, boş içi boş', (
    tester,
  ) async {
    // Geniş şeritler: ortalarındaki piksel okunabilsin.
    await pumpIy(
      tester,
      _row(const [
        IyResultDot.correct,
        IyResultDot.wrong,
        IyResultDot.empty,
      ], width: 300),
      palette: IyPalette.modern,
    );
    final iy = IyTheme.of(tester.element(find.byType(IyResultDots)));
    final rect = tester.getRect(find.byType(IyResultDots));
    final data = await captureScreen(tester);
    final background = pixel(tester, data, rect.topLeft - const Offset(0, 4));
    final gap = iy.spacing.xs;
    final w = (rect.width - 2 * gap) / 3;
    Offset center(int i) =>
        Offset(rect.left + i * (w + gap) + w / 2, rect.center.dy);

    expect(pixel(tester, data, center(0)), iy.colors.success);
    expect(
      pixel(tester, data, center(1)),
      background,
      reason: 'yanlış şerit ortasından kırıktır',
    );
    expect(pixel(tester, data, center(1) - Offset(w / 4, 0)), iy.colors.error);
    expect(
      pixel(tester, data, center(2)),
      background,
      reason: 'boş şeridin içi boştur',
    );
    expect(
      bestShapeContrast(
        data,
        tester.view.physicalSize.width.round(),
        Rect.fromCenter(center: center(2), width: w, height: rect.height),
      ),
      greaterThan(1.5),
      reason: 'boş şeridin çerçevesi çizilir',
    );
  });

  testWidgets('Modern zeminde sonuç şeritleri en az 3:1 ayrışır', (
    tester,
  ) async {
    await pumpIy(
      tester,
      Builder(
        builder: (context) => ColoredBox(
          color: IyTheme.of(context).colors.bgMid,
          child: _row(const [
            IyResultDot.correct,
            IyResultDot.wrong,
            IyResultDot.empty,
            IyResultDot.current,
          ]),
        ),
      ),
      palette: IyPalette.modern,
    );
    final iy = IyTheme.of(tester.element(find.byType(IyResultDots)));
    for (final (name, color) in [
      ('doğru', iy.colors.success),
      ('yanlış', iy.colors.error),
      ('boş', iy.colors.gold),
      ('şu anki', iy.colors.accent),
    ]) {
      expect(
        contrastRatio(color, iy.colors.bgMid),
        greaterThanOrEqualTo(3.0),
        reason: '$name şeridi',
      );
    }
  });

  for (final palette in allPalettes) {
    testWidgets('${palette.name}: 50 soruda 320 dp genişlikte taşmaz', (
      tester,
    ) async {
      await pumpIy(
        tester,
        _row([
          for (var i = 0; i < 50; i++) _sample[i % _sample.length],
        ], width: 320 - 32),
        palette: palette,
        size: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(IyResultDots)).width, 320 - 32);
    });
  }

  goldenMatrix(
    'iy_result_dots',
    (context) => IyScene(
      children: [
        const IyResultDots(dots: _sample, semanticLabel: _label),
        IyResultDots(
          dots: [
            for (var i = 0; i < 10; i++)
              i < 3 ? _sample[i] : (i == 3 ? _sample[3] : _sample[4]),
          ],
          semanticLabel: _label,
        ),
        IyResultDots(
          dots: [for (var i = 0; i < 50; i++) _sample[i % 3]],
          semanticLabel: _label,
        ),
      ],
    ),
    size: const Size(390, 220),
  );
}
