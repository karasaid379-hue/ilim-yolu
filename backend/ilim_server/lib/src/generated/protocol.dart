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
import 'assistant_daily_usage.dart' as _iusxy8ri;
import 'assistant_feedback_daily.dart' as _i585xcgr;
import 'assistant_spend_watermark.dart' as _i6vwuycw;
export 'api_unavailable_exception.dart';
export 'app_version_policy.dart';
export 'assistant_daily_usage.dart';
export 'assistant_feedback_daily.dart';
export 'assistant_spend_watermark.dart';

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
          _is.getType<_iusxy8ri.AssistantDailyUsage>,
          _is.getType<_i585xcgr.AssistantFeedbackDaily>,
          _is.getType<_i6vwuycw.AssistantSpendWatermark>,
          _is.getType<_i04whulh.ApiUnavailableException?>,
          _is.getType<_iud8ywvj.AppVersionPolicy?>,
          _is.getType<_iusxy8ri.AssistantDailyUsage?>,
          _is.getType<_i585xcgr.AssistantFeedbackDaily?>,
          _is.getType<_i6vwuycw.AssistantSpendWatermark?>,
        ],
        modules: const [
          _i7tc54l3.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'ApiUnavailableException',
          'AppVersionPolicy',
          'AssistantDailyUsage',
          'AssistantFeedbackDaily',
          'AssistantSpendWatermark',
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
    _isp.TableDefinition(
      name: 'assistant_daily_usage',
      dartName: 'AssistantDailyUsage',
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
          name: 'day',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'providerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'modelId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'tier',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'requestCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'providerCalls',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'promptTokens',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'candidatesTokens',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'thoughtsTokens',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'reservedMicroUsd',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'chargedMicroUsd',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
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
          indexName: 'assistant_daily_usage_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'day',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'providerId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'modelId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'tier',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'assistant_feedback_daily',
      dartName: 'AssistantFeedbackDaily',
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
          name: 'day',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'providerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'modelId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'promptVersion',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'intentSchemaVersion',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'intentKind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'intentJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'reportCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'assistant_feedback_daily_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'day',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'providerId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'modelId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'promptVersion',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'intentSchemaVersion',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'intentJson',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'assistant_spend_watermark',
      dartName: 'AssistantSpendWatermark',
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
          name: 'day',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'providerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'modelId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'tier',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'leasedMicroUsd',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'leasedCalls',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'leasedTokens',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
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
          indexName: 'assistant_spend_watermark_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'day',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'providerId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'modelId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'tier',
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
    if (t == _iusxy8ri.AssistantDailyUsage) {
      return _iusxy8ri.AssistantDailyUsage.fromJson(data) as T;
    }
    if (t == _i585xcgr.AssistantFeedbackDaily) {
      return _i585xcgr.AssistantFeedbackDaily.fromJson(data) as T;
    }
    if (t == _i6vwuycw.AssistantSpendWatermark) {
      return _i6vwuycw.AssistantSpendWatermark.fromJson(data) as T;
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
    if (t == _is.getType<_iusxy8ri.AssistantDailyUsage?>()) {
      return (data != null
              ? _iusxy8ri.AssistantDailyUsage.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i585xcgr.AssistantFeedbackDaily?>()) {
      return (data != null
              ? _i585xcgr.AssistantFeedbackDaily.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i6vwuycw.AssistantSpendWatermark?>()) {
      return (data != null
              ? _i6vwuycw.AssistantSpendWatermark.fromJson(data)
              : null)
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
      _iusxy8ri.AssistantDailyUsage => 'AssistantDailyUsage',
      _i585xcgr.AssistantFeedbackDaily => 'AssistantFeedbackDaily',
      _i6vwuycw.AssistantSpendWatermark => 'AssistantSpendWatermark',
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
      case _iusxy8ri.AssistantDailyUsage():
        return 'AssistantDailyUsage';
      case _i585xcgr.AssistantFeedbackDaily():
        return 'AssistantFeedbackDaily';
      case _i6vwuycw.AssistantSpendWatermark():
        return 'AssistantSpendWatermark';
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
    if (dataClassName == 'AssistantDailyUsage') {
      return deserialize<_iusxy8ri.AssistantDailyUsage>(data['data']);
    }
    if (dataClassName == 'AssistantFeedbackDaily') {
      return deserialize<_i585xcgr.AssistantFeedbackDaily>(data['data']);
    }
    if (dataClassName == 'AssistantSpendWatermark') {
      return deserialize<_i6vwuycw.AssistantSpendWatermark>(data['data']);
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
      case _iusxy8ri.AssistantDailyUsage:
        return _iusxy8ri.AssistantDailyUsage.t;
      case _i585xcgr.AssistantFeedbackDaily:
        return _i585xcgr.AssistantFeedbackDaily.t;
      case _i6vwuycw.AssistantSpendWatermark:
        return _i6vwuycw.AssistantSpendWatermark.t;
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
