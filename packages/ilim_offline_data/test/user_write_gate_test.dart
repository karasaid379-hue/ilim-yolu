/// Tamamı denetlenmemiş büyük dosya: yazmalar bekler, bozuksa hiçbiri
/// dosyaya ulaşmaz.
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'large_history.dart';
import 'support.dart';
import 'user_support.dart';

/// Testlerin "büyük dosya" sınırı (bayt).
const int _limit = 64 * 1024;

/// Dosyaya boş sayfa listesi ekler ve listeyi bozar: boş görünen sayfa aslında
/// `rounds` tablosunun köküdür. İlk ekranın tabloları sağlam kalır.
void _corruptFreeList(File file) {
  final database = sqlite3.open(file.path)
    ..execute(
      'INSERT INTO outbox (profile_id, kind, payload_json, created_at) '
      "VALUES (1, 'kukla', zeroblob(200000), 0)",
    )
    ..execute("DELETE FROM outbox WHERE kind = 'kukla'");
  final root =
      database
              .select(
                "SELECT rootpage FROM sqlite_master WHERE name = 'rounds'",
              )
              .first
              .values
              .first!
          as int;
  final size = database.select('PRAGMA page_size').first.values.first! as int;
  database.close();
  final bytes = file.readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  // Başlığın 32. baytı: boş sayfa listesinin ilk sayfası. Orada sonraki sayfa,
  // yaprak sayısı ve yaprak sayfa numaraları durur.
  final trunk = (data.getUint32(32) - 1) * size;
  final leaves = data.getUint32(trunk + 4);
  expect(leaves, greaterThan(0));
  for (var i = 0; i < leaves; i++) {
    data.setUint32(trunk + 8 + i * 4, root);
  }
  file.writeAsBytesSync(bytes, flush: true);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory device;
  late File file;
  late UserDataSuspicion suspicion;

  setUp(() async {
    device = tempDirectory();
    final userDirectory = Directory.fromUri(device.uri.resolve('user/'))
      ..createSync();
    file = File.fromUri(userDirectory.uri.resolve(userDbFileName));
    suspicion = UserDataSuspicion(userDirectory);
    await writeLargeHistory(file, profiles: 2, roundsPerProfile: 60);
    expect(file.lengthSync(), greaterThan(_limit));
  });

  /// Uygulamadaki gibi önce yoklanır, sonra arka plan isolate'inde açılır.
  Future<UserDatabase> open({int limit = _limit}) async {
    await checkUserDatabase(
      file,
      currentVersion: UserDatabase.currentSchemaVersion,
      fullCheckLimit: limit,
    );
    final database = UserDatabase(
      NativeDatabase.createInBackground(file),
      fullCheckLimit: limit,
    );
    addTearDown(database.close);
    await database.customSelect('SELECT 1').get();
    return database;
  }

  Matcher failsWith(UserDataProblem problem) => throwsA(
    isA<UserDataException>().having((e) => e.problem, 'problem', problem),
  );

  FinishedRound round(String id) => sampleRound(profileId: 1, runId: id);

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 200));

  test('boş sayfa listesi bozuk büyük dosyada hiçbir satır ve bayt değişmez; '
      'bekleyen ve sonraki yazmalar hata alır', () async {
    _corruptFreeList(file);
    final before = file.readAsBytesSync();

    // Kısmi denetim bu bozukluğu görmez: uygulama açılır.
    final database = await open();
    expect(database.awaitsFullCheck, isTrue);
    final rounds = DriftRoundRepository(database);
    final profiles = DriftProfileRepository(database);
    final badges = DriftBadgeRepository(database);
    final writes = <String, Future<void> Function()>{
      'tur': () => rounds.saveFinished(round('yeni')),
      'profil': () => profiles.create(name: 'Yeni', age: 9, avatarId: 'a'),
      'son kullanım': () => profiles.markUsed(1),
      'rozet': () => badges.award(const [], evaluatedRunId: 'x'),
      'silme': () => profiles.delete(2),
      'toplu': () => database.batch(
        (batch) => batch.customStatement('DELETE FROM outbox'),
      ),
    };
    final finished = <String>[];
    final pending = [
      for (final MapEntry(:key, :value) in writes.entries)
        expectLater(
          value().whenComplete(() => finished.add(key)),
          failsWith(UserDataProblem.corrupt),
        ),
    ];

    // Okumalar beklemez; yazmalar bekler.
    expect(await rounds.page(1), hasLength(30));
    expect(await profiles.all(), hasLength(2));
    await settle();
    expect(finished, isEmpty);

    final result = await database.runFullCheck();
    expect(result.problem, UserDataProblem.corrupt);
    await Future.wait(pending);
    for (final MapEntry(:key, :value) in writes.entries) {
      await expectLater(
        value(),
        failsWith(UserDataProblem.corrupt),
        reason: key,
      );
    }
    await database.close();
    expect(file.readAsBytesSync(), before);
    expect(suspicion.isSet, isTrue);

    // Sonraki açılış ve "Yeniden dene": artık tam denetim, uygulama açılmaz.
    await expectLater(open(), failsWith(UserDataProblem.corrupt));
    expect(file.readAsBytesSync(), before);
  });

  test('işaret dosyası tek başına (yeni süreç) tam denetim ister', () async {
    _corruptFreeList(file);
    await checkUserDatabase(file, currentVersion: 6, fullCheckLimit: _limit);
    // Bayrağı bu süreçte hiç konmamış bir işaret.
    File.fromUri(suspicion.directory.uri.resolve(UserDataSuspicion.fileName))
      ..createSync(recursive: true)
      ..writeAsBytesSync(const []);

    await expectLater(
      checkUserDatabase(file, currentVersion: 6, fullCheckLimit: _limit),
      failsWith(UserDataProblem.corrupt),
    );
  });

  test('işaret yazılamasa da süreç içi bayrak tam denetim ister', () async {
    _corruptFreeList(file);
    // İşaret klasörünün yerinde bir dosya: klasör oluşturulamaz.
    File(suspicion.directory.path.replaceAll(RegExp(r'[/\\]+$'), ''))
        .writeAsStringSync('');
    suspicion.mark();
    expect(suspicion.isSet, isTrue);

    await expectLater(open(), failsWith(UserDataProblem.corrupt));
  });

  test('temiz tam denetim işareti kaldırır', () async {
    suspicion.mark();
    expect(suspicion.directory.existsSync(), isTrue);
    await checkUserDatabase(file, currentVersion: 6, fullCheckLimit: _limit);
    expect(suspicion.isSet, isFalse);
    expect(suspicion.directory.existsSync(), isFalse);

    // Dosya hiç yoksa işaretin de anlamı yoktur.
    suspicion.mark();
    file.deleteSync();
    await checkUserDatabase(file, currentVersion: 6, fullCheckLimit: _limit);
    expect(suspicion.isSet, isFalse);
  });

  test('temizse bekleyen yazmalar sürer; salt okunur işlemler hiç '
      'beklemez', () async {
    final database = await open();
    final rounds = DriftRoundRepository(database);
    var saved = false;
    final write = rounds
        .saveFinished(round('yeni'))
        .whenComplete(() => saved = true);

    // İki okuma birden fazla sorguyu tek işlemde yapar.
    expect(await rounds.recentRoundQuestionIds(1), hasLength(5));
    await rounds.fastestRounds();
    await settle();
    expect(saved, isFalse);

    final result = await database.runFullCheck();
    expect((result.problem, result.errorType), (null, null));
    await write;
    expect(await rounds.byRunId('yeni'), isNotNull);
    expect(database.awaitsFullCheck, isFalse);
    expect(suspicion.isSet, isFalse);
    // İkinci çağrı aynı sonucu verir, yeniden denetlemez.
    expect(await database.runFullCheck(), result);
  });

  test('küçük ve bellek içi veritabanı beklemez', () async {
    final small = await open(limit: 1 << 30);
    expect(small.awaitsFullCheck, isFalse);
    await DriftRoundRepository(small).saveFinished(round('yeni'));
    expect((await small.runFullCheck()).problem, isNull);

    final memory = memoryUserDatabase();
    await memory.customSelect('SELECT 1').get();
    expect(memory.awaitsFullCheck, isFalse);
  });

  test('denetim, SQLite bekleme süresinden uzun sürse de kayıt hata '
      'almaz', () async {
    /// [hold] boyunca okuma kilidi tutan denetim.
    Future<UserDataCheck> slow(File file) async {
      final reader = sqlite3.open(file.path, mode: OpenMode.readOnly)
        ..execute('BEGIN')
        ..select('SELECT count(*) FROM rounds');
      await Future<void>.delayed(const Duration(milliseconds: 700));
      reader
        ..execute('COMMIT')
        ..close();
      return (problem: null, errorType: null);
    }

    // Bekleme süresi (uygulamada 10 sn) burada 50 ms: denetim ondan uzun.
    Future<void> shortTimeout(UserDatabase database) =>
        database.customSelect('PRAGMA busy_timeout = 50').get();

    // Kapı olmasaydı: aynı kilitte kayıt düşer.
    final ungated = await open(limit: 1 << 30);
    await shortTimeout(ungated);
    final holding = slow(file);
    await expectLater(
      DriftRoundRepository(ungated).saveFinished(round('kapisiz')),
      throwsA(
        predicate<Object>(
          (e) => classifyUserDataError(e) == UserDataProblem.unavailable,
        ),
      ),
    );
    await holding;
    await ungated.close();

    final database = await open();
    await shortTimeout(database);
    final rounds = DriftRoundRepository(database);
    final check = database.runFullCheck(check: slow);
    final write = rounds.saveFinished(round('kapili'));
    // Denetim sürerken okuma da çalışır.
    expect(await rounds.page(1), isNotEmpty);
    await write;
    expect((await check).problem, isNull);
    expect(await rounds.byRunId('kapili'), isNotNull);
  });

  test('okunamayan dosya yeniden denenir; hâlâ okunamıyorsa '
      'yazılmaz', () async {
    const failure = (problem: UserDataProblem.unavailable, errorType: 'Kukla');
    var calls = 0;
    final recovering = await open();
    final result = await recovering.runFullCheck(
      check: (_) async =>
          ++calls < 3 ? failure : (problem: null, errorType: null),
      retryDelay: Duration.zero,
    );
    expect((calls, result.problem), (3, null));
    await DriftRoundRepository(recovering).saveFinished(round('sonra'));
    await recovering.close();

    final database = await open();
    final before = file.readAsBytesSync();
    final write = expectLater(
      DriftRoundRepository(database).saveFinished(round('yeni')),
      failsWith(UserDataProblem.unavailable),
    );
    expect(
      await database.runFullCheck(
        check: (_) async => failure,
        retryDelay: Duration.zero,
      ),
      failure,
    );
    await write;
    expect(file.readAsBytesSync(), before);
    // Bozuk bulunmadı: işaretlenmez.
    expect(suspicion.isSet, isFalse);
  });

  test('bağlantı kapanırsa bekleyen yazma asılı kalmaz', () async {
    final database = await open();
    final write = expectLater(
      DriftRoundRepository(database).saveFinished(round('yeni')),
      failsWith(UserDataProblem.unavailable),
    );
    await settle();
    await database.close();
    await write;
  });

  test('tam denetim hatayı atmaz; yalnız türünü verir', () async {
    final missing = File.fromUri(device.uri.resolve('olmayan.db'));
    final result = await checkWholeUserDatabase(missing);
    expect(result.problem, UserDataProblem.unavailable);
    expect(result.errorType, startsWith('SqliteException '));
    expect(result.errorType, isNot(contains('olmayan')));
  });
}
