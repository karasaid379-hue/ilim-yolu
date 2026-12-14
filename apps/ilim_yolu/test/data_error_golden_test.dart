import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/data_error_app.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/golden_matrix.dart';

void main() {
  goldenMatrix('data_error_screen', (context) => const DataErrorScreen());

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
