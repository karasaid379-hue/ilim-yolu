import 'package:go_router/go_router.dart';
import 'package:ilim_features/module_api.dart';
import 'package:material_ui/material_ui.dart';

/// Kukla modül; [error] verilirse `init` hata atar.
final class FakeModule implements UiFeatureModule {
  FakeModule({
    this.id = 'sahte',
    this.path = '/deneme',
    this.error,
    this.intentParser,
  });

  @override
  final String id;

  /// Eklenen rotanın yolu.
  final String path;

  /// `init` sırasında atılacak hata.
  final Object? error;

  /// `init` çağrısında verilen bağlam.
  ModuleContext? context;

  @override
  List<RouteBase> get routes => [
    GoRoute(path: path, builder: (context, state) => Text('$id-ekran')),
  ];

  @override
  List<HomeCardBuilder> get homeCards => const [];

  @override
  List<SettingsSectionBuilder> get settingsSections => const [];

  @override
  List<LeaderboardSource> get leaderboardSources => const [];

  @override
  final IntentParser? intentParser;

  @override
  Future<void> init(ModuleContext context) async {
    this.context = context;
    if (error case final error?) throw error;
  }
}
