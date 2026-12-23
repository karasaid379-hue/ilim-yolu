/// Avatar istemci testlerinin sahte taşıması (ağ yok) ve ortak değerleri.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';

/// Güncel politika.
AvatarPolicy avatarPolicy({
  bool enabled = true,
  int disclosureVersion = kClientAvatarDisclosureVersion,
  int processingPolicyVersion = kClientAvatarProcessingPolicyVersion,
  String providerId = 'anthropic',
  String providerDisplayName = kAnthropicProviderDisplayName,
}) => AvatarPolicy(
  enabled: enabled,
  audience: kAvatarAudienceAdults18,
  disclosureVersion: disclosureVersion,
  processingPolicyVersion: processingPolicyVersion,
  providerId: providerId,
  providerDisplayName: providerDisplayName,
  catalogVersion: kAvatarCatalogVersion,
);

/// Kayıtlı onay (güncel).
const AvatarConsentRecord currentRecord = AvatarConsentRecord(
  disclosureVersion: kClientAvatarDisclosureVersion,
  processingPolicyVersion: kClientAvatarProcessingPolicyVersion,
  providerId: 'anthropic',
  providerDisplayName: kAnthropicProviderDisplayName,
);

/// Taslak JSON'u.
String characterDraft(
  String outfit,
  String background, {
  List<String> accessories = const [],
  String palette = 'pal.turkuaz',
}) => AvatarCodec.encodeDraft(
  CharacterDraft(
    outfitId: outfit,
    backgroundId: background,
    accessoryIds: accessories,
    paletteId: palette,
  ),
);

/// Birbirinden farklı üç taslak.
final List<String> threeDrafts = [
  characterDraft('outfit.onluk', 'bg.bahce'),
  characterDraft('outfit.kazak', 'bg.kutuphane'),
  characterDraft('outfit.spor', 'bg.gokyuzu'),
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

  /// Çağrıların sırası.
  final List<String> log = [];

  /// Politika yanıtı.
  AvatarPolicy policyValue = avatarPolicy();

  /// Yetki durumu.
  AvatarApiStatus grantStatus = AvatarApiStatus.ok;

  /// Sırayla döndürülecek öneri yanıtları; biterse [suggestValue].
  final List<AvatarSuggestResponse> suggestQueue = [];

  /// Varsayılan öneri yanıtı.
  AvatarSuggestResponse suggestValue = AvatarSuggestResponse(
    status: AvatarApiStatus.ok,
    drafts: threeDrafts,
  );

  /// Çağrı başına bekleyen kanca (zaman aşımı ve yarış testleri).
  Future<void> Function(String call)? before;

  /// Gönderilen kabul işlemleri.
  final List<AvatarConsentAcceptance> acceptances = [];

  /// Gönderilen iptaller.
  final List<AvatarRevokeRequest> revokes = [];

  /// Gönderilen öneri istekleri.
  final List<AvatarSuggestRequest> requests = [];

  Future<void> _enter(String call) async {
    log.add(call);
    await before?.call(call);
  }

  @override
  Future<AvatarPolicy> policy() async {
    policyCalls++;
    await _enter('policy');
    return policyValue;
  }

  @override
  Future<AvatarConsentGrant> grantConsent(
    AvatarConsentAcceptance acceptance,
  ) async {
    grantCalls++;
    acceptances.add(acceptance);
    await _enter('grant');
    return AvatarConsentGrant(
      status: grantStatus,
      grant: grantStatus == AvatarApiStatus.ok ? 'yetki-$grantCalls' : null,
    );
  }

  @override
  Future<AvatarApiStatus> revokeConsent(AvatarRevokeRequest request) async {
    revokeCalls++;
    revokes.add(request);
    await _enter('revoke');
    return AvatarApiStatus.ok;
  }

  @override
  Future<AvatarSuggestResponse> suggest(AvatarSuggestRequest request) async {
    suggestCalls++;
    requests.add(request);
    await _enter('suggest');
    return suggestQueue.isEmpty ? suggestValue : suggestQueue.removeAt(0);
  }
}

/// Kurulu düzenek.
final class AvatarRig {
  /// Düzenek. [record] verilirse profil onaylı başlar.
  AvatarRig({
    Duration budget = AvatarApi.maxWait,
    Duration minimumCall = AvatarSuggestService.defaultMinimumCall,
    StartTimer startTimer = startStopwatch,
    AvatarConsentStore? store,
    AvatarApi? api,
  }) : transport = FakeAvatarTransport(),
       store = store ?? MemoryAvatarConsentStore() {
    this.api = api ?? AvatarApi(transport);
    consent = AvatarConsentManager(
      api: this.api,
      store: this.store,
      providers: clientAvatarProviders(debug: false),
      startTimer: startTimer,
    );
    service = AvatarSuggestService(
      api: this.api,
      consent: consent,
      budget: budget,
      minimumCall: minimumCall,
      startTimer: startTimer,
    );
  }

  /// Taşıma.
  final FakeAvatarTransport transport;

  /// Depo.
  final AvatarConsentStore store;

  /// API.
  late final AvatarApi api;

  /// Onay.
  late final AvatarConsentManager consent;

  /// Hizmet.
  late final AvatarSuggestService service;

  /// Profile onay kaydı yazar.
  Future<void> consented([String key = 'p1-1']) =>
      store.save(key, currentRecord);

  /// 30 yaşında, kişi türü seçili yetişkin isteği.
  Future<AvatarSuggestOutcome> suggest(
    String text, {
    String profileKey = 'p1-1',
    int? age = 30,
    AvatarKind kind = AvatarKind.character,
    String? figure = 'figure.kadin',
    CharacterSpec? existing,
    AvatarPreferences preferences = const AvatarPreferences(),
  }) => service.suggest(
    profileKey: profileKey,
    age: age,
    kind: kind,
    text: text,
    preferences: preferences,
    session: AvatarLocalFields(figureId: figure),
    existing: existing,
  );
}
