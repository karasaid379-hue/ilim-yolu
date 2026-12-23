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

/// Akıllı Rehber çevrimiçi anlama isteği (ADR 0024 §1). İZİN LİSTESİ: yalnız bu altı
/// alan. Yaş, ad, seviye, profil anahtarı, hesap kimliği ve cevap geçmişi YOKTUR
/// (ADR 0023 §4); alan eklemek gizlilik değerlendirmesi ister.
abstract class AssistantParseRequest
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AssistantParseRequest._({
    required this.text,
    required this.catalogVersion,
    required this.installId,
    required this.disclosureVersion,
    required this.appVersion,
    required this.intentSchemaVersion,
  });

  factory AssistantParseRequest({
    required String text,
    required String catalogVersion,
    required String installId,
    required int disclosureVersion,
    required String appVersion,
    required int intentSchemaVersion,
  }) = _AssistantParseRequestImpl;

  factory AssistantParseRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantParseRequest(
      text: jsonSerialization['text'] as String,
      catalogVersion: jsonSerialization['catalogVersion'] as String,
      installId: jsonSerialization['installId'] as String,
      disclosureVersion: jsonSerialization['disclosureVersion'] as int,
      appVersion: jsonSerialization['appVersion'] as String,
      intentSchemaVersion: jsonSerialization['intentSchemaVersion'] as int,
    );
  }

  /// İstemci temizleyicisinden geçmiş komut metni (en çok 200 karakter; kırpılmaz).
  String text;

  /// İstemcinin konu kataloğu parmak izi (küçük harfli SHA-256 onaltılık).
  String catalogVersion;

  /// Kuruluma özel rastgele kimlik; yalnız hız sınırı için, sunucuda HMAC'li ve bellekte.
  String installId;

  /// Kullanıcının onayladığı bilgilendirme sürümü.
  int disclosureVersion;

  /// Uygulama sürümü (SemVer).
  String appVersion;

  /// Niyet şeması sürümü (bugün 3).
  int intentSchemaVersion;

  /// Returns a shallow copy of this [AssistantParseRequest]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AssistantParseRequest copyWith({
    String? text,
    String? catalogVersion,
    String? installId,
    int? disclosureVersion,
    String? appVersion,
    int? intentSchemaVersion,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantParseRequest',
      'text': text,
      'catalogVersion': catalogVersion,
      'installId': installId,
      'disclosureVersion': disclosureVersion,
      'appVersion': appVersion,
      'intentSchemaVersion': intentSchemaVersion,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantParseRequest',
      'text': text,
      'catalogVersion': catalogVersion,
      'installId': installId,
      'disclosureVersion': disclosureVersion,
      'appVersion': appVersion,
      'intentSchemaVersion': intentSchemaVersion,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _AssistantParseRequestImpl extends AssistantParseRequest {
  _AssistantParseRequestImpl({
    required String text,
    required String catalogVersion,
    required String installId,
    required int disclosureVersion,
    required String appVersion,
    required int intentSchemaVersion,
  }) : super._(
         text: text,
         catalogVersion: catalogVersion,
         installId: installId,
         disclosureVersion: disclosureVersion,
         appVersion: appVersion,
         intentSchemaVersion: intentSchemaVersion,
       );

  /// Returns a shallow copy of this [AssistantParseRequest]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AssistantParseRequest copyWith({
    String? text,
    String? catalogVersion,
    String? installId,
    int? disclosureVersion,
    String? appVersion,
    int? intentSchemaVersion,
  }) {
    return AssistantParseRequest(
      text: text ?? this.text,
      catalogVersion: catalogVersion ?? this.catalogVersion,
      installId: installId ?? this.installId,
      disclosureVersion: disclosureVersion ?? this.disclosureVersion,
      appVersion: appVersion ?? this.appVersion,
      intentSchemaVersion: intentSchemaVersion ?? this.intentSchemaVersion,
    );
  }
}
