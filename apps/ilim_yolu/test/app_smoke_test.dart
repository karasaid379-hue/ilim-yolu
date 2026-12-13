import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_features/module_api.dart'
    hide HomeCardBuilder, SettingsSectionBuilder, UiFeatureModule;
import 'package:ilim_yolu/bootstrap.dart';
import 'package:material_ui/material_ui.dart';

final class _FakeModule implements UiFeatureModule {
  @override
  String get id => 'sahte';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: '/deneme',
      builder: (context, state) => const Text('deneme-ekran'),
    ),
  ];

  @override
  List<HomeCardBuilder> get homeCards => const [];

  @override
  List<SettingsSectionBuilder> get settingsSections => const [];

  @override
  List<LeaderboardSource> get leaderboardSources => const [];

  @override
  IntentParser? get intentParser => null;

  @override
  Future<void> init(ModuleContext context) async {}
}

void main() {
  testWidgets('çevrimdışı uygulama Türkçe ana ekranla açılır', (tester) async {
    await bootstrap(modules: const []);
    await tester.pumpAndSettle();

    expect(find.text('İlim Yolu'), findsOneWidget);
    final context = tester.element(find.byType(PlaceholderHomeScreen));
    expect(Localizations.localeOf(context), const Locale('tr'));
  });

  testWidgets('bootstrap ile verilen modülün rotası açılır', (tester) async {
    await bootstrap(modules: [_FakeModule()]);
    await tester.pumpAndSettle();

    GoRouter.of(tester.element(find.byType(PlaceholderHomeScreen)))
        .go('/deneme');
    await tester.pumpAndSettle();

    expect(find.text('deneme-ekran'), findsOneWidget);
  });
}
