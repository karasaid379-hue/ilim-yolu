// Bozukluk ile geçici hata ayrımı ve açılış yoklaması.
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late Directory device;
  late Directory userDirectory;
  late File file;
  late FakeAssets assets;

  setUp(() async {
    device = tempDirectory();
    userDirectory = Directory.fromUri(device.uri.resolve('user/'));
    file = File.fromUri(userDirectory.uri.resolve(userDbFileName));
    assets = await FakeAssets.pack();
  });

  Future<OfflineDataEnvironment> open() => OfflineDataEnvironment.open(
    contentDirectory: Directory.fromUri(device.uri.resolve('content/')),
    userDirectory: userDirectory,
    readAsset: assets.read,
    allowDev: false,
  );

  /// Bir profil içeren sağlam dosya.
  Future<void> createHealthy() async {
    final environment = await open();
    await environment.profiles.create(name: 'Kukla', age: 9, avatarId: 'a');
    await environment.close();
  }

  Future<UserDataProblem?> problemOnOpen() async {
    try {
      final environment = await open();
      await environment.close();
      return null;
    } on Object catch (error) {
      return classifyUserDataError(error);
    }
  }

  void corruptTablePage(String table) {
    final database = sqlite3.open(file.path);
    final root =
        database
                .select('SELECT rootpage FROM sqlite_master WHERE name = ?', [
                  table,
                ])
                .first
                .values
                .first!
            as int;
    final size = database.select('PRAGMA page_size').first.values.first! as int;
    database.close();
    final bytes = file.readAsBytesSync()
      ..fillRange((root - 1) * size, root * size, 0x5a);
    file.writeAsBytesSync(bytes, flush: true);
  }

  test('veritabanı olmayan dosya bozuk sayılır; dosya değişmez', () async {
    userDirectory.createSync();
    final bytes = List<int>.generate(4096, (i) => i % 251);
    file.writeAsBytesSync(bytes);

    expect(await problemOnOpen(), UserDataProblem.corrupt);

    expect(file.readAsBytesSync(), bytes);
    expect(readableProfileCount(file), 0);
  });

  test('açılışta görünmeyen bozuk sayfa da yakalanır; dosya değişmez, '
      'okunabilen profil sayılır', () async {
    await createHealthy();
    corruptTablePage('rounds');
    final bytes = file.readAsBytesSync();

    expect(await problemOnOpen(), UserDataProblem.corrupt);

    expect(file.readAsBytesSync(), bytes);
    expect(readableProfileCount(file), 1);
  });

  test('kesik (yarısı kayıp) dosya bozuk sayılır', () async {
    await createHealthy();
    final bytes = file.readAsBytesSync();
    file.writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2), flush: true);

    expect(await problemOnOpen(), UserDataProblem.corrupt);
  });

  test('daha yeni şema: ayrı neden; sürüm ve dosya değişmez', () async {
    await createHealthy();
    sqlite3.open(file.path)
      ..execute('PRAGMA user_version = 99')
      ..close();
    final bytes = file.readAsBytesSync();

    expect(await problemOnOpen(), UserDataProblem.newerVersion);

    expect(file.readAsBytesSync(), bytes);
  });

  test('kilitli dosya geçicidir; kilit kalkınca veriler yerinde', () async {
    await createHealthy();
    final holder = sqlite3.open(file.path)..execute('BEGIN EXCLUSIVE');
    addTearDown(holder.close);

    expect(await problemOnOpen(), UserDataProblem.unavailable);

    holder.execute('ROLLBACK');
    final environment = await open();
    addTearDown(environment.close);
    expect(await environment.profiles.all(), hasLength(1));
  });

  test('dosya yerine klasör (açılamayan yol) geçicidir', () async {
    Directory(file.path).createSync(recursive: true);
    // Yoklama dosya görmez; açılış SQLite hatası verir.
    expect(await problemOnOpen(), UserDataProblem.unavailable);
  });

  test('dolu disk, izin ve G/Ç hataları bozukluk sayılmaz', () {
    // FULL, IOERR, PERM, READONLY, CANTOPEN, BUSY.
    for (final code in [13, 10, 3, 8, 14, 5]) {
      expect(
        classifyUserDataError(
          SqliteException(extendedResultCode: code, message: 'kukla'),
        ),
        UserDataProblem.unavailable,
        reason: '$code',
      );
    }
    // Genişletilmiş bozukluk kodu (SQLITE_CORRUPT_INDEX) da bozukluktur.
    expect(
      classifyUserDataError(
        SqliteException(extendedResultCode: 779, message: 'kukla'),
      ),
      UserDataProblem.corrupt,
    );
    expect(
      classifyUserDataError(const FileSystemException('kukla')),
      UserDataProblem.unavailable,
    );
    expect(
      classifyUserDataError(StateError('kukla')),
      UserDataProblem.unavailable,
    );
    expect(
      const UserDataException(UserDataProblem.corrupt).toString(),
      'UserDataException(corrupt)',
    );
  });

  group('büyük dosya', () {
    /// Sağlam, sınırın ([limit]) üstünde bir dosya.
    const limit = 40 * 1024;

    Future<void> check() =>
        checkUserDatabase(file, currentVersion: 6, fullCheckLimit: limit);

    Matcher corrupt() => throwsA(
      isA<UserDataException>().having(
        (e) => e.problem,
        'problem',
        UserDataProblem.corrupt,
      ),
    );

    setUp(() async {
      await createHealthy();
      expect(file.lengthSync(), greaterThan(limit));
    });

    test('sağlamsa ikisi de geçer', () async {
      await check();
      expect((await checkWholeUserDatabase(file)).problem, isNull);
    });

    test('geçmişteki bozuk sayfa açılışı bekletmez, tam denetimde yakalanır; '
        'dosya değişmez', () async {
      corruptTablePage('round_answers');
      final bytes = file.readAsBytesSync();

      await check();
      expect(
        (await checkWholeUserDatabase(file)).problem,
        UserDataProblem.corrupt,
      );

      expect(file.readAsBytesSync(), bytes);
    });

    for (final table in ['profiles', 'profile_settings', 'app_meta']) {
      test('$table bozuksa açılışta yakalanır', () async {
        corruptTablePage(table);
        await expectLater(check(), corrupt());
      });
    }

    test('kesik dosya açılışta yakalanır', () async {
      final bytes = file.readAsBytesSync();
      file.writeAsBytesSync(bytes.sublist(0, bytes.length - 4096), flush: true);
      expect(file.lengthSync(), greaterThan(limit));
      await expectLater(check(), corrupt());
    });

    test('göç bekleyen ya da günlüğü kalmış dosya baştan sona '
        'denetlenir', () async {
      corruptTablePage('round_answers');
      final journal = File('${file.path}-journal')
        ..writeAsBytesSync(const [], flush: true);
      await expectLater(check(), corrupt());
      if (journal.existsSync()) journal.deleteSync();
      // Bir kez bozuk bulunan dosya artık hep tam denetlenir.
      await expectLater(check(), corrupt());
      UserDataSuspicion(userDirectory).clear();

      await check();
      await expectLater(
        checkUserDatabase(file, currentVersion: 7, fullCheckLimit: limit),
        corrupt(),
      );
    });

    test('denetim sürerken yazan bağlantı hata vermez, bekler', () async {
      final environment = await open();
      addTearDown(environment.close);
      await environment.profiles.all();
      // Tam denetimin okuma kilidi: açık bir okuma işlemi.
      final reader = sqlite3.open(file.path)
        ..execute('BEGIN')
        ..select('SELECT count(*) FROM rounds');
      addTearDown(reader.close);

      var done = false;
      final write = environment.profiles
          .create(name: 'Örnek', age: 9, avatarId: 'a')
          .whenComplete(() => done = true);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(done, isFalse);
      reader.execute('COMMIT');

      await write;
      expect(await environment.profiles.all(), hasLength(2));
    });
  });

  test('dosya yoksa yoklama ve sayım bir şey yapmaz', () async {
    await checkUserDatabase(file, currentVersion: 6);
    expect(readableProfileCount(file), 0);
    expect(file.existsSync(), isFalse);
  });

  test('profil tablosu olmayan veritabanında sayım 0', () {
    userDirectory.createSync();
    sqlite3.open(file.path)
      ..execute('CREATE TABLE kukla (a)')
      ..close();

    expect(readableProfileCount(file), 0);
  });

  test('paket yeniden kurulur; kullanıcı verisi etkilenmez', () async {
    final good = assets;
    assets = FakeAssets();
    final environment = await open();
    addTearDown(environment.close);
    final source = environment.contentPacks;
    expect(environment.contentPackState, isA<ContentPackUnavailable>());
    await environment.profiles.create(name: 'Kukla', age: 9, avatarId: 'a');

    assets.files.addAll(good.files);
    await environment.reloadContent();

    expect(environment.contentPackState, isA<ContentPackReady>());
    expect(await source.latest(), good.manifest);
    expect(source.id, 'installed');
    expect(await environment.questions.byIds(['kukla-0001']), hasLength(1));
    expect((await environment.content.topicCatalog()).groups, isNotEmpty);
    expect(await environment.profiles.all(), hasLength(1));
    // Kurulu pakette ikinci kez de çalışır.
    await environment.reloadContent();
    expect(environment.contentPackState, isA<ContentPackReady>());
  });

  test('paket okuma beklenmedik hata verirse uygulama verisi açılır', () async {
    final environment = await OfflineDataEnvironment.open(
      contentDirectory: Directory.fromUri(device.uri.resolve('content/')),
      userDirectory: userDirectory,
      readAsset: (name) async => throw StateError('kukla'),
      allowDev: false,
    );
    addTearDown(environment.close);

    expect(
      environment.contentPackState,
      const ContentPackState.unavailable(ContentPackProblem.missing),
    );
    expect(await environment.profiles.all(), isEmpty);
  });

  test('bellek içi ortamda paket yenileme bir şey yapmaz', () async {
    final environment = OfflineDataEnvironment.inMemory();
    addTearDown(environment.close);

    await environment.reloadContent();

    expect(environment.contentPackState, isA<ContentPackUnavailable>());
  });
}
