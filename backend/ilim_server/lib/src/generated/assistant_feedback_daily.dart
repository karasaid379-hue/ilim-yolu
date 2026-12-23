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

/// "Yanlış anladı" günlük toplamı (ADR 0024 §7).
///
/// Tekil bildirim tutulmaz; yalnız gün başına sayı. intentJson kanonik niyet
/// JSON'udur ve kapalı değer kümesinden oluşur (konu kimlikleri, sayı,
/// zorluk, mod); kullanıcı metni, profil ve kurulum bilgisi YOKTUR.
/// Saklama 12 ay (günlük temizlik). İstemciye GİTMEZ (serverOnly).
abstract class AssistantFeedbackDaily
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  AssistantFeedbackDaily._({
    this.id,
    required this.day,
    required this.providerId,
    required this.modelId,
    required this.promptVersion,
    required this.intentSchemaVersion,
    required this.intentKind,
    required this.intentJson,
    int? reportCount,
  }) : reportCount = reportCount ?? 0;

  factory AssistantFeedbackDaily({
    int? id,
    required DateTime day,
    required String providerId,
    required String modelId,
    required String promptVersion,
    required int intentSchemaVersion,
    required String intentKind,
    required String intentJson,
    int? reportCount,
  }) = _AssistantFeedbackDailyImpl;

  factory AssistantFeedbackDaily.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantFeedbackDaily(
      id: jsonSerialization['id'] as int?,
      day: _is.DateTimeJsonExtension.fromJson(jsonSerialization['day']),
      providerId: jsonSerialization['providerId'] as String,
      modelId: jsonSerialization['modelId'] as String,
      promptVersion: jsonSerialization['promptVersion'] as String,
      intentSchemaVersion: jsonSerialization['intentSchemaVersion'] as int,
      intentKind: jsonSerialization['intentKind'] as String,
      intentJson: jsonSerialization['intentJson'] as String,
      reportCount: jsonSerialization['reportCount'] as int?,
    );
  }

  static final t = AssistantFeedbackDailyTable();

  static const db = AssistantFeedbackDailyRepository._();

  @override
  int? id;

  /// UTC günü (00.00).
  DateTime day;

  String providerId;

  String modelId;

  String promptVersion;

  int intentSchemaVersion;

  /// Niyet türü (create_round, review_mistakes, unclear, refuse).
  String intentKind;

  String intentJson;

  int reportCount;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [AssistantFeedbackDaily]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AssistantFeedbackDaily copyWith({
    int? id,
    DateTime? day,
    String? providerId,
    String? modelId,
    String? promptVersion,
    int? intentSchemaVersion,
    String? intentKind,
    String? intentJson,
    int? reportCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantFeedbackDaily',
      if (id != null) 'id': id,
      'day': day.toJson(),
      'providerId': providerId,
      'modelId': modelId,
      'promptVersion': promptVersion,
      'intentSchemaVersion': intentSchemaVersion,
      'intentKind': intentKind,
      'intentJson': intentJson,
      'reportCount': reportCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static AssistantFeedbackDailyInclude include() {
    return AssistantFeedbackDailyInclude._();
  }

  static AssistantFeedbackDailyIncludeList includeList({
    _is.WhereExpressionBuilder<AssistantFeedbackDailyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantFeedbackDailyTable>? orderBy,
    _is.OrderByListBuilder<AssistantFeedbackDailyTable>? orderByList,
    AssistantFeedbackDailyInclude? include,
  }) {
    return AssistantFeedbackDailyIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantFeedbackDaily.t),
      orderByList: orderByList?.call(AssistantFeedbackDaily.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantFeedbackDailyImpl extends AssistantFeedbackDaily {
  _AssistantFeedbackDailyImpl({
    int? id,
    required DateTime day,
    required String providerId,
    required String modelId,
    required String promptVersion,
    required int intentSchemaVersion,
    required String intentKind,
    required String intentJson,
    int? reportCount,
  }) : super._(
         id: id,
         day: day,
         providerId: providerId,
         modelId: modelId,
         promptVersion: promptVersion,
         intentSchemaVersion: intentSchemaVersion,
         intentKind: intentKind,
         intentJson: intentJson,
         reportCount: reportCount,
       );

  /// Returns a shallow copy of this [AssistantFeedbackDaily]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AssistantFeedbackDaily copyWith({
    Object? id = _Undefined,
    DateTime? day,
    String? providerId,
    String? modelId,
    String? promptVersion,
    int? intentSchemaVersion,
    String? intentKind,
    String? intentJson,
    int? reportCount,
  }) {
    return AssistantFeedbackDaily(
      id: id is int? ? id : this.id,
      day: day ?? this.day,
      providerId: providerId ?? this.providerId,
      modelId: modelId ?? this.modelId,
      promptVersion: promptVersion ?? this.promptVersion,
      intentSchemaVersion: intentSchemaVersion ?? this.intentSchemaVersion,
      intentKind: intentKind ?? this.intentKind,
      intentJson: intentJson ?? this.intentJson,
      reportCount: reportCount ?? this.reportCount,
    );
  }
}

class AssistantFeedbackDailyUpdateTable
    extends _is.UpdateTable<AssistantFeedbackDailyTable> {
  AssistantFeedbackDailyUpdateTable(super.table);

  _is.ColumnValue<DateTime, DateTime> day(DateTime value) => _is.ColumnValue(
    table.day,
    value,
  );

  _is.ColumnValue<String, String> providerId(String value) => _is.ColumnValue(
    table.providerId,
    value,
  );

  _is.ColumnValue<String, String> modelId(String value) => _is.ColumnValue(
    table.modelId,
    value,
  );

  _is.ColumnValue<String, String> promptVersion(String value) =>
      _is.ColumnValue(
        table.promptVersion,
        value,
      );

  _is.ColumnValue<int, int> intentSchemaVersion(int value) => _is.ColumnValue(
    table.intentSchemaVersion,
    value,
  );

  _is.ColumnValue<String, String> intentKind(String value) => _is.ColumnValue(
    table.intentKind,
    value,
  );

  _is.ColumnValue<String, String> intentJson(String value) => _is.ColumnValue(
    table.intentJson,
    value,
  );

  _is.ColumnValue<int, int> reportCount(int value) => _is.ColumnValue(
    table.reportCount,
    value,
  );
}

class AssistantFeedbackDailyTable extends _is.Table<int?> {
  AssistantFeedbackDailyTable({super.tableRelation})
    : super(tableName: 'assistant_feedback_daily') {
    updateTable = AssistantFeedbackDailyUpdateTable(this);
    day = _is.ColumnDateTime(
      'day',
      this,
    );
    providerId = _is.ColumnString(
      'providerId',
      this,
    );
    modelId = _is.ColumnString(
      'modelId',
      this,
    );
    promptVersion = _is.ColumnString(
      'promptVersion',
      this,
    );
    intentSchemaVersion = _is.ColumnInt(
      'intentSchemaVersion',
      this,
    );
    intentKind = _is.ColumnString(
      'intentKind',
      this,
    );
    intentJson = _is.ColumnString(
      'intentJson',
      this,
    );
    reportCount = _is.ColumnInt(
      'reportCount',
      this,
      hasDefault: true,
    );
  }

  late final AssistantFeedbackDailyUpdateTable updateTable;

  /// UTC günü (00.00).
  late final _is.ColumnDateTime day;

  late final _is.ColumnString providerId;

  late final _is.ColumnString modelId;

  late final _is.ColumnString promptVersion;

  late final _is.ColumnInt intentSchemaVersion;

  /// Niyet türü (create_round, review_mistakes, unclear, refuse).
  late final _is.ColumnString intentKind;

  late final _is.ColumnString intentJson;

  late final _is.ColumnInt reportCount;

  @override
  List<_is.Column> get columns => [
    id,
    day,
    providerId,
    modelId,
    promptVersion,
    intentSchemaVersion,
    intentKind,
    intentJson,
    reportCount,
  ];
}

class AssistantFeedbackDailyInclude extends _is.IncludeObject {
  AssistantFeedbackDailyInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => AssistantFeedbackDaily.t;
}

class AssistantFeedbackDailyIncludeList extends _is.IncludeList {
  AssistantFeedbackDailyIncludeList._({
    _is.WhereExpressionBuilder<AssistantFeedbackDailyTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AssistantFeedbackDaily.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => AssistantFeedbackDaily.t;
}

class AssistantFeedbackDailyRepository {
  const AssistantFeedbackDailyRepository._();

  /// Returns a list of [AssistantFeedbackDaily]s matching the given query parameters.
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
  Future<List<AssistantFeedbackDaily>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantFeedbackDailyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantFeedbackDailyTable>? orderBy,
    _is.OrderByListBuilder<AssistantFeedbackDailyTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AssistantFeedbackDaily>(
      where: where?.call(AssistantFeedbackDaily.t),
      orderBy: orderBy?.call(AssistantFeedbackDaily.t),
      orderByList: orderByList?.call(AssistantFeedbackDaily.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [AssistantFeedbackDaily]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `AssistantFeedbackDaily.t`.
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
  _ida.Stream<List<AssistantFeedbackDaily>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantFeedbackDailyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantFeedbackDailyTable>? orderBy,
    _is.OrderByListBuilder<AssistantFeedbackDailyTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<AssistantFeedbackDaily>(
      where: where?.call(AssistantFeedbackDaily.t),
      orderBy: orderBy?.call(AssistantFeedbackDaily.t),
      orderByList: orderByList?.call(AssistantFeedbackDaily.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [AssistantFeedbackDaily] matching the given query parameters.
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
  Future<AssistantFeedbackDaily?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantFeedbackDailyTable>? where,
    int? offset,
    _is.OrderByBuilder<AssistantFeedbackDailyTable>? orderBy,
    _is.OrderByListBuilder<AssistantFeedbackDailyTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AssistantFeedbackDaily>(
      where: where?.call(AssistantFeedbackDaily.t),
      orderBy: orderBy?.call(AssistantFeedbackDaily.t),
      orderByList: orderByList?.call(AssistantFeedbackDaily.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AssistantFeedbackDaily] by its [id] or null if no such row exists.
  Future<AssistantFeedbackDaily?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AssistantFeedbackDaily>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AssistantFeedbackDaily]s in the list and returns the inserted rows.
  ///
  /// The returned [AssistantFeedbackDaily]s will have their `id` fields set.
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
  Future<List<AssistantFeedbackDaily>> insert(
    _is.DatabaseSession session,
    List<AssistantFeedbackDaily> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AssistantFeedbackDaily>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AssistantFeedbackDaily] and returns the inserted row.
  ///
  /// The returned [AssistantFeedbackDaily] will have its `id` field set.
  Future<AssistantFeedbackDaily> insertRow(
    _is.DatabaseSession session,
    AssistantFeedbackDaily row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AssistantFeedbackDaily>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AssistantFeedbackDaily]s in the list and returns the resulting rows.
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
  /// The returned [AssistantFeedbackDaily]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantFeedbackDaily>> upsert(
    _is.DatabaseSession session,
    List<AssistantFeedbackDaily> rows, {
    required _is.ColumnSelections<AssistantFeedbackDailyTable> conflictColumns,
    _is.ColumnSelections<AssistantFeedbackDailyTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantFeedbackDailyTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AssistantFeedbackDaily>(
      rows,
      conflictColumns: conflictColumns(AssistantFeedbackDaily.t),
      updateColumns: updateColumns?.call(AssistantFeedbackDaily.t),
      updateWhere: updateWhere?.call(AssistantFeedbackDaily.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AssistantFeedbackDaily] and returns the resulting row.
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
  /// The returned [AssistantFeedbackDaily] will have its `id` field set.
  Future<AssistantFeedbackDaily?> upsertRow(
    _is.DatabaseSession session,
    AssistantFeedbackDaily row, {
    required _is.ColumnSelections<AssistantFeedbackDailyTable> conflictColumns,
    _is.ColumnSelections<AssistantFeedbackDailyTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantFeedbackDailyTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AssistantFeedbackDaily>(
      row,
      conflictColumns: conflictColumns(AssistantFeedbackDaily.t),
      updateColumns: updateColumns?.call(AssistantFeedbackDaily.t),
      updateWhere: updateWhere?.call(AssistantFeedbackDaily.t),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantFeedbackDaily]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantFeedbackDaily>> update(
    _is.DatabaseSession session,
    List<AssistantFeedbackDaily> rows, {
    _is.ColumnSelections<AssistantFeedbackDailyTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AssistantFeedbackDaily>(
      rows,
      columns: columns?.call(AssistantFeedbackDaily.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AssistantFeedbackDaily]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AssistantFeedbackDaily> updateRow(
    _is.DatabaseSession session,
    AssistantFeedbackDaily row, {
    _is.ColumnSelections<AssistantFeedbackDailyTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AssistantFeedbackDaily>(
      row,
      columns: columns?.call(AssistantFeedbackDaily.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AssistantFeedbackDaily] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AssistantFeedbackDaily?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AssistantFeedbackDailyUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AssistantFeedbackDaily>(
      id,
      columnValues: columnValues(AssistantFeedbackDaily.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantFeedbackDaily]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantFeedbackDaily>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AssistantFeedbackDailyUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<AssistantFeedbackDailyTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantFeedbackDailyTable>? orderBy,
    _is.OrderByListBuilder<AssistantFeedbackDailyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AssistantFeedbackDaily>(
      columnValues: columnValues(AssistantFeedbackDaily.t.updateTable),
      where: where(AssistantFeedbackDaily.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantFeedbackDaily.t),
      orderByList: orderByList?.call(AssistantFeedbackDaily.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AssistantFeedbackDaily]s in the list and returns the deleted rows.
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
  Future<List<AssistantFeedbackDaily>> delete(
    _is.DatabaseSession session,
    List<AssistantFeedbackDaily> rows, {
    _is.OrderByBuilder<AssistantFeedbackDailyTable>? orderBy,
    _is.OrderByListBuilder<AssistantFeedbackDailyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AssistantFeedbackDaily>(
      rows,
      orderBy: orderBy?.call(AssistantFeedbackDaily.t),
      orderByList: orderByList?.call(AssistantFeedbackDaily.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AssistantFeedbackDaily].
  Future<AssistantFeedbackDaily> deleteRow(
    _is.DatabaseSession session,
    AssistantFeedbackDaily row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AssistantFeedbackDaily>(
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
  Future<List<AssistantFeedbackDaily>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantFeedbackDailyTable> where,
    _is.OrderByBuilder<AssistantFeedbackDailyTable>? orderBy,
    _is.OrderByListBuilder<AssistantFeedbackDailyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AssistantFeedbackDaily>(
      where: where(AssistantFeedbackDaily.t),
      orderBy: orderBy?.call(AssistantFeedbackDaily.t),
      orderByList: orderByList?.call(AssistantFeedbackDaily.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantFeedbackDailyTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AssistantFeedbackDaily>(
      where: where?.call(AssistantFeedbackDaily.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AssistantFeedbackDaily] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantFeedbackDailyTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AssistantFeedbackDaily>(
      where: where(AssistantFeedbackDaily.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
