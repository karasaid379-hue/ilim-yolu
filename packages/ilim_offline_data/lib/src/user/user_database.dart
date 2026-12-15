/// user.db erişimi.
library;

import 'package:drift/drift.dart';

import 'user_database.steps.dart';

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
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // drift göçleri işlemsiz çalıştırır ve sürümü en son yazar. Kurulum ve
    // sürüm tek işlemde yazılır; yoksa yarıda kalan ilk açılış, sonraki her
    // açılışta "index already exists" hatası verir.
    onCreate: (migrator) => transaction(() async {
      await migrator.createAll();
      await customStatement('PRAGMA user_version = $schemaVersion');
    }),
    // Göçler ve sürüm de tek işlemde: yarıda kalan göç geri alınır, sonraki
    // açılışta baştan çalışır. Veri kaybı yok: yalnızca sütun eklenir.
    onUpgrade: (migrator, from, to) => transaction(() async {
      await _steps(migrator, from, to);
      await customStatement('PRAGMA user_version = $to');
    }),
    // SQLite yabancı anahtarları ve güvenli silme her bağlantıda ayrıca
    // açılır. secure_delete: silinen satırların baytları sıfırlanır (profil
    // adı dosyada kalmasın).
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA secure_delete = ON');
    },
  );

  /// Sürüm adımları (`dart run drift_dev make-migrations` şemalarıyla).
  static final OnUpgrade _steps = stepByStep(
    // v2: profil başına görünüm tercihleri (varsayılanlarla).
    from1To2: (m, schema) async {
      await m.addColumn(schema.profiles, schema.profiles.camAppearance);
      await m.addColumn(schema.profiles, schema.profiles.textSize);
      await m.addColumn(schema.profiles, schema.profiles.reduceMotion);
      await m.addColumn(schema.profiles, schema.profiles.reduceTransparency);
    },
    // v3: yazı boyutu sürekli çarpan olur. Eski adlar eşlenir, ardından eski
    // sütun kaldırılır. Tablo yeniden kurulmaz (DROP COLUMN, SQLite 3.35+):
    // profile bağlı satırlar ON DELETE CASCADE'e takılmaz.
    from2To3: (m, schema) async {
      await m.addColumn(schema.profiles, schema.profiles.textScale);
      await m.database.customStatement(
        'UPDATE profiles SET text_scale = CASE text_size '
        "WHEN 'large' THEN 1.3 WHEN 'larger' THEN 1.6 "
        "WHEN 'largest' THEN 2.0 ELSE 1.0 END",
      );
      await m.database.customStatement(
        'ALTER TABLE profiles DROP COLUMN text_size',
      );
    },
  );
}
