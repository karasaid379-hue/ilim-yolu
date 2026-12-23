// Tur kaydı yarıda kalırsa: tur ya tam ya hiç, eski veriler aynı, dosya
// sağlam (A7 veri dayanıklılığı).
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'stats_support.dart';
import 'support.dart';
import 'user_support.dart';

/// Kurulduktan ([armed]) sonraki [failAt]. işlem sınırında hata atar: her
/// deyimden önce ve işlem onaylanmadan önce.
final class _FailAt extends QueryInterceptor {
  _FailAt(this.failAt);

  final int failAt;
  bool armed = false;
  int seen = 0;

  void _boundary() {
    if (armed && ++seen == failAt) throw StateError('yarıda kesildi');
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    _boundary();
    return executor.runSelect(statement, args);
  }

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    _boundary();
    return executor.runInsert(statement, args);
  }

  @override
  Future<int> runDelete(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    _boundary();
    return executor.runDelete(statement, args);
  }

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) {
    _boundary();
    return executor.runBatched(statements);
  }

  @override
  Future<void> commitTransaction(TransactionExecutor inner) {
    _boundary();
    return inner.send();
  }
}

/// Eski verinin karşılaştırılabilir görünümü ([exclude] turu hariç).
Future<String> _snapshot(File file, {String exclude = ''}) async {
  final database = UserDatabase(NativeDatabase(file));
  try {
    final out = StringBuffer();
    for (final sql in [
      'SELECT * FROM profiles ORDER BY id',
      'SELECT * FROM rounds WHERE run_id <> ? ORDER BY run_id',
      'SELECT * FROM round_answers WHERE run_id <> ? ORDER BY run_id, idx',
      'SELECT * FROM badges WHERE run_id <> ? ORDER BY 1, 2',
    ]) {
      final rows = await database
          .customSelect(
            sql,
            variables: [if (sql.contains('?')) Variable<String>(exclude)],
          )
          .get();
      for (final row in rows) {
        out.writeln(row.data);
      }
    }
    return '$out';
  } finally {
    await database.close();
  }
}

Future<int> _count(UserDatabase database, String sql) async =>
    (await database.customSelect(sql).getSingle()).data.values.single! as int;

Future<void> _expectIntact(UserDatabase database) async {
  final check = await database
      .customSelect('PRAGMA integrity_check')
      .getSingle();
  expect(check.data.values.single, 'ok');
  expect(
    await database.customSelect('PRAGMA foreign_key_check').get(),
    isEmpty,
  );
}

/// [runId] turu ya bütün parçalarıyla var ya da hiç yok. Var mı döner.
Future<bool> _allOrNothing(
  UserDatabase database,
  String runId,
  int answers,
) async {
  final rounds = await _count(
    database,
    "SELECT count(*) FROM rounds WHERE run_id = '$runId'",
  );
  final rows = await _count(
    database,
    "SELECT count(*) FROM round_answers WHERE run_id = '$runId'",
  );
  final outbox = await _count(
    database,
    "SELECT count(*) FROM outbox WHERE payload_json LIKE '%$runId%'",
  );
  expect((rounds, rows, outbox), anyOf((0, 0, 0), (1, answers, 1)));
  return rounds == 1;
}

/// `dart` aracı: `flutter test` altında yürütülen dosya flutter_tester'dır.
String _dart() {
  final flutter = Platform.environment['FLUTTER_ROOT'];
  final executable = Platform.resolvedExecutable;
  if (executable.split(Platform.pathSeparator).last.startsWith('dart')) {
    return executable;
  }
  final name = Platform.isWindows ? 'dart.exe' : 'dart';
  return flutter == null ? name : '$flutter/bin/cache/dart-sdk/bin/$name';
}

void main() {
  late FakeAssets assets;
  late Directory device;
  late Directory userDirectory;
  late File file;
  late int other;
  late int profile;

  Future<OfflineDataEnvironment> open() async {
    final environment = await OfflineDataEnvironment.open(
      contentDirectory: Directory.fromUri(device.uri.resolve('content/')),
      userDirectory: userDirectory,
      readAsset: assets.read,
      allowDev: false,
    );
    await environment.runDataBackfill();
    return environment;
  }

  /// Bir profilde eski bir tur ve rozeti; öteki profil henüz turu olmayan.
  setUp(() async {
    assets = await FakeAssets.pack();
    device = tempDirectory();
    userDirectory = Directory.fromUri(device.uri.resolve('user/'));
    file = File.fromUri(userDirectory.uri.resolve(userDbFileName));
    final environment = await open();
    other = (await environment.profiles.create(
      name: 'Eski',
      age: 30,
      avatarId: 'a',
    )).id;
    final old = sampleRound(profileId: other, runId: 'eski');
    await environment.rounds.saveFinished(old);
    await environment.badges.award([
      (
        profileId: other,
        id: BadgeId.firstStep,
        detail: '',
        runId: 'eski',
        earnedAt: old.finishedAt,
      ),
    ]);
    profile = (await environment.profiles.create(
      name: 'Yeni',
      age: 9,
      avatarId: 'a',
    )).id;
    // Eski turun konu ve zorluğu baştan dolsun; sonradan bir geri tarama
    // çalışsa da eski satırlar değişmez.
    await environment.badges.markHistoryIncomplete();
    await environment.runDataBackfill();
    await environment.close();
  });

  test('her işlem sınırındaki hatada tur ya tam ya hiç; yeniden denenir ve '
      'rozet kaybolmaz', () async {
    final seed = file.readAsBytesSync();
    final before = await _snapshot(file, exclude: 'yeni');
    // Olağan tur: rozet (ilk adım) kazandırır.
    final round = tur(
      'yeni',
      profileId: profile,
      finishedAt: DateTime.utc(2026, 1, 2, 12),
      answers: [cevap(0, 'kukla-0001'), cevap(1, 'ornek-0001'), cevap(2, 'x')],
    );
    expect(RoundRules.isRegular(round), isTrue);
    var failures = 0;
    for (var k = 1; ; k++) {
      file.writeAsBytesSync(seed, flush: true);
      final fail = _FailAt(k);
      final database = UserDatabase(NativeDatabase(file).interceptWith(fail));
      await database.customSelect('SELECT 1').get();
      fail.armed = true;
      var failed = false;
      try {
        // Uygulamadaki sıra: tur tek işlemde, ardından rozetler.
        final rounds = DriftRoundRepository(database);
        await rounds.saveFinished(round);
        await BadgeAwarder(
          stats: rounds,
          badges: DriftBadgeRepository(database),
        ).awardAfter(round, groupOf: (_) => null);
      } on StateError {
        failed = true;
        failures++;
      }
      await database.close();

      final environment = await open();
      final saved = await environment.rounds.byRunId('yeni') != null;
      final badges = await environment.badges.earned(profile);
      expect(
        badges.where((b) => b.id == BadgeId.firstStep).length,
        saved ? 1 : 0,
        reason: 'sınır $k',
      );
      // "Tekrar dene": aynı kimlikle kayıpsız ve tek kopya.
      await environment.rounds.saveFinished(round);
      await environment.close();

      final check = UserDatabase(NativeDatabase(file));
      await _expectIntact(check);
      expect(await _allOrNothing(check, 'yeni', round.answers.length), isTrue);
      await check.close();
      expect(await _snapshot(file, exclude: 'yeni'), before, reason: '$k');
      if (!failed) break;
    }
    // Sorgu, tur, üç cevap, giden kutusu, işaret, onay ve rozet adımları.
    expect(failures, greaterThanOrEqualTo(9));
  });

  group('zorla sonlandırılan süreç', () {
    /// Öldürülen sürecin dosya tutamaçları bırakılana dek bekler (Windows
    /// bunları eşzamansız kapatır; açık tutamaç varken klasör taşınamaz).
    Future<void> released() async {
      final moved = '${device.path}/user-serbest';
      while (true) {
        try {
          final away = await userDirectory.rename(moved);
          await away.rename('${device.path}/user');
          return;
        } on FileSystemException {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      }
    }

    /// Yazıcıyı başlatır, işaretini bekler, [check]'i çağırıp süreci öldürür.
    Future<void> killWriter(String mode, void Function() check) async {
      final marker = File.fromUri(device.uri.resolve('hazir-$mode'));
      final process = await Process.start(_dart(), [
        'run',
        'test/support_files/kill_writer.dart',
        file.path,
        marker.path,
        mode,
      ]);
      final output = StringBuffer();
      process.stdout.transform(systemEncoding.decoder).listen(output.write);
      process.stderr.transform(systemEncoding.decoder).listen(output.write);
      int? exited;
      final done = process.exitCode.then((code) => exited = code);
      try {
        // El sıkışma: süreç öldürülme noktasına gelince dosya belirir. Süre
        // sınırı yalnız takılmaya karşıdır.
        while (!marker.existsSync()) {
          if (exited != null) fail('yazıcı erken çıktı ($exited): $output');
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        check();
      } finally {
        // `dart run` ayrı bir VM süreci açabilir: betiğin kendi kimliği.
        if (marker.existsSync()) {
          Process.killPid(
            int.parse(marker.readAsStringSync()),
            ProcessSignal.sigkill,
          );
        }
        process.kill(ProcessSignal.sigkill);
        await done;
        await released();
      }
    }

    test('işlem ortasında: tur hiç yok, eski veriler aynı', () async {
      final before = await _snapshot(file);
      final size = file.lengthSync();

      await killWriter('mid', () {
        // Gerçekten yazılıyordu: günlük var, sayfalar ana dosyaya taşmış.
        expect(File('${file.path}-journal').lengthSync(), greaterThan(0));
        expect(file.lengthSync(), greaterThan(size));
      });

      final environment = await open();
      expect(await environment.rounds.byRunId('yarim'), isNull);
      await environment.close();
      final database = UserDatabase(NativeDatabase(file));
      await _expectIntact(database);
      expect(await _allOrNothing(database, 'yarim', 200), isFalse);
      await database.close();
      expect(await _snapshot(file), before);
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('ardışık yazarken: onaylanan turlar tam, yarım tur yok', () async {
      final before = await _snapshot(file);

      await killWriter('loop', () {});

      final environment = await open();
      final saved = (await environment.rounds.history(
        other,
        limit: 100000,
      )).map((r) => r.runId).where((id) => id.startsWith('dongu-')).toList();
      await environment.close();
      expect(saved.length, greaterThanOrEqualTo(5));
      final database = UserDatabase(NativeDatabase(file));
      await _expectIntact(database);
      for (final runId in saved) {
        expect(await _allOrNothing(database, runId, 200), isTrue);
      }
      expect(
        await _count(
          database,
          'SELECT count(*) FROM round_answers WHERE run_id NOT IN '
          '(SELECT run_id FROM rounds)',
        ),
        0,
      );
      expect(
        await _count(
          database,
          "SELECT count(*) FROM outbox WHERE payload_json LIKE '%dongu-%'",
        ),
        saved.length,
      );
      await database.close();
      // Döngünün turları dışında her şey aynı.
      final after = await _snapshot(file);
      for (final line in before.split('\n')) {
        expect(after, contains(line));
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}
