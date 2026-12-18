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
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;

import 'api_unavailable_exception.dart' as _i04whulh;
import 'app_version_policy.dart' as _iud8ywvj;
export 'api_unavailable_exception.dart';
export 'app_version_policy.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_i04whulh.ApiUnavailableException>,
          _is.getType<_iud8ywvj.AppVersionPolicy>,
          _is.getType<_i04whulh.ApiUnavailableException?>,
          _is.getType<_iud8ywvj.AppVersionPolicy?>,
        ],
        modules: const [
          _i7tc54l3.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'ApiUnavailableException',
          'AppVersionPolicy',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'app_version_policy',
      dartName: 'AppVersionPolicy',
      schema: 'public',
      module: 'ilim',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'singletonKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'active\'',
        ),
        _isp.ColumnDefinition(
          name: 'minimumSupportedAppVersion',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'latestAppVersion',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'maintenance',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'app_version_policy_singleton_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'singletonKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    ..._i7tc54l3.Protocol() is _is.DatabaseSerializationManager
        ? (_i7tc54l3.Protocol() as _is.DatabaseSerializationManager)
              .getOwnTableDefinitions()
        : [],
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i04whulh.ApiUnavailableException) {
      return _i04whulh.ApiUnavailableException.fromJson(data) as T;
    }
    if (t == _iud8ywvj.AppVersionPolicy) {
      return _iud8ywvj.AppVersionPolicy.fromJson(data) as T;
    }
    if (t == _is.getType<_i04whulh.ApiUnavailableException?>()) {
      return (data != null
              ? _i04whulh.ApiUnavailableException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iud8ywvj.AppVersionPolicy?>()) {
      return (data != null ? _iud8ywvj.AppVersionPolicy.fromJson(data) : null)
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i04whulh.ApiUnavailableException => 'ApiUnavailableException',
      _iud8ywvj.AppVersionPolicy => 'AppVersionPolicy',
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
      case _i04whulh.ApiUnavailableException():
        return 'ApiUnavailableException';
      case _iud8ywvj.AppVersionPolicy():
        return 'AppVersionPolicy';
    }
    className = _i7tc54l3.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'ilim_online_contracts.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ApiUnavailableException') {
      return deserialize<_i04whulh.ApiUnavailableException>(data['data']);
    }
    if (dataClassName == 'AppVersionPolicy') {
      return deserialize<_iud8ywvj.AppVersionPolicy>(data['data']);
    }
    if (dataClassName.startsWith('ilim_online_contracts.')) {
      return _i7tc54l3.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(22),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _i7tc54l3.Protocol().registerHostProtocol('ilim', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var protocol = _i7tc54l3.Protocol();
      var table = protocol is _is.DatabaseSerializationManager
          ? (protocol as _is.DatabaseSerializationManager).getTableForType(t)
          : null;
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _iud8ywvj.AppVersionPolicy:
        return _iud8ywvj.AppVersionPolicy.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
    try {
      return _isp.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
