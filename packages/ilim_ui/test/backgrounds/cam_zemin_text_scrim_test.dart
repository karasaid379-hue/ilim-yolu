import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

const _body = 'Bugün 3/5 tur';

Finder _decoration() => find.descendant(
  of: find.byType(CamZeminTextScrim),
  matching: find.byType(DecoratedBox),
);

Widget _sample() => const Center(child: CamZeminTextScrim(child: Text(_body)));

/// Golden sahnesi: Cam'da zemin şerit süpürmesinin tepesinde (t = 19 sn, en
/// kötü an), diğer paletlerde palet degradesi.
Widget _goldenScene(BuildContext context) {
  final iy = IyTheme.of(context);
  final style = iy.type.body.copyWith(color: iy.colors.onBackground);
  return Stack(
    children: [
      Positioned.fill(
        child: iy.palette.isCam
            ? const CamZemin.still(at: Duration(seconds: 19))
            : const IyScene(children: []),
      ),
      Center(
        child: Padding(
          padding: EdgeInsets.all(iy.spacing.xl),
          child: CamZeminTextScrim(
            child: Text(_body, style: style, textAlign: TextAlign.center),
          ),
        ),
      ),
    ],
  );
}

void main() {
  testWidgets('Cam gece: token renginde, yuvarlak köşeli katman', (
    tester,
  ) async {
    await pumpIy(tester, _sample());
    final box = tester.widget<DecoratedBox>(_decoration());
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.color, IyCamZeminLook.night.textScrim);
    expect(
      decoration.borderRadius,
      IyRadii.forPalette(IyPalette.camNight).buttonRadius,
    );
    expect(
      CamZeminTextScrim.colorOf(tester.element(find.text(_body))),
      IyCamZeminLook.night.textScrim,
    );
  });

  for (final palette in [IyPalette.camDay, IyPalette.oyun, IyPalette.modern]) {
    testWidgets('${palette.name}: katman saydam, çizilmez', (tester) async {
      await pumpIy(tester, _sample(), palette: palette);
      expect(_decoration(), findsNothing);
      expect(CamZeminTextScrim.colorOf(tester.element(find.text(_body))).a, 0);
    });
  }

  for (final palette in IyPalette.values) {
    testWidgets(
      '${palette.name}: varsayılan iç boşluk spacing.m × spacing.xs',
      (tester) async {
        await pumpIy(tester, _sample(), palette: palette);
        const s = IySpacing();
        final outer = tester.getSize(find.byType(CamZeminTextScrim));
        final inner = tester.getSize(find.text(_body));
        expect(outer.width - inner.width, closeTo(2 * s.m, 0.01));
        expect(outer.height - inner.height, closeTo(2 * s.xs, 0.01));
      },
    );
  }

  testWidgets('verilen iç boşluk kullanılır', (tester) async {
    await pumpIy(
      tester,
      const Center(
        child: CamZeminTextScrim(padding: EdgeInsets.zero, child: Text(_body)),
      ),
    );
    expect(
      tester.getSize(find.byType(CamZeminTextScrim)),
      tester.getSize(find.text(_body)),
    );
  });

  testWidgets('anlam ağacına yalnızca metin girer; animasyon yok', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpIy(tester, _sample());
    expect(find.bySemanticsLabel(_body), findsOneWidget);
    expect(
      tester.getSemantics(find.text(_body)),
      matchesSemantics(label: _body),
    );
    // Katman kendi anlam düğümünü kurmaz: en yakın düğüm sayfa kökü.
    final scrimNode = tester.getSemantics(find.byType(CamZeminTextScrim));
    expect(scrimNode.label, isEmpty);
    expect(scrimNode, isNot(same(tester.getSemantics(find.text(_body)))));
    expect(tester.binding.transientCallbackCount, 0);
    handle.dispose();
  });

  goldenMatrix('cam_zemin_text_scrim', _goldenScene);
}
