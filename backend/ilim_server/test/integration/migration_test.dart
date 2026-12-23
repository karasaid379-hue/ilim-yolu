import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod/serverpod.dart'
    show DatabaseException, Session, applyMigrationsAndVerify;
import 'package:test/test.dart';

import '../support/ephemeral_database.dart';
import '../support/paths.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Göç testleri (B0 Görev 11), gerçek gömülü PostgreSQL üzerinde.
///
/// Serverpod sıfır veritabanında göç zincirini DEĞİL, en son göçün
/// `definition.sql` dosyasını uygular; yükseltmede `migration.sql` zincirini.
/// Bu yüzden ilk satır (tohum) iki dosyada da bulunmalı ve ikisi de burada
/// denenir. Her `withServerpod` grubu kendi boş veritabanını alır (göç
/// uygulanmış olarak); test gövdeleri o veritabanında koşar.
///
///  1. İki ayrı boş veritabanında göç başarılı (grup A ve grup B).
///  2. Aynı veritabanında göç ikinci kez hata vermez, mükerrer satır yok.
///  3. Singleton kısıtı ikinci etkin kaydı reddeder.
///  4. Gelecek göçler tohum satırını unutmasın diye en son göçün iki dosyası
///     da tohumu içermelidir.
/// Kayıt defterindeki göç klasörleri, uygulama sırasıyla.
Future<List<Directory>> _migrationDirs() async {
  final root = await serverRoot();
  final registry = File(
    p.join(root.path, 'migrations', 'migration_registry.txt'),
  );
  final versions = registry
      .readAsLinesSync()
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty && !l.startsWith('#'))
      .toList();
  expect(versions, isNotEmpty);
  return [
    for (final v in versions) Directory(p.join(root.path, 'migrations', v)),
  ];
}

Future<Directory> _latestMigrationDir() async => (await _migrationDirs()).last;

Future<int> _policyCount(Session session, {String schema = 'public'}) async {
  final result = await session.db.unsafeQuery(
    'SELECT count(*) FROM "$schema"."app_version_policy"',
  );
  return result.first.first! as int;
}

Future<List<String>> _installedMigrations(Session session) async {
  final result = await session.db.unsafeQuery(
    'SELECT module, version FROM serverpod_migrations ORDER BY module',
  );
  return [for (final row in result) '${row[0]}=${row[1]}'];
}

void main() {
  withServerpod('Given a fresh empty database A', (sessionBuilder, endpoints) {
    test('when the server started then the migration was applied and the '
        'policy has exactly the seeded row', () async {
      final session = sessionBuilder.build();
      expectOwnEphemeralDatabase(await currentDatabase(session));
      final latest = p.basename((await _latestMigrationDir()).path);

      expect(await _installedMigrations(session), contains('ilim=$latest'));
      expect(await _policyCount(session), 1);
      final info = await endpoints.version.get(sessionBuilder);
      expect(info.minimumSupportedAppVersion, '1.0.0');
      expect(info.latestAppVersion, '1.0.0');
      expect(info.maintenance, isFalse);
    });

    test('when the unique index is inspected then it is unique and covers '
        'only singletonKey', () async {
      final result = await sessionBuilder.build().db.unsafeQuery(
        "SELECT indexdef FROM pg_indexes WHERE tablename = 'app_version_policy' "
        "AND indexname = 'app_version_policy_singleton_idx'",
      );
      expect(result, hasLength(1));
      final def = result.first.first! as String;
      expect(def, contains('CREATE UNIQUE INDEX'));
      expect(def, contains('("singletonKey")'));
    });
  });

  withServerpod(
    'Given a fresh empty database B',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test('when the migration ran in a second, separate database '
          'then it succeeded there too', () async {
        final session = sessionBuilder.build();

        expectOwnEphemeralDatabase(await currentDatabase(session));
        expect(await _policyCount(session), 1);
        expect(await _installedMigrations(session), isNotEmpty);
      });

      test('when the migration is applied a second time on the same database '
          'then it does not fail and adds no duplicate row', () async {
        final session = sessionBuilder.build();
        final root = await serverRoot();

        final result = await applyMigrationsAndVerify(
          session: session,
          projectDirectory: root,
          runMode: 'test',
          applyRepairMigration: false,
          applyMigrations: true,
        );

        expect(result.migrationsApplied, isEmpty);
        expect(result.databaseMatchesTargetState, isTrue);
        expect(await _policyCount(session), 1);
      });

      test('when the seed statement is executed again '
          'then ON CONFLICT DO NOTHING keeps exactly one row', () async {
        final session = sessionBuilder.build();
        final dir = await _latestMigrationDir();
        final seed = _seedStatement(
          File(p.join(dir.path, 'migration.sql')).readAsStringSync(),
        );

        await session.db.unsafeSimpleExecute(seed);
        await session.db.unsafeSimpleExecute(seed);

        expect(await _policyCount(session), 1);
        final info = await endpoints.version.get(sessionBuilder);
        expect(info.latestAppVersion, '1.0.0');
      });

      test('when a second active row is inserted with raw SQL '
          'then the singleton constraint rejects it', () async {
        final session = sessionBuilder.build();

        await expectLater(
          session.db.unsafeSimpleExecute(
            'INSERT INTO "app_version_policy" '
            '("singletonKey", "minimumSupportedAppVersion", '
            '"latestAppVersion", "maintenance") '
            "VALUES ('active', '9.0.0', '9.0.0', true)",
          ),
          throwsA(isA<DatabaseException>()),
        );
        expect(await _policyCount(session), 1);
      });

      test(
        'when the migration.sql chain runs on an empty schema '
        'then it succeeds, seeds one row and the latest seed is idempotent',
        () async {
          final session = sessionBuilder.build();
          final dirs = await _migrationDirs();
          final chain = [
            for (final dir in dirs)
              File(p.join(dir.path, 'migration.sql')).readAsStringSync(),
          ];

          // Yükseltme yolunu (bütün migration.sql zinciri, kayıt sırasıyla)
          // boş bir şemada dener: tablolar `mig_scratch` içine kurulur,
          // gerçek şemaya dokunmaz. Tek çağrıda koşar ki search_path aynı
          // bağlantıda kalsın. İlk göçten sonraki her göç tohumu yeniden
          // dener; satır varsa dokunmaz (tek satır kalır).
          await session.db.unsafeSimpleExecute(
            'CREATE SCHEMA mig_scratch; '
            'SET search_path TO mig_scratch; '
            '${chain.join('\n')} '
            'RESET search_path;',
          );

          expect(await _policyCount(session, schema: 'mig_scratch'), 1);
          final latest = p.basename(dirs.last.path);
          final installed = await session.db.unsafeQuery(
            'SELECT version FROM "mig_scratch"."serverpod_migrations" '
            "WHERE module = 'ilim'",
          );
          expect(installed.single.single, latest);
          await session.db.unsafeSimpleExecute(
            'SET search_path TO mig_scratch; '
            '${_seedStatement(chain.last)} '
            'RESET search_path;',
          );
          expect(await _policyCount(session, schema: 'mig_scratch'), 1);
          expect(
            await _policyCount(session),
            1,
            reason: 'gerçek şema etkilenmez',
          );
        },
      );
    },
  );

  group('Seed guard for future migrations', () {
    test('the latest migration seeds app_version_policy in both '
        'migration.sql and definition.sql', () async {
      final dir = await _latestMigrationDir();
      for (final name in ['migration.sql', 'definition.sql']) {
        final sql = File(p.join(dir.path, name)).readAsStringSync();
        expect(
          sql,
          contains('INSERT INTO "app_version_policy"'),
          reason:
              '$name tohum satırını içermiyor: sıfırdan kurulan veritabanında '
              'sürüm politikası olmaz. Serverpod sıfır veritabanında yalnız '
              'definition.sql uygular; yeni her göçte tohumu elle taşıyın.',
        );
        expect(sql, contains('ON CONFLICT ("singletonKey") DO NOTHING'));
      }
    });

    test('the latest migration folder carries a NOT.md', () async {
      final dir = await _latestMigrationDir();
      expect(File(p.join(dir.path, 'NOT.md')).existsSync(), isTrue);
    });
  });
}

/// `migration.sql` içindeki tohum INSERT deyimini ayıklar.
String _seedStatement(String sql) {
  final match = RegExp(
    r'INSERT INTO "app_version_policy".*?ON CONFLICT \("singletonKey"\) DO NOTHING;',
    dotAll: true,
  ).firstMatch(sql);
  expect(match, isNotNull, reason: 'Tohum satırı migration.sql içinde yok');
  return match!.group(0)!;
}
