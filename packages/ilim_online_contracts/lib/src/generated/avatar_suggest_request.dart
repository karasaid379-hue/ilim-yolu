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

/// `avatar.suggest` isteği (B6; plan §5.1, §8.1). İZİN LİSTESİ: yalnız bu yedi alan.
/// Kişi türü, ten, saç, saç rengi, başlık, sakal, yüz, yaş, ad ve profil alanı YOKTUR
/// ve eklenemez (sözleşme testi); bunlar cihazda kalır. `AvatarSpec` ya da
/// `AvatarDraft` taşımaz. Alan eklemek gizlilik değerlendirmesi ister.
abstract class AvatarSuggestRequest
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AvatarSuggestRequest._({
    required this.text,
    required this.kind,
    required this.catalogVersion,
    required this.disclosureVersion,
    required this.processingPolicyVersion,
    required this.consentGrant,
    required this.installId,
  });

  factory AvatarSuggestRequest({
    required String text,
    required _i7tc54l3.AvatarKindDto kind,
    required int catalogVersion,
    required int disclosureVersion,
    required int processingPolicyVersion,
    required String consentGrant,
    required String installId,
  }) = _AvatarSuggestRequestImpl;

  factory AvatarSuggestRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AvatarSuggestRequest(
      text: jsonSerialization['text'] as String,
      kind: _i7tc54l3.AvatarKindDto.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      catalogVersion: jsonSerialization['catalogVersion'] as int,
      disclosureVersion: jsonSerialization['disclosureVersion'] as int,
      processingPolicyVersion:
          jsonSerialization['processingPolicyVersion'] as int,
      consentGrant: jsonSerialization['consentGrant'] as String,
      installId: jsonSerialization['installId'] as String,
    );
  }

  /// Cihazda temizlenmiş kendini tanıtma metni (en çok 200 karakter; kırpılmaz).
  String text;

  _i7tc54l3.AvatarKindDto kind;

  /// İstemcinin avatar katalog sürümü; taslaklar bu sürümle doğrulanır.
  int catalogVersion;

  int disclosureVersion;

  int processingPolicyVersion;

  /// `grantConsent`'ten alınan imzalı yetki.
  String consentGrant;

  /// Yetki bu kuruluma bağlıdır; hız sınırında HMAC'li ve bellekte kullanılır.
  String installId;

  /// Returns a shallow copy of this [AvatarSuggestRequest]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AvatarSuggestRequest copyWith({
    String? text,
    _i7tc54l3.AvatarKindDto? kind,
    int? catalogVersion,
    int? disclosureVersion,
    int? processingPolicyVersion,
    String? consentGrant,
    String? installId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AvatarSuggestRequest',
      'text': text,
      'kind': kind.toJson(),
      'catalogVersion': catalogVersion,
      'disclosureVersion': disclosureVersion,
      'processingPolicyVersion': processingPolicyVersion,
      'consentGrant': consentGrant,
      'installId': installId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AvatarSuggestRequest',
      'text': text,
      'kind': kind.toJson(),
      'catalogVersion': catalogVersion,
      'disclosureVersion': disclosureVersion,
      'processingPolicyVersion': processingPolicyVersion,
      'consentGrant': consentGrant,
      'installId': installId,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _AvatarSuggestRequestImpl extends AvatarSuggestRequest {
  _AvatarSuggestRequestImpl({
    required String text,
    required _i7tc54l3.AvatarKindDto kind,
    required int catalogVersion,
    required int disclosureVersion,
    required int processingPolicyVersion,
    required String consentGrant,
    required String installId,
  }) : super._(
         text: text,
         kind: kind,
         catalogVersion: catalogVersion,
         disclosureVersion: disclosureVersion,
         processingPolicyVersion: processingPolicyVersion,
         consentGrant: consentGrant,
         installId: installId,
       );

  /// Returns a shallow copy of this [AvatarSuggestRequest]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AvatarSuggestRequest copyWith({
    String? text,
    _i7tc54l3.AvatarKindDto? kind,
    int? catalogVersion,
    int? disclosureVersion,
    int? processingPolicyVersion,
    String? consentGrant,
    String? installId,
  }) {
    return AvatarSuggestRequest(
      text: text ?? this.text,
      kind: kind ?? this.kind,
      catalogVersion: catalogVersion ?? this.catalogVersion,
      disclosureVersion: disclosureVersion ?? this.disclosureVersion,
      processingPolicyVersion:
          processingPolicyVersion ?? this.processingPolicyVersion,
      consentGrant: consentGrant ?? this.consentGrant,
      installId: installId ?? this.installId,
    );
  }
}
