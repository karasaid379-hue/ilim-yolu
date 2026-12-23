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

/// Açık onay kabul işlemi (B6; plan §3.2 `grantConsent`). İZİN LİSTESİ: yalnız bu
/// dört alan. İstemcinin kullanıcıya GÖSTERDİĞİ sürümler ve sağlayıcı kimliği taşınır;
/// sunucunun güncel değerleriyle birebir eşleşmezse yetki üretilmez. Yaş, ad ve
/// profil bilgisi YOKTUR.
abstract class AvatarConsentAcceptance
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AvatarConsentAcceptance._({
    required this.disclosureVersion,
    required this.processingPolicyVersion,
    required this.providerId,
    required this.installId,
  });

  factory AvatarConsentAcceptance({
    required int disclosureVersion,
    required int processingPolicyVersion,
    required String providerId,
    required String installId,
  }) = _AvatarConsentAcceptanceImpl;

  factory AvatarConsentAcceptance.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AvatarConsentAcceptance(
      disclosureVersion: jsonSerialization['disclosureVersion'] as int,
      processingPolicyVersion:
          jsonSerialization['processingPolicyVersion'] as int,
      providerId: jsonSerialization['providerId'] as String,
      installId: jsonSerialization['installId'] as String,
    );
  }

  int disclosureVersion;

  int processingPolicyVersion;

  String providerId;

  /// Kuruluma özel rastgele kimlik; yetkinin cihaza bağlanması ve hız sınırı için.
  String installId;

  /// Returns a shallow copy of this [AvatarConsentAcceptance]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AvatarConsentAcceptance copyWith({
    int? disclosureVersion,
    int? processingPolicyVersion,
    String? providerId,
    String? installId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AvatarConsentAcceptance',
      'disclosureVersion': disclosureVersion,
      'processingPolicyVersion': processingPolicyVersion,
      'providerId': providerId,
      'installId': installId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AvatarConsentAcceptance',
      'disclosureVersion': disclosureVersion,
      'processingPolicyVersion': processingPolicyVersion,
      'providerId': providerId,
      'installId': installId,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _AvatarConsentAcceptanceImpl extends AvatarConsentAcceptance {
  _AvatarConsentAcceptanceImpl({
    required int disclosureVersion,
    required int processingPolicyVersion,
    required String providerId,
    required String installId,
  }) : super._(
         disclosureVersion: disclosureVersion,
         processingPolicyVersion: processingPolicyVersion,
         providerId: providerId,
         installId: installId,
       );

  /// Returns a shallow copy of this [AvatarConsentAcceptance]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AvatarConsentAcceptance copyWith({
    int? disclosureVersion,
    int? processingPolicyVersion,
    String? providerId,
    String? installId,
  }) {
    return AvatarConsentAcceptance(
      disclosureVersion: disclosureVersion ?? this.disclosureVersion,
      processingPolicyVersion:
          processingPolicyVersion ?? this.processingPolicyVersion,
      providerId: providerId ?? this.providerId,
      installId: installId ?? this.installId,
    );
  }
}
