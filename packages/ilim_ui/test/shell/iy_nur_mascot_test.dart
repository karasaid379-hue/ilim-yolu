import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/scene.dart';

Finder _inMascot(Type type) =>
    find.descendant(of: find.byType(IyNurMascot), matching: find.byType(type));

void main() {
  testWidgets('döngü karesinde kutu ve çizici yeniden kurulmaz', (
    tester,
  ) async {
    await pumpIy(
      tester,
      const Center(child: IyNurMascot()),
      palette: IyPalette.oyun,
    );
    final box = tester.widget<IyBox>(_inMascot(IyBox));
    final paint = tester.widget<CustomPaint>(_inMascot(CustomPaint).last);
    final offset = tester.getTopLeft(_inMascot(IyBox));

    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 70));
    }

    // Aynı widget örneği: durağan alt ağaç (kutu, çizici) kurulmadı.
    expect(identical(tester.widget<IyBox>(_inMascot(IyBox)), box), isTrue);
    expect(
      identical(tester.widget<CustomPaint>(_inMascot(CustomPaint).last), paint),
      isTrue,
    );
    // Sallanma yine de canlanır; alev çizicisi denetleyiciyi dinler.
    expect(tester.getTopLeft(_inMascot(IyBox)), isNot(offset));
    expect(tester.hasRunningAnimations, isTrue);
    expect(_inMascot(RepaintBoundary), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hareketi azaltta durağan, döngü yok', (tester) async {
    await pumpIy(
      tester,
      const Center(child: IyNurMascot()),
      palette: IyPalette.oyun,
      reduceMotion: true,
    );
    final offset = tester.getTopLeft(_inMascot(IyBox));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.getTopLeft(_inMascot(IyBox)), offset);
  });
}
