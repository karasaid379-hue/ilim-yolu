import 'package:ilim_core/ilim_core.dart' show kAvatarCatalogVersion;
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:serverpod/serverpod.dart';

import '../avatar/avatar_config.dart';
import '../avatar/avatar_events.dart';
import '../avatar/avatar_runtime.dart';
import 'assistant_endpoint.dart' show requestContextOf;

/// Yapay zekâ avatarı uçları (B6-D6; plan §3.2, §8).
///
/// - `logSessions => false`: oturum ve sorgu logu tutulmaz.
/// - Metin ve yetki URL'de taşınmaz; sorgu dizgili istek reddedilir.
/// - İstisna istemciye taşınmaz; her hata bir durum koduyla döner. Hata
///   nesnesi ve istek nesnesi (üretilen `toString` metin ve yetki içerir)
///   hiçbir yere yazılmaz.
class AvatarEndpoint extends Endpoint {
  @override
  bool get logSessions => false;

  /// Sunucunun avatar politikası.
  Future<AvatarPolicy> policy(Session session) async {
    final closed = AvatarPolicy(
      enabled: false,
      audience: kAvatarAudienceAdults18,
      disclosureVersion: kAvatarDisclosureVersion,
      processingPolicyVersion: kAvatarProcessingPolicyVersion,
      providerId: '',
      providerDisplayName: '',
      catalogVersion: kAvatarCatalogVersion,
    );
    final runtime = AvatarRuntime.current;
    if (runtime == null) return closed;
    return _guarded(runtime, closed, () {
      final context = requestContextOf(session);
      if (context.hasUrlQuery) return Future.value(closed);
      return runtime.consent.policy(context);
    });
  }

  /// Açık kabul işleminden kısa ömürlü onay yetkisi üretir.
  Future<AvatarConsentGrant> grantConsent(
    Session session,
    AvatarConsentAcceptance acceptance,
  ) async {
    final runtime = AvatarRuntime.current;
    if (runtime == null) {
      return AvatarConsentGrant(status: AvatarApiStatus.disabled);
    }
    return _guarded(
      runtime,
      AvatarConsentGrant(status: AvatarApiStatus.providerUnavailable),
      () => runtime.consent.grant(
        acceptance,
        requestContextOf(session, parameterName: 'acceptance'),
      ),
    );
  }

  /// Onay yetkisini iptal eder.
  Future<AvatarApiStatus> revokeConsent(
    Session session,
    AvatarRevokeRequest request,
  ) async {
    final runtime = AvatarRuntime.current;
    if (runtime == null) return AvatarApiStatus.disabled;
    return _guarded(
      runtime,
      AvatarApiStatus.providerUnavailable,
      () => runtime.consent.revoke(
        request,
        requestContextOf(session, parameterName: 'request'),
      ),
    );
  }

  /// Kendini tanıtma metninden avatar taslakları önerir.
  Future<AvatarSuggestResponse> suggest(
    Session session,
    AvatarSuggestRequest request,
  ) async {
    final runtime = AvatarRuntime.current;
    if (runtime == null) {
      return AvatarSuggestResponse(status: AvatarApiStatus.disabled);
    }
    return _guarded(
      runtime,
      AvatarSuggestResponse(status: AvatarApiStatus.providerUnavailable),
      () => runtime.pipeline.suggest(
        request,
        requestContextOf(session, parameterName: 'request'),
      ),
    );
  }

  /// Beklenmeyen hatada güvenli yanıt; yalnız hata sınıfı kaydedilir.
  Future<T> _guarded<T>(
    AvatarRuntime runtime,
    T fallback,
    Future<T> Function() body,
  ) async {
    try {
      return await body();
    } on Object {
      runtime.components.events.operation(AvatarOperationError.internalError);
      return fallback;
    }
  }
}
