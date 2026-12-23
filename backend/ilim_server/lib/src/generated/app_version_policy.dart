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
import 'dart:async' as _ida;

import 'package:serverpod/serverpod.dart' as _is;

/// Sürüm politikası: yalnız sunucuda yaşayan, tek satırlık tablo.
///
/// Tek etkin kayıt `singletonKey` üzerindeki benzersiz indeksle zorlanır;
/// anahtar her zaman 'active'tir. İlk satır göç SQL'ine elle eklenir
/// (migrations/*-b0-v1/migration.sql, idempotent). İstemciye GİTMEZ
/// (serverOnly); istemci yalnız VersionInfo görür.
abstract class AppVersionPolicy
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  AppVersionPolicy._({
    this.id,
    String? singletonKey,
    required this.minimumSupportedAppVersion,
    required this.latestAppVersion,
    bool? maintenance,
    DateTime? updatedAt,
  }) : singletonKey = singletonKey ?? 'active',
       maintenance = maintenance ?? false,
       updatedAt = updatedAt ?? DateTime.now();

  factory AppVersionPolicy({
    int? id,
    String? singletonKey,
    required String minimumSupportedAppVersion,
    required String latestAppVersion,
    bool? maintenance,
    DateTime? updatedAt,
  }) = _AppVersionPolicyImpl;

  factory AppVersionPolicy.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppVersionPolicy(
      id: jsonSerialization['id'] as int?,
      singletonKey: jsonSerialization['singletonKey'] as String?,
      minimumSupportedAppVersion:
          jsonSerialization['minimumSupportedAppVersion'] as String,
      latestAppVersion: jsonSerialization['latestAppVersion'] as String,
      maintenance: jsonSerialization['maintenance'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['maintenance']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = AppVersionPolicyTable();

  static const db = AppVersionPolicyRepository._();

  @override
  int? id;

  String singletonKey;

  String minimumSupportedAppVersion;

  String latestAppVersion;

  bool maintenance;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [AppVersionPolicy]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AppVersionPolicy copyWith({
    int? id,
    String? singletonKey,
    String? minimumSupportedAppVersion,
    String? latestAppVersion,
    bool? maintenance,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppVersionPolicy',
      if (id != null) 'id': id,
      'singletonKey': singletonKey,
      'minimumSupportedAppVersion': minimumSupportedAppVersion,
      'latestAppVersion': latestAppVersion,
      'maintenance': maintenance,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static AppVersionPolicyInclude include() {
    return AppVersionPolicyInclude._();
  }

  static AppVersionPolicyIncludeList includeList({
    _is.WhereExpressionBuilder<AppVersionPolicyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AppVersionPolicyTable>? orderBy,
    _is.OrderByListBuilder<AppVersionPolicyTable>? orderByList,
    AppVersionPolicyInclude? include,
  }) {
    return AppVersionPolicyIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AppVersionPolicy.t),
      orderByList: orderByList?.call(AppVersionPolicy.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AppVersionPolicyImpl extends AppVersionPolicy {
  _AppVersionPolicyImpl({
    int? id,
    String? singletonKey,
    required String minimumSupportedAppVersion,
    required String latestAppVersion,
    bool? maintenance,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         singletonKey: singletonKey,
         minimumSupportedAppVersion: minimumSupportedAppVersion,
         latestAppVersion: latestAppVersion,
         maintenance: maintenance,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [AppVersionPolicy]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AppVersionPolicy copyWith({
    Object? id = _Undefined,
    String? singletonKey,
    String? minimumSupportedAppVersion,
    String? latestAppVersion,
    bool? maintenance,
    DateTime? updatedAt,
  }) {
    return AppVersionPolicy(
      id: id is int? ? id : this.id,
      singletonKey: singletonKey ?? this.singletonKey,
      minimumSupportedAppVersion:
          minimumSupportedAppVersion ?? this.minimumSupportedAppVersion,
      latestAppVersion: latestAppVersion ?? this.latestAppVersion,
      maintenance: maintenance ?? this.maintenance,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AppVersionPolicyUpdateTable
    extends _is.UpdateTable<AppVersionPolicyTable> {
  AppVersionPolicyUpdateTable(super.table);

  _is.ColumnValue<String, String> singletonKey(String value) => _is.ColumnValue(
    table.singletonKey,
    value,
  );

  _is.ColumnValue<String, String> minimumSupportedAppVersion(String value) =>
      _is.ColumnValue(
        table.minimumSupportedAppVersion,
        value,
      );

  _is.ColumnValue<String, String> latestAppVersion(String value) =>
      _is.ColumnValue(
        table.latestAppVersion,
        value,
      );

  _is.ColumnValue<bool, bool> maintenance(bool value) => _is.ColumnValue(
    table.maintenance,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class AppVersionPolicyTable extends _is.Table<int?> {
  AppVersionPolicyTable({super.tableRelation})
    : super(tableName: 'app_version_policy') {
    updateTable = AppVersionPolicyUpdateTable(this);
    singletonKey = _is.ColumnString(
      'singletonKey',
      this,
      hasDefault: true,
    );
    minimumSupportedAppVersion = _is.ColumnString(
      'minimumSupportedAppVersion',
      this,
    );
    latestAppVersion = _is.ColumnString(
      'latestAppVersion',
      this,
    );
    maintenance = _is.ColumnBool(
      'maintenance',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final AppVersionPolicyUpdateTable updateTable;

  late final _is.ColumnString singletonKey;

  late final _is.ColumnString minimumSupportedAppVersion;

  late final _is.ColumnString latestAppVersion;

  late final _is.ColumnBool maintenance;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    singletonKey,
    minimumSupportedAppVersion,
    latestAppVersion,
    maintenance,
    updatedAt,
  ];
}

class AppVersionPolicyInclude extends _is.IncludeObject {
  AppVersionPolicyInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => AppVersionPolicy.t;
}

class AppVersionPolicyIncludeList extends _is.IncludeList {
  AppVersionPolicyIncludeList._({
    _is.WhereExpressionBuilder<AppVersionPolicyTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AppVersionPolicy.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => AppVersionPolicy.t;
}

class AppVersionPolicyRepository {
  const AppVersionPolicyRepository._();

  /// Returns a list of [AppVersionPolicy]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<AppVersionPolicy>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AppVersionPolicyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AppVersionPolicyTable>? orderBy,
    _is.OrderByListBuilder<AppVersionPolicyTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AppVersionPolicy>(
      where: where?.call(AppVersionPolicy.t),
      orderBy: orderBy?.call(AppVersionPolicy.t),
      orderByList: orderByList?.call(AppVersionPolicy.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [AppVersionPolicy]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `AppVersionPolicy.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<AppVersionPolicy>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AppVersionPolicyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AppVersionPolicyTable>? orderBy,
    _is.OrderByListBuilder<AppVersionPolicyTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<AppVersionPolicy>(
      where: where?.call(AppVersionPolicy.t),
      orderBy: orderBy?.call(AppVersionPolicy.t),
      orderByList: orderByList?.call(AppVersionPolicy.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [AppVersionPolicy] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<AppVersionPolicy?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AppVersionPolicyTable>? where,
    int? offset,
    _is.OrderByBuilder<AppVersionPolicyTable>? orderBy,
    _is.OrderByListBuilder<AppVersionPolicyTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AppVersionPolicy>(
      where: where?.call(AppVersionPolicy.t),
      orderBy: orderBy?.call(AppVersionPolicy.t),
      orderByList: orderByList?.call(AppVersionPolicy.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AppVersionPolicy] by its [id] or null if no such row exists.
  Future<AppVersionPolicy?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AppVersionPolicy>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AppVersionPolicy]s in the list and returns the inserted rows.
  ///
  /// The returned [AppVersionPolicy]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AppVersionPolicy>> insert(
    _is.DatabaseSession session,
    List<AppVersionPolicy> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AppVersionPolicy>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AppVersionPolicy] and returns the inserted row.
  ///
  /// The returned [AppVersionPolicy] will have its `id` field set.
  Future<AppVersionPolicy> insertRow(
    _is.DatabaseSession session,
    AppVersionPolicy row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AppVersionPolicy>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AppVersionPolicy]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [AppVersionPolicy]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AppVersionPolicy>> upsert(
    _is.DatabaseSession session,
    List<AppVersionPolicy> rows, {
    required _is.ColumnSelections<AppVersionPolicyTable> conflictColumns,
    _is.ColumnSelections<AppVersionPolicyTable>? updateColumns,
    _is.WhereExpressionBuilder<AppVersionPolicyTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AppVersionPolicy>(
      rows,
      conflictColumns: conflictColumns(AppVersionPolicy.t),
      updateColumns: updateColumns?.call(AppVersionPolicy.t),
      updateWhere: updateWhere?.call(AppVersionPolicy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AppVersionPolicy] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [AppVersionPolicy] will have its `id` field set.
  Future<AppVersionPolicy?> upsertRow(
    _is.DatabaseSession session,
    AppVersionPolicy row, {
    required _is.ColumnSelections<AppVersionPolicyTable> conflictColumns,
    _is.ColumnSelections<AppVersionPolicyTable>? updateColumns,
    _is.WhereExpressionBuilder<AppVersionPolicyTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AppVersionPolicy>(
      row,
      conflictColumns: conflictColumns(AppVersionPolicy.t),
      updateColumns: updateColumns?.call(AppVersionPolicy.t),
      updateWhere: updateWhere?.call(AppVersionPolicy.t),
      transaction: transaction,
    );
  }

  /// Updates all [AppVersionPolicy]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AppVersionPolicy>> update(
    _is.DatabaseSession session,
    List<AppVersionPolicy> rows, {
    _is.ColumnSelections<AppVersionPolicyTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AppVersionPolicy>(
      rows,
      columns: columns?.call(AppVersionPolicy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AppVersionPolicy]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AppVersionPolicy> updateRow(
    _is.DatabaseSession session,
    AppVersionPolicy row, {
    _is.ColumnSelections<AppVersionPolicyTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AppVersionPolicy>(
      row,
      columns: columns?.call(AppVersionPolicy.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AppVersionPolicy] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AppVersionPolicy?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AppVersionPolicyUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AppVersionPolicy>(
      id,
      columnValues: columnValues(AppVersionPolicy.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AppVersionPolicy]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AppVersionPolicy>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AppVersionPolicyUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<AppVersionPolicyTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AppVersionPolicyTable>? orderBy,
    _is.OrderByListBuilder<AppVersionPolicyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AppVersionPolicy>(
      columnValues: columnValues(AppVersionPolicy.t.updateTable),
      where: where(AppVersionPolicy.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AppVersionPolicy.t),
      orderByList: orderByList?.call(AppVersionPolicy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AppVersionPolicy]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AppVersionPolicy>> delete(
    _is.DatabaseSession session,
    List<AppVersionPolicy> rows, {
    _is.OrderByBuilder<AppVersionPolicyTable>? orderBy,
    _is.OrderByListBuilder<AppVersionPolicyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AppVersionPolicy>(
      rows,
      orderBy: orderBy?.call(AppVersionPolicy.t),
      orderByList: orderByList?.call(AppVersionPolicy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AppVersionPolicy].
  Future<AppVersionPolicy> deleteRow(
    _is.DatabaseSession session,
    AppVersionPolicy row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AppVersionPolicy>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AppVersionPolicy>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AppVersionPolicyTable> where,
    _is.OrderByBuilder<AppVersionPolicyTable>? orderBy,
    _is.OrderByListBuilder<AppVersionPolicyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AppVersionPolicy>(
      where: where(AppVersionPolicy.t),
      orderBy: orderBy?.call(AppVersionPolicy.t),
      orderByList: orderByList?.call(AppVersionPolicy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AppVersionPolicyTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AppVersionPolicy>(
      where: where?.call(AppVersionPolicy.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AppVersionPolicy] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AppVersionPolicyTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AppVersionPolicy>(
      where: where(AppVersionPolicy.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
