/// Yapay zekâ avatarının onay akışı (B6-E2; plan §3).
///
/// - Onay, istemcinin **gösterebildiği** bilgilendirme sürümü, işleme
///   politikası sürümü ve sağlayıcı için alınır; açık kabul işlemi
///   `grantConsent` ile sunucuya bildirilir.
/// - İmzalı yetki yalnız **bellekte** durur, profile bağlıdır ve süresi
///   monotonik saatle izlenir (cihaz saati kullanılmaz). Loglanmaz ve metne
///   çevrilmez.
/// - Geri çekme sırası (§3.2): yeni istekler kesilir → bellekteki metin ve
///   öneriler temizlenir (dinleyiciler) → yerel kayıt silinir →
///   `revokeConsent` → kurulum kimliği yenilenir. Bir adım hata verse de
///   sonrakiler yürür; hata en sonda bildirilir.
/// - 18 altında ve yaşı bilinmeyen profil için hiçbir onay çağrısı yapılmaz.
library;

import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import '../assistant/assistant_api.dart';
import '../assistant/online_assist_policy.dart';
import 'avatar_api.dart';
import 'avatar_consent_store.dart';

/// İstemcinin avatar bilgilendirme metninin sürümü. Metin, sağlayıcı ya da
/// görünen ad değişirse artar ve onay yenilenir (ADR 0023 §2).
const int kClientAvatarDisclosureVersion = 1;

/// İstemcinin bildiği veri işleme politikası sürümü.
const int kClientAvatarProcessingPolicyVersion = 1;

/// Bilgilendirmede adı geçebilen sağlayıcılar (kimlik → görünen ad). Sahte
/// sağlayıcı yalnız debug yapısında eklenir.
Map<String, String> clientAvatarProviders({required bool debug}) => {
  'anthropic': kAnthropicProviderDisplayName,
  if (debug) 'fake': kFakeProviderDisplayName,
};

/// Yaş avatar yapay zekâsına izin veriyor mu (Akıllı Rehber ile aynı 18+
/// kuralı; ADR 0023). Sunucu yetkisinin yerine geçmez.
bool avatarAgeAllows(int? age) => OnlineAssistPolicy.ageAllows(age);

/// Monotonik süre ölçer başlatır; dönen işlev geçen süreyi verir.
typedef StartTimer = Duration Function() Function();

/// Varsayılan ölçer ([Stopwatch]).
Duration Function() startStopwatch() {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsed;
}

/// Açma isteğinin sonucu (diyalog gösterilmeden önce).
sealed class AvatarOffer {
  const AvatarOffer();
}

/// Bilgilendirme gösterilebilir.
final class AvatarOfferReady extends AvatarOffer {
  /// Sonuç.
  const AvatarOfferReady(this.policy);

  /// Sunucu politikası (sağlayıcının adı buradan gösterilir).
  final AvatarPolicy policy;
}

/// Gösterilemez.
final class AvatarOfferRefused extends AvatarOffer {
  /// Sonuç.
  const AvatarOfferRefused(this.reason);

  /// Neden.
  final AvatarOfferRefusal reason;
}

/// Açma reddinin nedeni.
enum AvatarOfferRefusal {
  /// 18 altı ya da yaşı bilinmiyor: ağ çağrısı yapılmadı.
  ineligible,

  /// Sunucu özelliği kapattı.
  disabled,

  /// Sunucunun sürümü ya da sağlayıcısı bu istemcinin bilgilendirmesinde
  /// yok.
  unsupported,

  /// Sunucuya ulaşılamadı.
  unreachable,
}

/// Onay verme sonucu.
enum AvatarAcceptResult {
  /// Onay kaydedildi.
  accepted,

  /// Özellik kapalı.
  disabled,

  /// Bilgilendirme eskidi.
  outdated,

  /// Tamamlanamadı.
  failed,
}

/// Yetki isteme sonucu.
sealed class AvatarGrantResult {
  const AvatarGrantResult();
}

/// Yetki hazır.
final class AvatarGrantReady extends AvatarGrantResult {
  /// Sonuç.
  const AvatarGrantReady(this.grant);

  /// Opak yetki; loglanmaz.
  final String grant;

  @override
  String toString() => 'AvatarGrantReady';
}

/// Yetki alınamadı: ya sunucunun durum kodu ya da çağrı hatası.
final class AvatarGrantFailed extends AvatarGrantResult {
  /// Sonuç.
  const AvatarGrantFailed({this.status, this.failure});

  /// Sunucu durumu.
  final AvatarApiStatus? status;

  /// Çağrı hatası.
  final AssistantFailure? failure;
}

final class _Grant {
  _Grant(this.token, this.age);

  final String token;

  /// Verilişten beri geçen süre.
  final Duration Function() age;

  @override
  String toString() => '_Grant';
}

/// Onay yöneticisi.
final class AvatarConsentManager {
  /// Yönetici.
  AvatarConsentManager({
    required this.api,
    required this.store,
    required this.providers,
    this.startTimer = startStopwatch,
  });

  /// Sunucunun yetki süresi.
  static const Duration grantTtl = Duration(minutes: 15);

  /// Süre dolmadan bu kadar önce yetki yenilenir.
  static const Duration grantMargin = Duration(seconds: 30);

  /// Uçlar.
  final AvatarApi api;

  /// Yerel kayıt.
  final AvatarConsentStore store;

  /// Bilgilendirmede adı geçebilen sağlayıcılar.
  final Map<String, String> providers;

  /// Monotonik ölçer.
  final StartTimer startTimer;

  final Map<String, _Grant> _grants = {};
  final Map<String, int> _epochs = {};
  final Set<String> _withdrawn = {};
  final Set<String> _removalFailed = {};
  final List<void Function(String profileKey)> _listeners = [];
  final List<void Function()> _changeListeners = [];

  /// Profilin geri çekme sayacı: arada değiştiyse süren işin sonucu atılır.
  int epochOf(String profileKey) => _epochs[profileKey] ?? 0;

  /// Geri çekmede çağrılır (ekrandaki metin ve öneriler temizlenir).
  void addListener(void Function(String profileKey) listener) =>
      _listeners.add(listener);

  /// Dinleyiciyi kaldırır.
  void removeListener(void Function(String profileKey) listener) =>
      _listeners.remove(listener);

  /// Bir onay kaydı yazılınca ya da silinince çağrılır (ayar görünümleri
  /// kaydı yeniden okur).
  void addChangeListener(void Function() listener) =>
      _changeListeners.add(listener);

  /// Dinleyiciyi kaldırır.
  void removeChangeListener(void Function() listener) =>
      _changeListeners.remove(listener);

  void _changed() {
    for (final listener in [..._changeListeners]) {
      listener();
    }
  }

  /// Etkin profil: başka profillerin bellekteki yetkileri silinir.
  void activate(String profileKey) =>
      _grants.removeWhere((key, _) => key != profileKey);

  /// Profilin bellekteki yetkisini siler (yenilenmesi için).
  void dropGrant(String profileKey) => _grants.remove(profileKey);

  /// Bellekte yetki var mı (testler).
  bool hasGrant(String profileKey) => _grants.containsKey(profileKey);

  /// Geri çekmede yerel kayıt silinemedi mi: onay bu oturumda yine de
  /// geçersizdir; [withdraw] yeniden denenmelidir.
  bool removalFailed(String profileKey) => _removalFailed.contains(profileKey);

  /// Profilin yerel onayı; yoksa ya da geri çekildiyse `null`.
  Future<AvatarConsentRecord?> record(String profileKey) async =>
      _withdrawn.contains(profileKey) ? null : await store.read(profileKey);

  /// Bu istemci politikayı gösterebilir mi: sürümler, sağlayıcı ve kitle.
  bool supports(AvatarPolicy policy) =>
      policy.audience == kAvatarAudienceAdults18 &&
      policy.disclosureVersion == kClientAvatarDisclosureVersion &&
      policy.processingPolicyVersion == kClientAvatarProcessingPolicyVersion &&
      providers[policy.providerId] == policy.providerDisplayName;

  /// Kayıtlı onay güncel politikayla örtüşüyor mu.
  bool matches(AvatarConsentRecord record, AvatarPolicy policy) =>
      supports(policy) &&
      record.disclosureVersion == policy.disclosureVersion &&
      record.processingPolicyVersion == policy.processingPolicyVersion &&
      record.providerId == policy.providerId &&
      record.providerDisplayName == policy.providerDisplayName;

  /// Kullanıcı "aç" dedi: politika sorulur.
  Future<AvatarOffer> offer({required int? age}) async {
    if (!avatarAgeAllows(age)) {
      return const AvatarOfferRefused(AvatarOfferRefusal.ineligible);
    }
    final call = await api.policy();
    if (call is! AssistantCallOk<AvatarPolicy>) {
      return const AvatarOfferRefused(AvatarOfferRefusal.unreachable);
    }
    final policy = call.value;
    if (!policy.enabled) {
      return const AvatarOfferRefused(AvatarOfferRefusal.disabled);
    }
    if (!supports(policy)) {
      return const AvatarOfferRefused(AvatarOfferRefusal.unsupported);
    }
    return AvatarOfferReady(policy);
  }

  /// Kullanıcı bilgilendirmeyi **açıkça onayladı**: kabul işlemi sunucuya
  /// bildirilir; yetki gelirse onay kaydedilir.
  Future<AvatarAcceptResult> accept({
    required String profileKey,
    required int? age,
    required AvatarPolicy shown,
  }) async {
    if (!avatarAgeAllows(age) || !supports(shown)) {
      return AvatarAcceptResult.failed;
    }
    final record = AvatarConsentRecord(
      disclosureVersion: shown.disclosureVersion,
      processingPolicyVersion: shown.processingPolicyVersion,
      providerId: shown.providerId,
      providerDisplayName: shown.providerDisplayName,
    );
    final result = await grant(profileKey, record);
    switch (result) {
      case AvatarGrantReady():
        await store.save(profileKey, record);
        _withdrawn.remove(profileKey);
        _removalFailed.remove(profileKey);
        _changed();
        return AvatarAcceptResult.accepted;
      case AvatarGrantFailed(:final status):
        return switch (status) {
          AvatarApiStatus.disabled => AvatarAcceptResult.disabled,
          AvatarApiStatus.disclosureOutdated => AvatarAcceptResult.outdated,
          _ => AvatarAcceptResult.failed,
        };
    }
  }

  /// Geçerli yetki: bellekteki ya da [record] ile yenisi. [limit] kalan
  /// bütçedir.
  Future<AvatarGrantResult> grant(
    String profileKey,
    AvatarConsentRecord record, {
    Duration limit = AvatarApi.maxWait,
  }) async {
    final cached = _grants[profileKey];
    if (cached != null && cached.age() < grantTtl - grantMargin) {
      return AvatarGrantReady(cached.token);
    }
    _grants.remove(profileKey);
    final epoch = epochOf(profileKey);
    final installId = await store.installId();
    final age = startTimer();
    final call = await api.grantConsent(
      AvatarConsentAcceptance(
        disclosureVersion: record.disclosureVersion,
        processingPolicyVersion: record.processingPolicyVersion,
        providerId: record.providerId,
        installId: installId,
      ),
      limit: limit,
    );
    switch (call) {
      case AssistantCallFailed(:final failure):
        return AvatarGrantFailed(failure: failure);
      case AssistantCallOk(:final value):
        final token = value.grant;
        if (value.status != AvatarApiStatus.ok || token == null) {
          return AvatarGrantFailed(status: value.status);
        }
        if (epochOf(profileKey) != epoch) {
          // Beklerken geri çekildi: yeni yetki de iptal edilir.
          await _revoke(token, installId);
          return const AvatarGrantFailed(
            status: AvatarApiStatus.consentRequired,
          );
        }
        _grants[profileKey] = _Grant(token, age);
        return AvatarGrantReady(token);
    }
  }

  /// Onayı geri çeker (plan §3.2 sırası). Bir adım hata verirse kalanlar
  /// yine yürür ve ilk hata sonunda fırlatılır; onay bu oturumda bellekte
  /// geri gelmez.
  Future<void> withdraw(String profileKey) async {
    // 1. Yeni istekler kesilir.
    _withdrawn.add(profileKey);
    _epochs[profileKey] = epochOf(profileKey) + 1;
    final held = _grants.remove(profileKey);
    // 2. Bellekteki metin ve öneriler temizlenir.
    for (final listener in [..._listeners]) {
      listener(profileKey);
    }
    final failures = _Failures();
    // 3. Yerel onay kaydı silinir.
    final removed = await failures.guard(() => store.remove(profileKey));
    if (removed) {
      _removalFailed.remove(profileKey);
    } else {
      _removalFailed.add(profileKey);
    }
    _changed();
    // 4. Sunucuda iptal. Başarısızsa yerel iptal yine geçerlidir; yetki en
    // geç 15 dakikada düşer.
    if (held != null && held.age() < grantTtl) {
      await failures.guard(
        () async => _revoke(held.token, await store.installId()),
      );
    }
    // 5. Kurulum kimliği yenilenir; eski kimliğe bağlı yetkiler kullanılamaz.
    await failures.guard(store.renewInstallId);
    _grants.clear();
    failures.rethrowFirst();
  }

  /// Yaşı 18'in altına düşen, bilinmeyen ya da cihazdan silinmiş
  /// profillerin onayını geri çeker. [profiles] cihazdaki bütün profillerdir.
  /// Kaydı ve yetkisi olmayan profil için hiçbir şey yapılmaz (ağ çağrısı
  /// yok). Bir profildeki hata ötekileri durdurmaz; ilk hata sonunda
  /// fırlatılır.
  Future<void> revokeIneligible(
    Iterable<({String profileKey, int? age})> profiles,
  ) async {
    final eligible = <String>{
      for (final profile in profiles)
        if (avatarAgeAllows(profile.age)) profile.profileKey,
    };
    final held = {..._grants.keys};
    final failures = _Failures();
    await failures.guard(() async => held.addAll(await store.profileKeys()));
    for (final key in held.difference(eligible)) {
      await failures.guard(() => withdraw(key));
    }
    failures.rethrowFirst();
  }

  Future<void> _revoke(String token, String installId) => api.revokeConsent(
    AvatarRevokeRequest(consentGrant: token, installId: installId),
  );
}

/// Art arda yürüyen adımların ilk hatasını sona saklar.
final class _Failures {
  Object? _error;
  StackTrace? _stack;

  /// [step] çalışır; hata vermezse `true`.
  Future<bool> guard(Future<void> Function() step) async {
    try {
      await step();
      return true;
    } on Object catch (error, stack) {
      _error ??= error;
      _stack ??= stack;
      return false;
    }
  }

  void rethrowFirst() {
    final error = _error;
    if (error != null) Error.throwWithStackTrace(error, _stack!);
  }
}
