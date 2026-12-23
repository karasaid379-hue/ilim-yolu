import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_offline_data/src/user/user_database.dart'
    show AppMetaCompanion;
import 'package:test/test.dart';

import 'user_support.dart';

void main() {
  late UserDatabase database;
  late DriftDeviceSettingsRepository settings;

  setUp(() {
    database = memoryUserDatabase();
    settings = DriftDeviceSettingsRepository(database);
  });

  Future<void> writeRaw(String key, String value) => database
      .into(database.appMeta)
      .insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));

  test('kayıt yoksa varsayılanlar', () async {
    expect(
      await settings.visualQualityPreference(),
      VisualQualityPreference.auto,
    );
    expect(await settings.autoVisualQuality(), isNull);
    expect(await settings.autoQualityCeiling(), isNull);
    expect(await settings.parentGate(), ParentGateRecord.initial);
    expect(await rowCount(database, 'app_meta'), 0);
  });

  test('görsel kalite tercihi kaydedilir ve geri okunur', () async {
    for (final value in VisualQualityPreference.values) {
      await settings.saveVisualQualityPreference(value);
      expect(await settings.visualQualityPreference(), value);
    }
    expect(await rowCount(database, 'app_meta'), 1);
  });

  test('önceki sürümün kayıtlı kademeleri aynen okunur (göç yok)', () async {
    // Önceki sürüm `device.visual_quality` altına VisualQuality adını
    // yazıyordu.
    expect(AppMetaKeys.visualQuality, 'device.visual_quality');
    for (final (raw, expected) in [
      ('high', VisualQualityPreference.high),
      ('balanced', VisualQualityPreference.balanced),
      ('batterySaver', VisualQualityPreference.batterySaver),
    ]) {
      await writeRaw(AppMetaKeys.visualQuality, raw);
      expect(await settings.visualQualityPreference(), expected, reason: raw);
      expect(expected.fixed?.name, raw);
    }
  });

  test('Otomatik\'in öğrendiği kademe ayrı anahtarda saklanır', () async {
    for (final quality in VisualQuality.values) {
      await settings.saveAutoVisualQuality(quality);
      expect(await settings.autoVisualQuality(), quality);
    }
    // Tercih değişmez (Otomatik kalır).
    expect(
      await settings.visualQualityPreference(),
      VisualQualityPreference.auto,
    );
    await settings.saveVisualQualityPreference(VisualQualityPreference.high);
    expect(await settings.autoVisualQuality(), VisualQuality.batterySaver);
    expect(await rowCount(database, 'app_meta'), 2);
  });

  test('ebeveyn kapısı durumu kaydedilir ve geri okunur', () async {
    const locked = ParentGateRecord(failures: 3, lockedOut: true);
    await settings.saveParentGate(locked);
    expect(await settings.parentGate(), locked);

    await settings.saveParentGate(ParentGateRecord.initial);
    expect(await settings.parentGate(), ParentGateRecord.initial);
    expect(await rowCount(database, 'app_meta'), 2);
  });

  test('bozuk değerler varsayılana düşer', () async {
    await writeRaw(AppMetaKeys.visualQuality, 'yok-boyle-kalite');
    await writeRaw(AppMetaKeys.parentGateFailures, 'abc');
    await writeRaw(AppMetaKeys.parentGateLockedOut, 'evet');
    await writeRaw(AppMetaKeys.visualQualityAuto, 'auto');
    expect(
      await settings.visualQualityPreference(),
      VisualQualityPreference.auto,
    );
    expect(await settings.autoVisualQuality(), isNull);
    expect(await settings.parentGate(), ParentGateRecord.initial);

    await writeRaw(AppMetaKeys.parentGateFailures, '-4');
    expect((await settings.parentGate()).failures, 0);
  });

  test('cihaz ayarları profil silmeden etkilenmez', () async {
    final profiles = DriftProfileRepository(database, clock: FakeClock());
    final profile = await profiles.create(
      name: 'Kukla',
      age: 9,
      avatarId: 'kukla-avatar',
    );
    await settings.saveVisualQualityPreference(
      VisualQualityPreference.batterySaver,
    );
    await settings.saveAutoVisualQuality(VisualQuality.high);
    await profiles.delete(profile.id);
    expect(
      await settings.visualQualityPreference(),
      VisualQualityPreference.batterySaver,
    );
    expect(await settings.autoVisualQuality(), VisualQuality.high);
  });

  test('Otomatik\'in kalıcı tavanı anı ile saklanır (UTC)', () async {
    final ceiling = AutoQualityCeiling(
      tier: VisualQuality.balanced,
      since: DateTime.utc(2026, 12, 15, 9, 30),
    );
    await settings.saveAutoQualityCeiling(ceiling);
    expect(await settings.autoQualityCeiling(), ceiling);
    expect(AppMetaKeys.visualQualityCeiling, 'device.visual_quality_ceiling');
    expect(
      AppMetaKeys.visualQualityCeilingAt,
      'device.visual_quality_ceiling_at',
    );

    // Yerel saatle verilen an da UTC yazılır; yeni iniş eskisinin üstüne.
    final later = AutoQualityCeiling(
      tier: VisualQuality.batterySaver,
      since: DateTime.utc(2026, 12, 16).toLocal(),
    );
    await settings.saveAutoQualityCeiling(later);
    final read = (await settings.autoQualityCeiling())!;
    expect(read, later);
    expect(read.since.isUtc, isTrue);
    expect(await settings.autoVisualQuality(), isNull, reason: 'ayrı anahtar');
  });

  test('tavan kaydı eksik ya da bozuksa yok sayılır', () async {
    await writeRaw(AppMetaKeys.visualQualityCeiling, 'balanced');
    expect(await settings.autoQualityCeiling(), isNull, reason: 'an yok');
    await writeRaw(AppMetaKeys.visualQualityCeilingAt, 'dün');
    expect(await settings.autoQualityCeiling(), isNull, reason: 'an bozuk');
    await writeRaw(AppMetaKeys.visualQualityCeilingAt, '2026-12-15T09:30:00Z');
    await writeRaw(AppMetaKeys.visualQualityCeiling, 'auto');
    expect(await settings.autoQualityCeiling(), isNull, reason: 'kademe');
  });

  test('anahtarlar benzersiz', () {
    expect({
      AppMetaKeys.visualQuality,
      AppMetaKeys.visualQualityAuto,
      AppMetaKeys.visualQualityCeiling,
      AppMetaKeys.visualQualityCeilingAt,
      AppMetaKeys.parentGateFailures,
      AppMetaKeys.parentGateLockedOut,
    }, hasLength(6));
  });
}
