import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_module.dart';

List<RouteBase> _baseRoutes() => [
  GoRoute(
    path: '/',
    builder: (context, state) => const PlaceholderHomeScreen(),
  ),
];

void main() {
  testWidgets('modül rotası router.go ile açılır', (tester) async {
    final router = buildAppRouter(
      modules: [FakeModule()],
      baseRoutes: _baseRoutes(),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('İlim Yolu'), findsOneWidget);

    router.go('/deneme');
    await tester.pumpAndSettle();
    expect(find.text('deneme-ekran'), findsOneWidget);
  });

  testWidgets('initialLocation verilirse açılışta o rota gösterilir', (
    tester,
  ) async {
    final router = buildAppRouter(
      modules: [FakeModule()],
      baseRoutes: _baseRoutes(),
      initialLocation: '/deneme',
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('deneme-ekran'), findsOneWidget);
    expect(find.text('İlim Yolu'), findsNothing);
  });

  test('aynı yolu iki modül tanımlarsa StateError', () {
    expect(
      () => buildAppRouter(
        modules: [
          FakeModule(id: 'a'),
          FakeModule(id: 'b'),
        ],
        baseRoutes: _baseRoutes(),
      ),
      throwsStateError,
    );
  });

  test('modül temel rota yolunu tekrarlarsa StateError', () {
    expect(
      () => buildAppRouter(
        modules: [FakeModule(path: '/')],
        baseRoutes: _baseRoutes(),
      ),
      throwsStateError,
    );
  });

  test('aynı modül kimliği iki kez verilirse StateError', () {
    expect(
      () => buildAppRouter(
        modules: [
          FakeModule(),
          FakeModule(path: '/baska'),
        ],
        baseRoutes: _baseRoutes(),
      ),
      throwsStateError,
    );
  });
}
