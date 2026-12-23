import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_yolu/data/device_data.dart';

/// Listelenirken hata veren klasör.
final class _Unlistable implements Directory {
  @override
  String get path => 'kukla';

  @override
  bool existsSync() => true;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw const FileSystemException('kukla');
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  void mockBackupChannel(Future<Object?> Function(MethodCall call) handler) {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      backupChannel,
      handler,
    );
    addTearDown(
      () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
        backupChannel,
        null,
      ),
    );
  }

  Directory content() {
    final root = Directory.systemTemp.createTempSync('ilim_yolu_yedek');
    addTearDown(() => root.deleteSync(recursive: true));
    final directory = Directory.fromUri(root.uri.resolve('content/'))
      ..createSync();
    File.fromUri(directory.uri.resolve('content.db')).writeAsStringSync('a');
    return directory;
  }

  /// [files] içindeki asset anahtarlarını sunar; istenen anahtarları döndürür.
  List<String> mockAssets(Map<String, List<int>> files) {
    final requested = <String>[];
    binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', (
      message,
    ) async {
      final key = utf8.decode(Uint8List.sublistView(message!));
      requested.add(key);
      final bytes = files[key];
      return bytes == null
          ? null
          : ByteData.sublistView(Uint8List.fromList(bytes));
    });
    addTearDown(
      () => binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        null,
      ),
    );
    return requested;
  }

  test('paket dosyası assets/content/ altından okunur', () async {
    final requested = mockAssets({
      'assets/content/content.db': [1, 2, 3],
    });

    expect(await readBundledPack('content.db'), [1, 2, 3]);
    expect(requested, ['assets/content/content.db']);
  });

  test('uygulamayla gelmeyen paket dosyası null döner', () async {
    expect(await readBundledPack('yok.bin'), isNull);
  });

  group('cihaz ortamı', () {
    setUp(() {
      final support = Directory.systemTemp.createTempSync('ilim_yolu_destek');
      addTearDown(() => support.deleteSync(recursive: true));
      const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        pathProvider,
        (call) async => support.path,
      );
      addTearDown(
        () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
          pathProvider,
          null,
        ),
      );
      // Yalnızca bildirim: paket kabul edilirse sıra veritabanına gelir.
      final manifest = ContentPackManifest(
        packVersion: '9.9.9',
        schemaVersion: contentSchemaVersion,
        questionCount: 0,
        sha256: '0' * 64,
        createdAt: DateTime.utc(2026),
        dev: true,
      );
      mockAssets({
        'assets/content/$manifestFileName': utf8.encode(
          jsonEncode(manifest.toJson()),
        ),
      });
    });

    for (final (name, releaseMode, problem) in [
      (
        'release yapısında geliştirme paketi reddedilir',
        true,
        ContentPackProblem.devPackRejected,
      ),
      // Paket kabul edilir; veritabanı dosyası verilmediği için "yok" olur.
      (
        'release olmayan yapıda geliştirme paketi reddedilmez',
        false,
        ContentPackProblem.missing,
      ),
    ]) {
      test(name, () async {
        final environment = await openDeviceData(releaseMode: releaseMode);
        addTearDown(environment.close);

        expect(
          environment.contentPackState,
          ContentPackState.unavailable(problem),
        );
      });
    }
  });

  test('eski kopya ve yarım silme klasörleri yedekten hariç tutulur', () {
    final vault = UserDataVault(Directory('kukla'));

    expect(
      backupExcludedDirectories(vault).map((d) => d.path),
      containsAll([
        vault.userDirectory.path,
        vault.oldDirectory.path,
        ...vault.pendingDirectories.map((d) => d.path),
      ]),
    );
    expect(backupExcludedDirectories(vault), hasLength(5));
  });

  test('bozuk user.db açılışta bozukluk bildirir; dosya değişmez; yarım silme '
      'tamamlanır', () async {
    final support = Directory.systemTemp.createTempSync('ilim_yolu_destek');
    addTearDown(() => support.deleteSync(recursive: true));
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      pathProvider,
      (call) async => support.path,
    );
    addTearDown(
      () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
        pathProvider,
        null,
      ),
    );
    mockAssets({});
    final vault = await openDeviceVault();
    vault.userDirectory.createSync();
    final file = File.fromUri(vault.userDirectory.uri.resolve(userDbFileName));
    final bytes = List<int>.generate(4096, (i) => i % 251);
    file.writeAsBytesSync(bytes);
    final trash = Directory.fromUri(support.uri.resolve('user_old.deleting/'))
      ..createSync();

    // iOS yolu: yedek işareti kanalı hata verse de bozukluk bildirilir.
    var marks = 0;
    mockBackupChannel((call) async {
      marks++;
      throw PlatformException(code: 'yedek');
    });

    await expectLater(
      openDeviceData(ios: true),
      throwsA(
        isA<UserDataException>().having(
          (e) => e.problem,
          'problem',
          UserDataProblem.corrupt,
        ),
      ),
    );

    expect(file.readAsBytesSync(), bytes);
    expect(trash.existsSync(), isFalse);
    expect(marks, 1);
  });

  test('yedekten hariç tutmaya dizin ve dosyalar gönderilir', () async {
    final directory = content();
    final missing = Directory.fromUri(directory.uri.resolve('yok/'));
    MethodCall? received;
    mockBackupChannel((call) async {
      received = call;
      return null;
    });

    await excludeFromBackup([directory, missing]);

    expect(received!.method, 'haricTut');
    final paths = (received!.arguments as List<Object?>).cast<String>();
    expect(paths, hasLength(2));
    expect(paths.first, directory.path);
    expect(paths.last, endsWith('content.db'));
  });

  test('klasör listelenemezse hata atmaz', () async {
    await expectLater(excludeFromBackup([_Unlistable()]), completes);
  });

  test('kanal yoksa açılış sürer', () async {
    await expectLater(excludeFromBackup([content()]), completes);
  });

  test('kanal hata verirse açılış sürer', () async {
    mockBackupChannel((call) async => throw PlatformException(code: 'yedek'));

    await expectLater(excludeFromBackup([content()]), completes);
  });
}
