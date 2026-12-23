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

/// Sunucunun yapay zekâ avatarı politikası (B6; plan §3.1). İstemci kendi 18+
/// kuralıyla bundan dar olanı uygular; bu uç yaş doğrulaması yapmaz.
abstract class AvatarPolicy
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AvatarPolicy._({
    required this.enabled,
    required this.audience,
    required this.disclosureVersion,
    required this.processingPolicyVersion,
    required this.providerId,
    required this.providerDisplayName,
    required this.catalogVersion,
  });

  factory AvatarPolicy({
    required bool enabled,
    required String audience,
    required int disclosureVersion,
    required int processingPolicyVersion,
    required String providerId,
    required String providerDisplayName,
    required int catalogVersion,
  }) = _AvatarPolicyImpl;

  factory AvatarPolicy.fromJson(Map<String, dynamic> jsonSerialization) {
    return AvatarPolicy(
      enabled: _iss.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
      audience: jsonSerialization['audience'] as String,
      disclosureVersion: jsonSerialization['disclosureVersion'] as int,
      processingPolicyVersion:
          jsonSerialization['processingPolicyVersion'] as int,
      providerId: jsonSerialization['providerId'] as String,
      providerDisplayName: jsonSerialization['providerDisplayName'] as String,
      catalogVersion: jsonSerialization['catalogVersion'] as int,
    );
  }

  /// Özellik açık mı.
  bool enabled;

  /// İzinli kitle; yalnız `adults18`.
  String audience;

  /// Güncel avatar bilgilendirme sürümü (B5 bilgilendirmesinden ayrıdır).
  int disclosureVersion;

  /// Güncel veri işleme politikası sürümü.
  int processingPolicyVersion;

  /// İşlemi yapan sağlayıcının kimliği (görünen ad değil).
  String providerId;

  /// Sağlayıcının kullanıcıya gösterilen adı.
  String providerDisplayName;

  /// Sunucunun güncel avatar katalog sürümü.
  int catalogVersion;

  /// Returns a shallow copy of this [AvatarPolicy]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AvatarPolicy copyWith({
    bool? enabled,
    String? audience,
    int? disclosureVersion,
    int? processingPolicyVersion,
    String? providerId,
    String? providerDisplayName,
    int? catalogVersion,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AvatarPolicy',
      'enabled': enabled,
      'audience': audience,
      'disclosureVersion': disclosureVersion,
      'processingPolicyVersion': processingPolicyVersion,
      'providerId': providerId,
      'providerDisplayName': providerDisplayName,
      'catalogVersion': catalogVersion,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AvatarPolicy',
      'enabled': enabled,
      'audience': audience,
      'disclosureVersion': disclosureVersion,
      'processingPolicyVersion': processingPolicyVersion,
      'providerId': providerId,
      'providerDisplayName': providerDisplayName,
      'catalogVersion': catalogVersion,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _AvatarPolicyImpl extends AvatarPolicy {
  _AvatarPolicyImpl({
    required bool enabled,
    required String audience,
    required int disclosureVersion,
    required int processingPolicyVersion,
    required String providerId,
    required String providerDisplayName,
    required int catalogVersion,
  }) : super._(
         enabled: enabled,
         audience: audience,
         disclosureVersion: disclosureVersion,
         processingPolicyVersion: processingPolicyVersion,
         providerId: providerId,
         providerDisplayName: providerDisplayName,
         catalogVersion: catalogVersion,
       );

  /// Returns a shallow copy of this [AvatarPolicy]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AvatarPolicy copyWith({
    bool? enabled,
    String? audience,
    int? disclosureVersion,
    int? processingPolicyVersion,
    String? providerId,
    String? providerDisplayName,
    int? catalogVersion,
  }) {
    return AvatarPolicy(
      enabled: enabled ?? this.enabled,
      audience: audience ?? this.audience,
      disclosureVersion: disclosureVersion ?? this.disclosureVersion,
      processingPolicyVersion:
          processingPolicyVersion ?? this.processingPolicyVersion,
      providerId: providerId ?? this.providerId,
      providerDisplayName: providerDisplayName ?? this.providerDisplayName,
      catalogVersion: catalogVersion ?? this.catalogVersion,
    );
  }
}
