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

  late final EndpointVersion version = EndpointVersion(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {'version': version};

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
