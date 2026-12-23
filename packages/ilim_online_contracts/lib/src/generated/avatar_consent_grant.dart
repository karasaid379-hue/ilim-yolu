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
import 'package:ilim_online_contracts/ilim_online_contracts.dart' as _i7tc54l3;
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// `grantConsent` yanıtı (B6; plan §3.2). `grant` imzalı ve opak bir yetkidir:
/// istemci içini yorumlamaz, loglamaz, kalıcı günlüğe yazmaz. İmzalı yetki, sunucunun
/// bir onay beyanını kabul ettiğini gösterir; kullanıcının bilgilendirmeyi okuduğunu
/// kriptografik olarak kanıtlamaz.
abstract class AvatarConsentGrant
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AvatarConsentGrant._({required this.status, this.grant, this.expiresAt});

  factory AvatarConsentGrant({
    required _i7tc54l3.AvatarApiStatus status,
    String? grant,
    DateTime? expiresAt,
  }) = _AvatarConsentGrantImpl;

  factory AvatarConsentGrant.fromJson(Map<String, dynamic> jsonSerialization) {
    return AvatarConsentGrant(
      status: _i7tc54l3.AvatarApiStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      grant: jsonSerialization['grant'] as String?,
      expiresAt: jsonSerialization['expiresAt'] == null
          ? null
          : _iss.DateTimeJsonExtension.fromJson(jsonSerialization['expiresAt']),
    );
  }

  _i7tc54l3.AvatarApiStatus status;

  /// Yalnız `ok` durumunda dolu.
  String? grant;

  /// Yetkinin sona erme anı (UTC); yalnız `ok` durumunda dolu.
  DateTime? expiresAt;

  /// Returns a shallow copy of this [AvatarConsentGrant]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AvatarConsentGrant copyWith({
    _i7tc54l3.AvatarApiStatus? status,
    String? grant,
    DateTime? expiresAt = const _iss.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AvatarConsentGrant',
      'status': status.toJson(),
      if (grant != null) 'grant': grant,
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AvatarConsentGrant',
      'status': status.toJson(),
      if (grant != null) 'grant': grant,
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AvatarConsentGrantImpl extends AvatarConsentGrant {
  _AvatarConsentGrantImpl({
    required _i7tc54l3.AvatarApiStatus status,
    String? grant,
    DateTime? expiresAt,
  }) : super._(status: status, grant: grant, expiresAt: expiresAt);

  /// Returns a shallow copy of this [AvatarConsentGrant]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AvatarConsentGrant copyWith({
    _i7tc54l3.AvatarApiStatus? status,
    Object? grant = _Undefined,
    DateTime? expiresAt = const _iss.$UndefinedDateTime(),
  }) {
    return AvatarConsentGrant(
      status: status ?? this.status,
      grant: grant is String? ? grant : this.grant,
      expiresAt: expiresAt is _iss.UndefinedSentinel
          ? this.expiresAt
          : expiresAt,
    );
  }
}
