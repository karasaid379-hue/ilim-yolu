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

/// Akıllı Rehber günlük kullanım ve harcama toplamı (ADR 0024 §6).
///
/// Satır: UTC günü × sağlayıcı × model × katman × durum. Kişisel veri,
/// kullanıcı metni, installId ve IP YOKTUR. Tutarlar mikro-USD tamsayıdır
/// (yukarı yuvarlanır, tutucu). İstemciye GİTMEZ (serverOnly).
abstract class AssistantDailyUsage
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  AssistantDailyUsage._({
    this.id,
    required this.day,
    required this.providerId,
    required this.modelId,
    required this.tier,
    required this.status,
    int? requestCount,
    int? providerCalls,
    int? promptTokens,
    int? candidatesTokens,
    int? thoughtsTokens,
    int? reservedMicroUsd,
    int? chargedMicroUsd,
    DateTime? updatedAt,
  }) : requestCount = requestCount ?? 0,
       providerCalls = providerCalls ?? 0,
       promptTokens = promptTokens ?? 0,
       candidatesTokens = candidatesTokens ?? 0,
       thoughtsTokens = thoughtsTokens ?? 0,
       reservedMicroUsd = reservedMicroUsd ?? 0,
       chargedMicroUsd = chargedMicroUsd ?? 0,
       updatedAt = updatedAt ?? DateTime.now();

  factory AssistantDailyUsage({
    int? id,
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    required String status,
    int? requestCount,
    int? providerCalls,
    int? promptTokens,
    int? candidatesTokens,
    int? thoughtsTokens,
    int? reservedMicroUsd,
    int? chargedMicroUsd,
    DateTime? updatedAt,
  }) = _AssistantDailyUsageImpl;

  factory AssistantDailyUsage.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantDailyUsage(
      id: jsonSerialization['id'] as int?,
      day: _is.DateTimeJsonExtension.fromJson(jsonSerialization['day']),
      providerId: jsonSerialization['providerId'] as String,
      modelId: jsonSerialization['modelId'] as String,
      tier: jsonSerialization['tier'] as String,
      status: jsonSerialization['status'] as String,
      requestCount: jsonSerialization['requestCount'] as int?,
      providerCalls: jsonSerialization['providerCalls'] as int?,
      promptTokens: jsonSerialization['promptTokens'] as int?,
      candidatesTokens: jsonSerialization['candidatesTokens'] as int?,
      thoughtsTokens: jsonSerialization['thoughtsTokens'] as int?,
      reservedMicroUsd: jsonSerialization['reservedMicroUsd'] as int?,
      chargedMicroUsd: jsonSerialization['chargedMicroUsd'] as int?,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = AssistantDailyUsageTable();

  static const db = AssistantDailyUsageRepository._();

  @override
  int? id;

  /// UTC günü (00.00).
  DateTime day;

  String providerId;

  String modelId;

  /// Sağlayıcı katmanı: free, paid ya da none (sahte sağlayıcı).
  String tier;

  /// İsteğin sonuç durumu (AssistantParseStatus adı). Bellekte toplanır,
  /// en çok 60 sn'de bir ve kapanışta toplu yazılır.
  String status;

  int requestCount;

  /// Sağlayıcıya yapılan çağrı sayısı (yeniden deneme dahil).
  int providerCalls;

  int promptTokens;

  int candidatesTokens;

  int thoughtsTokens;

  /// Yapılan rezervasyonların toplamı.
  int reservedMicroUsd;

  /// Bütçeden düşülen tutar: gerçek maliyet ya da yanıtsız çağrıda tam
  /// rezervasyon. Ücretsiz katmanda varsayımsal maliyettir.
  int chargedMicroUsd;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [AssistantDailyUsage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AssistantDailyUsage copyWith({
    int? id,
    DateTime? day,
    String? providerId,
    String? modelId,
    String? tier,
    String? status,
    int? requestCount,
    int? providerCalls,
    int? promptTokens,
    int? candidatesTokens,
    int? thoughtsTokens,
    int? reservedMicroUsd,
    int? chargedMicroUsd,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantDailyUsage',
      if (id != null) 'id': id,
      'day': day.toJson(),
      'providerId': providerId,
      'modelId': modelId,
      'tier': tier,
      'status': status,
      'requestCount': requestCount,
      'providerCalls': providerCalls,
      'promptTokens': promptTokens,
      'candidatesTokens': candidatesTokens,
      'thoughtsTokens': thoughtsTokens,
      'reservedMicroUsd': reservedMicroUsd,
      'chargedMicroUsd': chargedMicroUsd,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static AssistantDailyUsageInclude include() {
    return AssistantDailyUsageInclude._();
  }

  static AssistantDailyUsageIncludeList includeList({
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    AssistantDailyUsageInclude? include,
  }) {
    return AssistantDailyUsageIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantDailyUsageImpl extends AssistantDailyUsage {
  _AssistantDailyUsageImpl({
    int? id,
    required DateTime day,
    required String providerId,
    required String modelId,
    required String tier,
    required String status,
    int? requestCount,
    int? providerCalls,
    int? promptTokens,
    int? candidatesTokens,
    int? thoughtsTokens,
    int? reservedMicroUsd,
    int? chargedMicroUsd,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         day: day,
         providerId: providerId,
         modelId: modelId,
         tier: tier,
         status: status,
         requestCount: requestCount,
         providerCalls: providerCalls,
         promptTokens: promptTokens,
         candidatesTokens: candidatesTokens,
         thoughtsTokens: thoughtsTokens,
         reservedMicroUsd: reservedMicroUsd,
         chargedMicroUsd: chargedMicroUsd,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [AssistantDailyUsage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AssistantDailyUsage copyWith({
    Object? id = _Undefined,
    DateTime? day,
    String? providerId,
    String? modelId,
    String? tier,
    String? status,
    int? requestCount,
    int? providerCalls,
    int? promptTokens,
    int? candidatesTokens,
    int? thoughtsTokens,
    int? reservedMicroUsd,
    int? chargedMicroUsd,
    DateTime? updatedAt,
  }) {
    return AssistantDailyUsage(
      id: id is int? ? id : this.id,
      day: day ?? this.day,
      providerId: providerId ?? this.providerId,
      modelId: modelId ?? this.modelId,
      tier: tier ?? this.tier,
      status: status ?? this.status,
      requestCount: requestCount ?? this.requestCount,
      providerCalls: providerCalls ?? this.providerCalls,
      promptTokens: promptTokens ?? this.promptTokens,
      candidatesTokens: candidatesTokens ?? this.candidatesTokens,
      thoughtsTokens: thoughtsTokens ?? this.thoughtsTokens,
      reservedMicroUsd: reservedMicroUsd ?? this.reservedMicroUsd,
      chargedMicroUsd: chargedMicroUsd ?? this.chargedMicroUsd,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AssistantDailyUsageUpdateTable
    extends _is.UpdateTable<AssistantDailyUsageTable> {
  AssistantDailyUsageUpdateTable(super.table);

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

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<int, int> requestCount(int value) => _is.ColumnValue(
    table.requestCount,
    value,
  );

  _is.ColumnValue<int, int> providerCalls(int value) => _is.ColumnValue(
    table.providerCalls,
    value,
  );

  _is.ColumnValue<int, int> promptTokens(int value) => _is.ColumnValue(
    table.promptTokens,
    value,
  );

  _is.ColumnValue<int, int> candidatesTokens(int value) => _is.ColumnValue(
    table.candidatesTokens,
    value,
  );

  _is.ColumnValue<int, int> thoughtsTokens(int value) => _is.ColumnValue(
    table.thoughtsTokens,
    value,
  );

  _is.ColumnValue<int, int> reservedMicroUsd(int value) => _is.ColumnValue(
    table.reservedMicroUsd,
    value,
  );

  _is.ColumnValue<int, int> chargedMicroUsd(int value) => _is.ColumnValue(
    table.chargedMicroUsd,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class AssistantDailyUsageTable extends _is.Table<int?> {
  AssistantDailyUsageTable({super.tableRelation})
    : super(tableName: 'assistant_daily_usage') {
    updateTable = AssistantDailyUsageUpdateTable(this);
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
    status = _is.ColumnString(
      'status',
      this,
    );
    requestCount = _is.ColumnInt(
      'requestCount',
      this,
      hasDefault: true,
    );
    providerCalls = _is.ColumnInt(
      'providerCalls',
      this,
      hasDefault: true,
    );
    promptTokens = _is.ColumnInt(
      'promptTokens',
      this,
      hasDefault: true,
    );
    candidatesTokens = _is.ColumnInt(
      'candidatesTokens',
      this,
      hasDefault: true,
    );
    thoughtsTokens = _is.ColumnInt(
      'thoughtsTokens',
      this,
      hasDefault: true,
    );
    reservedMicroUsd = _is.ColumnInt(
      'reservedMicroUsd',
      this,
      hasDefault: true,
    );
    chargedMicroUsd = _is.ColumnInt(
      'chargedMicroUsd',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final AssistantDailyUsageUpdateTable updateTable;

  /// UTC günü (00.00).
  late final _is.ColumnDateTime day;

  late final _is.ColumnString providerId;

  late final _is.ColumnString modelId;

  /// Sağlayıcı katmanı: free, paid ya da none (sahte sağlayıcı).
  late final _is.ColumnString tier;

  /// İsteğin sonuç durumu (AssistantParseStatus adı). Bellekte toplanır,
  /// en çok 60 sn'de bir ve kapanışta toplu yazılır.
  late final _is.ColumnString status;

  late final _is.ColumnInt requestCount;

  /// Sağlayıcıya yapılan çağrı sayısı (yeniden deneme dahil).
  late final _is.ColumnInt providerCalls;

  late final _is.ColumnInt promptTokens;

  late final _is.ColumnInt candidatesTokens;

  late final _is.ColumnInt thoughtsTokens;

  /// Yapılan rezervasyonların toplamı.
  late final _is.ColumnInt reservedMicroUsd;

  /// Bütçeden düşülen tutar: gerçek maliyet ya da yanıtsız çağrıda tam
  /// rezervasyon. Ücretsiz katmanda varsayımsal maliyettir.
  late final _is.ColumnInt chargedMicroUsd;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    day,
    providerId,
    modelId,
    tier,
    status,
    requestCount,
    providerCalls,
    promptTokens,
    candidatesTokens,
    thoughtsTokens,
    reservedMicroUsd,
    chargedMicroUsd,
    updatedAt,
  ];
}

class AssistantDailyUsageInclude extends _is.IncludeObject {
  AssistantDailyUsageInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => AssistantDailyUsage.t;
}

class AssistantDailyUsageIncludeList extends _is.IncludeList {
  AssistantDailyUsageIncludeList._({
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AssistantDailyUsage.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => AssistantDailyUsage.t;
}

class AssistantDailyUsageRepository {
  const AssistantDailyUsageRepository._();

  /// Returns a list of [AssistantDailyUsage]s matching the given query parameters.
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
  Future<List<AssistantDailyUsage>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AssistantDailyUsage>(
      where: where?.call(AssistantDailyUsage.t),
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [AssistantDailyUsage]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `AssistantDailyUsage.t`.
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
  _ida.Stream<List<AssistantDailyUsage>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<AssistantDailyUsage>(
      where: where?.call(AssistantDailyUsage.t),
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [AssistantDailyUsage] matching the given query parameters.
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
  Future<AssistantDailyUsage?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    int? offset,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AssistantDailyUsage>(
      where: where?.call(AssistantDailyUsage.t),
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AssistantDailyUsage] by its [id] or null if no such row exists.
  Future<AssistantDailyUsage?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AssistantDailyUsage>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AssistantDailyUsage]s in the list and returns the inserted rows.
  ///
  /// The returned [AssistantDailyUsage]s will have their `id` fields set.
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
  Future<List<AssistantDailyUsage>> insert(
    _is.DatabaseSession session,
    List<AssistantDailyUsage> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AssistantDailyUsage>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AssistantDailyUsage] and returns the inserted row.
  ///
  /// The returned [AssistantDailyUsage] will have its `id` field set.
  Future<AssistantDailyUsage> insertRow(
    _is.DatabaseSession session,
    AssistantDailyUsage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AssistantDailyUsage>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AssistantDailyUsage]s in the list and returns the resulting rows.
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
  /// The returned [AssistantDailyUsage]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantDailyUsage>> upsert(
    _is.DatabaseSession session,
    List<AssistantDailyUsage> rows, {
    required _is.ColumnSelections<AssistantDailyUsageTable> conflictColumns,
    _is.ColumnSelections<AssistantDailyUsageTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AssistantDailyUsage>(
      rows,
      conflictColumns: conflictColumns(AssistantDailyUsage.t),
      updateColumns: updateColumns?.call(AssistantDailyUsage.t),
      updateWhere: updateWhere?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AssistantDailyUsage] and returns the resulting row.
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
  /// The returned [AssistantDailyUsage] will have its `id` field set.
  Future<AssistantDailyUsage?> upsertRow(
    _is.DatabaseSession session,
    AssistantDailyUsage row, {
    required _is.ColumnSelections<AssistantDailyUsageTable> conflictColumns,
    _is.ColumnSelections<AssistantDailyUsageTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AssistantDailyUsage>(
      row,
      conflictColumns: conflictColumns(AssistantDailyUsage.t),
      updateColumns: updateColumns?.call(AssistantDailyUsage.t),
      updateWhere: updateWhere?.call(AssistantDailyUsage.t),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantDailyUsage]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantDailyUsage>> update(
    _is.DatabaseSession session,
    List<AssistantDailyUsage> rows, {
    _is.ColumnSelections<AssistantDailyUsageTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AssistantDailyUsage>(
      rows,
      columns: columns?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AssistantDailyUsage]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AssistantDailyUsage> updateRow(
    _is.DatabaseSession session,
    AssistantDailyUsage row, {
    _is.ColumnSelections<AssistantDailyUsageTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AssistantDailyUsage>(
      row,
      columns: columns?.call(AssistantDailyUsage.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AssistantDailyUsage] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AssistantDailyUsage?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AssistantDailyUsageUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AssistantDailyUsage>(
      id,
      columnValues: columnValues(AssistantDailyUsage.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantDailyUsage]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantDailyUsage>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AssistantDailyUsageUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<AssistantDailyUsageTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AssistantDailyUsage>(
      columnValues: columnValues(AssistantDailyUsage.t.updateTable),
      where: where(AssistantDailyUsage.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AssistantDailyUsage]s in the list and returns the deleted rows.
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
  Future<List<AssistantDailyUsage>> delete(
    _is.DatabaseSession session,
    List<AssistantDailyUsage> rows, {
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AssistantDailyUsage>(
      rows,
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AssistantDailyUsage].
  Future<AssistantDailyUsage> deleteRow(
    _is.DatabaseSession session,
    AssistantDailyUsage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AssistantDailyUsage>(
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
  Future<List<AssistantDailyUsage>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantDailyUsageTable> where,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AssistantDailyUsage>(
      where: where(AssistantDailyUsage.t),
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AssistantDailyUsage>(
      where: where?.call(AssistantDailyUsage.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AssistantDailyUsage] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantDailyUsageTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AssistantDailyUsage>(
      where: where(AssistantDailyUsage.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
