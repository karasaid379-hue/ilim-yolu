import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('yer tutucu tema ile uygulama hatasız açılır', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: buildPlaceholderTheme(), home: const SizedBox()),
    );
    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(SizedBox));
    expect(Theme.of(context).useMaterial3, isTrue);
  });
}
