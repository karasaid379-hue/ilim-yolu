import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_module.dart';
import 'support.dart';

void main() {
  testWidgets('çevrimdışı uygulama Türkçe ana ekranla açılır', (tester) async {
    await bootstrap(modules: const [], data: factoryFor(memoryEnvironment()));
    await tester.pumpAndSettle();

    expect(find.text('İlim Yolu'), findsOneWidget);
    final context = tester.element(find.byType(PlaceholderHomeScreen));
    expect(Localizations.localeOf(context), const Locale('tr'));
    expect(find.text('Geliştirme paketi'), findsNothing);
  });

  testWidgets('bootstrap ile verilen modülün rotası açılır', (tester) async {
    await bootstrap(
      modules: [FakeModule()],
      data: factoryFor(memoryEnvironment()),
    );
    await tester.pumpAndSettle();

    GoRouter.of(tester.element(find.byType(PlaceholderHomeScreen)))
        .go('/deneme');
    await tester.pumpAndSettle();

    expect(find.text('sahte-ekran'), findsOneWidget);
  });
}
