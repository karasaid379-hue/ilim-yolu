// user.db şema göçü testleri. Şema değişince paket klasöründe:
//   dart run drift_dev make-migrations
//   dart run drift_dev schema generate drift_schemas/user_db \
//     test/drift/user_db/generated
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('kayıtlı şema sürümleri güncel sürümü içerir', () async {
    final database = UserDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    expect(GeneratedHelper.versions.last, database.schemaVersion);
  });

  test('sıfırdan oluşturulan şema kayıtlı v1 ile aynı', () async {
    final database = UserDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, 1);
  });

  test('v1 veritabanı güncel kodla açılır ve veri korunur', () async {
    final schema = await verifier.schemaAt(1);
    addTearDown(schema.close);
    schema.rawDatabase.execute(
      "INSERT INTO app_meta (\"key\", value) VALUES ('kukla', '1')",
    );
    final database = UserDatabase(schema.newConnection());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, database.schemaVersion);

    final rows = await database.select(database.appMeta).get();
    expect(rows.single.value, '1');
  });
}
