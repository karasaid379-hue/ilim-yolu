// Yarıda kalan ilk kurulum, sonraki açılışı engellememeli.
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'support.dart';

/// Göç sırasında, içinde [failOn] geçen ilk deyimde hata atar.
final class _Interrupt extends QueryInterceptor {
  _Interrupt(this.failOn);

  final String failOn;

  @override
  Future<bool> ensureOpen(QueryExecutor executor, QueryExecutorUser user) =>
      executor.ensureOpen(_InterceptedUser(user, this));

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (statement.contains(failOn)) throw StateError('yarıda kesildi');
    return executor.runCustom(statement, args);
  }
}

/// Göç deyimleri de araya girilen yürütücüden geçsin diye.
final class _InterceptedUser implements QueryExecutorUser {
  _InterceptedUser(this.user, this.interceptor);

  final QueryExecutorUser user;
  final QueryInterceptor interceptor;

  @override
  int get schemaVersion => user.schemaVersion;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) =>
      user.beforeOpen(executor.interceptWith(interceptor), details);
}

Future<void> _open(QueryExecutor executor) async {
  final database = UserDatabase(executor);
  try {
    await database.customSelect('SELECT 1').get();
  } finally {
    await database.close();
  }
}

void main() {
  for (final (name, failOn) in [
    ('tablo ve dizin kurulurken', 'outbox_pending'),
    // beforeOpen kurulumdan sonra, drift sürümü yazmadan önce çalışır.
    ('kurulum bitip sürüm yazılmadan', 'PRAGMA foreign_keys'),
  ]) {
    test('$name kesilen ilk kurulum sonraki açılışta tamamlanır', () async {
      final file = File.fromUri(tempDirectory().uri.resolve('user.db'));

      await expectLater(
        _open(NativeDatabase(file).interceptWith(_Interrupt(failOn))),
        throwsStateError,
      );

      final database = UserDatabase(NativeDatabase(file));
      addTearDown(database.close);
      final version = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), database.schemaVersion);
      final indexes = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            r"AND name LIKE 'outbox\_%' ESCAPE '\' ORDER BY name",
          )
          .get();
      expect(indexes.map((row) => row.read<String>('name')), [
        'outbox_pending',
        'outbox_profile',
      ]);
    });
  }
}
