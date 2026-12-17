import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility_channel.dart';
import 'app_router.dart';
import 'audio_services.dart';
import 'data/device_data.dart';
import 'data_error_app.dart';
import 'dev_pack_banner.dart';

/// Temel rotalar ile modül rotalarını birleştiren yönlendirici. Profil
/// yoksa profil oluşturma, varsa son kullanılan profille ana ekran açılır.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = buildIlimRouter(
    ref: ref,
    modules: ref.watch(featureModulesProvider),
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Veri ortamını hazırlayan işlev; testler bellek içi olanı verir.
typedef OfflineDataFactory = Future<OfflineDataEnvironment> Function();

/// Çevrimdışı ve çevrimiçi giriş noktalarının ortak başlatma işlevi.
///
/// [data] verilmezse cihazdaki veritabanları açılır. Açılamazsa modüller
/// başlatılmadan [DataErrorApp] gösterilir.
///
/// [audio] verilmezse gerçek ses, titreşim ve sesli okuma kurulur
/// ([createDeviceAudio]); testler sahte bir fabrika verir ve ses motoru
/// başlatılmaz. Kurulum hata verirse uygulama sessiz açılır. Ses yüklemesi
/// (`preload`) uygulamanın açılmasını BEKLETMEZ.
Future<void> bootstrap({
  required List<UiFeatureModule> modules,
  OfflineDataFactory? data,
  AppAudioFactory audio = createDeviceAudio,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerIlimUiLicenses();
  final OfflineDataEnvironment environment;
  final Profile? lastProfile;
  try {
    environment = await (data ?? openDeviceData)();
    lastProfile = await environment.profiles.lastUsed();
  } on Object catch (error) {
    // İleti dosya yolu veya kayıt içeriği taşıyabilir; yalnızca tür yazılır.
    debugPrint('Veri açılamadı (${error.runtimeType})');
    runApp(const DataErrorApp());
    return;
  }
  try {
    // Güncellemeden sonraki tek seferlik doldurma (yalnız cihaz verisi).
    await environment.runDataBackfill();
  } on Object catch (error) {
    // Uygulama yine açılır; yazım geri alınmıştır, sonraki açılışta yeniden
    // denenir.
    debugPrint('Veri güncellenemedi (${error.runtimeType})');
  }
  final active = await _initModules(
    modules,
    ModuleContext(
      outbox: environment.outbox,
      contentPacks: environment.contentPacks,
    ),
  );
  final services = _startAudio(audio, lastProfile?.sound ?? const SoundPrefs());
  runApp(
    ProviderScope(
      overrides: [
        featureModulesProvider.overrideWithValue(active),
        questionRepositoryProvider.overrideWithValue(environment.questions),
        contentRepositoryProvider.overrideWithValue(environment.content),
        profileRepositoryProvider.overrideWithValue(environment.profiles),
        roundRepositoryProvider.overrideWithValue(environment.rounds),
        roundStatsRepositoryProvider.overrideWithValue(environment.roundStats),
        mistakeRepositoryProvider.overrideWithValue(environment.mistakes),
        badgeRepositoryProvider.overrideWithValue(environment.badges),
        deviceSettingsRepositoryProvider.overrideWithValue(
          environment.deviceSettings,
        ),
        initialProfileProvider.overrideWithValue(lastProfile),
        // Ebeveyn kapısı: yazıyla sorulan çarpma. Kimlik doğrulaması
        // değildir; yanlışlıkla değiştirmeyi zorlaştırır.
        parentGateProvider.overrideWithValue(const DialogParentGate()),
        contentPackStateProvider.overrideWithValue(
          environment.contentPackState,
        ),
        // Ses, titreşim ve cihaz üstü sesli okuma. Ses tercihlerini servise
        // IlimAudioRoot uygular (profil değişince); burada ikinci bir
        // bağlama yoktur.
        audioServiceProvider.overrideWithValue(services.audio),
        hapticServiceProvider.overrideWithValue(services.haptic),
        questionReadAloudProvider.overrideWithValue(services.readAloud),
        // iOS "şeffaflığı azalt" (kanal kayıtlı değilse false).
        platformReduceTransparencyOverride,
      ],
      child: const IlimYoluApp(),
    ),
  );
}

/// Ses hizmetlerini kurar ve yüklemeyi arka planda başlatır.
///
/// Fabrika hata verirse sessiz hizmetler kullanılır. Yükleme hatası
/// uygulamayı etkilemez: ses servisi hazır olmadan çalmaz (sessiz kalır).
/// Yalnız hata türü yazılır; ileti dosya yolu taşıyabilir.
AppAudio _startAudio(AppAudioFactory factory, SoundPrefs initialPrefs) {
  final AppAudio services;
  try {
    services = factory(initialPrefs);
  } on Object catch (error) {
    debugPrint('Ses kurulamadı, sessiz çalışılıyor (${error.runtimeType})');
    return const AppAudio.silent();
  }
  unawaited(_preload(services.audio));
  return services;
}

Future<void> _preload(AudioService audio) async {
  try {
    await audio.preload();
  } on Object catch (error) {
    debugPrint('Sesler yüklenemedi (${error.runtimeType})');
  }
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
///
/// Tema profilden (tema tercihi ya da yaşa göre) ve Cam için profilin
/// görünüm tercihinden ya da platform parlaklığından gelir; platform
/// parlaklığı değişince güncellenir.
class IlimYoluApp extends ConsumerStatefulWidget {
  /// Kök bileşeni oluşturur.
  const IlimYoluApp({super.key});

  @override
  ConsumerState<IlimYoluApp> createState() => _IlimYoluAppState();
}

class _IlimYoluAppState extends ConsumerState<IlimYoluApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    ref
        .read(platformBrightnessProvider.notifier)
        .update(WidgetsBinding.instance.platformDispatcher.platformBrightness);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: ref.watch(appRouterProvider),
      theme: ref.watch(themeDataProvider),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Görsel ayarlar kökte bir kez sarılır: kalite cihaz ayarından; yazı
      // boyutu, hareketi/şeffaflığı azalt ve Cam gece/gündüz profilin
      // görünüm tercihinden, platform ayarıyla birleştirilerek.
      builder: (context, child) =>
          IlimAppearanceRoot(child: DevPackBanner(child: child!)),
    );
  }
}
