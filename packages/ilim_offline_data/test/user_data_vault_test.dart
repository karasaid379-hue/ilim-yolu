// Kenara alma, silme, kesinti ve "en çok bir eski kopya" kuralı.
import 'dart:io';

import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'support.dart';

const _files = ['user.db', 'user.db-journal', 'user.db-wal', 'user.db-shm'];

void main() {
  late Directory root;
  late UserDataVault vault;

  setUp(() {
    root = tempDirectory();
    vault = UserDataVault(root);
  });

  /// Canlı klasöre [mark] içerikli dosyalar koyar.
  void seed(String mark) {
    vault.userDirectory.createSync();
    for (final name in _files) {
      fileIn(vault.userDirectory, name).writeAsStringSync('$mark:$name');
    }
  }

  List<String> names(Directory directory) => directory.existsSync()
      ? (directory.listSync().map((e) => e.uri.pathSegments.last).toList()
          ..sort())
      : const [];

  List<String> folders() =>
      root
          .listSync()
          .map((e) => e.uri.pathSegments.reversed.elementAt(1))
          .toList()
        ..sort();

  String read(Directory directory, String name) =>
      fileIn(directory, name).readAsStringSync();

  test('kenara alma ve kaldırma bozukluk işaretini de kaldırır; eski '
      'kopyayı kaldırmak kaldırmaz', () async {
    for (final reset in <Future<void> Function()>[
      vault.setAside,
      vault.discardCurrent,
    ]) {
      seed('canlı');
      vault.suspicion.mark();
      await vault.discardOldCopy();
      expect(vault.suspicion.isSet, isTrue);

      await reset();

      expect(vault.suspicion.isSet, isFalse);
      expect(folders(), isNot(contains(UserDataSuspicion.directoryName)));
    }
    // Canlı klasör zaten yoksa da işaret kalmaz.
    vault.suspicion.mark();
    await vault.setAside();
    expect(vault.suspicion.isSet, isFalse);
  });

  test('silinmeyi bekleyen klasörler: canlı verinin ve eski kopyanınki', () {
    // Uygulama bu listeyi iOS yedeğinden hariç tutmak için kullanır.
    expect(
      vault.pendingDirectories
          .map((d) => d.uri.pathSegments.reversed.elementAt(1))
          .toList(),
      ['user.deleting', 'user_old.deleting'],
    );
    for (final directory in vault.pendingDirectories) {
      expect(directory.parent.path, root.path);
      expect(directory.existsSync(), isFalse);
    }
  });

  test(
    'kenara alma veritabanını günlük, WAL ve SHM ile birlikte taşır',
    () async {
      seed('ilk');

      expect(vault.hasOldCopy, isFalse);
      await vault.setAside();

      expect(vault.hasOldCopy, isTrue);
      expect(vault.userDirectory.existsSync(), isFalse);
      expect(names(vault.oldDirectory), [..._files]..sort());
      for (final name in _files) {
        expect(read(vault.oldDirectory, name), 'ilk:$name');
      }
    },
  );

  test(
    'ikinci kez: onaysız hiçbir şeye dokunmaz; onayla tek kopya kalır',
    () async {
      seed('ilk');
      await vault.setAside();
      seed('ikinci');

      await expectLater(vault.setAside(), throwsStateError);
      expect(read(vault.oldDirectory, 'user.db'), 'ilk:user.db');
      expect(read(vault.userDirectory, 'user.db'), 'ikinci:user.db');

      await vault.setAside(replaceOld: true);

      expect(read(vault.oldDirectory, 'user.db'), 'ikinci:user.db');
      expect(folders(), ['user_old']);
    },
  );

  test('canlı veri yoksa kenara alma bir şey yapmaz', () async {
    await vault.setAside();

    expect(folders(), isEmpty);
  });

  test('silmeden sonra hiçbir dosya yok ve açılamaz', () async {
    seed('ilk');
    await vault.setAside();
    seed('ikinci');

    await vault.discardOldCopy();
    await vault.discardCurrent();
    // Olmayan klasörü silmek hata değildir.
    await vault.discardOldCopy();

    expect(folders(), isEmpty);
    for (final directory in [vault.userDirectory, vault.oldDirectory]) {
      for (final name in _files) {
        final file = fileIn(directory, name);
        expect(file.existsSync(), isFalse);
        expect(file.openSync, throwsA(isA<FileSystemException>()));
      }
    }
  });

  test('yarıda kalan silme sonraki açılışta tamamlanır; eski kopya geri '
      'görünmez', () async {
    for (final discard in ['old', 'current']) {
      seed(discard);
      if (discard == 'old') await vault.setAside();
      final interrupted = UserDataVault(
        root,
        checkpoint: (step) => throw StateError('kesildi'),
      );

      await expectLater(
        discard == 'old'
            ? interrupted.discardOldCopy()
            : interrupted.discardCurrent(),
        throwsStateError,
      );
      // Klasör geri görünmez; silinemeyen veri yine de "var" sayılır.
      expect(vault.oldDirectory.existsSync(), isFalse);
      expect(vault.hasOldCopy, discard == 'old');
      expect(vault.hasRemovableData, isTrue);
      expect(folders(), hasLength(1));
      expect(
        folders().single,
        discard == 'old' ? 'user_old.deleting' : 'user.deleting',
      );

      await UserDataVault(root).finishPending();
      expect(folders(), isEmpty);
    }
  });

  for (final (name, trash) in [
    ('eski kopya', 'user_old.deleting'),
    ('canlı veri', 'user.deleting'),
  ]) {
    test('$name: ilk silme düşerse ikinci deneme siler; o da düşerse hata '
        'verir ve veri görünür kalır', () async {
      seed('ilk');
      final old = trash.startsWith('user_old');
      if (old) await vault.setAside();
      final locked = UserDataVault(
        root,
        checkpoint: (step) => throw const FileSystemException('kilitli'),
      );
      Future<void> discard(UserDataVault on) =>
          old ? on.discardOldCopy() : on.discardCurrent();

      await expectLater(discard(locked), throwsA(isA<FileSystemException>()));
      await expectLater(discard(locked), throwsA(isA<FileSystemException>()));
      await expectLater(
        locked.discardLeftovers(),
        throwsA(isA<FileSystemException>()),
      );
      expect(folders(), [trash]);
      expect(vault.hasOldCopy, old);
      expect(vault.hasRemovableData, isTrue);

      await discard(vault);

      expect(folders(), isEmpty);
      expect(vault.hasRemovableData, isFalse);
    });
  }

  test('yarım kalanları kaldırmak canlı veriye dokunmaz', () async {
    seed('canlı');
    Directory('${root.path}/user.deleting').createSync();
    Directory('${root.path}/user_old.deleting').createSync();

    await vault.discardLeftovers();

    expect(folders(), ['user']);
    expect(read(vault.userDirectory, 'user.db'), 'canlı:user.db');
  });

  test('silinemeyen eski kopya varken ikinci kenara alma onay ister', () async {
    seed('canlı');
    Directory('${root.path}/user_old.deleting').createSync();
    final locked = UserDataVault(
      root,
      checkpoint: (step) => throw const FileSystemException('kilitli'),
    );

    await expectLater(locked.setAside(), throwsStateError);
    await expectLater(
      locked.setAside(replaceOld: true),
      throwsA(isA<FileSystemException>()),
    );

    expect(folders(), ['user', 'user_old.deleting']);
  });

  test('tamamlanamayan silme hata atmaz, sonraki açılışa kalır', () async {
    Directory('${root.path}/user.deleting').createSync();
    Directory('${root.path}/user_old.deleting').createSync();
    final steps = <VaultStep>[];
    final locked = UserDataVault(
      root,
      checkpoint: (step) {
        steps.add(step);
        if (steps.length == 1) throw const FileSystemException('kilitli');
      },
    );

    await locked.finishPending();

    // İlki kaldı, ikincisi yine de silindi.
    expect(steps, List.filled(2, VaultStep.finishingDeletion));
    expect(folders(), ['user.deleting']);
    await UserDataVault(root).finishPending();
    expect(folders(), isEmpty);
  });

  test('önceki yarım silme yeni silmeyi engellemez', () async {
    Directory('${root.path}/user_old.deleting').createSync();
    fileIn(
      Directory('${root.path}/user_old.deleting'),
      'user.db',
    ).writeAsStringSync('artık');
    seed('ilk');
    await vault.setAside();
    Directory('${root.path}/user_old.deleting').createSync();

    await vault.discardOldCopy();

    expect(folders(), isEmpty);
  });

  test('kesinti: eski kopya silinip taşıma yapılmadan kalırsa canlı veri '
      'durur', () async {
    seed('ilk');
    await vault.setAside();
    seed('ikinci');
    final interrupted = UserDataVault(
      root,
      checkpoint: (step) => throw StateError('kesildi'),
    );

    await expectLater(interrupted.setAside(replaceOld: true), throwsStateError);

    expect(read(vault.userDirectory, 'user.db'), 'ikinci:user.db');
    await UserDataVault(root).finishPending();
    expect(folders(), ['user']);
  });

  test('gerçek akış: bozuk dosya kenara alınır, yeni veritabanı kurulur, '
      'eski baytlar aynen durur', () async {
    final assets = await FakeAssets.pack();
    Future<OfflineDataEnvironment> open() => OfflineDataEnvironment.open(
      contentDirectory: Directory.fromUri(root.uri.resolve('content/')),
      userDirectory: vault.userDirectory,
      readAsset: assets.read,
      allowDev: false,
    );
    vault.userDirectory.createSync();
    final bytes = List<int>.generate(4096, (i) => i % 251);
    fileIn(vault.userDirectory, userDbFileName).writeAsBytesSync(bytes);
    await expectLater(open(), throwsA(isA<UserDataException>()));

    await vault.setAside();
    final environment = await open();
    addTearDown(environment.close);

    expect(await environment.profiles.all(), isEmpty);
    expect(fileIn(vault.oldDirectory, userDbFileName).readAsBytesSync(), bytes);
  });
}
