import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'text_contrast.dart';

/// `text_contrast.dart` yedek ölçümünün öz testi: yalnız yönergenin
/// işaretlediği metinleri ölçer, gerçek ihlali aklamaz, `hitTestable`
/// olmayan metni raporlar.
Widget _app(Widget child) => MaterialApp(
  home: Scaffold(
    backgroundColor: Colors.white,
    body: Center(child: child),
  ),
);

void main() {
  testWidgets('işaretlenen düğümler etiketten ayrıştırılır (tırnak ve satır '
      'sonu dahil)', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Text(
          'Açık "gri"\nikinci',
          style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 12),
        ),
      ),
    );
    final evaluation = await textContrastGuideline.evaluate(tester);
    expect(evaluation.passed, isFalse);
    final flagged = parseFlaggedTexts(evaluation.reason!);
    expect(flagged, hasLength(1));
    expect(flagged.single.label, 'Açık "gri"\nikinci');
    expect(flagged.single.fontSize, '12.0');
    expect(flagged.single.ratio, lessThan(2));
    handle.dispose();
  });

  testWidgets('gerçek ihlal aklanmaz: açık gri metin beyaz zeminde düşer', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Text(
          'Soluk metin',
          style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 12),
        ),
      ),
    );
    await expectLater(
      expectTextContrast(tester, meetsGuideline(textContrastGuideline)),
      throwsA(isA<TestFailure>()),
    );
    handle.dispose();
  });

  testWidgets('yeterli kontrast geçer', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Text(
          'Koyu metin',
          style: TextStyle(color: Color(0xFF202020), fontSize: 14),
        ),
      ),
    );
    await expectTextContrast(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('yalnız işaretlenen metin ölçülür: yanındaki iyi metin '
      'raporda yok', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('İyi', style: TextStyle(color: Color(0xFF000000))),
            Text(
              'Kötü',
              style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 12),
            ),
          ],
        ),
      ),
    );
    final evaluation = await textContrastGuideline.evaluate(tester);
    final flagged = parseFlaggedTexts(evaluation.reason!);
    expect(flagged.map((f) => f.label), ['Kötü']);
    final measurement = await measureFlaggedTexts(tester, flagged);
    expect(measurement.failures, hasLength(1));
    expect(measurement.failures.single, contains('Kötü'));
    expect(measurement.unmeasured, isEmpty);
    handle.dispose();
  });

  testWidgets('görünür karşılığı olmayan işaretli metin ölçülemedi sayılır '
      '(aklanmaz)', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const SizedBox()));
    final measurement = await measureFlaggedTexts(tester, const [
      FlaggedText('Hayalet', '12.0', 1.2),
    ]);
    expect(measurement.unmeasured, hasLength(1));
    expect(measurement.failures, isEmpty);
    handle.dispose();
  });

  testWidgets('hitTestable olmayan (IgnorePointer) düşük kontrastlı metin '
      'raporlanır', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const IgnorePointer(
          child: Text(
            'Dokunulmaz soluk',
            style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 12),
          ),
        ),
      ),
    );
    final lines = await lowContrastUncheckedTexts(tester);
    expect(lines, hasLength(1));
    expect(lines.single, contains('Dokunulmaz soluk'));
    handle.dispose();
  });

  testWidgets('Offstage (görünmez) metin ölçülmez', (tester) async {
    await tester.pumpWidget(
      _app(
        const Offstage(
          child: Text(
            'Gizli',
            style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 12),
          ),
        ),
      ),
    );
    expect(await lowContrastUncheckedTexts(tester), isEmpty);
  });
}
