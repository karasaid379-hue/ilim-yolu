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

/// Akıllı Rehber çevrimiçi anlama yanıtı (ADR 0024 §1-2). Kullanıcı metnini taşımaz.
abstract class AssistantParseResponse
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AssistantParseResponse._({
    required this.status,
    this.intentJson,
    this.parseRequestId,
    this.promptVersion,
    this.modelId,
    this.providerId,
    required this.intentSchemaVersion,
    this.currentCatalogVersion,
    this.requestSettings,
  });

  factory AssistantParseResponse({
    required _i7tc54l3.AssistantParseStatus status,
    String? intentJson,
    String? parseRequestId,
    String? promptVersion,
    String? modelId,
    String? providerId,
    required int intentSchemaVersion,
    String? currentCatalogVersion,
    String? requestSettings,
  }) = _AssistantParseResponseImpl;

  factory AssistantParseResponse.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantParseResponse(
      status: _i7tc54l3.AssistantParseStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      intentJson: jsonSerialization['intentJson'] as String?,
      parseRequestId: jsonSerialization['parseRequestId'] as String?,
      promptVersion: jsonSerialization['promptVersion'] as String?,
      modelId: jsonSerialization['modelId'] as String?,
      providerId: jsonSerialization['providerId'] as String?,
      intentSchemaVersion: jsonSerialization['intentSchemaVersion'] as int,
      currentCatalogVersion:
          jsonSerialization['currentCatalogVersion'] as String?,
      requestSettings: jsonSerialization['requestSettings'] as String?,
    );
  }

  _i7tc54l3.AssistantParseStatus status;

  /// Doğrulanmış niyet JSON'u (şema v3, metin olarak); yalnız `ok` durumunda dolu.
  String? intentJson;

  /// Rastgele yanıt kimliği; yalnız `ok`'ta. 15 dk geçerli, tek kullanımlık ("Yanlış anladı").
  String? parseRequestId;

  String? promptVersion;

  String? modelId;

  String? providerId;

  int intentSchemaVersion;

  /// Sunucunun güncel katalog sürümü (özellikle `catalogUnsupported`'ta).
  String? currentCatalogVersion;

  /// Sağlayıcı istek biçimi ayarlarının kısa özeti (yalnız `ok`'ta; ADR 0024 §1).
  /// Ör. `thinking=reasoning_effort;disableThinking=true;strict=false;format=json_object`.
  /// Yalnız izinli anahtarlar; anahtar, URL, istem ya da kullanıcı metni taşımaz.
  /// Eski sunucu göndermez (null).
  String? requestSettings;

  /// Returns a shallow copy of this [AssistantParseResponse]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AssistantParseResponse copyWith({
    _i7tc54l3.AssistantParseStatus? status,
    String? intentJson,
    String? parseRequestId,
    String? promptVersion,
    String? modelId,
    String? providerId,
    int? intentSchemaVersion,
    String? currentCatalogVersion,
    String? requestSettings,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantParseResponse',
      'status': status.toJson(),
      if (intentJson != null) 'intentJson': intentJson,
      if (parseRequestId != null) 'parseRequestId': parseRequestId,
      if (promptVersion != null) 'promptVersion': promptVersion,
      if (modelId != null) 'modelId': modelId,
      if (providerId != null) 'providerId': providerId,
      'intentSchemaVersion': intentSchemaVersion,
      if (currentCatalogVersion != null)
        'currentCatalogVersion': currentCatalogVersion,
      if (requestSettings != null) 'requestSettings': requestSettings,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantParseResponse',
      'status': status.toJson(),
      if (intentJson != null) 'intentJson': intentJson,
      if (parseRequestId != null) 'parseRequestId': parseRequestId,
      if (promptVersion != null) 'promptVersion': promptVersion,
      if (modelId != null) 'modelId': modelId,
      if (providerId != null) 'providerId': providerId,
      'intentSchemaVersion': intentSchemaVersion,
      if (currentCatalogVersion != null)
        'currentCatalogVersion': currentCatalogVersion,
      if (requestSettings != null) 'requestSettings': requestSettings,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantParseResponseImpl extends AssistantParseResponse {
  _AssistantParseResponseImpl({
    required _i7tc54l3.AssistantParseStatus status,
    String? intentJson,
    String? parseRequestId,
    String? promptVersion,
    String? modelId,
    String? providerId,
    required int intentSchemaVersion,
    String? currentCatalogVersion,
    String? requestSettings,
  }) : super._(
         status: status,
         intentJson: intentJson,
         parseRequestId: parseRequestId,
         promptVersion: promptVersion,
         modelId: modelId,
         providerId: providerId,
         intentSchemaVersion: intentSchemaVersion,
         currentCatalogVersion: currentCatalogVersion,
         requestSettings: requestSettings,
       );

  /// Returns a shallow copy of this [AssistantParseResponse]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AssistantParseResponse copyWith({
    _i7tc54l3.AssistantParseStatus? status,
    Object? intentJson = _Undefined,
    Object? parseRequestId = _Undefined,
    Object? promptVersion = _Undefined,
    Object? modelId = _Undefined,
    Object? providerId = _Undefined,
    int? intentSchemaVersion,
    Object? currentCatalogVersion = _Undefined,
    Object? requestSettings = _Undefined,
  }) {
    return AssistantParseResponse(
      status: status ?? this.status,
      intentJson: intentJson is String? ? intentJson : this.intentJson,
      parseRequestId: parseRequestId is String?
          ? parseRequestId
          : this.parseRequestId,
      promptVersion: promptVersion is String?
          ? promptVersion
          : this.promptVersion,
      modelId: modelId is String? ? modelId : this.modelId,
      providerId: providerId is String? ? providerId : this.providerId,
      intentSchemaVersion: intentSchemaVersion ?? this.intentSchemaVersion,
      currentCatalogVersion: currentCatalogVersion is String?
          ? currentCatalogVersion
          : this.currentCatalogVersion,
      requestSettings: requestSettings is String?
          ? requestSettings
          : this.requestSettings,
    );
  }
}
