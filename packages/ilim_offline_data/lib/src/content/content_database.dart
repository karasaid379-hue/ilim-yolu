/// content.db erişimi.
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:sqlite3/sqlite3.dart';

part 'content_database.g.dart';

/// `pack_meta` tablosunun anahtarları.
abstract final class PackMetaKeys {
  /// Geliştirme paketi mi (`true` / `false`).
  static const String dev = 'dev';

  /// Paket sürümü.
  static const String packVersion = 'pack_version';

  /// Soru sayısı.
  static const String questionCount = 'question_count';

  /// Şema sürümü.
  static const String schemaVersion = 'schema_version';

  /// Deneme paketi mi; yalnız deneme paketinde `true` olarak yazılır.
  static const String trial = 'trial';
}

/// [level] için `questions.levels` bit maskesindeki bit.
int levelBit(AgeLevel level) => 1 << level.index;

/// Dosyanın şema sürümü uygulamanınkiyle uyuşmuyor.
final class ContentSchemaMismatch implements Exception {
  /// [found] sürümü okunan bir dosya için oluşturur.
  const ContentSchemaMismatch(this.found);

  /// Dosyadaki `user_version`.
  final int found;

  @override
  String toString() =>
      'ContentSchemaMismatch: bulunan $found, beklenen $contentSchemaVersion';
}

/// Soru paketi veritabanı.
@DriftDatabase(include: {'content.drift'})
class ContentDatabase extends _$ContentDatabase {
  /// [executor] üzerinde bir veritabanı açar. Boş bir veritabanında şema
  /// oluşturulur.
  ContentDatabase(super.executor);

  /// Kurulu paketi salt okunur açar.
  ///
  /// Şema sürümü farklıysa [ContentSchemaMismatch], dosya yoksa veya
  /// veritabanı değilse [SqliteException] atar. Dosya değiştirilmez.
  factory ContentDatabase.openReadOnly(File file) {
    final database = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      final version = database.userVersion;
      if (version != contentSchemaVersion) {
        throw ContentSchemaMismatch(version);
      }
    } on Object {
      database.close();
      rethrow;
    }
    return ContentDatabase(
      NativeDatabase.opened(database, enableMigrations: false),
    );
  }

  @override
  int get schemaVersion => contentSchemaVersion;

  // Paket yerinde güncellenmez; yeni şema yeni dosya demektir.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async => throw ContentSchemaMismatch(from),
  );
}
