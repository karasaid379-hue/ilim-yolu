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

/// "Yanlış anladı" bildirimi (ADR 0024 §7). Kullanıcı DENEYİMİ geri bildirimidir.
/// Kullanıcı metni, profil ve kurulum bilgisi YOKTUR. Sunucuda yalnız kişisel veri
/// içermeyen günlük toplam olarak 12 ay saklanır.
abstract class MisunderstandingReport
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  MisunderstandingReport._({
    required this.parseRequestId,
    required this.intentJson,
    required this.promptVersion,
    required this.intentSchemaVersion,
    required this.modelId,
    required this.appVersion,
    required this.reportedAt,
  });

  factory MisunderstandingReport({
    required String parseRequestId,
    required String intentJson,
    required String promptVersion,
    required int intentSchemaVersion,
    required String modelId,
    required String appVersion,
    required DateTime reportedAt,
  }) = _MisunderstandingReportImpl;

  factory MisunderstandingReport.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return MisunderstandingReport(
      parseRequestId: jsonSerialization['parseRequestId'] as String,
      intentJson: jsonSerialization['intentJson'] as String,
      promptVersion: jsonSerialization['promptVersion'] as String,
      intentSchemaVersion: jsonSerialization['intentSchemaVersion'] as int,
      modelId: jsonSerialization['modelId'] as String,
      appVersion: jsonSerialization['appVersion'] as String,
      reportedAt: _iss.DateTimeJsonExtension.fromJson(
        jsonSerialization['reportedAt'],
      ),
    );
  }

  /// Sunucunun `ok` yanıtındaki tek kullanımlık kimlik (15 dk).
  String parseRequestId;

  /// Modelin döndürdüğü, sunucu çıktı kapısından geçmiş niyet JSON'u (şema v3;
  /// kartın birleşik sonucu değil).
  String intentJson;

  String promptVersion;

  int intentSchemaVersion;

  String modelId;

  String appVersion;

  /// Yalnız gün (UTC gece yarısı); saat bilgisi taşımaz.
  DateTime reportedAt;

  /// Returns a shallow copy of this [MisunderstandingReport]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  MisunderstandingReport copyWith({
    String? parseRequestId,
    String? intentJson,
    String? promptVersion,
    int? intentSchemaVersion,
    String? modelId,
    String? appVersion,
    DateTime? reportedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MisunderstandingReport',
      'parseRequestId': parseRequestId,
      'intentJson': intentJson,
      'promptVersion': promptVersion,
      'intentSchemaVersion': intentSchemaVersion,
      'modelId': modelId,
      'appVersion': appVersion,
      'reportedAt': reportedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MisunderstandingReport',
      'parseRequestId': parseRequestId,
      'intentJson': intentJson,
      'promptVersion': promptVersion,
      'intentSchemaVersion': intentSchemaVersion,
      'modelId': modelId,
      'appVersion': appVersion,
      'reportedAt': reportedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _MisunderstandingReportImpl extends MisunderstandingReport {
  _MisunderstandingReportImpl({
    required String parseRequestId,
    required String intentJson,
    required String promptVersion,
    required int intentSchemaVersion,
    required String modelId,
    required String appVersion,
    required DateTime reportedAt,
  }) : super._(
         parseRequestId: parseRequestId,
         intentJson: intentJson,
         promptVersion: promptVersion,
         intentSchemaVersion: intentSchemaVersion,
         modelId: modelId,
         appVersion: appVersion,
         reportedAt: reportedAt,
       );

  /// Returns a shallow copy of this [MisunderstandingReport]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  MisunderstandingReport copyWith({
    String? parseRequestId,
    String? intentJson,
    String? promptVersion,
    int? intentSchemaVersion,
    String? modelId,
    String? appVersion,
    DateTime? reportedAt,
  }) {
    return MisunderstandingReport(
      parseRequestId: parseRequestId ?? this.parseRequestId,
      intentJson: intentJson ?? this.intentJson,
      promptVersion: promptVersion ?? this.promptVersion,
      intentSchemaVersion: intentSchemaVersion ?? this.intentSchemaVersion,
      modelId: modelId ?? this.modelId,
      appVersion: appVersion ?? this.appVersion,
      reportedAt: reportedAt ?? this.reportedAt,
    );
  }
}
