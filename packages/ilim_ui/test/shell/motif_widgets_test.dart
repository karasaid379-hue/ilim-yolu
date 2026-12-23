import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

void main() {
  group('OyunDesen', () {
    testWidgets('zemin rengi ve desen çizilir, ekran okuyucudan gizli', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpIy(
        tester,
        const SizedBox.expand(
          child: OyunDesen(child: Center(child: Text('içerik'))),
        ),
        palette: IyPalette.oyun,
      );
      expect(find.text('içerik'), findsOneWidget);
      final painter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((p) => p.painter)
          .whereType<OyunDesenPainter>()
          .single;
      expect(painter.tile, IyOyunDesenTokens.tile);
      expect(
        tester
            .widget<ColoredBox>(
              find
                  .descendant(
                    of: find.byType(OyunDesen),
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color,
        IyColors.forPalette(IyPalette.oyun).bgMid,
      );
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('hareket yok: durağan', (tester) async {
      await pumpIy(
        tester,
        const SizedBox.expand(child: OyunDesen()),
        palette: IyPalette.oyun,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });

    goldenMatrix(
      'oyun_desen',
      (context) => const OyunDesen(child: Center(child: Text('İlim Yolu'))),
    );
  });

  group('ModernFiligran', () {
    testWidgets('filigran tuvaldeki boyut ve konumla çizilir', (tester) async {
      await pumpIy(
        tester,
        const SizedBox.expand(child: ModernFiligran()),
        palette: IyPalette.modern,
      );
      final painter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((p) => p.painter)
          .whereType<ModernFiligranPainter>()
          .single;
      expect(painter.edge, 620);
      expect(painter.origin, const Offset(-115, 300));
      expect(
        tester
            .widget<ColoredBox>(
              find
                  .descendant(
                    of: find.byType(ModernFiligran),
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color,
        IyColors.forPalette(IyPalette.modern).bgMid,
      );
    });

    testWidgets('hareket yok: durağan', (tester) async {
      await pumpIy(
        tester,
        const SizedBox.expand(child: ModernFiligran()),
        palette: IyPalette.modern,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });

    goldenMatrix(
      'modern_filigran',
      (context) =>
          const ModernFiligran(child: Center(child: Text('İlim Yolu'))),
    );
  });
}
