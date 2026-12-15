// user.db şema göçü testleri. Şema değişince paket klasöründe:
//   dart run drift_dev make-migrations
//   dart run drift_dev schema generate drift_schemas/user_db \
//     test/drift/user_db/generated
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:ilim_core/ilim_core.dart';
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

  test('sıfırdan oluşturulan şema kayıtlı güncel sürümle aynı', () async {
    final database = UserDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, database.schemaVersion);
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

  test('v1 → güncel: profil ve ayar korunur; görünüm varsayılanla '
      'eklenir', () async {
    final schema = await verifier.schemaAt(1);
    addTearDown(schema.close);
    schema.rawDatabase
      ..execute(
        'INSERT INTO profiles (id, name, age, level, theme_mode, avatar_id, '
        "created_at, last_used_at) VALUES (1, 'Kukla', 9, 'filiz', 'cam', "
        "'kiz-cocuk', 10, 20)",
      )
      ..execute(
        'INSERT INTO profile_settings (profile_id, mixed, topic_ids_json, '
        "difficulty, count, mode, penalty, remember) VALUES (1, 1, '[]', "
        "'medium', 20, 'classic', 0, 1)",
      );
    final database = UserDatabase(schema.newConnection());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, database.schemaVersion);

    final repository = DriftProfileRepository(database);
    final profile = (await repository.byId(1))!;
    expect(profile.name, 'Kukla');
    expect(profile.age, 9);
    expect(profile.themeChoice, ThemeChoice.cam);
    expect(
      profile.lastUsedAt,
      DateTime.fromMicrosecondsSinceEpoch(20, isUtc: true),
    );
    expect(profile.appearance, const AppearancePrefs());
    expect((await repository.settingsFor(1))!.count, 20);
    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.data.values.single, database.schemaVersion);
  });

  test('v2 → v3: yazı boyutu adları çarpana eşlenir; profile bağlı '
      'satırlar korunur', () async {
    final schema = await verifier.schemaAt(2);
    addTearDown(schema.close);
    for (final (id, size) in [
      (1, 'normal'),
      (2, 'large'),
      (3, 'larger'),
      (4, 'largest'),
      (5, 'bilinmeyen'),
    ]) {
      schema.rawDatabase
        ..execute(
          'INSERT INTO profiles (id, name, age, level, theme_mode, avatar_id, '
          'created_at, last_used_at, cam_appearance, text_size, '
          "reduce_motion, reduce_transparency) VALUES ($id, 'P$id', 20, "
          "'yetiskin', 'auto', 'dede', 10, 20, 'day', '$size', 1, 0)",
        )
        ..execute(
          'INSERT INTO profile_settings (profile_id, mixed, topic_ids_json, '
          "difficulty, count, mode, penalty, remember) VALUES ($id, 1, '[]', "
          "'medium', 15, 'classic', 0, 1)",
        );
    }
    final database = UserDatabase(schema.newConnection());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, 3);

    final repository = DriftProfileRepository(database);
    final scales = [
      for (var id = 1; id <= 5; id++)
        (await repository.byId(id))!.appearance.textScale,
    ];
    expect(scales, [1.0, 1.3, 1.6, 2.0, 1.0]);
    final first = (await repository.byId(2))!.appearance;
    expect(first.camAppearance, CamAppearance.day);
    expect(first.reduceMotion, isTrue);
    expect(first.reduceTransparency, isFalse);
    for (var id = 1; id <= 5; id++) {
      expect((await repository.settingsFor(id))!.count, 15);
    }
  });
}
