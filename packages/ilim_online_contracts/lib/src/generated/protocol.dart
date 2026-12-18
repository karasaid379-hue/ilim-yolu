/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:ilim_online_contracts/ilim_online_contracts.dart' as _i7tc54l3;
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

import 'answer_dto.dart' as _ixd8akm5;
import 'difficulty_dto.dart' as _irrw2aal;
import 'quiz_mode_dto.dart' as _ia6x8owj;
import 'round_source_dto.dart' as _ias26f3a;
import 'round_upload_dto.dart' as _izzg3caz;
import 'version_info.dart' as _i8xgvui2;
export 'answer_dto.dart';
export 'difficulty_dto.dart';
export 'quiz_mode_dto.dart';
export 'round_source_dto.dart';
export 'round_upload_dto.dart';
export 'version_info.dart';

class Protocol extends _iss.SerializationManager
    implements _iss.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  final Set<_iss.SerializationManager> _hostProtocols = {};

  @override
  _iss.ProtocolDeserialization get deserializationMetadata =>
      _iss.ProtocolDeserialization.cached(
        this,
        types: const [
          _iss.getType<_ixd8akm5.AnswerDto>,
          _iss.getType<_irrw2aal.DifficultyDto>,
          _iss.getType<_ia6x8owj.QuizModeDto>,
          _iss.getType<_ias26f3a.RoundSourceDto>,
          _iss.getType<_izzg3caz.RoundUploadDto>,
          _iss.getType<_i8xgvui2.VersionInfo>,
          _iss.getType<_ixd8akm5.AnswerDto?>,
          _iss.getType<_irrw2aal.DifficultyDto?>,
          _iss.getType<_ia6x8owj.QuizModeDto?>,
          _iss.getType<_ias26f3a.RoundSourceDto?>,
          _iss.getType<_izzg3caz.RoundUploadDto?>,
          _iss.getType<_i8xgvui2.VersionInfo?>,
          _iss.getType<List<String>>,
          _iss.getType<List<String>?>,
          _iss.getType<List<_i7tc54l3.AnswerDto>>,
        ],
        modules: const [],
        classNames: const [
          'AnswerDto',
          'DifficultyDto',
          'QuizModeDto',
          'RoundSourceDto',
          'RoundUploadDto',
          'VersionInfo',
        ],
      );

  void registerHostProtocol(
    String projectName,
    _iss.SerializationManager protocol,
  ) {
    _hostProtocols.add(protocol);
  }

  static String? getClassNameFromObjectJson(dynamic data) =>
      _iss.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(dynamic data, [Type? t]) {
    t ??= T;
    final rawDataClassName = _iss.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _iss.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ixd8akm5.AnswerDto) {
      return _ixd8akm5.AnswerDto.fromJson(data) as T;
    }
    if (t == _irrw2aal.DifficultyDto) {
      return _irrw2aal.DifficultyDto.fromJson(data) as T;
    }
    if (t == _ia6x8owj.QuizModeDto) {
      return _ia6x8owj.QuizModeDto.fromJson(data) as T;
    }
    if (t == _ias26f3a.RoundSourceDto) {
      return _ias26f3a.RoundSourceDto.fromJson(data) as T;
    }
    if (t == _izzg3caz.RoundUploadDto) {
      return _izzg3caz.RoundUploadDto.fromJson(data) as T;
    }
    if (t == _i8xgvui2.VersionInfo) {
      return _i8xgvui2.VersionInfo.fromJson(data) as T;
    }
    if (t == _iss.getType<_ixd8akm5.AnswerDto?>()) {
      return (data != null ? _ixd8akm5.AnswerDto.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_irrw2aal.DifficultyDto?>()) {
      return (data != null ? _irrw2aal.DifficultyDto.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_ia6x8owj.QuizModeDto?>()) {
      return (data != null ? _ia6x8owj.QuizModeDto.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_ias26f3a.RoundSourceDto?>()) {
      return (data != null ? _ias26f3a.RoundSourceDto.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_izzg3caz.RoundUploadDto?>()) {
      return (data != null ? _izzg3caz.RoundUploadDto.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_i8xgvui2.VersionInfo?>()) {
      return (data != null ? _i8xgvui2.VersionInfo.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _iss.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i7tc54l3.AnswerDto>) {
      return (data as List)
              .map((e) => deserialize<_i7tc54l3.AnswerDto>(e))
              .toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ixd8akm5.AnswerDto => 'AnswerDto',
      _irrw2aal.DifficultyDto => 'DifficultyDto',
      _ia6x8owj.QuizModeDto => 'QuizModeDto',
      _ias26f3a.RoundSourceDto => 'RoundSourceDto',
      _izzg3caz.RoundUploadDto => 'RoundUploadDto',
      _i8xgvui2.VersionInfo => 'VersionInfo',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('ilim.', '');
    }

    switch (data) {
      case _ixd8akm5.AnswerDto():
        return 'AnswerDto';
      case _irrw2aal.DifficultyDto():
        return 'DifficultyDto';
      case _ia6x8owj.QuizModeDto():
        return 'QuizModeDto';
      case _ias26f3a.RoundSourceDto():
        return 'RoundSourceDto';
      case _izzg3caz.RoundUploadDto():
        return 'RoundUploadDto';
      case _i8xgvui2.VersionInfo():
        return 'VersionInfo';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AnswerDto') {
      return deserialize<_ixd8akm5.AnswerDto>(data['data']);
    }
    if (dataClassName == 'DifficultyDto') {
      return deserialize<_irrw2aal.DifficultyDto>(data['data']);
    }
    if (dataClassName == 'QuizModeDto') {
      return deserialize<_ia6x8owj.QuizModeDto>(data['data']);
    }
    if (dataClassName == 'RoundSourceDto') {
      return deserialize<_ias26f3a.RoundSourceDto>(data['data']);
    }
    if (dataClassName == 'RoundUploadDto') {
      return deserialize<_izzg3caz.RoundUploadDto>(data['data']);
    }
    if (dataClassName == 'VersionInfo') {
      return deserialize<_i8xgvui2.VersionInfo>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  Object? dynamicFieldToJson(Object? object, {bool forProtocol = false}) {
    if ((object is List || object is Set || object is Map) ||
        getClassNameForObject(object) != null) {
      return super.dynamicFieldToJson(object, forProtocol: forProtocol);
    }
    for (final protocol in _hostProtocols) {
      final className = protocol.getClassNameForObject(object);
      if (className == null) continue;
      final host = protocol.getModuleName();
      final wrapped = {
        'className': className.contains('.') ? className : '$host.$className',
        'data': object,
      };
      return forProtocol
          ? _iss.SerializationManager.toEncodableForProtocol(wrapped)
          : _iss.SerializationManager.toEncodable(wrapped);
    }
    return super.dynamicFieldToJson(object, forProtocol: forProtocol);
  }

  @override
  dynamic deserializeDynamicFieldValue(Object? value) {
    if (value == null) return null;
    if (value is! Map<String, dynamic> || value['className'] is! String) {
      throw FormatException(
        'Dynamic fields are encoded as a Map with className and data, but got '
        '${value.runtimeType} instead.',
      );
    }
    final className = value['className'] as String;
    for (final protocol in _hostProtocols) {
      final host = protocol.getModuleName();
      final hostPrefix = '$host.';
      if (className.startsWith(hostPrefix)) {
        final strippedClassName = className.substring(hostPrefix.length);
        if (strippedClassName.contains('.')) {
          throw FormatException(
            'Dynamic field className must not use multiple prefixes: $className',
          );
        }
        final hostData = Map<String, dynamic>.from(value);
        hostData['className'] = strippedClassName;
        return protocol.deserializeByClassName(hostData);
      }
    }
    if (className.contains('.')) {
      for (final protocol in _hostProtocols) {
        try {
          return protocol.deserializeByClassName(value);
        } on _iss.DeserializationClassNameNotFoundException catch (_) {}
      }
    }
    return deserializeByClassName(value);
  }

  @override
  String getModuleName() => 'ilim';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
