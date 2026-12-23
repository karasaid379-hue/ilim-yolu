import 'dart:async';
import 'dart:io';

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
import 'app_version.dart';
import 'audio_services.dart';
import 'data/device_data.dart';
import 'data/vault_old_data_store.dart';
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

/// Kullanıcı verisi kasasını veren işlev.
typedef UserDataVaultFactory = Future<UserDataVault> Function();

/// Çevrimdışı ve çevrimiçi giriş noktalarının ortak başlatma işlevi.
///
/// [data] verilmezse cihazdaki veritabanları açılır. Açılamazsa modüller
/// başlatılmadan hata ekranı gösterilir: dosya gerçekten bozuksa kurtarma
/// ekranı ([DataRecoveryApp]), değilse yalnız "Yeniden dene" sunan
/// [DataErrorApp]. Uygulama kendiliğinden hiçbir veriyi sıfırlamaz.
///
/// [vault] kurtarma ve eski kopya işlemlerinin klasörleridir; [data] de
/// [vault] de verilmezse cihazınki kullanılır.
///
/// [audio] verilmezse gerçek ses, titreşim ve sesli okuma kurulur
/// ([createDeviceAudio]); testler sahte bir fabrika verir ve ses motoru
/// başlatılmaz. Kurulum hata verirse uygulama sessiz açılır. Ses yüklemesi
/// (`preload`) uygulamanın açılmasını BEKLETMEZ.
Future<void> bootstrap({
  required List<UiFeatureModule> modules,
  OfflineDataFactory? data,
  AppAudioFactory audio = createDeviceAudio,
  UserDataVaultFactory? vault,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerIlimUiLicenses();
  await _Launcher(
    modules: modules,
    data: data ?? openDeviceData,
    audio: audio,
    vault: vault ?? (data == null ? openDeviceVault : null),
  ).launch();
}

/// Açılış denemesi; "Yeniden dene" ve kurtarma işlemleri yeniden çağırır.
final class _Launcher {
  _Launcher({
    required this.modules,
    required this.data,
    required this.audio,
    required this.vault,
  });

  final List<UiFeatureModule> modules;
  final OfflineDataFactory data;
  final AppAudioFactory audio;
  final UserDataVaultFactory? vault;

  bool _launching = false;

  /// Ses hizmetleri bir kez kurulur; kurtarmadan sonraki açılış da aynısını
  /// kullanır.
  AppAudio? _services;

  /// Sonradan bozuk çıkan verinin bağlantısı kapandı mı; kurtarma işlemleri
  /// dosyaya dokunmadan önce bunu bekler.
  Future<void> _released = Future.value();

  Future<void> launch() async {
    // Art arda dokunuş ikinci bir açılış başlatmasın.
    if (_launching) return;
    _launching = true;
    try {
      await _open();
    } finally {
      _launching = false;
    }
  }

  Future<void> _open() async {
    // Bozuk çıkan önceki bağlantı hâlâ kapanıyor olabilir.
    await _released;
    OfflineDataEnvironment? opened;
    final Profile? lastProfile;
    try {
      opened = await data();
      lastProfile = await opened.profiles.lastUsed();
    } on Object catch (error) {
      // İleti dosya yolu veya kayıt içeriği taşıyabilir; yalnızca tür
      // yazılır.
      debugPrint('Veri açılamadı (${error.runtimeType})');
      // Kurtarma dosyaları taşır: açık bağlantı kalmamalı.
      try {
        if (opened != null) await opened.close();
      } on Object catch (closing) {
        debugPrint('Veri kapatılamadı (${closing.runtimeType})');
      }
      await _showError(classifyUserDataError(error));
      return;
    }
    final environment = opened;
    // Büyük dosyada doldurma da yazma olduğundan tam denetimi bekler; ilk
    // kareyi geciktirmez.
    final checkLater = environment.awaitsFullCheck;
    final backfilled = Completer<void>();
    if (!checkLater) await _backfill(environment);
    final active = await _initModules(
      modules,
      ModuleContext(
        outbox: environment.outbox,
        contentPacks: environment.contentPacks,
      ),
    );
    final services = _services ??= _startAudio(
      audio,
      lastProfile?.sound ?? const SoundPrefs(),
    );
    runApp(
      _IlimRoot(
        environment: environment,
        modules: active,
        services: services,
        lastProfile: lastProfile,
        vault: vault,
        backfilled: checkLater ? backfilled.future : null,
      ),
    );
    if (checkLater) unawaited(_checkLarge(environment, backfilled));
  }

  /// Güncellemeden sonraki tek seferlik doldurma (yalnız cihaz verisi).
  Future<void> _backfill(OfflineDataEnvironment environment) async {
    try {
      await environment.runDataBackfill();
    } on Object catch (error) {
      // Uygulama yine açılır; yazım geri alınmıştır, sonraki açılışta yeniden
      // denenir.
      debugPrint('Veri güncellenemedi (${error.runtimeType})');
    }
  }

  /// Açılışta yalnız bir kısmı denetlenen büyük dosyanın tam denetimi, ilk
  /// kareden sonra. O ana kadar gelen yazmalar bekler, okumalar sürer.
  ///
  /// Temizse doldurma çalışır ve [backfilled] tamamlanır. Bozuksa bekleyen
  /// yazmalar hata alır, kurtarma ekranına geçilir ve bağlantı kapanır; dosya
  /// denetlenemediyse aynı biçimde hata ekranına. Dosyaya dokunulmaz.
  Future<void> _checkLarge(
    OfflineDataEnvironment environment,
    Completer<void> backfilled,
  ) async {
    await WidgetsBinding.instance.endOfFrame;
    final (:problem, :errorType) = await environment.runFullCheck();
    if (problem == null) {
      await _backfill(environment);
      backfilled.complete();
      return;
    }
    debugPrint(
      problem == UserDataProblem.corrupt
          ? 'Veri bozuk bulundu'
          : 'Veri denetlenemedi ($errorType)',
    );
    final closed = Completer<void>();
    _released = closed.future;
    await _showError(problem);
    // Önce uygulamanın ağacı kalkar, sonra bağlantı kapanır.
    await WidgetsBinding.instance.endOfFrame;
    try {
      await environment.close();
    } on Object catch (error) {
      debugPrint('Veri kapatılamadı (${error.runtimeType})');
    } finally {
      closed.complete();
    }
  }

  Future<void> _showError(UserDataProblem problem) async {
    final open = vault;
    if (problem == UserDataProblem.corrupt && open != null) {
      try {
        final folders = await open();
        final hadOldCopy = folders.hasOldCopy;
        // İşaret açılıştan sonra da yazılabilir; iOS yedeğine girmesin.
        // Öteki platformlarda kanal yoktur, çağrı bir şey yapmaz.
        unawaited(excludeFromBackup([folders.suspicion.directory]));
        runApp(
          DataRecoveryApp(
            gateStore: FileParentGateStore(
              File.fromUri(folders.root.uri.resolve(recoveryGateFileName)),
            ),
            screen: DataRecoveryScreen(
              hasOldCopy: hadOldCopy,
              readableProfiles: readableProfileCount(
                File.fromUri(folders.userDirectory.uri.resolve(userDbFileName)),
              ),
              onRetry: launch,
              onStartFresh: () async {
                await _released;
                await folders.setAside(replaceOld: hadOldCopy);
                await launch();
              },
              onRemove: () async {
                await _released;
                await folders.discardOldCopy();
                await folders.discardCurrent();
                await launch();
              },
            ),
          ),
        );
        return;
      } on Object catch (error) {
        debugPrint('Kurtarma açılamadı (${error.runtimeType})');
      }
    }
    runApp(DataErrorApp(problem: problem, onRetry: launch));
  }
}

/// Açılmış veriyle uygulama. Soru paketi yeniden denendiğinde sağlayıcı kabı
/// baştan kurulur; kullanıcı veritabanı açık kalır.
class _IlimRoot extends StatefulWidget {
  const _IlimRoot({
    required this.environment,
    required this.modules,
    required this.services,
    required this.lastProfile,
    required this.vault,
    required this.backfilled,
  });

  final OfflineDataEnvironment environment;
  final List<UiFeatureModule> modules;
  final AppAudio services;
  final Profile? lastProfile;
  final UserDataVaultFactory? vault;

  /// Doldurma ilk kareden sonraya kaldıysa bitişi; yoksa `null`.
  final Future<void>? backfilled;

  @override
  State<_IlimRoot> createState() => _IlimRootState();
}

class _IlimRootState extends State<_IlimRoot> {
  late Profile? _lastProfile = widget.lastProfile;
  int _generation = 0;
  bool _reloading = false;

  Future<void> _reloadContent() async {
    if (_reloading) return;
    _reloading = true;
    try {
      await widget.environment.reloadContent();
      final last = await widget.environment.profiles.lastUsed();
      if (!mounted) return;
      setState(() {
        _lastProfile = last;
        _generation++;
      });
    } finally {
      _reloading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final environment = widget.environment;
    final services = widget.services;
    final vault = widget.vault;
    final parser = moduleIntentParser(widget.modules);
    return ProviderScope(
      key: ValueKey(_generation),
      overrides: [
        featureModulesProvider.overrideWithValue(widget.modules),
        // Modül yoksa (Dal 1) cihazdaki kural ayrıştırıcısı kalır. Profil
        // bilgisi isteyen ayrıştırıcıya salt okunur okuyucu verilir.
        if (parser != null)
          intentParserProvider.overrideWith((ref) {
            if (parser is ProfileAwareIntentParser) {
              parser.attachProfiles(ProviderModuleProfileReader(ref));
            }
            return parser;
          }),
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
        initialProfileProvider.overrideWithValue(_lastProfile),
        // Ebeveyn kapısı: yazıyla sorulan çarpma. Kimlik doğrulaması
        // değildir; yanlışlıkla değiştirmeyi zorlaştırır.
        parentGateProvider.overrideWithValue(const DialogParentGate()),
        contentPackStateProvider.overrideWithValue(
          environment.contentPackState,
        ),
        contentReloadProvider.overrideWithValue(_reloadContent),
        contentReloadedProvider.overrideWithValue(_generation > 0),
        appVersionProvider.overrideWithValue(kAppVersion),
        if (vault != null)
          oldUserDataStoreProvider.overrideWithValue(VaultOldDataStore(vault)),
        // Ses, titreşim ve cihaz üstü sesli okuma. Ses tercihlerini servise
        // IlimAudioRoot uygular (profil değişince); burada ikinci bir
        // bağlama yoktur.
        audioServiceProvider.overrideWithValue(services.audio),
        hapticServiceProvider.overrideWithValue(services.haptic),
        questionReadAloudProvider.overrideWithValue(services.readAloud),
        // iOS "şeffaflığı azalt" (kanal kayıtlı değilse false).
        platformReduceTransparencyOverride,
      ],
      child: _RefreshAfter(widget.backfilled, child: const IlimYoluApp()),
    );
  }
}

/// [done] bitince kayıtlardan okunan verileri yeniler: o ana kadar açılmış
/// ekranlar doldurulmamış konu ve rozetleri okumuş olabilir.
class _RefreshAfter extends StatefulWidget {
  const _RefreshAfter(this.done, {required this.child});

  final Future<void>? done;
  final Widget child;

  @override
  State<_RefreshAfter> createState() => _RefreshAfterState();
}

class _RefreshAfterState extends State<_RefreshAfter> {
  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final done = widget.done;
    if (done == null) return;
    await done;
    if (!mounted) return;
    invalidateRoundData(ProviderScope.containerOf(context, listen: false));
  }

  @override
  Widget build(BuildContext context) => widget.child;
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

/// Başlatılmış modüllerden ilk ayrıştırıcı veren modülün ayrıştırıcısı;
/// yoksa `null` (Rehber cihazdaki kural ayrıştırıcısıyla çalışır).
@visibleForTesting
IntentParser? moduleIntentParser(List<UiFeatureModule> modules) {
  for (final module in modules) {
    if (module.intentParser case final parser?) return parser;
  }
  return null;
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
