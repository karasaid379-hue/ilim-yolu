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

/// Akıllı Rehber harcama filigranı (ADR 0024 §6 "Kalıcı yazma").
///
/// Satır: UTC günü × sağlayıcı × model × katman. Sağlayıcı çağrısından ÖNCE
/// yazılır; değer yalnız yükselir. Çökmeden sonra bugünün harcaması en az bu
/// değerden başlar (tutucu). Kişisel veri, kullanıcı metni, installId ve IP
/// YOKTUR. Tutar mikro-USD tamsayıdır (yukarı yuvarlanır). İstemciye GİTMEZ.
abstract class AssistantSpendWatermark
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  AssistantSpendWatermark._({
    this.id,
    required this.day,
    required this.providerId,
    required this.modelId,
    required this.tier,
    int? leasedMicroUsd,
    int? leasedCalls,
    int? leasedTokens,
    DateTime? updatedAt,
  }) : leasedMicroUsd = leasedMicroUsd ?? 0,
       leasedCalls = leasedCalls ?? 0,
       leasedTokens = leasedTokens ?? 0,
       updatedAt = updatedAt ?? DateTime.now();

  factory AssistantSpendWatermark({
    int? id,
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    int? leasedMicroUsd,
    int? leasedCalls,
    int? leasedTokens,
    DateTime? updatedAt,
  }) = _AssistantSpendWatermarkImpl;

  factory AssistantSpendWatermark.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantSpendWatermark(
      id: jsonSerialization['id'] as int?,
      day: _is.DateTimeJsonExtension.fromJson(jsonSerialization['day']),
      providerId: jsonSerialization['providerId'] as String,
      modelId: jsonSerialization['modelId'] as String,
      tier: jsonSerialization['tier'] as String,
      leasedMicroUsd: jsonSerialization['leasedMicroUsd'] as int?,
      leasedCalls: jsonSerialization['leasedCalls'] as int?,
      leasedTokens: jsonSerialization['leasedTokens'] as int?,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = AssistantSpendWatermarkTable();

  static const db = AssistantSpendWatermarkRepository._();

  @override
  int? id;

  /// UTC günü (00.00).
  DateTime day;

  String providerId;

  String modelId;

  /// Sağlayıcı katmanı: free ya da paid.
  String tier;

  /// Bütçeden düşülebilecek en çok tutar.
  int leasedMicroUsd;

  /// En çok sağlayıcı çağrısı.
  int leasedCalls;

  /// En çok giriş + çıkış token.
  int leasedTokens;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [AssistantSpendWatermark]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AssistantSpendWatermark copyWith({
    int? id,
    DateTime? day,
    String? providerId,
    String? modelId,
    String? tier,
    int? leasedMicroUsd,
    int? leasedCalls,
    int? leasedTokens,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantSpendWatermark',
      if (id != null) 'id': id,
      'day': day.toJson(),
      'providerId': providerId,
      'modelId': modelId,
      'tier': tier,
      'leasedMicroUsd': leasedMicroUsd,
      'leasedCalls': leasedCalls,
      'leasedTokens': leasedTokens,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static AssistantSpendWatermarkInclude include() {
    return AssistantSpendWatermarkInclude._();
  }

  static AssistantSpendWatermarkIncludeList includeList({
    _is.WhereExpressionBuilder<AssistantSpendWatermarkTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantSpendWatermarkTable>? orderBy,
    _is.OrderByListBuilder<AssistantSpendWatermarkTable>? orderByList,
    AssistantSpendWatermarkInclude? include,
  }) {
    return AssistantSpendWatermarkIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantSpendWatermark.t),
      orderByList: orderByList?.call(AssistantSpendWatermark.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantSpendWatermarkImpl extends AssistantSpendWatermark {
  _AssistantSpendWatermarkImpl({
    int? id,
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    int? leasedMicroUsd,
    int? leasedCalls,
    int? leasedTokens,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         day: day,
         providerId: providerId,
         modelId: modelId,
         tier: tier,
         leasedMicroUsd: leasedMicroUsd,
         leasedCalls: leasedCalls,
         leasedTokens: leasedTokens,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [AssistantSpendWatermark]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AssistantSpendWatermark copyWith({
    Object? id = _Undefined,
    DateTime? day,
    String? providerId,
    String? modelId,
    String? tier,
    int? leasedMicroUsd,
    int? leasedCalls,
    int? leasedTokens,
    DateTime? updatedAt,
  }) {
    return AssistantSpendWatermark(
      id: id is int? ? id : this.id,
      day: day ?? this.day,
      providerId: providerId ?? this.providerId,
      modelId: modelId ?? this.modelId,
      tier: tier ?? this.tier,
      leasedMicroUsd: leasedMicroUsd ?? this.leasedMicroUsd,
      leasedCalls: leasedCalls ?? this.leasedCalls,
      leasedTokens: leasedTokens ?? this.leasedTokens,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AssistantSpendWatermarkUpdateTable
    extends _is.UpdateTable<AssistantSpendWatermarkTable> {
  AssistantSpendWatermarkUpdateTable(super.table);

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

  _is.ColumnValue<String, String> tier(String value) => _is.ColumnValue(
    table.tier,
    value,
  );

  _is.ColumnValue<int, int> leasedMicroUsd(int value) => _is.ColumnValue(
    table.leasedMicroUsd,
    value,
  );

  _is.ColumnValue<int, int> leasedCalls(int value) => _is.ColumnValue(
    table.leasedCalls,
    value,
  );

  _is.ColumnValue<int, int> leasedTokens(int value) => _is.ColumnValue(
    table.leasedTokens,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class AssistantSpendWatermarkTable extends _is.Table<int?> {
  AssistantSpendWatermarkTable({super.tableRelation})
    : super(tableName: 'assistant_spend_watermark') {
    updateTable = AssistantSpendWatermarkUpdateTable(this);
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
    tier = _is.ColumnString(
      'tier',
      this,
    );
    leasedMicroUsd = _is.ColumnInt(
      'leasedMicroUsd',
      this,
      hasDefault: true,
    );
    leasedCalls = _is.ColumnInt(
      'leasedCalls',
      this,
      hasDefault: true,
    );
    leasedTokens = _is.ColumnInt(
      'leasedTokens',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final AssistantSpendWatermarkUpdateTable updateTable;

  /// UTC günü (00.00).
  late final _is.ColumnDateTime day;

  late final _is.ColumnString providerId;

  late final _is.ColumnString modelId;

  /// Sağlayıcı katmanı: free ya da paid.
  late final _is.ColumnString tier;

  /// Bütçeden düşülebilecek en çok tutar.
  late final _is.ColumnInt leasedMicroUsd;

  /// En çok sağlayıcı çağrısı.
  late final _is.ColumnInt leasedCalls;

  /// En çok giriş + çıkış token.
  late final _is.ColumnInt leasedTokens;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    day,
    providerId,
    modelId,
    tier,
    leasedMicroUsd,
    leasedCalls,
    leasedTokens,
    updatedAt,
  ];
}

class AssistantSpendWatermarkInclude extends _is.IncludeObject {
  AssistantSpendWatermarkInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => AssistantSpendWatermark.t;
}

class AssistantSpendWatermarkIncludeList extends _is.IncludeList {
  AssistantSpendWatermarkIncludeList._({
    _is.WhereExpressionBuilder<AssistantSpendWatermarkTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AssistantSpendWatermark.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => AssistantSpendWatermark.t;
}

class AssistantSpendWatermarkRepository {
  const AssistantSpendWatermarkRepository._();

  /// Returns a list of [AssistantSpendWatermark]s matching the given query parameters.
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
  Future<List<AssistantSpendWatermark>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantSpendWatermarkTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantSpendWatermarkTable>? orderBy,
    _is.OrderByListBuilder<AssistantSpendWatermarkTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AssistantSpendWatermark>(
      where: where?.call(AssistantSpendWatermark.t),
      orderBy: orderBy?.call(AssistantSpendWatermark.t),
      orderByList: orderByList?.call(AssistantSpendWatermark.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [AssistantSpendWatermark]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `AssistantSpendWatermark.t`.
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
  _ida.Stream<List<AssistantSpendWatermark>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantSpendWatermarkTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantSpendWatermarkTable>? orderBy,
    _is.OrderByListBuilder<AssistantSpendWatermarkTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<AssistantSpendWatermark>(
      where: where?.call(AssistantSpendWatermark.t),
      orderBy: orderBy?.call(AssistantSpendWatermark.t),
      orderByList: orderByList?.call(AssistantSpendWatermark.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [AssistantSpendWatermark] matching the given query parameters.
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
  Future<AssistantSpendWatermark?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantSpendWatermarkTable>? where,
    int? offset,
    _is.OrderByBuilder<AssistantSpendWatermarkTable>? orderBy,
    _is.OrderByListBuilder<AssistantSpendWatermarkTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AssistantSpendWatermark>(
      where: where?.call(AssistantSpendWatermark.t),
      orderBy: orderBy?.call(AssistantSpendWatermark.t),
      orderByList: orderByList?.call(AssistantSpendWatermark.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AssistantSpendWatermark] by its [id] or null if no such row exists.
  Future<AssistantSpendWatermark?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AssistantSpendWatermark>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AssistantSpendWatermark]s in the list and returns the inserted rows.
  ///
  /// The returned [AssistantSpendWatermark]s will have their `id` fields set.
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
  Future<List<AssistantSpendWatermark>> insert(
    _is.DatabaseSession session,
    List<AssistantSpendWatermark> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AssistantSpendWatermark>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AssistantSpendWatermark] and returns the inserted row.
  ///
  /// The returned [AssistantSpendWatermark] will have its `id` field set.
  Future<AssistantSpendWatermark> insertRow(
    _is.DatabaseSession session,
    AssistantSpendWatermark row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AssistantSpendWatermark>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AssistantSpendWatermark]s in the list and returns the resulting rows.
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
  /// The returned [AssistantSpendWatermark]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantSpendWatermark>> upsert(
    _is.DatabaseSession session,
    List<AssistantSpendWatermark> rows, {
    required _is.ColumnSelections<AssistantSpendWatermarkTable> conflictColumns,
    _is.ColumnSelections<AssistantSpendWatermarkTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantSpendWatermarkTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AssistantSpendWatermark>(
      rows,
      conflictColumns: conflictColumns(AssistantSpendWatermark.t),
      updateColumns: updateColumns?.call(AssistantSpendWatermark.t),
      updateWhere: updateWhere?.call(AssistantSpendWatermark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AssistantSpendWatermark] and returns the resulting row.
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
  /// The returned [AssistantSpendWatermark] will have its `id` field set.
  Future<AssistantSpendWatermark?> upsertRow(
    _is.DatabaseSession session,
    AssistantSpendWatermark row, {
    required _is.ColumnSelections<AssistantSpendWatermarkTable> conflictColumns,
    _is.ColumnSelections<AssistantSpendWatermarkTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantSpendWatermarkTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AssistantSpendWatermark>(
      row,
      conflictColumns: conflictColumns(AssistantSpendWatermark.t),
      updateColumns: updateColumns?.call(AssistantSpendWatermark.t),
      updateWhere: updateWhere?.call(AssistantSpendWatermark.t),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantSpendWatermark]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantSpendWatermark>> update(
    _is.DatabaseSession session,
    List<AssistantSpendWatermark> rows, {
    _is.ColumnSelections<AssistantSpendWatermarkTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AssistantSpendWatermark>(
      rows,
      columns: columns?.call(AssistantSpendWatermark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AssistantSpendWatermark]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AssistantSpendWatermark> updateRow(
    _is.DatabaseSession session,
    AssistantSpendWatermark row, {
    _is.ColumnSelections<AssistantSpendWatermarkTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AssistantSpendWatermark>(
      row,
      columns: columns?.call(AssistantSpendWatermark.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AssistantSpendWatermark] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AssistantSpendWatermark?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AssistantSpendWatermarkUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AssistantSpendWatermark>(
      id,
      columnValues: columnValues(AssistantSpendWatermark.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantSpendWatermark]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantSpendWatermark>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AssistantSpendWatermarkUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<AssistantSpendWatermarkTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantSpendWatermarkTable>? orderBy,
    _is.OrderByListBuilder<AssistantSpendWatermarkTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AssistantSpendWatermark>(
      columnValues: columnValues(AssistantSpendWatermark.t.updateTable),
      where: where(AssistantSpendWatermark.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantSpendWatermark.t),
      orderByList: orderByList?.call(AssistantSpendWatermark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AssistantSpendWatermark]s in the list and returns the deleted rows.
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
  Future<List<AssistantSpendWatermark>> delete(
    _is.DatabaseSession session,
    List<AssistantSpendWatermark> rows, {
    _is.OrderByBuilder<AssistantSpendWatermarkTable>? orderBy,
    _is.OrderByListBuilder<AssistantSpendWatermarkTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AssistantSpendWatermark>(
      rows,
      orderBy: orderBy?.call(AssistantSpendWatermark.t),
      orderByList: orderByList?.call(AssistantSpendWatermark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AssistantSpendWatermark].
  Future<AssistantSpendWatermark> deleteRow(
    _is.DatabaseSession session,
    AssistantSpendWatermark row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AssistantSpendWatermark>(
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
  Future<List<AssistantSpendWatermark>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantSpendWatermarkTable> where,
    _is.OrderByBuilder<AssistantSpendWatermarkTable>? orderBy,
    _is.OrderByListBuilder<AssistantSpendWatermarkTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AssistantSpendWatermark>(
      where: where(AssistantSpendWatermark.t),
      orderBy: orderBy?.call(AssistantSpendWatermark.t),
      orderByList: orderByList?.call(AssistantSpendWatermark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantSpendWatermarkTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AssistantSpendWatermark>(
      where: where?.call(AssistantSpendWatermark.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AssistantSpendWatermark] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantSpendWatermarkTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AssistantSpendWatermark>(
      where: where(AssistantSpendWatermark.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
