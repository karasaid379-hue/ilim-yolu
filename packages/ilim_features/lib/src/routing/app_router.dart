import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../module/ui_feature_module.dart';

/// Temel rotalar ile modül rotalarını birleştiren yönlendiriciyi kurar.
///
/// [initialLocation] uygulama açılınca gösterilen konumdur (varsayılan `/`).
/// [redirect] ve [refreshListenable] doğrudan [GoRouter]'a verilir.
/// İki modül aynı kimliği taşırsa ya da iki rota aynı yolu tanımlarsa
/// [StateError] fırlatır.
GoRouter buildAppRouter({
  required List<UiFeatureModule> modules,
  required List<RouteBase> baseRoutes,
  String initialLocation = '/',
  GoRouterRedirect? redirect,
  Listenable? refreshListenable,
}) {
  final ids = <String>{};
  for (final module in modules) {
    if (!ids.add(module.id)) {
      throw StateError('Aynı modül kimliği iki kez kayıtlı: ${module.id}');
    }
  }

  final routes = <RouteBase>[
    ...baseRoutes,
    for (final module in modules) ...module.routes,
  ];
  _checkPaths(routes, '', <String>{});
  return GoRouter(
    routes: routes,
    initialLocation: initialLocation,
    redirect: redirect,
    refreshListenable: refreshListenable,
  );
}

void _checkPaths(List<RouteBase> routes, String parent, Set<String> seen) {
  for (final route in routes) {
    var prefix = parent;
    if (route is GoRoute) {
      prefix = _join(parent, route.path);
      // Parametre adı farklı olsa da `/a/:id` ile `/a/:ad` çakışır.
      final key = prefix.replaceAll(RegExp(r':[^/]+'), ':');
      if (!seen.add(key)) {
        throw StateError('Aynı rota yolu iki kez tanımlı: $prefix');
      }
    }
    _checkPaths(route.routes, prefix, seen);
  }
}

String _join(String parent, String path) {
  final segments = '$parent/$path'.split('/').where((s) => s.isNotEmpty);
  return '/${segments.join('/')}';
}
