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
import 'package:serverpod/serverpod.dart' as _is;

/// İstemciye dönen genel hata. Ayrıntı (tablo adı, SQL, değer, yığın izi)
/// taşımaz; `code` sabit ve genel bir makine kodudur ("service_unavailable").
/// Gerçek neden yalnız sunucu logunda, veri içermeyen kısa bir kodla tutulur.
abstract class ApiUnavailableException
    implements
        _is.SerializableException,
        _is.SerializableModel,
        _is.ProtocolSerialization {
  ApiUnavailableException._({required this.code});

  factory ApiUnavailableException({required String code}) =
      _ApiUnavailableExceptionImpl;

  factory ApiUnavailableException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ApiUnavailableException(code: jsonSerialization['code'] as String);
  }

  String code;

  /// Returns a shallow copy of this [ApiUnavailableException]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ApiUnavailableException copyWith({String? code});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ApiUnavailableException',
      'code': code,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ApiUnavailableException',
      'code': code,
    };
  }

  @override
  String toString() {
    return 'ApiUnavailableException(code: $code)';
  }
}

class _ApiUnavailableExceptionImpl extends ApiUnavailableException {
  _ApiUnavailableExceptionImpl({required String code}) : super._(code: code);

  /// Returns a shallow copy of this [ApiUnavailableException]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ApiUnavailableException copyWith({String? code}) {
    return ApiUnavailableException(code: code ?? this.code);
  }
}
