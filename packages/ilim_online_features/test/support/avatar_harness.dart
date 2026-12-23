/// Yapay zekâ avatarı arayüz testlerinin düzeneği: sahte taşıma (ağ yok),
/// bellek içi onay deposu, profil düzenlemedeki gibi kurulmuş avatar seçicisi
/// ve profil bölümü.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_online_features/ilim_online_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Test profili anahtarı.
const String avatarProfileKey = 'p1-1';

/// Güncel politika.
AvatarPolicy avatarPolicy({
  bool enabled = true,
  String providerDisplayName = kAnthropicProviderDisplayName,
}) => AvatarPolicy(
  enabled: enabled,
  audience: kAvatarAudienceAdults18,
  disclosureVersion: kClientAvatarDisclosureVersion,
  processingPolicyVersion: kClientAvatarProcessingPolicyVersion,
  providerId: 'anthropic',
  providerDisplayName: providerDisplayName,
  catalogVersion: kAvatarCatalogVersion,
);

/// Güncel onay kaydı.
const AvatarConsentRecord currentRecord = AvatarConsentRecord(
  disclosureVersion: kClientAvatarDisclosureVersion,
  processingPolicyVersion: kClientAvatarProcessingPolicyVersion,
  providerId: 'anthropic',
  providerDisplayName: kAnthropicProviderDisplayName,
);

String _draft(String outfit, String background) => AvatarCodec.encodeDraft(
  CharacterDraft(
    outfitId: outfit,
    backgroundId: background,
    accessoryIds: const [],
    paletteId: 'pal.turkuaz',
  ),
);

/// Birbirinden farklı üç taslak.
final List<String> threeDrafts = [
  _draft('outfit.onluk', 'bg.bahce'),
  _draft('outfit.kazak', 'bg.kutuphane'),
  _draft('outfit.spor', 'bg.gokyuzu'),
];

/// Çağrıları sayan sahte taşıma.
final class FakeAvatarTransport implements AvatarTransport {
  /// Politika çağrıları.
  int policyCalls = 0;

  /// Yetki çağrıları.
  int grantCalls = 0;

  /// İptal çağrıları.
  int revokeCalls = 0;

  /// Öneri çağrıları.
  int suggestCalls = 0;

  /// Bütün çağrılar.
  int get calls => policyCalls + grantCalls + revokeCalls + suggestCalls;

  /// Politika yanıtı.
  AvatarPolicy policyValue = avatarPolicy();

  /// Politika çağrısında atılacak hata.
  Object? policyError;

  /// Öneri yanıtı.
  AvatarSuggestResponse suggestValue = AvatarSuggestResponse(
    status: AvatarApiStatus.ok,
    drafts: threeDrafts,
  );

  /// Öneri yanıtının gecikmesi.
  Duration? suggestDelay;

  /// Gönderilen öneri istekleri.
  final List<AvatarSuggestRequest> requests = [];

  @override
  Future<AvatarPolicy> policy() async {
    policyCalls++;
    final error = policyError;
    if (error != null) throw error;
    return policyValue;
  }

  @override
  Future<AvatarConsentGrant> grantConsent(
    AvatarConsentAcceptance acceptance,
  ) async {
    grantCalls++;
    return AvatarConsentGrant(status: AvatarApiStatus.ok, grant: 'yetki');
  }

  @override
  Future<AvatarApiStatus> revokeConsent(AvatarRevokeRequest request) async {
    revokeCalls++;
    return AvatarApiStatus.ok;
  }

  @override
  Future<AvatarSuggestResponse> suggest(AvatarSuggestRequest request) async {
    suggestCalls++;
    requests.add(request);
    final delay = suggestDelay;
    if (delay != null) await Future<void>.delayed(delay);
    return suggestValue;
  }
}

/// Silmesi istenince hata veren bellek deposu.
final class FlakyAvatarStore implements AvatarConsentStore {
  final MemoryAvatarConsentStore _inner = MemoryAvatarConsentStore();

  /// `true` iken [remove] hata verir.
  bool failRemove = false;

  @override
  Future<AvatarConsentRecord?> read(String profileKey) =>
      _inner.read(profileKey);

  @override
  Future<void> save(String profileKey, AvatarConsentRecord record) =>
      _inner.save(profileKey, record);

  @override
  Future<void> remove(String profileKey) async {
    if (failRemove) throw StateError('yazılamadı');
    await _inner.remove(profileKey);
  }

  @override
  Future<Set<String>> profileKeys() => _inner.profileKeys();

  @override
  Future<String> installId() => _inner.installId();

  @override
  Future<void> renewInstallId() => _inner.renewInstallId();
}

/// Modül, sahte taşıması ve deposu.
final class AvatarUi {
  /// Düzenek.
  AvatarUi() : transport = FakeAvatarTransport() {
    module = OnlineAvatarModule(
      api: AvatarApi(transport),
      store: store,
      providers: clientAvatarProviders(debug: false),
    );
  }

  /// Taşıma.
  final FakeAvatarTransport transport;

  /// Depo.
  final FlakyAvatarStore store = FlakyAvatarStore();

  /// Modül.
  late final OnlineAvatarModule module;

  /// Profili onaylı yapar.
  Future<void> consented([String key = avatarProfileKey]) =>
      store.save(key, currentRecord);
}

/// Kadın kişi türünde birleşik avatar.
ComposedAvatar composedWoman() => ComposedAvatar(
  LocalAvatarSuggester(AvatarCatalog.current)
      .neutral(
        AvatarKind.character,
        resolvedLocal: ResolvedLocalAvatar.defaults(
          AvatarCatalog.current,
          figureId: 'figure.kadin',
        ),
      )
      .first
      .spec,
);

/// Profil düzenlemedeki gibi kurulmuş seçici.
class PickerHost extends StatefulWidget {
  /// Düzenek.
  const PickerHost({
    required this.module,
    this.age = 30,
    this.profileKey = avatarProfileKey,
    this.selected,
    super.key,
  });

  /// Modül.
  final OnlineAvatarModule module;

  /// Açılış yaşı.
  final int? age;

  /// Açılış profil anahtarı.
  final String? profileKey;

  /// Açılışta seçili avatar.
  final AvatarSource? selected;

  @override
  State<PickerHost> createState() => PickerHostState();
}

/// Seçicinin durumu (testler profili ve yaşı değiştirir).
class PickerHostState extends State<PickerHost> {
  late int? _age = widget.age;
  late String? _profileKey = widget.profileKey;

  /// Seçili avatar.
  late AvatarSource? selected = widget.selected;

  /// Sekmeden bildirilen seçimler.
  final List<AvatarSource> picked = [];

  /// Etkin profili ya da yaşını değiştirir.
  void show({required int? age, required String? profileKey}) => setState(() {
    _age = age;
    _profileKey = profileKey;
  });

  void _pick(AvatarSource source) => setState(() {
    selected = source;
    picked.add(source);
  });

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final tab = widget.module.avatarTab(
      context,
      AvatarTabRequest(
        age: _age,
        profileId: _profileKey == null ? null : 1,
        profileKey: _profileKey,
        selected: selected,
        onSelected: _pick,
      ),
    );
    return IySurface(
      padding: EdgeInsets.all(iy.spacing.xl),
      child: IyAvatarPicker(
        selectedSource: selected,
        onSourceSelected: _pick,
        composerBuilder: (context, _) => const SizedBox.shrink(),
        extraTabBuilderWithContext: tab == null ? null : (context, _) => tab,
      ),
    );
  }
}

/// [child]'ı profil sayfasına benzer zeminde kurar.
Future<void> pumpAvatarScene(
  WidgetTester tester,
  Widget child, {
  IyPalette palette = IyPalette.camNight,
  double textScale = 1,
  bool reduceTransparency = false,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildIyThemeForPalette(palette),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('tr')],
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: IyVisualSettings(
          reduceMotion: true,
          reduceTransparency: reduceTransparency,
          child: inner!,
        ),
      ),
      home: Builder(
        builder: (context) {
          final iy = IyTheme.of(context);
          final c = iy.colors;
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
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Seçiciyi kurar ve (varsa) "Yapay zekâ" sekmesine geçer.
Future<PickerHostState> pumpPicker(
  WidgetTester tester,
  AvatarUi ui, {
  int? age = 30,
  String? profileKey = avatarProfileKey,
  AvatarSource? selected,
  IyPalette palette = IyPalette.camNight,
  double textScale = 1,
  bool reduceTransparency = false,
  Size size = const Size(390, 2000),
}) async {
  final key = GlobalKey<PickerHostState>();
  await pumpAvatarScene(
    tester,
    PickerHost(
      key: key,
      module: ui.module,
      age: age,
      profileKey: profileKey,
      selected: selected,
    ),
    palette: palette,
    textScale: textScale,
    reduceTransparency: reduceTransparency,
    size: size,
  );
  final tab = find.text('Yapay zekâ');
  if (tab.evaluate().isNotEmpty) {
    await tester.tap(tab);
    await tester.pumpAndSettle();
  }
  return key.currentState!;
}

/// Metin alanına yazar ve "öner"e dokunur.
Future<void> suggestWith(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byKey(avatarAiTextKey),
      matching: find.byType(TextField),
    ),
    text,
  );
  await tester.ensureVisible(find.byKey(avatarAiSuggestKey));
  await tester.tap(find.byKey(avatarAiSuggestKey));
  await tester.pumpAndSettle();
}

/// Profil bölümünün düzeneği.
final class SectionHarness {
  SectionHarness._(this.container);

  /// Sağlayıcı kabı.
  final ProviderContainer container;

  /// Etkin profili değiştirir.
  void setProfile(ModuleProfile? profile) =>
      container.read(activeTestProfile.notifier).set(profile);

  /// Cihazdaki profil listesini değiştirir.
  void setDeviceProfiles(List<ModuleProfile> profiles) =>
      container.read(deviceTestProfiles.notifier).set(profiles);
}

/// Testte değiştirilebilen etkin profil.
final class ActiveTestProfile extends Notifier<ModuleProfile?> {
  /// [initial] ile başlar.
  ActiveTestProfile(this.initial);

  /// Açılış profili.
  final ModuleProfile? initial;

  @override
  ModuleProfile? build() => initial;

  /// Profili değiştirir.
  void set(ModuleProfile? profile) => state = profile;
}

/// Testte değiştirilebilen profil listesi.
final class DeviceTestProfiles extends Notifier<List<ModuleProfile>> {
  /// [initial] ile başlar.
  DeviceTestProfiles(this.initial);

  /// Açılış listesi.
  final List<ModuleProfile> initial;

  @override
  List<ModuleProfile> build() => initial;

  /// Listeyi değiştirir.
  void set(List<ModuleProfile> profiles) => state = profiles;
}

/// Etkin profil (test).
final activeTestProfile = NotifierProvider<ActiveTestProfile, ModuleProfile?>(
  () => ActiveTestProfile(null),
);

/// Profil listesi (test).
final deviceTestProfiles =
    NotifierProvider<DeviceTestProfiles, List<ModuleProfile>>(
      () => DeviceTestProfiles(const []),
    );

/// Yetişkin profil.
const ModuleProfile adultProfile = ModuleProfile(
  key: avatarProfileKey,
  age: 30,
);

/// Modülün profil bölümünü kurar.
Future<SectionHarness> pumpSection(
  WidgetTester tester,
  AvatarUi ui, {
  ModuleProfile? profile = adultProfile,
  List<ModuleProfile>? deviceProfiles,
  IyPalette palette = IyPalette.camNight,
  double textScale = 1,
  bool reduceTransparency = false,
}) async {
  final container = ProviderContainer(
    overrides: [
      activeTestProfile.overrideWith(() => ActiveTestProfile(profile)),
      moduleProfileProvider.overrideWith((ref) => ref.watch(activeTestProfile)),
      deviceTestProfiles.overrideWith(
        () => DeviceTestProfiles(deviceProfiles ?? [?profile]),
      ),
      moduleDeviceProfilesProvider.overrideWith(
        (ref) async => ref.watch(deviceTestProfiles),
      ),
    ],
  );
  addTearDown(container.dispose);
  await pumpAvatarScene(
    tester,
    UncontrolledProviderScope(
      container: container,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final section in ui.module.settingsSections)
            Builder(builder: section),
        ],
      ),
    ),
    palette: palette,
    textScale: textScale,
    reduceTransparency: reduceTransparency,
  );
  return SectionHarness._(container);
}
