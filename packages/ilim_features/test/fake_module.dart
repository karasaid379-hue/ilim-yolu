import 'package:go_router/go_router.dart';
import 'package:ilim_features/module_api.dart';
import 'package:material_ui/material_ui.dart';

/// Testlerde kullanılan sahte modül.
final class FakeModule implements UiFeatureModule {
  FakeModule({this.id = 'sahte', this.path = '/deneme'});

  final String path;

  @override
  final String id;

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: path,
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
