import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Uygulamanın teması. A2'de profil ve ayarlara göre değişir.
final themeDataProvider = Provider<ThemeData>((ref) => buildPlaceholderTheme());

/// Temel rotalar ile modül rotalarını birleştiren yönlendirici.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = buildAppRouter(
    modules: ref.watch(featureModulesProvider),
    baseRoutes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const PlaceholderHomeScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Çevrimdışı ve çevrimiçi giriş noktalarının ortak başlatma işlevi.
Future<void> bootstrap({required List<UiFeatureModule> modules}) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Modüllerin `init(ModuleContext)` çağrısı A1'de eklenir: giden kutusu ve
  // içerik paketi kaynakları veri katmanıyla birlikte gelir.
  runApp(
    ProviderScope(
      overrides: [featureModulesProvider.overrideWithValue(modules)],
      child: const IlimYoluApp(),
    ),
  );
}

/// İlim Yolu uygulamasının kök bileşeni.
class IlimYoluApp extends ConsumerWidget {
  /// Kök bileşeni oluşturur.
  const IlimYoluApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      routerConfig: ref.watch(appRouterProvider),
      theme: ref.watch(themeDataProvider),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
