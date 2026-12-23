import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late Directory device;

  setUp(() => device = tempDirectory());

  Future<ContentPackInstallation> install(
    FakeAssets assets, {
    bool allowDev = false,
  }) async {
    final installation = await ContentPackInstaller(
      directory: Directory.fromUri(device.uri.resolve('content/')),
      readAsset: assets.read,
      allowDev: allowDev,
    ).install();
    // Dosya açıkken Windows klasörü sildirmez.
    addTearDown(() async => installation.database?.close());
    return installation;
  }

  File installed() =>
      File.fromUri(device.uri.resolve('content/$contentDbFileName'));

  Matcher unavailable(ContentPackProblem problem) =>
      isA<ContentPackInstallation>()
          .having(
            (i) => i.state,
            'state',
            ContentPackState.unavailable(problem),
          )
          .having((i) => i.database, 'database', isNull);

  test('paket kopyalanır ve salt okunur açılır', () async {
    final assets = await FakeAssets.pack();

    final installation = await install(assets);

    expect(installation.state, ContentPackState.ready(assets.manifest));
    expect(installed().readAsBytesSync(), assets.files[contentDbFileName]);
    final database = installation.database!;
    expect(await database.select(database.questions).get(), hasLength(2));
    await expectLater(
      database.delete(database.questions).go(),
      throwsA(isA<SqliteException>()),
    );
  });

  test('ikinci açılışta paket dosyası yeniden okunmaz', () async {
    final assets = await FakeAssets.pack();
    await (await install(assets)).database!.close();
    final stamp = DateTime.utc(2000);
    installed().setLastModifiedSync(stamp);
    assets.reads.clear();

    final installation = await install(assets);

    expect(installation.state, isA<ContentPackReady>());
    expect(assets.reads, [manifestFileName]);
    expect(installed().lastModifiedSync().toUtc(), stamp);
  });

  test('uygulama güncellenince yeni paket eskisinin yerine geçer', () async {
    final old = await FakeAssets.pack(version: '1.0.0');
    await (await install(old)).database!.close();
    final next = await FakeAssets.pack(
      version: '2.0.0',
      questions: [fullQuestion()],
    );

    final installation = await install(next);

    expect(installation.state, ContentPackState.ready(next.manifest));
    expect(installed().readAsBytesSync(), next.files[contentDbFileName]);
    final database = installation.database!;
    expect(await database.select(database.questions).get(), hasLength(1));
  });

  test('cihazdaki bozuk dosya paketten yenilenir', () async {
    final assets = await FakeAssets.pack();
    await (await install(assets)).database!.close();
    installed().writeAsStringSync('bozuk');

    final installation = await install(assets);

    expect(installation.state, isA<ContentPackReady>());
    expect(installed().readAsBytesSync(), assets.files[contentDbFileName]);
  });

  test('özet uyuşmazsa paket kurulmaz', () async {
    final assets = await FakeAssets.pack();
    assets.writeManifest({'sha256': 'a' * 64});

    expect(
      await install(assets),
      unavailable(ContentPackProblem.checksumMismatch),
    );
    expect(installed().existsSync(), isFalse);
  });

  group('asset yok', () {
    test('manifest yok', () async {
      expect(
        await install(FakeAssets()),
        unavailable(ContentPackProblem.missing),
      );
    });

    test('content.db yok', () async {
      final assets = await FakeAssets.pack();
      assets.files.remove(contentDbFileName);

      expect(await install(assets), unavailable(ContentPackProblem.missing));
    });
  });

  test('okunamayan manifest reddedilir', () async {
    for (final text in ['{', '[]', '{"packVersion": "1"}']) {
      final assets = FakeAssets()
        ..files[manifestFileName] = Uint8List.fromList(utf8.encode(text));

      expect(
        await install(assets),
        unavailable(ContentPackProblem.invalidManifest),
        reason: text,
      );
    }
  });

  test('manifestteki şema sürümü farklıysa reddedilir', () async {
    final assets = await FakeAssets.pack();
    assets.writeManifest({'schemaVersion': contentSchemaVersion + 1});

    expect(
      await install(assets),
      unavailable(ContentPackProblem.schemaMismatch),
    );
  });

  test('dosyanın şema sürümü farklıysa reddedilir', () async {
    final assets = await FakeAssets.pack();
    assets.alterPack(
      'PRAGMA user_version = ${contentSchemaVersion + 1}',
      directory: tempDirectory(),
    );

    expect(
      await install(assets),
      unavailable(ContentPackProblem.schemaMismatch),
    );
  });

  test('veritabanı olmayan dosya reddedilir', () async {
    final assets = await FakeAssets.pack();
    assets.replacePack(Uint8List.fromList(utf8.encode('kukla' * 200)));

    expect(
      await install(assets),
      unavailable(ContentPackProblem.schemaMismatch),
    );
  });

  test('pack_meta tablosu olmayan dosya reddedilir', () async {
    final assets = await FakeAssets.pack();
    assets.alterPack('DROP TABLE pack_meta', directory: tempDirectory());

    expect(
      await install(assets),
      unavailable(ContentPackProblem.schemaMismatch),
    );
  });

  group('geliştirme paketi', () {
    test('izin yoksa kopyalanmadan reddedilir', () async {
      final assets = await FakeAssets.pack(dev: true);

      expect(
        await install(assets),
        unavailable(ContentPackProblem.devPackRejected),
      );
      expect(assets.reads, [manifestFileName]);
      expect(installed().existsSync(), isFalse);
    });

    test('izin varsa kabul edilir ve dev olarak bildirilir', () async {
      final assets = await FakeAssets.pack(dev: true);

      final installation = await install(assets, allowDev: true);

      expect(installation.state, ContentPackState.ready(assets.manifest));
      expect(assets.manifest.dev, isTrue);
    });

    test('yalnız pack_meta dev diyorsa da reddedilir', () async {
      final assets = await FakeAssets.pack(dev: true);
      assets.writeManifest({'dev': false});

      expect(
        await install(assets),
        unavailable(ContentPackProblem.devPackRejected),
      );
    });

    test('yalnız manifest dev diyorsa da reddedilir', () async {
      final assets = await FakeAssets.pack();
      assets.writeManifest({'dev': true});

      expect(
        await install(assets),
        unavailable(ContentPackProblem.devPackRejected),
      );
    });

    test('pack_meta dev satırı yoksa dev sayılır', () async {
      final assets = await FakeAssets.pack();
      assets.alterPack(
        "DELETE FROM pack_meta WHERE \"key\" = 'dev'",
        directory: tempDirectory(),
      );

      expect(
        await install(assets),
        unavailable(ContentPackProblem.devPackRejected),
      );
    });

    test('çelişkide izinli yapı paketi dev olarak bildirir', () async {
      final assets = await FakeAssets.pack(dev: true);
      assets.writeManifest({'dev': false});

      final installation = await install(assets, allowDev: true);

      expect(
        installation.state,
        isA<ContentPackReady>().having((s) => s.manifest.dev, 'dev', isTrue),
      );
    });
  });

  test('kurulamayan disk hata atmaz', () async {
    final assets = await FakeAssets.pack();
    // Klasör yerine dosya: oluşturulamaz.
    File.fromUri(device.uri.resolve('content')).writeAsStringSync('kukla');

    expect(await install(assets), unavailable(ContentPackProblem.missing));
  });

  test('özet manifestte dosyanın SHA-256 değeridir', () async {
    final assets = await FakeAssets.pack();

    expect(
      assets.manifest.sha256,
      '${sha256.convert(assets.files[contentDbFileName]!)}',
    );
  });
}
