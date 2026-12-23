/// Çevrimiçi anlama politikası (B5; ADR 0023 §1, §2, §4).
///
/// - Yalnız profil yaşı **18 ve üstü**; yaşı bilinmeyen profilde kapalı.
///   Kural yaşa bakar; seviye ve tema kullanılmaz.
/// - Yetişkin profilde de varsayılan kapalı: kullanıcı açıkça onaylamış
///   olmalı, onayladığı bilgilendirme sürümü güncel olmalı ve onayladığı
///   sağlayıcı sunucunun bugünkü sağlayıcısıyla aynı olmalı (yönetici kararı
///   2026-12-20; [OnlineAssistPolicy.consentMatches]).
/// - Sunucu `policy()` ikinci anahtardır. İstemci kendi kuralıyla sunucunun
///   politikasından **dar olanı** uygular: ikisi de izin vermeden çağrı
///   yapılmaz. Sunucu politikası alınamazsa kapalı.
/// - Yaş ve profil bilgisi sunucuya gitmez; karar cihazda verilir. 18
///   altında sunucu hiç çağrılmaz ([localDecision] sunucusuz verilir).
library;

import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import 'online_assist_store.dart';

/// Bu istemcinin gösterdiği bilgilendirme metninin sürümü (ARB'deki onay
/// diyaloğu). Sunucunun güncel sürümü bundan farklıysa istemci o
/// bilgilendirmeyi gösteremez: açma kullanılamaz, onay kaydedilmez ve sunucu
/// çağrılmaz (uygulama güncellemesi gerekir).
///
/// Sürüm 2 (ADR 0025): kendi sunucumuzda çalışan açık model
/// ([kSelfHostedProviderDisplayName]) eklendi; sürüm 1 onayı eskidir ve ayar
/// kapanır (ADR 0023 §2).
///
/// Sürüm 3 (ADR 0026): Anthropic Claude ([kAnthropicProviderDisplayName])
/// eklendi; sürüm 1 ve 2 onayları eskidir ve ayar kapanır.
const int kClientDisclosureVersion = 3;

/// Kendi sunucumuzda çalışan açık modelin görünen adı
/// (`backend/ilim_server/lib/src/assistant/assistant_config.dart`,
/// `kDisclosureProvidersByVersion` sürüm 2; eşitliği test sabitler).
const String kSelfHostedProviderDisplayName = 'İlim Yolu sunucusu (Qwen)';

/// Google Gemini'nin görünen adı (yalnız geliştirme ve karşılaştırma;
/// ADR 0022 §6, ADR 0025).
const String kGeminiProviderDisplayName = 'Google Gemini';

/// Anthropic Claude'un görünen adı (ADR 0026;
/// `backend/ilim_server/lib/src/assistant/assistant_config.dart`,
/// `kDisclosureProvidersByVersion` sürüm 3; eşitliği test sabitler).
const String kAnthropicProviderDisplayName = 'Anthropic Claude';

/// Bu istemcinin bilgilendirme metninde adını verebildiği sağlayıcılar
/// (sunucunun bildirdiği görünen ad). Listede olmayan sağlayıcıyla açma
/// kullanılamaz ve sunucu çağrılmaz. Yayın ve profil yapısındaki listedir;
/// debug yapısı için [clientDisclosedProviders].
const Set<String> kClientDisclosedProviders = {
  kGeminiProviderDisplayName,
  kSelfHostedProviderDisplayName,
  kAnthropicProviderDisplayName,
};

/// Onay diyaloğunun metin türü: sağlayıcıya göre seçilir.
enum DisclosureKind {
  /// Metin bir yapay zekâ şirketinin hizmetine gider (Gemini, Claude; sahte
  /// sağlayıcı da bu metni gösterir). Sağlayıcının güvenlik amaçlı saklama ve inceleme
  /// cümlesi gösterilir.
  thirdPartyProvider,

  /// Metin, İlim Yolu'nun kiraladığı sunucuda çalışan açık modele gider; bir
  /// yapay zekâ şirketine gönderilmez (ADR 0025).
  selfHosted,
}

/// [providerDisplayName] için gösterilecek bilgilendirme türü.
DisclosureKind disclosureKindFor(String providerDisplayName) =>
    providerDisplayName == kSelfHostedProviderDisplayName
    ? DisclosureKind.selfHosted
    : DisclosureKind.thirdPartyProvider;

/// Sunucunun sahte sağlayıcısının görünen adı
/// (`backend/ilim_server/lib/src/assistant/assistant_config.dart`,
/// `kDisclosureProvidersByVersion`; eşitliği test sabitler).
const String kFakeProviderDisplayName = 'Sahte sağlayıcı (geliştirme)';

/// Yapıya göre izin listesi (yönetici kararı 2026-12-19): sahte sağlayıcı
/// **yalnız debug** yapısında eklenir; yayın ve profil yapısında liste
/// yalnız [kClientDisclosedProviders]'tır. Bu paket Flutter'a bağımlı
/// olmadığı için [debug] çağıran tarafından verilir (`kDebugMode`).
Set<String> clientDisclosedProviders({required bool debug}) => debug
    ? const {...kClientDisclosedProviders, kFakeProviderDisplayName}
    : kClientDisclosedProviders;

/// Sunucunun bilgilendirmesi bu istemcinin gösterdiği metinle aynı mı.
/// [clientVersion] ve [providers] yalnız testte değişir.
bool clientSupportsDisclosure(
  AssistantPolicy server, {
  int clientVersion = kClientDisclosureVersion,
  Set<String> providers = kClientDisclosedProviders,
}) =>
    server.disclosureVersion == clientVersion &&
    providers.contains(server.providerDisplayName);

/// Çevrimiçi anlamanın kapalı olma nedeni.
enum OnlineAssistDenial {
  /// Profil yaşı bilinmiyor.
  ageUnknown,

  /// Profil 18 yaşın altında (kalıcı kapalı).
  underAge,

  /// Kullanıcı açmadı ya da onay yok.
  notEnabled,

  /// Onay sunucunun bugünkü bilgilendirmesini kapsamıyor: onaylanan sürüm
  /// sunucununkinden eski ya da onaylanan sağlayıcı sunucunun bildirdiği
  /// sağlayıcı değil (sağlayıcı adı saklanmamış eski kayıt dahil).
  disclosureOutdated,

  /// Sunucu politikası alınamadı.
  serverUnavailable,

  /// Sunucu kapalı dedi.
  serverDisabled,

  /// Sunucunun bildirdiği kitle tanınmıyor (dar taraf: kapalı).
  audienceUnsupported,

  /// Sunucunun kitlesi bu profilin yaşına izin vermiyor.
  audienceExcludesAge,

  /// Sunucunun bilgilendirme sürümü ya da sağlayıcısı bu istemcinin
  /// gösterdiği metinle uyuşmuyor ([clientSupportsDisclosure]).
  disclosureUnsupported,
}

/// Politika kararı.
final class OnlineAssistDecision {
  const OnlineAssistDecision._(this.denial);

  /// İzin.
  static const OnlineAssistDecision allowed = OnlineAssistDecision._(null);

  /// Ret.
  const OnlineAssistDecision.denied(OnlineAssistDenial reason) : this._(reason);

  /// Kapalılık nedeni; izinliyse null.
  final OnlineAssistDenial? denial;

  /// Çağrı yapılabilir mi.
  bool get isAllowed => denial == null;

  @override
  bool operator ==(Object other) =>
      other is OnlineAssistDecision && other.denial == denial;

  @override
  int get hashCode => denial.hashCode;

  @override
  String toString() => 'OnlineAssistDecision(${denial?.name ?? 'allowed'})';
}

/// Çevrimiçi anlama politikası.
abstract final class OnlineAssistPolicy {
  /// İstemci kuralının en küçük yaşı.
  static const int minimumAge = 18;

  /// Sunucu kitlesinin en küçük yaşı; tanınmayan kitle için null (kapalı).
  static int? audienceMinimumAge(String audience) => switch (audience) {
    kAssistantAudienceAdults18 => 18,
    _ => null,
  };

  /// Yaş bu profilde çevrimiçi anlamaya izin veriyor mu (ayar bölümünün
  /// görünürlüğü için de kullanılır). Yaşı bilinmeyen: hayır.
  static bool ageAllows(int? age) => age != null && age >= minimumAge;

  /// Profil yaşı 18 altına düşmüşse ya da bilinmiyorsa saklı onay silinmeli
  /// (ADR 0023 §2).
  static bool mustRevoke({
    required int? age,
    required OnlineAssistSettings settings,
  }) => !ageAllows(age) && (settings.enabled || settings.hasConsent);

  /// Ayarı okur ve yaşı **her okumada** yeniden denetler: yaş 18'in
  /// altındaysa ya da bilinmiyorsa saklı onay silinir ve kapalı döner.
  static Future<OnlineAssistSettings> readChecked(
    OnlineAssistSettingsStore store, {
    required String profileKey,
    required int? age,
  }) async {
    final settings = await store.read(profileKey);
    if (!mustRevoke(age: age, settings: settings)) return settings;
    await store.disable(profileKey);
    return OnlineAssistSettings.off;
  }

  /// Cihazdaki bütün profillerden yaşı 18'in altında ya da bilinmeyenlerin
  /// saklı onayını siler (etkin olmayan profiller dahil). Silinen sayıyı
  /// döndürür.
  static Future<int> revokeIneligible(
    OnlineAssistSettingsStore store,
    Iterable<({String profileKey, int? age})> profiles,
  ) async {
    var revoked = 0;
    for (final profile in profiles) {
      if (ageAllows(profile.age)) continue;
      final settings = await store.read(profile.profileKey);
      if (!mustRevoke(age: profile.age, settings: settings)) continue;
      await store.disable(profile.profileKey);
      revoked++;
    }
    return revoked;
  }

  /// Saklı onay sunucunun bugünkü bilgilendirmesini kapsıyor mu: onaylanan
  /// sürüm sunucununkinden eski değil **ve** onaylanan sağlayıcının görünen
  /// adı sunucunun `policy()` yanıtındaki adla birebir aynı (yönetici kararı
  /// 2026-12-20). Sağlayıcı adı saklanmamış eski kayıt hiçbir adla eşleşmez
  /// (yeniden onay). Kapsamıyorsa onay eskimiştir: ayar kapanır ve
  /// ayrıştırma isteği gönderilmez.
  static bool consentMatches(
    OnlineAssistSettings settings,
    AssistantPolicy server,
  ) =>
      settings.acceptedDisclosureVersion >= server.disclosureVersion &&
      settings.acceptedProviderName != null &&
      settings.acceptedProviderName == server.providerDisplayName;

  /// Sunucu çağrılmadan verilen karar: yaş ve kullanıcının ayarı. İzin
  /// vermiyorsa sunucu (politika dahil) hiç çağrılmaz.
  static OnlineAssistDecision localDecision({
    required int? age,
    required OnlineAssistSettings settings,
  }) {
    if (age == null) {
      return const OnlineAssistDecision.denied(OnlineAssistDenial.ageUnknown);
    }
    if (age < minimumAge) {
      return const OnlineAssistDecision.denied(OnlineAssistDenial.underAge);
    }
    if (!settings.enabled || !settings.hasConsent) {
      return const OnlineAssistDecision.denied(OnlineAssistDenial.notEnabled);
    }
    return OnlineAssistDecision.allowed;
  }

  /// Bütün karar: yerel kural ve sunucu politikasından dar olanı.
  ///
  /// [clientVersion] ve [providers] yalnız testte değişir (bkz.
  /// [clientSupportsDisclosure]).
  static OnlineAssistDecision decide({
    required int? age,
    required OnlineAssistSettings settings,
    required AssistantPolicy? server,
    int clientVersion = kClientDisclosureVersion,
    Set<String> providers = kClientDisclosedProviders,
  }) {
    final local = localDecision(age: age, settings: settings);
    if (!local.isAllowed) return local;
    if (server == null) {
      return const OnlineAssistDecision.denied(
        OnlineAssistDenial.serverUnavailable,
      );
    }
    if (!server.enabled) {
      return const OnlineAssistDecision.denied(
        OnlineAssistDenial.serverDisabled,
      );
    }
    final serverMinimum = audienceMinimumAge(server.audience);
    if (serverMinimum == null) {
      return const OnlineAssistDecision.denied(
        OnlineAssistDenial.audienceUnsupported,
      );
    }
    final required = serverMinimum > minimumAge ? serverMinimum : minimumAge;
    if (age! < required) {
      return const OnlineAssistDecision.denied(
        OnlineAssistDenial.audienceExcludesAge,
      );
    }
    if (!clientSupportsDisclosure(
      server,
      clientVersion: clientVersion,
      providers: providers,
    )) {
      return const OnlineAssistDecision.denied(
        OnlineAssistDenial.disclosureUnsupported,
      );
    }
    if (!consentMatches(settings, server)) {
      return const OnlineAssistDecision.denied(
        OnlineAssistDenial.disclosureOutdated,
      );
    }
    return OnlineAssistDecision.allowed;
  }
}
