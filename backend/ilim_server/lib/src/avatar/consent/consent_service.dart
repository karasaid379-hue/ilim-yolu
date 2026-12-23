/// Politika, onay yetkisi verme, denetleme ve iptal (B6-D2; plan §3.2).
///
/// Serverpod'a bağımlı değildir; uç noktalar (B6-D6) yalnız çağırır. Kurulum
/// kimliği ve yetki hiçbir loga yazılmaz.
library;

import 'package:ilim_core/ilim_core.dart' show kAvatarCatalogVersion;
import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import '../../assistant/pipeline/request_context.dart';
import '../auth/caller_authorizer.dart';
import '../avatar_config.dart';
import '../avatar_events.dart';
import 'consent_grant.dart';
import 'consent_store.dart';

/// Kurulum kimliği biçimi (Akıllı Rehber ile aynı).
final RegExp kAvatarInstallIdPattern = RegExp(r'^[A-Za-z0-9_-]{16,128}$');

/// Taşıma bilgisi izin listesine uyuyor mu: sorgu dizgisi, ek parametre ve
/// listede olmayan ya da eksik alan yok.
bool isAllowedAvatarRequestShape(RequestContext context, Set<String> fields) {
  if (context.hasUrlQuery || context.extraParameters.isNotEmpty) return false;
  final keys = context.requestKeys;
  return keys == null ||
      keys.length == fields.length && keys.containsAll(fields);
}

/// İşlemi yapan sağlayıcı (Akıllı Rehber ile paylaşılan örnekten).
final class AvatarProviderInfo {
  /// Bir bilgi oluşturur.
  const AvatarProviderInfo({required this.id, required this.displayName});

  /// Sağlayıcı kimliği.
  final String id;

  /// Kullanıcıya gösterilen ad.
  final String displayName;
}

/// Yetki denetiminin sonucu.
sealed class ConsentCheck {
  const ConsentCheck();
}

/// Geçerli yetki.
final class ConsentAccepted extends ConsentCheck {
  /// Bir sonuç.
  const ConsentAccepted(this.claims);

  /// Alanlar.
  final ConsentClaims claims;
}

/// Reddedilen yetki.
final class ConsentRefused extends ConsentCheck {
  /// Bir sonuç.
  const ConsentRefused(this.status);

  /// İstemciye giden durum.
  final AvatarApiStatus status;

  @override
  String toString() => 'ConsentRefused(${status.name})';
}

/// Onay hizmeti.
final class ConsentService {
  /// Bir hizmet oluşturur. [signer] anahtar yoksa, [provider] sağlayıcı
  /// yoksa `null`; ikisinde de özellik kapalıdır.
  ConsentService({
    required this.config,
    required this.authorizer,
    required this.signer,
    required this.store,
    required this.provider,
    required this.events,
  });

  /// Yapılandırma.
  final AvatarConfig config;

  /// Yetki denetimi.
  final CallerAuthorizer authorizer;

  /// İmzalayıcı.
  final ConsentGrantSigner? signer;

  /// İptal deposu.
  final ConsentStore store;

  /// Sağlayıcı.
  final AvatarProviderInfo? provider;

  /// Güvenlik olayları.
  final AvatarEventLog events;

  /// Özellik açık mı (çağırandan bağımsız).
  bool get isOpen {
    final p = provider;
    return config.enabled &&
        signer != null &&
        p != null &&
        isAvatarDisclosedProvider(id: p.id, displayName: p.displayName);
  }

  /// `avatar.policy`. Yetkisiz çağırana ve kapalı özellikte `enabled: false`
  /// ve boş sağlayıcı döner.
  Future<AvatarPolicy> policy(RequestContext context) async {
    final open = await authorizer.authorize(context: context) != null && isOpen;
    return AvatarPolicy(
      enabled: open,
      audience: kAvatarAudienceAdults18,
      disclosureVersion: kAvatarDisclosureVersion,
      processingPolicyVersion: kAvatarProcessingPolicyVersion,
      providerId: open ? provider!.id : '',
      providerDisplayName: open ? provider!.displayName : '',
      catalogVersion: kAvatarCatalogVersion,
    );
  }

  /// `avatar.grantConsent`: yetkili çağıran, açık politika ve güncel
  /// değerlerle birebir eşleşen açık kabul işlemi birlikte gerekir.
  Future<AvatarConsentGrant> grant(
    AvatarConsentAcceptance acceptance,
    RequestContext context,
  ) async {
    AvatarConsentGrant no(AvatarApiStatus status) =>
        AvatarConsentGrant(status: status);

    final caller = await authorizer.authorize(
      context: context,
      installId: acceptance.installId,
    );
    if (caller == null || !isOpen) return no(AvatarApiStatus.disabled);
    if (!isAllowedAvatarRequestShape(context, kAvatarConsentAcceptanceFields)) {
      events.security(AvatarSecurityEvent.requestFieldRejected);
      return no(AvatarApiStatus.badRequest);
    }
    if (!kAvatarInstallIdPattern.hasMatch(acceptance.installId)) {
      return no(AvatarApiStatus.badRequest);
    }
    if (acceptance.disclosureVersion != kAvatarDisclosureVersion ||
        acceptance.processingPolicyVersion != kAvatarProcessingPolicyVersion ||
        acceptance.providerId != provider!.id) {
      return no(AvatarApiStatus.disclosureOutdated);
    }
    final issued = signer!.issue(
      subjectId: caller.subjectId,
      sessionId: caller.sessionId,
      installId: acceptance.installId,
      disclosureVersion: acceptance.disclosureVersion,
      processingPolicyVersion: acceptance.processingPolicyVersion,
      providerId: acceptance.providerId,
    );
    return AvatarConsentGrant(
      status: AvatarApiStatus.ok,
      grant: issued.token,
      expiresAt: issued.claims.expiresAt,
    );
  }

  /// Yetkinin kendisi geçerli mi (§8.1 adım 2): imza, anahtar, kitle, süre,
  /// sahip, cihaz bağı ve iptal. Sürüm ve sağlayıcı eşleşmesi ayrıdır
  /// ([matchesCurrent], adım 5). İmzalayıcı yoksa `disabled`.
  Future<ConsentCheck> check(
    String grant, {
    required AvatarCaller caller,
    required String installId,
  }) async {
    final signer = this.signer;
    if (signer == null) return const ConsentRefused(AvatarApiStatus.disabled);
    if (grant.isEmpty) {
      return const ConsentRefused(AvatarApiStatus.consentRequired);
    }
    const invalid = ConsentRefused(AvatarApiStatus.consentInvalid);
    switch (signer.verify(grant)) {
      case ConsentInvalid(:final reason):
        if (reason != ConsentRejection.expired) {
          events.security(AvatarSecurityEvent.consentSignatureInvalid);
        }
        return invalid;
      case ConsentVerified(:final claims):
        if (claims.subjectId != caller.subjectId ||
            !signer.isBoundTo(
              claims,
              installId: installId,
              sessionId: caller.sessionId,
            )) {
          events.security(AvatarSecurityEvent.consentBindingMismatch);
          return invalid;
        }
        if (await store.isRevoked(claims.grantId)) {
          events.security(AvatarSecurityEvent.consentRevokedUsed);
          return invalid;
        }
        return ConsentAccepted(claims);
    }
  }

  /// Yetki güncel bilgilendirme, politika ve sağlayıcıyla mı verilmiş.
  bool matchesCurrent(ConsentClaims claims) =>
      claims.disclosureVersion == kAvatarDisclosureVersion &&
      claims.processingPolicyVersion == kAvatarProcessingPolicyVersion &&
      claims.providerId == provider?.id;

  /// `avatar.revokeConsent`. Geri çekme, yetkinin imzasına ve cihaz bağına
  /// bakar; çağıranın güncel yetkisi aranmaz ve özellik kapatılmış olsa da
  /// çalışır. Uzak kipte özellik kapalıyken `disabled`.
  Future<AvatarApiStatus> revoke(
    AvatarRevokeRequest request,
    RequestContext context,
  ) async {
    final signer = this.signer;
    if (signer == null || config.isRemote && !config.enabled) {
      return AvatarApiStatus.disabled;
    }
    if (!isAllowedAvatarRequestShape(context, kAvatarRevokeRequestFields)) {
      events.security(AvatarSecurityEvent.requestFieldRejected);
      return AvatarApiStatus.badRequest;
    }
    if (!kAvatarInstallIdPattern.hasMatch(request.installId)) {
      return AvatarApiStatus.badRequest;
    }
    switch (signer.verify(request.consentGrant)) {
      // Süresi geçmiş yetki zaten kullanılamaz.
      case ConsentInvalid(reason: ConsentRejection.expired):
        return AvatarApiStatus.ok;
      case ConsentInvalid():
        events.security(AvatarSecurityEvent.consentSignatureInvalid);
        return AvatarApiStatus.consentInvalid;
      case ConsentVerified(:final claims):
        // Yetki aranmaz; ama B1'de cihaz bağı oturum kimliğini de içerir.
        final caller = await authorizer.authorize(
          context: context,
          installId: request.installId,
        );
        if (!signer.isBoundTo(
          claims,
          installId: request.installId,
          sessionId: caller?.sessionId,
        )) {
          events.security(AvatarSecurityEvent.consentBindingMismatch);
          return AvatarApiStatus.consentInvalid;
        }
        await store.revoke(claims.grantId, expiresAt: claims.expiresAt);
        return AvatarApiStatus.ok;
    }
  }
}
