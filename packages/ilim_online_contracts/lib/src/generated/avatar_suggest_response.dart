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

/// `avatar.suggest` yanıtı (B6; plan §8.1). Kullanıcı metnini taşımaz. Sunucu yalnız
/// doğrulanmış yapay zekâ taslaklarını döndürür; eksik önerileri istemci yerel
/// adaylarla tamamlar (§5.4) ve cihazda kalan alanları kendisi birleştirir.
abstract class AvatarSuggestResponse
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AvatarSuggestResponse._({
    required this.status,
    this.drafts,
    this.currentCatalogVersion,
    this.promptVersion,
    this.modelId,
    this.providerId,
  });

  factory AvatarSuggestResponse({
    required _i7tc54l3.AvatarApiStatus status,
    List<String>? drafts,
    int? currentCatalogVersion,
    String? promptVersion,
    String? modelId,
    String? providerId,
  }) = _AvatarSuggestResponseImpl;

  factory AvatarSuggestResponse.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AvatarSuggestResponse(
      status: _i7tc54l3.AvatarApiStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      drafts: jsonSerialization['drafts'] == null
          ? null
          : _i7tc54l3.Protocol().deserialize<List<String>>(
              jsonSerialization['drafts'],
            ),
      currentCatalogVersion: jsonSerialization['currentCatalogVersion'] as int?,
      promptVersion: jsonSerialization['promptVersion'] as String?,
      modelId: jsonSerialization['modelId'] as String?,
      providerId: jsonSerialization['providerId'] as String?,
    );
  }

  _i7tc54l3.AvatarApiStatus status;

  /// Yalnız `ok`'ta: 1-3 adet kanonik `AvatarDraft` JSON metni
  /// (`AvatarCodec.encodeDraft`). İstemci yeniden doğrular.
  List<String>? drafts;

  /// `catalogUnsupported`'ta sunucunun güncel katalog sürümü.
  int? currentCatalogVersion;

  /// Ölçüm için (yalnız `ok`'ta).
  String? promptVersion;

  String? modelId;

  String? providerId;

  /// Returns a shallow copy of this [AvatarSuggestResponse]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AvatarSuggestResponse copyWith({
    _i7tc54l3.AvatarApiStatus? status,
    List<String>? drafts = const _iss.$UndefinedList<String>(),
    int? currentCatalogVersion,
    String? promptVersion,
    String? modelId,
    String? providerId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AvatarSuggestResponse',
      'status': status.toJson(),
      if (drafts != null) 'drafts': drafts?.toJson(),
      if (currentCatalogVersion != null)
        'currentCatalogVersion': currentCatalogVersion,
      if (promptVersion != null) 'promptVersion': promptVersion,
      if (modelId != null) 'modelId': modelId,
      if (providerId != null) 'providerId': providerId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AvatarSuggestResponse',
      'status': status.toJson(),
      if (drafts != null) 'drafts': drafts?.toJson(),
      if (currentCatalogVersion != null)
        'currentCatalogVersion': currentCatalogVersion,
      if (promptVersion != null) 'promptVersion': promptVersion,
      if (modelId != null) 'modelId': modelId,
      if (providerId != null) 'providerId': providerId,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AvatarSuggestResponseImpl extends AvatarSuggestResponse {
  _AvatarSuggestResponseImpl({
    required _i7tc54l3.AvatarApiStatus status,
    List<String>? drafts,
    int? currentCatalogVersion,
    String? promptVersion,
    String? modelId,
    String? providerId,
  }) : super._(
         status: status,
         drafts: drafts,
         currentCatalogVersion: currentCatalogVersion,
         promptVersion: promptVersion,
         modelId: modelId,
         providerId: providerId,
       );

  /// Returns a shallow copy of this [AvatarSuggestResponse]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AvatarSuggestResponse copyWith({
    _i7tc54l3.AvatarApiStatus? status,
    List<String>? drafts = const _iss.$UndefinedList<String>(),
    Object? currentCatalogVersion = _Undefined,
    Object? promptVersion = _Undefined,
    Object? modelId = _Undefined,
    Object? providerId = _Undefined,
  }) {
    return AvatarSuggestResponse(
      status: status ?? this.status,
      drafts: drafts is _iss.UndefinedSentinel
          ? this.drafts?.map((e0) => e0).toList()
          : drafts,
      currentCatalogVersion: currentCatalogVersion is int?
          ? currentCatalogVersion
          : this.currentCatalogVersion,
      promptVersion: promptVersion is String?
          ? promptVersion
          : this.promptVersion,
      modelId: modelId is String? ? modelId : this.modelId,
      providerId: providerId is String? ? providerId : this.providerId,
    );
  }
}
