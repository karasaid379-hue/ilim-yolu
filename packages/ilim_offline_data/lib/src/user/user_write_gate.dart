/// Kullanıcı verisi tam denetimden geçene kadar yazmaları bekleten kapı.
library;

import 'dart:async';

import 'package:drift/drift.dart';

import 'user_db_health.dart';

/// Kapalıyken [guard] ile sarılmış bağlantının yazmaları bekler, okumaları
/// sürer.
///
/// Bekleme Dart tarafındadır: yazma SQLite'a hiç gitmez, işlem hiç açılmaz.
/// Böylece ne dosya kilidi ne de veritabanı isolate'i tutulur, bekleme
/// `busy_timeout` ile sınırlı değildir. [fail] çağrılırsa bekleyen ve sonraki
/// bütün yazmalar o hatayı alır; hiçbiri dosyaya ulaşmaz.
final class UserWriteGate extends QueryInterceptor {
  static const Symbol _snapshotZone = #ilimUserSnapshot;

  /// Verisi okunan, yazmayan deyimler. `INSERT … RETURNING` de `runSelect`
  /// ile gelir ve yazmadır.
  static final RegExp _reads = RegExp(
    r'^\s*(SELECT|WITH|PRAGMA|EXPLAIN)\b',
    caseSensitive: false,
  );

  Completer<void>? _closed;
  bool _failed = false;

  /// Yazmalar bekliyor mu.
  bool get isClosed => _closed != null && !_closed!.isCompleted;

  /// [executor]'ı bu kapıyla sarar.
  QueryExecutor guard(QueryExecutor executor) =>
      // DatabaseConnection'ın akış deposu korunmalı.
      executor is DatabaseConnection
      ? executor.interceptWith(this)
      : executor.interceptWith(this);

  /// Bundan sonraki yazmaları bekletir.
  void shut() {
    if (_closed != null) return;
    // Bekleyen yazma yokken gelen hata sahipsiz sayılmasın.
    _closed = Completer<void>()..future.ignore();
  }

  /// Bekleyen yazmaları sırayla bırakır. [fail]'den sonra etkisizdir.
  void open() {
    if (isClosed) _closed!.complete();
  }

  /// Bekleyen ve sonraki bütün yazmaları [error] ile düşürür.
  void fail(Object error) {
    if (_failed) return;
    if (_closed == null || _closed!.isCompleted) {
      _closed = Completer<void>()..future.ignore();
    }
    _failed = true;
    _closed!.completeError(error);
  }

  Future<void> _pass() => _closed?.future ?? Future<void>.value();

  /// [action] içinde açılan işlemler yalnız okur, kapıda beklemez.
  static T reading<T>(T Function() action) =>
      runZoned(action, zoneValues: {_snapshotZone: true});

  // İşlem daha başlamadan bekler: içindeki ilk yazmada beklese bağlantıyı
  // tutar, bütün okumaları durdururdu.
  @override
  Future<bool> ensureOpen(
    QueryExecutor executor,
    QueryExecutorUser user,
  ) async {
    if (executor is TransactionExecutor &&
        Zone.current[_snapshotZone] != true) {
      await _pass();
    }
    return super.ensureOpen(executor, user);
  }

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) async {
    await _pass();
    return super.runBatched(executor, statements);
  }

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    await _pass();
    return super.runCustom(executor, statement, args);
  }

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    await _pass();
    return super.runInsert(executor, statement, args);
  }

  @override
  Future<int> runDelete(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    await _pass();
    return super.runDelete(executor, statement, args);
  }

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    await _pass();
    return super.runUpdate(executor, statement, args);
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (!_reads.hasMatch(statement)) await _pass();
    return super.runSelect(executor, statement, args);
  }

  @override
  Future<void> close(QueryExecutor inner) {
    // Bekleyen yazma, kapanan bağlantıda asılı kalmasın.
    if (isClosed) {
      fail(const UserDataException(UserDataProblem.unavailable));
    }
    return super.close(inner);
  }
}
