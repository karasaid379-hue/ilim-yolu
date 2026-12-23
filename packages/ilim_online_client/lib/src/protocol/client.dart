/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;

import 'package:http/http.dart' as _i85jenna;
import 'package:ilim_online_contracts/ilim_online_contracts.dart' as _i7tc54l3;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

import 'protocol.dart' as _il2as5qe;

/// Akıllı Rehber çevrimiçi anlama ucu (B5; ADR 0023, ADR 0024).
///
/// - `logSessions => false`: oturum ve sorgu logu tutulmaz.
/// - Metin URL'de taşınmaz; sorgu dizgili istek `badRequest` olur.
/// - İstisna fırlatılmaz; her hata bir durum koduyla döner ve istemci kural
///   sonucunu kullanır. İletilerde metin yoktur.
/// - Geliştirici erişim belirteci yalnız geliştirme kipindedir ve gerçek
///   kullanıcı kimlik doğrulaması değildir (ADR 0023 §5).
/// {@category Endpoint}
class EndpointAssistant extends _isc.EndpointRef {
  EndpointAssistant(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'assistant';

  /// Komut metnini yarışma niyetine çevirir.
  _ida.Future<_i7tc54l3.AssistantParseResponse> parseQuizIntent(
    _i7tc54l3.AssistantParseRequest request,
  ) => caller.callServerEndpoint<_i7tc54l3.AssistantParseResponse>(
    'assistant',
    'parseQuizIntent',
    {'request': request},
  );

  /// Sunucunun çevrimiçi anlama politikası.
  _ida.Future<_i7tc54l3.AssistantPolicy> policy() => caller
      .callServerEndpoint<_i7tc54l3.AssistantPolicy>('assistant', 'policy', {});

  /// "Yanlış anladı" bildirimi. Yanıt her durumda aynıdır.
  _ida.Future<void> reportMisunderstanding(
    _i7tc54l3.MisunderstandingReport report,
  ) => caller.callServerEndpoint<void>('assistant', 'reportMisunderstanding', {
    'report': report,
  });
}

/// Yapay zekâ avatarı uçları (B6-D6; plan §3.2, §8).
///
/// - `logSessions => false`: oturum ve sorgu logu tutulmaz.
/// - Metin ve yetki URL'de taşınmaz; sorgu dizgili istek reddedilir.
/// - İstisna istemciye taşınmaz; her hata bir durum koduyla döner. Hata
///   nesnesi ve istek nesnesi (üretilen `toString` metin ve yetki içerir)
///   hiçbir yere yazılmaz.
/// {@category Endpoint}
class EndpointAvatar extends _isc.EndpointRef {
  EndpointAvatar(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'avatar';

  /// Sunucunun avatar politikası.
  _ida.Future<_i7tc54l3.AvatarPolicy> policy() =>
      caller.callServerEndpoint<_i7tc54l3.AvatarPolicy>('avatar', 'policy', {});

  /// Açık kabul işleminden kısa ömürlü onay yetkisi üretir.
  _ida.Future<_i7tc54l3.AvatarConsentGrant> grantConsent(
    _i7tc54l3.AvatarConsentAcceptance acceptance,
  ) => caller.callServerEndpoint<_i7tc54l3.AvatarConsentGrant>(
    'avatar',
    'grantConsent',
    {'acceptance': acceptance},
  );

  /// Onay yetkisini iptal eder.
  _ida.Future<_i7tc54l3.AvatarApiStatus> revokeConsent(
    _i7tc54l3.AvatarRevokeRequest request,
  ) => caller.callServerEndpoint<_i7tc54l3.AvatarApiStatus>(
    'avatar',
    'revokeConsent',
    {'request': request},
  );

  /// Kendini tanıtma metninden avatar taslakları önerir.
  _ida.Future<_i7tc54l3.AvatarSuggestResponse> suggest(
    _i7tc54l3.AvatarSuggestRequest request,
  ) => caller.callServerEndpoint<_i7tc54l3.AvatarSuggestResponse>(
    'avatar',
    'suggest',
    {'request': request},
  );
}

/// Sürüm ve bakım bilgisini verir (kimlik doğrulama gerektirmez).
///
/// Kişisel veri döndürmez. Politika kaydı eksik ya da geçersizse istemciye
/// yalnız genel bir [ApiUnavailableException] gider; neden, veri içermeyen kısa
/// bir kodla yalnız sunucu logunda yazılır.
/// {@category Endpoint}
class EndpointVersion extends _isc.EndpointRef {
  EndpointVersion(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'version';

  /// Geçerli sürüm bilgisini döndürür.
  _ida.Future<_i7tc54l3.VersionInfo> get() =>
      caller.callServerEndpoint<_i7tc54l3.VersionInfo>('version', 'get', {});
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(_isc.MethodCallContext, Object, StackTrace)? onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointAssistant assistant = EndpointAssistant(this);

  late final EndpointAvatar avatar = EndpointAvatar(this);

  late final EndpointVersion version = EndpointVersion(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'assistant': assistant,
    'avatar': avatar,
    'version': version,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
