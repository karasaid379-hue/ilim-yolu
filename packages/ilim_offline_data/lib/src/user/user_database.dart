/// user.db erişimi.
library;

import 'package:drift/drift.dart';

part 'user_database.g.dart';

/// Zaman damgası sütunlarına yazılan değer (epoch'tan beri mikrosaniye).
int toDbTime(DateTime time) => time.microsecondsSinceEpoch;

/// Zaman damgası sütunundan okunan an (UTC).
DateTime fromDbTime(int value) =>
    DateTime.fromMicrosecondsSinceEpoch(value, isUtc: true);

/// Kullanıcı verisi veritabanı.
@DriftDatabase(include: {'user.drift'})
class UserDatabase extends _$UserDatabase {
  /// [executor] üzerinde bir veritabanı açar. Boş bir veritabanında şema
  /// oluşturulur.
  UserDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // drift göçleri işlemsiz çalıştırır ve sürümü en son yazar. Kurulum ve
    // sürüm tek işlemde yazılır; yoksa yarıda kalan ilk açılış, sonraki her
    // açılışta "index already exists" hatası verir.
    onCreate: (migrator) => transaction(() async {
      await migrator.createAll();
      await customStatement('PRAGMA user_version = $schemaVersion');
    }),
    // SQLite yabancı anahtarları her bağlantıda ayrıca açılır.
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
