import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/data_error_app.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/golden_matrix.dart';

void main() {
  goldenMatrix('data_error_screen', (context) => const DataErrorScreen());
  // Uygulamanın gösterdiği biçimler: yeniden dene ve daha yeni şema.
  goldenMatrix(
    'data_error_retry',
    (context) => DataErrorScreen(onRetry: () {}),
  );
  goldenMatrix(
    'data_error_newer',
    (context) =>
        DataErrorScreen(problem: UserDataProblem.newerVersion, onRetry: () {}),
  );

  testWidgets('Yeniden dene düğmesi etiketli ve 48 dp', (tester) async {
    final handle = tester.ensureSemantics();
    var retries = 0;
    await tester.pumpWidget(DataErrorApp(onRetry: () async => retries++));
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.byType(IyButton));
    await tester.pumpAndSettle();
    expect(retries, 1);
    handle.dispose();
  });

  testWidgets('DataErrorApp Modern paletiyle açılır', (tester) async {
    await tester.pumpWidget(const DataErrorApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(DataErrorScreen));
    expect(IyTheme.of(context).palette, IyPalette.modern);
    expect(
      Theme.of(context).scaffoldBackgroundColor,
      IyTheme.of(context).colors.bgMid,
    );
  });
}
