// A7 (ADR 0028): deneme paketi, yeni biçim manifest ve içerik özeti.
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/content_pack_writer.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart'
    show ContentPackInstallation, ContentPackInstaller, OfflineDataEnvironment;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support.dart';

Future<File> _write(
  List<Question> questions, {
  String version = '1.0.0',
  bool trial = false,
}) async {
  final file = fileIn(tempDirectory());
  await const ContentPackWriter().write(
    file,
    catalog: dummyCatalog(),
    questions: questions,
    packVersion: version,
    dev: false,
    trial: trial,
  );
  return file;
}

Future<String> _hash(File file) async {
  final database = ContentDatabase.openReadOnly(file);
  try {
    return await contentHashOf(database);
  } finally {
    await database.close();
  }
}

void sqliteExecute(File file, String sql) => sqlite3.open(file.path)
  ..execute(sql)
  ..close();

void main() {
  late Directory device;

  setUp(() => device = tempDirectory());

  Future<ContentPackInstallation> install(
    FakeAssets assets, {
    bool allowTrial = false,
  }) async {
    final installation = await ContentPackInstaller(
      directory: Directory.fromUri(device.uri.resolve('content/')),
      readAsset: assets.read,
      allowDev: false,
      allowTrial: allowTrial,
    ).install();
    addTearDown(() async => installation.database?.close());
    return installation;
  }

  const rejected = ContentPackState.unavailable(
    ContentPackProblem.trialPackRejected,
  );
  final current = <String, Object?>{
    'manifestVersion': manifestFormatVersion,
    'trial': false,
    'contentLocale': 'tr',
    'topicCounts': <String, int>{},
    'difficultyCounts': <String, int>{},
    'approvedQuestionIds': <String>[],
    'contentHash': '0' * 64,
    'sources': <Object>[],
  };

  /// Yazıcının deneme işaretiyle ürettiği paketi bellek içi varlığa koyar.
  Future<FakeAssets> trialAssets() async {
    final assets = await FakeAssets.pack();
    final file = await _write([plainQuestion()], trial: true);
    assets.replacePack(file.readAsBytesSync());
    return assets;
  }

  group('deneme paketi', () {
    test('manifest trial diyorsa kopyalanmadan reddedilir', () async {
      final assets = await FakeAssets.pack();
      assets.writeManifest({...current, 'trial': true});

      final installation = await install(assets);

      expect(installation.state, rejected);
      expect(installation.database, isNull);
      expect(assets.reads, [manifestFileName]);
    });

    test('yalnız pack_meta trial diyorsa da reddedilir', () async {
      final assets = await trialAssets();

      expect((await install(assets)).state, rejected);
    });

    test('açıkça izin verilirse kabul edilir ve trial bildirilir', () async {
      final assets = await trialAssets();
      assets.writeManifest(current);

      final installation = await install(assets, allowTrial: true);

      final state = installation.state;
      expect(state, isA<ContentPackReady>());
      expect((state as ContentPackReady).manifest.trial, isTrue);
    });

    test('veri ortamı deneme paketini yalnız allowTrial ile açar', () async {
      final assets = await trialAssets();
      assets.writeManifest(current);

      for (final allowTrial in [false, true]) {
        final root = tempDirectory();
        final environment = await OfflineDataEnvironment.open(
          contentDirectory: Directory.fromUri(root.uri.resolve('content/')),
          userDirectory: Directory.fromUri(root.uri.resolve('user/')),
          readAsset: assets.read,
          allowDev: false,
          allowTrial: allowTrial,
        );
        final state = environment.contentPackState;
        await environment.close();

        expect(state, allowTrial ? isA<ContentPackReady>() : rejected);
      }
    });

    test('eski biçim yayın paketi hâlâ kurulur', () async {
      final assets = await FakeAssets.pack();

      final installation = await install(assets);

      expect(installation.state, ContentPackState.ready(assets.manifest));
      expect(assets.manifest.contentHash, isNull);
    });
  });

  group('içerik özeti', () {
    test('sürüm, işaret ve soru sırasından bağımsız', () async {
      final base = await _hash(await _write([fullQuestion(), plainQuestion()]));
      final other = await _write(
        [plainQuestion(), fullQuestion()],
        version: '2.0.0',
        trial: true,
      );

      expect(await _hash(other), base);
      expect(base, hasLength(64));
    });

    test('içerikteki her değişiklik özeti değiştirir', () async {
      final questions = [fullQuestion(), plainQuestion()];
      final base = await _hash(await _write(questions));
      final alone = await _hash(await _write([fullQuestion()]));
      expect(alone, isNot(base));
    });

    test('dosya düzeni özeti değiştirmez, tek satır değiştirir', () async {
      final file = await _write([fullQuestion(), plainQuestion()]);
      final base = await _hash(file);
      final bytes = file.readAsBytesSync();

      sqliteExecute(file, 'PRAGMA page_size = 8192; VACUUM');
      expect(file.readAsBytesSync(), isNot(bytes));
      expect(await _hash(file), base);

      for (final sql in [
        "UPDATE hadith_refs SET number = '2'",
        "UPDATE ayah_refs SET ayah = '3'",
        "UPDATE sources SET license = 'başka'",
        "UPDATE topic_aliases SET alias_norm = 'x'",
      ]) {
        final changed = await _write([fullQuestion(), plainQuestion()]);
        sqliteExecute(changed, sql);
        expect(await _hash(changed), isNot(base), reason: sql);
      }
    });
  });
}
