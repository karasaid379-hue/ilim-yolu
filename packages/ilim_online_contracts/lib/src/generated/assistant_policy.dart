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

/// Sunucunun çevrimiçi anlama politikası (ADR 0023 §4). İstemci kendi 18+ kuralıyla
/// bundan dar olanı uygular; bu uç yaş doğrulaması yapmaz.
abstract class AssistantPolicy
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AssistantPolicy._({
    required this.enabled,
    required this.audience,
    required this.disclosureVersion,
    required this.providerDisplayName,
    required this.catalogVersion,
  });

  factory AssistantPolicy({
    required bool enabled,
    required String audience,
    required int disclosureVersion,
    required String providerDisplayName,
    required String catalogVersion,
  }) = _AssistantPolicyImpl;

  factory AssistantPolicy.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantPolicy(
      enabled: _iss.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
      audience: jsonSerialization['audience'] as String,
      disclosureVersion: jsonSerialization['disclosureVersion'] as int,
      providerDisplayName: jsonSerialization['providerDisplayName'] as String,
      catalogVersion: jsonSerialization['catalogVersion'] as String,
    );
  }

  /// Uç genel olarak açık mı.
  bool enabled;

  /// İzinli kitle; bugün yalnız `adults18`.
  String audience;

  /// Güncel bilgilendirme sürümü.
  int disclosureVersion;

  /// Sağlayıcının kullanıcıya gösterilen adı (ör. "Google Gemini").
  String providerDisplayName;

  /// Güncel katalog sürümü.
  String catalogVersion;

  /// Returns a shallow copy of this [AssistantPolicy]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AssistantPolicy copyWith({
    bool? enabled,
    String? audience,
    int? disclosureVersion,
    String? providerDisplayName,
    String? catalogVersion,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantPolicy',
      'enabled': enabled,
      'audience': audience,
      'disclosureVersion': disclosureVersion,
      'providerDisplayName': providerDisplayName,
      'catalogVersion': catalogVersion,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantPolicy',
      'enabled': enabled,
      'audience': audience,
      'disclosureVersion': disclosureVersion,
      'providerDisplayName': providerDisplayName,
      'catalogVersion': catalogVersion,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _AssistantPolicyImpl extends AssistantPolicy {
  _AssistantPolicyImpl({
    required bool enabled,
    required String audience,
    required int disclosureVersion,
    required String providerDisplayName,
    required String catalogVersion,
  }) : super._(
         enabled: enabled,
         audience: audience,
         disclosureVersion: disclosureVersion,
         providerDisplayName: providerDisplayName,
         catalogVersion: catalogVersion,
       );

  /// Returns a shallow copy of this [AssistantPolicy]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AssistantPolicy copyWith({
    bool? enabled,
    String? audience,
    int? disclosureVersion,
    String? providerDisplayName,
    String? catalogVersion,
  }) {
    return AssistantPolicy(
      enabled: enabled ?? this.enabled,
      audience: audience ?? this.audience,
      disclosureVersion: disclosureVersion ?? this.disclosureVersion,
      providerDisplayName: providerDisplayName ?? this.providerDisplayName,
      catalogVersion: catalogVersion ?? this.catalogVersion,
    );
  }
}
