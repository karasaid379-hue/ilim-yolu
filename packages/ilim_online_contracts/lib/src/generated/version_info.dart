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

/// Sürüm ve bakım bilgisi (VersionEndpoint.get).
abstract class VersionInfo
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  VersionInfo._({
    required this.apiVersion,
    required this.minimumSupportedAppVersion,
    required this.latestAppVersion,
    required this.maintenance,
  });

  factory VersionInfo({
    required String apiVersion,
    required String minimumSupportedAppVersion,
    required String latestAppVersion,
    required bool maintenance,
  }) = _VersionInfoImpl;

  factory VersionInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return VersionInfo(
      apiVersion: jsonSerialization['apiVersion'] as String,
      minimumSupportedAppVersion:
          jsonSerialization['minimumSupportedAppVersion'] as String,
      latestAppVersion: jsonSerialization['latestAppVersion'] as String,
      maintenance: _iss.BoolJsonExtension.fromJson(
        jsonSerialization['maintenance'],
      ),
    );
  }

  String apiVersion;

  String minimumSupportedAppVersion;

  String latestAppVersion;

  bool maintenance;

  /// Returns a shallow copy of this [VersionInfo]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  VersionInfo copyWith({
    String? apiVersion,
    String? minimumSupportedAppVersion,
    String? latestAppVersion,
    bool? maintenance,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VersionInfo',
      'apiVersion': apiVersion,
      'minimumSupportedAppVersion': minimumSupportedAppVersion,
      'latestAppVersion': latestAppVersion,
      'maintenance': maintenance,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VersionInfo',
      'apiVersion': apiVersion,
      'minimumSupportedAppVersion': minimumSupportedAppVersion,
      'latestAppVersion': latestAppVersion,
      'maintenance': maintenance,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _VersionInfoImpl extends VersionInfo {
  _VersionInfoImpl({
    required String apiVersion,
    required String minimumSupportedAppVersion,
    required String latestAppVersion,
    required bool maintenance,
  }) : super._(
         apiVersion: apiVersion,
         minimumSupportedAppVersion: minimumSupportedAppVersion,
         latestAppVersion: latestAppVersion,
         maintenance: maintenance,
       );

  /// Returns a shallow copy of this [VersionInfo]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  VersionInfo copyWith({
    String? apiVersion,
    String? minimumSupportedAppVersion,
    String? latestAppVersion,
    bool? maintenance,
  }) {
    return VersionInfo(
      apiVersion: apiVersion ?? this.apiVersion,
      minimumSupportedAppVersion:
          minimumSupportedAppVersion ?? this.minimumSupportedAppVersion,
      latestAppVersion: latestAppVersion ?? this.latestAppVersion,
      maintenance: maintenance ?? this.maintenance,
    );
  }
}
