// `verify-pack`: klasör, APK ve AAB (ADR 0028).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:icerik_cli/icerik_cli.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'yapay.dart';

const String _apkFolder = 'assets/flutter_assets/assets/content';
const String _aabFolder = 'base/assets/flutter_assets/assets/content';

/// Küçük zip yazıcısı; okuyucu CRC denetlemez.
Uint8List _zip(List<(String, List<int>)> entries, {bool deflate = true}) {
  final body = BytesBuilder();
  final central = BytesBuilder();
  Uint8List record(int size, void Function(ByteData) fill) {
    final data = ByteData(size);
    fill(data);
    return data.buffer.asUint8List();
  }

  for (final (name, content) in entries) {
    final nameBytes = utf8.encode(name);
    final packed = deflate ? ZLibEncoder(raw: true).convert(content) : content;
    final offset = body.length;
    body
      ..add(
        record(30, (d) {
          d
            ..setUint32(0, 0x04034b50, Endian.little)
            ..setUint16(8, deflate ? 8 : 0, Endian.little)
            ..setUint32(18, packed.length, Endian.little)
            ..setUint32(22, content.length, Endian.little)
            ..setUint16(26, nameBytes.length, Endian.little);
        }),
      )
      ..add(nameBytes)
      ..add(packed);
    central
      ..add(
        record(46, (d) {
          d
            ..setUint32(0, 0x02014b50, Endian.little)
            ..setUint16(10, deflate ? 8 : 0, Endian.little)
            ..setUint32(20, packed.length, Endian.little)
            ..setUint32(24, content.length, Endian.little)
            ..setUint16(28, nameBytes.length, Endian.little)
            ..setUint32(42, offset, Endian.little);
        }),
      )
      ..add(nameBytes);
  }
  final centralOffset = body.length;
  final centralBytes = central.takeBytes();
  body
    ..add(centralBytes)
    ..add(
      record(22, (d) {
        d
          ..setUint32(0, 0x06054b50, Endian.little)
          ..setUint16(8, entries.length, Endian.little)
          ..setUint16(10, entries.length, Endian.little)
          ..setUint32(12, centralBytes.length, Endian.little)
          ..setUint32(16, centralOffset, Endian.little);
      }),
    );
  return body.takeBytes();
}

void main() {
  late Directory work;
  late Directory root;
  late ContentReport report;
  late Uint8List manifestBytes;
  late Uint8List databaseBytes;

  setUpAll(() async {
    work = Directory.systemTemp.createTempSync('verify_pack_test');
    root = Directory(p.join(work.path, 'root'))..createSync();
    Directory(p.join(root.path, 'content', 'schema'))
        .createSync(recursive: true);
    for (final name in [
      'konu-agaci.yaml',
      'soru.schema.json',
      'niyet.schema.json',
    ]) {
      File(p.join(root.path, 'content', 'schema', name))
          .writeAsStringSync(repoFile('content/schema/$name'));
    }
    registryIn(root).writeAsStringSync(dummyRegistry);
    Directory(p.join(root.path, 'content', 'sorular')).createSync();
    File(p.join(root.path, 'content', 'sorular', 'yapay.yaml'))
        .writeAsStringSync(syntheticSource());

    final out = Directory(p.join(work.path, 'yayin'));
    final result = await runCli([
      '--root',
      root.path,
      'build',
      '--release',
      '--out',
      out.path,
    ]);
    expect(result.code, exitOk, reason: result.err);
    manifestBytes = File(p.join(out.path, manifestFileName)).readAsBytesSync();
    databaseBytes = File(p.join(out.path, contentDbFileName)).readAsBytesSync();
    report = checkContent(root);
  });

  tearDownAll(() => work.deleteSync(recursive: true));

  Map<String, Object?> manifestJson([List<int>? bytes]) =>
      jsonDecode(utf8.decode(bytes ?? manifestBytes)) as Map<String, Object?>;

  Uint8List encode(Map<String, Object?> json) =>
      Uint8List.fromList(utf8.encode(jsonEncode(json)));

  Directory folder(List<int> manifest, List<int> database) {
    final directory = tempDirectory();
    File(p.join(directory.path, manifestFileName)).writeAsBytesSync(manifest);
    File(p.join(directory.path, contentDbFileName)).writeAsBytesSync(database);
    return directory;
  }

  File archive(String name, List<(String, List<int>)> entries) =>
      File(p.join(tempDirectory().path, name))..writeAsBytesSync(_zip(entries));

  /// Üç hedef biçimi: klasör, APK, AAB.
  Map<String, String> targets(List<int> manifest, List<int> database) => {
    'klasör': folder(manifest, database).path,
    for (final (kind, name, prefix) in [
      ('apk', 'a.apk', _apkFolder),
      ('aab', 'a.aab', _aabFolder),
    ])
      kind: archive(name, [
        ('classes.dex', [1, 2, 3]),
        ('assets/flutter_assets/FontManifest.json', utf8.encode('[]')),
        ('$prefix/$manifestFileName', manifest),
        ('$prefix/$contentDbFileName', database),
      ]).path,
  };

  /// Her üç biçimde [messages] nedenleriyle reddedilir. Eşikler karşılandığı
  /// için hiçbir ret yalnız eşik yüzünden olamaz.
  Future<void> expectRejected(
    List<int> manifest,
    List<int> database,
    List<String> messages,
  ) async {
    for (final MapEntry(key: kind, value: target) in targets(
      manifest,
      database,
    ).entries) {
      final result = await verifyPack(target, report);
      final all = result.problems.join('\n');
      for (final message in messages) {
        expect(all, contains(message), reason: kind);
      }
      expect(all, isNot(contains('yayın eşiği')), reason: kind);
      expect(all, isNot(contains('fidan sınırı')), reason: kind);
    }
  }

  /// Veritabanını [sql] ile oynar; bildirimin dosya özetini de uydurur.
  (Uint8List, Uint8List) tampered(String sql) {
    final file = File(p.join(tempDirectory().path, contentDbFileName))
      ..writeAsBytesSync(databaseBytes);
    sqlite3.open(file.path)
      ..execute(sql)
      ..close();
    final bytes = file.readAsBytesSync();
    return (
      encode({...manifestJson(), 'sha256': '${sha256.convert(bytes)}'}),
      bytes,
    );
  }

  /// content/ ile aynı ağaçtan, verilen kayıtlarla ayrı bir paket.
  Future<(Uint8List, Uint8List)> built(
    List<ParsedQuestion> questions, {
    bool includeDrafts = false,
    bool trial = false,
  }) async {
    final out = tempDirectory();
    await buildPack(
      catalog: report.tree!.catalog,
      questions: questions,
      out: out,
      includeDrafts: includeDrafts,
      packVersion: defaultPackVersion,
      createdAt: DateTime.utc(2026),
      sources: report.sources,
      trial: trial,
    );
    return (
      File(p.join(out.path, manifestFileName)).readAsBytesSync(),
      File(p.join(out.path, contentDbFileName)).readAsBytesSync(),
    );
  }

  test('yayın paketi üç biçimde de kabul edilir (CLI)', () async {
    for (final MapEntry(key: kind, value: target) in targets(
      manifestBytes,
      databaseBytes,
    ).entries) {
      final result = await runCli(['--root', root.path, 'verify-pack', target]);
      expect(result.code, exitOk, reason: '$kind ${result.err}');
      expect(result.out, contains('300 onaylı soru'));
    }
  });

  test('sıkıştırılmadan saklanan girdi de okunur', () async {
    final file = File(p.join(tempDirectory().path, 'b.apk'))
      ..writeAsBytesSync(
        _zip([
          ('$_apkFolder/$manifestFileName', manifestBytes),
          ('$_apkFolder/$contentDbFileName', databaseBytes),
        ], deflate: false),
      );
    expect((await verifyPack(file.path, report)).problems, isEmpty);
  });

  test('geliştirme paketi reddedilir', () async {
    final (manifest, database) = await built(
      report.questions,
      includeDrafts: true,
    );
    await expectRejected(manifest, database, ['(dev)', 'pack_meta']);
  });

  test('manifestte dev=false yazılmış geliştirme paketi reddedilir', () async {
    final (manifest, database) = await built(
      report.questions,
      includeDrafts: true,
    );
    await expectRejected(
      encode({...manifestJson(manifest), 'dev': false}),
      database,
      ['geliştirme paketi olarak işaretli'],
    );
  });

  test('deneme paketi reddedilir (işaret silinse de)', () async {
    final (manifest, database) = await built(report.questions, trial: true);
    await expectRejected(manifest, database, ['(trial)']);
    await expectRejected(
      encode({...manifestJson(manifest), 'trial': false}),
      database,
      ['deneme paketi olarak işaretli'],
    );
  });

  test('oynanmış veritabanı: dosya özeti', () async {
    final (_, database) = tampered(
      "UPDATE questions SET text = 'başka metin' WHERE id = 'namaz-0001'",
    );
    await expectRejected(manifestBytes, database, ['sha256']);
  });

  test('oynanmış veritabanı: özet uydurulsa da içerik yakalanır', () async {
    final (manifest, database) = tampered(
      "UPDATE questions SET answer_index = 1 WHERE id = 'namaz-0001'",
    );
    await expectRejected(manifest, database, [
      'contentHash veritabanı içeriğiyle uyuşmuyor',
      'contentHash content/ ile uyuşmuyor',
    ]);
  });

  test('bütün özetler yeniden yazılsa da content/ yakalar', () async {
    final questions = [...report.questions];
    final record = {...questions.first.data, 'aciklama': 'Başka açıklama.'};
    questions[0] = parsedRecord(record);
    final (manifest, database) = await built(questions);
    await expectRejected(manifest, database, [
      'contentHash content/ ile uyuşmuyor',
    ]);
  });

  test('yanlış contentHash', () async {
    await expectRejected(
      encode({...manifestJson(), 'contentHash': '0' * 64}),
      databaseBytes,
      ['contentHash veritabanı içeriğiyle uyuşmuyor'],
    );
  });

  test('oynanmış kimlik listesi', () async {
    final ids = (manifestJson()['approvedQuestionIds']! as List<Object?>)
        .cast<String>();
    for (final (changed, message) in [
      (ids.sublist(1), 'olmayan: esaslar'),
      ([...ids, 'zzz-0001'], 'zzz-0001'),
      (ids.reversed.toList(), 'sıralı değil'),
    ]) {
      await expectRejected(
        encode({...manifestJson(), 'approvedQuestionIds': changed}),
        databaseBytes,
        [
          message == 'olmayan: esaslar'
              ? 'manifest approvedQuestionIds'
              : message,
        ],
      );
    }
  });

  test('tek taslak soru', () async {
    final (manifest, database) = await built([
      ...report.questions,
      parsedRecord({...syntheticRecord(300), 'durum': 'taslak'}),
    ]);
    await expectRejected(manifest, database, [
      'onaylı olmayan soru var: namaz-0301',
      'content/ onaylıları içinde olmayan: namaz-0301',
    ]);
  });

  test('content/ içindeki onaylı bir soru pakette yoksa', () async {
    // Yerine aynı kovalarda başka bir soru konur; sayımlar aynı kalır.
    final (manifest, database) = await built([
      parsedRecord({...syntheticRecord(0), 'id': 'namaz-0999'}),
      ...report.questions.where((q) => q.id != 'namaz-0001'),
    ]);
    await expectRejected(manifest, database, [
      'content/ onaylıları içinde olup veritabanı içinde olmayan: namaz-0001',
      'veritabanı içinde olup content/ onaylıları içinde olmayan: namaz-0999',
    ]);
  });

  group('yayın eşikleri', () {
    /// [records] ile content/ ve ondan düz `build` ile üretilen paket; tek
    /// kusur eşik olabilir.
    Future<(ContentReport, Uint8List, Uint8List)> ownPack(
      List<Map<String, Object?>> records,
    ) async {
      final directory = tempRoot(syntheticSource(records));
      final out = tempDirectory();
      final result = await runCli([
        '--root',
        directory.path,
        'build',
        '--out',
        out.path,
      ]);
      expect(result.code, exitOk, reason: result.err);
      return (
        checkContent(directory),
        File(p.join(out.path, manifestFileName)).readAsBytesSync(),
        File(p.join(out.path, contentDbFileName)).readAsBytesSync(),
      );
    }

    test('0 sorulu yayın paketi reddedilir', () async {
      final (content, manifest, database) = await ownPack([
        {...syntheticRecord(0), 'durum': 'taslak'},
      ]);
      for (final MapEntry(key: kind, value: target) in targets(
        manifest,
        database,
      ).entries) {
        final result = await verifyPack(target, content);
        expect(result.problems, hasLength(27), reason: kind);
        expect(
          result.problems,
          contains('yayın eşiği: toplam onaylı soru 0/300'),
        );
        expect(
          result.problems.every((line) => line.startsWith('yayın eşiği: ')),
          isTrue,
        );
      }
    });

    test('eşiğin bir altı reddedilir; bildirim sayısı işe yaramaz', () async {
      final (content, manifest, database) = await ownPack(
        syntheticRecords().sublist(0, 299),
      );
      for (final MapEntry(key: kind, value: target) in targets(
        manifest,
        database,
      ).entries) {
        expect((await verifyPack(target, content)).problems, [
          'yayın eşiği: toplam onaylı soru 299/300',
        ], reason: kind);
      }
      final faked = folder(
        encode({...manifestJson(manifest), 'questionCount': 300}),
        database,
      );
      expect(
        (await verifyPack(faked.path, content)).problems,
        contains('yayın eşiği: toplam onaylı soru 299/300'),
      );
    });

    test('fidan sınırı paketteki satırdan denetlenir', () async {
      final (manifest, database) = tampered(
        'UPDATE questions SET choices_json = \'["1","2","3","4"]\' '
        "WHERE id = 'namaz-0001'",
      );
      final result = await verifyPack(folder(manifest, database).path, report);
      expect(result.problems, contains('fidan sınırı: namaz-0001 4 şık (2–3)'));
    });

    test('bozuk satır okunamaz sayılır', () async {
      final (manifest, database) = tampered(
        "UPDATE questions SET choices_json = '{}' WHERE id = 'namaz-0001'",
      );
      await expectRejected(manifest, database, ['namaz-0001: satır bozuk']);
    });
  });

  test('sayım ve künye alanları oynanmışsa', () async {
    await expectRejected(
      encode({
        ...manifestJson(),
        'sources': <Object>[],
        'contentLocale': 'en',
        'questionCount': 301,
        'packVersion': '9.9.9',
      }),
      databaseBytes,
      ['sources', 'contentLocale', 'soru sayısı', 'paket sürümü'],
    );
  });

  test('eski biçim, bozuk manifest ve bozuk veritabanı', () async {
    final old = manifestJson();
    await expectRejected(
      encode({
        for (final key in [
          'packVersion',
          'schemaVersion',
          'questionCount',
          'sha256',
          'createdAt',
          'dev',
        ])
          key: old[key],
      }),
      databaseBytes,
      ['eski biçimde'],
    );
    await expectRejected(utf8.encode('['), databaseBytes, ['okunamadı']);
    await expectRejected(utf8.encode('[]'), databaseBytes, ['nesne değil']);
    await expectRejected(manifestBytes, [1, 2, 3], ['content.db okunamadı']);
    final (manifest, database) = tampered('PRAGMA user_version = 9');
    await expectRejected(manifest, database, ['şema sürümü tanınmıyor']);
  });

  test('content/ hatalıysa reddedilir', () async {
    final broken = checkContent(tempRoot('- kukla\n'));
    final result = await verifyPack(
      folder(manifestBytes, databaseBytes).path,
      broken,
    );
    expect(result.problems.join(), contains('content/ doğrulanamıyor'));
  });

  group('paket bulma', () {
    Future<String> problem(String target) async =>
        (await verifyPack(target, report)).problems.single;

    test('hiç paket yoksa', () async {
      expect(await problem(tempDirectory().path), contains('paketi yok'));
      final apk = archive('c.apk', [
        ('classes.dex', [1]),
      ]);
      expect(await problem(apk.path), contains('paketi yok'));
    });

    test('birden çok paket varsa', () async {
      final apk = archive('d.apk', [
        ('$_apkFolder/$manifestFileName', manifestBytes),
        ('$_apkFolder/$contentDbFileName', databaseBytes),
        ('assets/ikinci/$contentDbFileName', databaseBytes),
      ]);
      expect(await problem(apk.path), contains('birden çok'));
      // Aynı adlı iki girdi.
      final twice = archive('e.apk', [
        ('$_apkFolder/$manifestFileName', manifestBytes),
        ('$_apkFolder/$contentDbFileName', databaseBytes),
        ('$_apkFolder/$contentDbFileName', databaseBytes),
      ]);
      expect(await problem(twice.path), contains('birden çok'));
    });

    test('paket yarımsa', () async {
      final apk = archive('f.apk', [
        ('$_apkFolder/$manifestFileName', manifestBytes),
      ]);
      expect(await problem(apk.path), contains('paket eksik'));
    });

    test('hedef klasör, apk ya da aab değilse ve zip bozuksa', () async {
      expect(await problem('olmayan.apk'), contains('değil'));
      final text = File(p.join(tempDirectory().path, 'a.txt'))
        ..writeAsStringSync('x');
      expect(await problem(text.path), contains('değil'));
      final broken = File(p.join(tempDirectory().path, 'g.apk'))
        ..writeAsBytesSync(List.filled(100, 7));
      expect(await problem(broken.path), contains('dizin sonu'));
      final short = File(p.join(tempDirectory().path, 'h.apk'))
        ..writeAsBytesSync([1, 2]);
      expect(await problem(short.path), contains('dizin sonu'));
    });

    test('hedef verilmezse kullanım hatası', () async {
      final result = await runCli(['--root', root.path, 'verify-pack']);
      expect(result.code, exitUsage);
    });
  });

  test('zip okuyucu bozuk girdileri reddeder', () {
    final good = _zip([
      ('a', [1, 2, 3, 4]),
    ], deflate: false);
    final central = good.length - 22 - 47;
    ZipReader corrupted(int at, int value) {
      final bytes = Uint8List.fromList(good);
      ByteData.sublistView(bytes).setUint32(at, value, Endian.little);
      return ZipReader(bytes);
    }

    void expectBad(void Function() action) =>
        expect(action, throwsFormatException);

    // Merkezî dizin imzası, ZIP64 ve ad uzunluğu.
    expectBad(() => corrupted(central, 0));
    expectBad(() => corrupted(good.length - 6, 0xFFFFFFFF));
    expectBad(() => corrupted(central + 28, 0xFFFF));
    for (final (at, value) in [
      (0, 0), // yerel başlık
      (central + 10, 99), // sıkıştırma yöntemi
      (central + 20, 4000), // kesik veri
      (central + 24, 5), // boyut
    ]) {
      final zip = corrupted(at, value);
      expectBad(() => zip.read(zip.entries.single));
    }
  });
}
