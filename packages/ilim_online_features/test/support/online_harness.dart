/// Çevrimiçi anlama arayüz testlerinin düzeneği: sahte taşıma, bellek içi
/// ayar deposu, değiştirilebilir etkin profil ve modülün bölümü ile
/// rotaları.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_online_features/ilim_online_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Çağrıları sayan sahte taşıma (ağ yok).
final class FakeTransport implements AssistantTransport {
  /// Ayrıştırma çağrıları.
  int parseCalls = 0;

  /// Politika çağrıları.
  int policyCalls = 0;

  /// Bildirim çağrıları.
  int reportCalls = 0;

  /// Politika çağrısında atılacak hata.
  Object? policyError;

  /// Verilirse politika yanıtı bu tamamlanana kadar bekler (bekleme
  /// durumunun testi).
  Completer<void>? policyGate;

  /// Ayrıştırma yanıtı.
  AssistantParseResponse parseValue = AssistantParseResponse(
    status: AssistantParseStatus.disabled,
    intentSchemaVersion: kIntentSchemaVersion,
  );

  /// Politika yanıtı.
  AssistantPolicy policyValue = AssistantPolicy(
    enabled: true,
    audience: kAssistantAudienceAdults18,
    disclosureVersion: kClientDisclosureVersion,
    providerDisplayName: 'Google Gemini',
    catalogVersion: 'b' * 64,
  );

  /// Bütün çağrılar.
  int get calls => parseCalls + policyCalls + reportCalls;

  @override
  Future<AssistantParseResponse> parseQuizIntent(
    AssistantParseRequest request,
  ) async {
    parseCalls++;
    return parseValue;
  }

  @override
  Future<AssistantPolicy> policy() async {
    policyCalls++;
    await policyGate?.future;
    final error = policyError;
    if (error != null) throw error;
    return policyValue;
  }

  @override
  Future<void> reportMisunderstanding(MisunderstandingReport report) async {
    reportCalls++;
  }
}

/// Testte değiştirilebilen etkin profil.
final class TestProfiles extends Notifier<ModuleProfile?> {
  /// [initial] ile başlar.
  TestProfiles(this.initial);

  /// Açılış profili.
  final ModuleProfile? initial;

  @override
  ModuleProfile? build() => initial;

  /// Etkin profili değiştirir.
  void set(ModuleProfile? profile) => state = profile;
}

/// Cihazdaki profil listesi (test; anahtar ve yaş).
final class TestDeviceProfiles extends Notifier<List<ModuleProfile>> {
  /// [initial] ile başlar.
  TestDeviceProfiles(this.initial);

  /// Açılış listesi.
  final List<ModuleProfile> initial;

  @override
  List<ModuleProfile> build() => initial;

  /// Listeyi değiştirir (ör. bir profilin yaşı düzenlendi).
  void set(List<ModuleProfile> profiles) => state = profiles;
}

/// Cihazdaki profil listesi (test).
final testDeviceProfilesProvider =
    NotifierProvider<TestDeviceProfiles, List<ModuleProfile>>(
      () => TestDeviceProfiles(const []),
    );

/// Etkin profil (test).
final testProfileProvider = NotifierProvider<TestProfiles, ModuleProfile?>(
  () => TestProfiles(null),
);

/// Uygulamadaki okuyucunun eşi: sağlayıcılardan okur.
final class RefProfileReader implements ModuleProfileReader {
  /// Okuyucu.
  RefProfileReader(this._ref);

  final Ref _ref;

  @override
  ModuleProfile? activeProfile() => _ref.read(moduleProfileProvider);

  @override
  Future<List<String>> deviceProfileNames() =>
      _ref.read(moduleDeviceProfileNamesProvider.future);

  /// Test kaynağından eşzamanlı okunur. `moduleDeviceProfilesProvider`
  /// bölüm tarafından pompalama sırasında (sahte zaman bölgesinde)
  /// dinlendiği için onun `future`'ı `tester.runAsync` içinde tamamlanmaz;
  /// aynı listeyi taşıyan [testDeviceProfilesProvider] okunur.
  @override
  Future<List<ModuleProfile>> deviceProfiles() async =>
      _ref.read(testDeviceProfilesProvider);
}

/// Kurulu düzenek.
final class OnlineHarness {
  OnlineHarness._(this.container, this.router, this.module);

  /// Sağlayıcı kabı.
  final ProviderContainer container;

  /// Yönlendirici.
  final GoRouter router;

  /// Modül.
  final OnlineModule module;

  /// Etkin profili değiştirir.
  void setProfile(ModuleProfile? profile) =>
      container.read(testProfileProvider.notifier).set(profile);

  /// Cihazdaki profil listesini değiştirir.
  void setDeviceProfiles(List<ModuleProfile> profiles) =>
      container.read(testDeviceProfilesProvider.notifier).set(profiles);
}

/// Yetişkin profil.
const ModuleProfile adult = ModuleProfile(key: 'p1-1', age: 30);

/// Modülün profil bölümünü (ve rotalarını) kurar. Uygulamanın kök
/// yerelleştirmesinde Dal 2 temsilcisi YOKTUR (uygulamadaki gibi); bölüm
/// kendi kapsamını kurmalıdır.
Future<OnlineHarness> pumpOnline(
  WidgetTester tester, {
  required OnlineModule module,
  ModuleProfile? profile = adult,
  List<String> names = const ['Ali', 'Zeynep'],
  List<ModuleProfile>? deviceProfiles,
  IyPalette palette = IyPalette.camNight,
  double textScale = 1,
  bool reduceTransparency = false,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      testProfileProvider.overrideWith(() => TestProfiles(profile)),
      moduleProfileProvider.overrideWith(
        (ref) => ref.watch(testProfileProvider),
      ),
      moduleDeviceProfileNamesProvider.overrideWith((ref) async => names),
      testDeviceProfilesProvider.overrideWith(
        () => TestDeviceProfiles(deviceProfiles ?? [?profile]),
      ),
      moduleDeviceProfilesProvider.overrideWith(
        (ref) async => ref.watch(testDeviceProfilesProvider),
      ),
      // Uygulamanın başlatmasındaki bağlamanın eşi.
      intentParserProvider.overrideWith((ref) {
        module.parser.attachProfiles(RefProfileReader(ref));
        return module.parser;
      }),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => _Scene(
          children: [
            for (final section in module.settingsSections)
              Builder(builder: section),
          ],
        ),
      ),
      ...module.routes,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        theme: buildIyThemeForPalette(palette),
        locale: const Locale('tr'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('tr')],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: IyVisualSettings(
            reduceMotion: true,
            reduceTransparency: reduceTransparency,
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return OnlineHarness._(container, router, module);
}

/// Modül (bellek içi depo, sahte taşıma).
OnlineModule testModule({
  required FakeTransport transport,
  required OnlineAssistSettingsStore store,
  bool developerPreview = false,
  bool? debugBuild,
}) => OnlineModule(
  api: AssistantApi(transport),
  store: store,
  appVersion: '1.0.0',
  developerPreview: developerPreview,
  debugBuild: debugBuild ?? kDebugMode,
);

/// Profil sayfasına benzer zemin: palet degradesi ve sayfa kenar boşluğu.
class _Scene extends StatelessWidget {
  const _Scene({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final c = iy.colors;
    // Profil sayfası gibi: metin stili Material'dan gelir.
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.bgTop, c.bgMid, c.bgBottom],
          ),
        ),
        child: SizedBox.expand(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(iy.spacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: iy.spacing.l,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Okuması [gate] tamamlanana kadar bekleyen depo (yükleniyor durumu).
final class SlowReadStore implements OnlineAssistSettingsStore {
  /// [inner] asıl depo.
  SlowReadStore(this.inner);

  /// Asıl depo.
  final OnlineAssistSettingsStore inner;

  /// Okumanın beklediği kapı.
  final Completer<void> gate = Completer<void>();

  @override
  Future<OnlineAssistSettings> read(String profileKey) async {
    await gate.future;
    return inner.read(profileKey);
  }

  @override
  Future<void> enable(
    String profileKey, {
    required int disclosureVersion,
    required String providerName,
  }) => inner.enable(
    profileKey,
    disclosureVersion: disclosureVersion,
    providerName: providerName,
  );

  @override
  Future<void> disable(String profileKey) => inner.disable(profileKey);

  @override
  Future<String> installId() => inner.installId();
}
