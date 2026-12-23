/// `avatar.suggest` kabul bölümü: plan §8.1 adım 1–13 (B6-D4).
///
/// Sağlayıcıya bağlı değildir; kabul edilen istek adım 14'ten (hız ve günlük
/// sınırlar) B6-D6'da sürer. Yetkisiz çağırmada metne dokunulmaz.
library;

import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import '../../assistant/pipeline/request_context.dart';
import '../auth/caller_authorizer.dart';
import '../avatar_events.dart';
import '../consent/consent_grant.dart';
import '../consent/consent_service.dart';
import '../guard/avatar_text_guard.dart';

/// Kabul sonucu.
sealed class AvatarAdmissionResult {
  const AvatarAdmissionResult();
}

/// İstek adım 13'ü geçti.
final class AvatarAdmitted extends AvatarAdmissionResult {
  /// Bir sonuç.
  const AvatarAdmitted({
    required this.cleanText,
    required this.caller,
    required this.consent,
  });

  /// Sağlayıcıya gidebilecek normalleştirilmiş metin.
  final String cleanText;

  /// Yetkili çağıran.
  final AvatarCaller caller;

  /// Doğrulanmış onay.
  final ConsentClaims consent;

  @override
  String toString() => 'AvatarAdmitted()';
}

/// İstek reddedildi.
final class AvatarRejected extends AvatarAdmissionResult {
  /// Bir sonuç.
  const AvatarRejected(this.status);

  /// İstemciye giden durum.
  final AvatarApiStatus status;

  @override
  String toString() => 'AvatarRejected(${status.name})';
}

/// Kabul bölümü.
final class AvatarAdmission {
  /// Bir bölüm oluşturur.
  const AvatarAdmission({required this.consent, required this.guard});

  /// Yetki, onay ve açıklık.
  final ConsentService consent;

  /// Metin korumaları.
  final AvatarTextGuard guard;

  /// İsteği sırayla denetler.
  Future<AvatarAdmissionResult> admit(
    AvatarSuggestRequest request,
    RequestContext context,
  ) async {
    AvatarRejected no(AvatarApiStatus status) => AvatarRejected(status);

    // 1. Çağıranın yetkisi.
    final caller = await consent.authorizer.authorize(
      context: context,
      installId: request.installId,
    );
    if (caller == null) return no(AvatarApiStatus.disabled);

    // 2. Onay yetkisi.
    final ConsentClaims claims;
    switch (await consent.check(
      request.consentGrant,
      caller: caller,
      installId: request.installId,
    )) {
      case ConsentRefused(:final status):
        return no(status);
      case ConsentAccepted(claims: final accepted):
        claims = accepted;
    }

    // 3. Özellik açık mı.
    if (!consent.isOpen) return no(AvatarApiStatus.disabled);

    // 4. Biçim.
    if (!isAllowedAvatarRequestShape(context, kAvatarSuggestRequestFields)) {
      consent.events.security(AvatarSecurityEvent.requestFieldRejected);
      return no(AvatarApiStatus.badRequest);
    }
    if (!kAvatarInstallIdPattern.hasMatch(request.installId) ||
        request.catalogVersion < 1 ||
        request.disclosureVersion < 1 ||
        request.processingPolicyVersion < 1) {
      return no(AvatarApiStatus.badRequest);
    }

    // 5. Bilgilendirme, politika ve sağlayıcı eşleşmesi.
    if (request.disclosureVersion != claims.disclosureVersion ||
        request.processingPolicyVersion != claims.processingPolicyVersion ||
        !consent.matchesCurrent(claims)) {
      return no(AvatarApiStatus.disclosureOutdated);
    }

    // 6–13. Metin.
    final verdict = guard.check(request.text);
    final status = verdict.status;
    if (status != null) return no(status);
    return AvatarAdmitted(
      cleanText: verdict.cleanText,
      caller: caller,
      consent: claims,
    );
  }
}
