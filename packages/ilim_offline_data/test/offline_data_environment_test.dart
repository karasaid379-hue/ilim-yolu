import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'support.dart';
import 'user_support.dart';

void main() {
  Future<OfflineDataEnvironment> open(
    Directory device,
    FakeAssets assets, {
    bool allowDev = false,
  }) async {
    final environment = await OfflineDataEnvironment.open(
      contentDirectory: Directory.fromUri(device.uri.resolve('content/')),
      userDirectory: Directory.fromUri(device.uri.resolve('user/')),
      readAsset: assets.read,
      allowDev: allowDev,
    );
    addTearDown(environment.close);
    return environment;
  }

  test('paket kurulur, depolar ve kaynak aynı paketi bildirir', () async {
    final device = tempDirectory();
    final assets = await FakeAssets.pack();

    final environment = await open(device, assets);

    expect(
      environment.contentPackState,
      ContentPackState.ready(assets.manifest),
    );
    expect(environment.contentPacks.id, 'installed');
    expect(await environment.contentPacks.latest(), assets.manifest);
    expect(await environment.questions.byIds(['kukla-0001']), hasLength(1));
    expect((await environment.content.topicCatalog()).groups, hasLength(2));
    expect(
      File.fromUri(device.uri.resolve('user/$userDbFileName')).existsSync(),
      isTrue,
    );
  });

  test('kullanıcı verisi kapanıp açılınca korunur', () async {
    final device = tempDirectory();
    final assets = await FakeAssets.pack();
    final first = await OfflineDataEnvironment.open(
      contentDirectory: Directory.fromUri(device.uri.resolve('content/')),
      userDirectory: Directory.fromUri(device.uri.resolve('user/')),
      readAsset: assets.read,
      allowDev: false,
    );
    final profile = await first.profiles.create(
      name: 'Kukla',
      age: 9,
      avatarId: 'a',
    );
    await first.rounds.saveFinished(sampleRound(profileId: profile.id));
    await first.deviceSettings.saveVisualQualityPreference(
      VisualQualityPreference.high,
    );
    await first.deviceSettings.saveAutoVisualQuality(VisualQuality.balanced);
    await first.close();

    final second = await open(device, assets);

    expect(await second.profiles.all(), [profile]);
    expect(
      await second.deviceSettings.visualQualityPreference(),
      VisualQualityPreference.high,
    );
    expect(
      await second.deviceSettings.autoVisualQuality(),
      VisualQuality.balanced,
    );
    expect(await second.rounds.history(profile.id), hasLength(1));
    expect(await second.outbox.pending(), hasLength(1));
  });

  test('reddedilen pakette içerik boştur, kullanıcı verisi çalışır', () async {
    final environment = await open(
      tempDirectory(),
      await FakeAssets.pack(dev: true),
    );

    expect(
      environment.contentPackState,
      const ContentPackState.unavailable(ContentPackProblem.devPackRejected),
    );
    expect(await environment.contentPacks.latest(), isNull);
    expect((await environment.content.topicCatalog()).topics, isEmpty);
    expect(await environment.questions.search('kukla'), isEmpty);
    final profile = await environment.profiles.create(
      name: 'Kukla',
      age: 9,
      avatarId: 'a',
    );
    expect(await environment.profiles.all(), [profile]);
  });

  test('bozuk user.db açılışta hata verir ve dosya silinmez', () async {
    final device = tempDirectory();
    Directory.fromUri(device.uri.resolve('user/')).createSync();
    final file = File.fromUri(device.uri.resolve('user/$userDbFileName'));
    final bytes = List<int>.generate(4096, (i) => i % 251);
    file.writeAsBytesSync(bytes);

    await expectLater(open(device, await FakeAssets.pack()), throwsA(anything));

    expect(file.readAsBytesSync(), bytes);
  });

  test('inMemory boş ve istenen durumda açılır', () async {
    final environment = OfflineDataEnvironment.inMemory();
    addTearDown(environment.close);

    expect(
      environment.contentPackState,
      const ContentPackState.unavailable(ContentPackProblem.missing),
    );
    expect(await environment.profiles.all(), isEmpty);
    expect((await environment.content.topicCatalog()).groups, isEmpty);
  });
}
