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
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// `avatar.revokeConsent` isteği (B6; plan §3.2). Yetkinin kendisi gönderilir: yalnız
/// yetkiyi elinde tutan cihaz iptal edebilir.
abstract class AvatarRevokeRequest
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AvatarRevokeRequest._({required this.consentGrant, required this.installId});

  factory AvatarRevokeRequest({
    required String consentGrant,
    required String installId,
  }) = _AvatarRevokeRequestImpl;

  factory AvatarRevokeRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return AvatarRevokeRequest(
      consentGrant: jsonSerialization['consentGrant'] as String,
      installId: jsonSerialization['installId'] as String,
    );
  }

  String consentGrant;

  String installId;

  /// Returns a shallow copy of this [AvatarRevokeRequest]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AvatarRevokeRequest copyWith({String? consentGrant, String? installId});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AvatarRevokeRequest',
      'consentGrant': consentGrant,
      'installId': installId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AvatarRevokeRequest',
      'consentGrant': consentGrant,
      'installId': installId,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _AvatarRevokeRequestImpl extends AvatarRevokeRequest {
  _AvatarRevokeRequestImpl({
    required String consentGrant,
    required String installId,
  }) : super._(consentGrant: consentGrant, installId: installId);

  /// Returns a shallow copy of this [AvatarRevokeRequest]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AvatarRevokeRequest copyWith({String? consentGrant, String? installId}) {
    return AvatarRevokeRequest(
      consentGrant: consentGrant ?? this.consentGrant,
      installId: installId ?? this.installId,
    );
  }
}
