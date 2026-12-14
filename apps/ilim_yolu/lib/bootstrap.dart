import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'app_router.dart';
import 'data/device_data.dart';
import 'data_error_app.dart';
import 'dev_pack_banner.dart';

/// Uygulamanın teması. Varsayılan Cam gece; profil ve ayarlara bağlama A2/P8'de yapılır.
final themeDataProvider = Provider<ThemeData>(
  (ref) => buildIyTheme(AppTheme.cam),
);

/// Temel rotalar ile modül rotalarını birleştiren yönlendirici.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = buildIlimRouter(modules: ref.watch(featureModulesProvider));
  ref.onDispose(router.dispose);
  return router;
});

/// Veri ortamını hazırlayan işlev; testler bellek içi olanı verir.
typedef OfflineDataFactory = Future<OfflineDataEnvironment> Function();

/// Çevrimdışı ve çevrimiçi giriş noktalarının ortak başlatma işlevi.
///
/// [data] verilmezse cihazdaki veritabanları açılır. Açılamazsa modüller
/// başlatılmadan [DataErrorApp] gösterilir.
Future<void> bootstrap({
  required List<UiFeatureModule> modules,
  OfflineDataFactory? data,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerIlimUiLicenses();
  final OfflineDataEnvironment environment;
  try {
    environment = await (data ?? openDeviceData)();
  } on Object catch (error) {
    // İleti dosya yolu veya kayıt içeriği taşıyabilir; yalnızca tür yazılır.
    debugPrint('Veri açılamadı (${error.runtimeType})');
    runApp(const DataErrorApp());
    return;
  }
  final active = await _initModules(
    modules,
    ModuleContext(
      outbox: environment.outbox,
      contentPacks: environment.contentPacks,
    ),
  );
  runApp(
    ProviderScope(
      overrides: [
        featureModulesProvider.overrideWithValue(active),
        questionRepositoryProvider.overrideWithValue(environment.questions),
        contentRepositoryProvider.overrideWithValue(environment.content),
        profileRepositoryProvider.overrideWithValue(environment.profiles),
        roundRepositoryProvider.overrideWithValue(environment.rounds),
        contentPackStateProvider.overrideWithValue(
          environment.contentPackState,
        ),
      ],
      child: const IlimYoluApp(),
    ),
  );
}

/// Modülleri sırayla başlatır; hata atan modül uygulamaya eklenmez.
Future<List<UiFeatureModule>> _initModules(
  List<UiFeatureModule> modules,
  ModuleContext context,
) async {
  final active = <UiFeatureModule>[];
  for (final module in modules) {
    try {
      await module.init(context);
      active.add(module);
    } on Object catch (error) {
      // Hata iletisi kişisel veri taşıyabilir; yalnızca türü yazılır.
      debugPrint('Modül başlatılamadı: ${module.id} (${error.runtimeType})');
    }
  }
  return active;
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
      // Görsel ayarlar (kalite, hareketi/şeffaflığı azalt) kökte bir kez
      // sarılır; kullanıcı ayarlarına bağlama A6'dadır.
      builder: (context, child) =>
          IyVisualSettings(child: DevPackBanner(child: child!)),
    );
  }
}
