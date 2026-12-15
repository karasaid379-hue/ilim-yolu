/// Cihaz ayarları deposu (user.db `app_meta`).
library;

import 'package:ilim_core/ilim_core.dart';

// Üretilen tablo sınıfı ilim_core'daki ProfileSettings ile aynı adda.
import 'user_database.dart' hide ProfileSettings;

/// `app_meta` anahtarları. Değerler metin olarak saklanır.
abstract final class AppMetaKeys {
  /// Görsel kalite tercihi (`VisualQualityPreference` adı: `auto`, `high`,
  /// `balanced`, `batterySaver`). Anahtar ve el ile seçilen kademelerin
  /// adları önceki sürümle aynıdır.
  static const String visualQuality = 'device.visual_quality';

  /// "Otomatik"in öğrendiği kademe (`VisualQuality` adı).
  static const String visualQualityAuto = 'device.visual_quality_auto';

  /// "Otomatik"in kalıcı tavanı (`VisualQuality` adı); bir kademeden inilince
  /// yazılır.
  static const String visualQualityCeiling = 'device.visual_quality_ceiling';

  /// Tavanın yazıldığı an (UTC, ISO 8601); bekleme süresi buradan ölçülür.
  static const String visualQualityCeilingAt =
      'device.visual_quality_ceiling_at';

  /// Ebeveyn kapısında art arda yanlış sayısı.
  static const String parentGateFailures = 'parent_gate.failures';

  /// Ebeveyn kapısında bekleme sürüyor mu (`1` / `0`). Bekleme süresinin
  /// kendisi saklanmaz: yeniden açılışta tam baştan başlar.
  static const String parentGateLockedOut = 'parent_gate.locked_out';
}

/// [DeviceSettingsRepository] uygulaması. Göç gerektirmez.
final class DriftDeviceSettingsRepository implements DeviceSettingsRepository {
  /// Bir depo oluşturur.
  DriftDeviceSettingsRepository(this._database);

  final UserDatabase _database;

  Future<String?> _read(String key) async {
    final query = _database.select(_database.appMeta)
      ..where((m) => m.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  }

  Future<void> _write(String key, String value) => _database
      .into(_database.appMeta)
      .insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));

  @override
  Future<VisualQualityPreference> visualQualityPreference() async =>
      VisualQualityPreference.tryParse(
        await _read(AppMetaKeys.visualQuality),
      ) ??
      VisualQualityPreference.auto;

  @override
  Future<void> saveVisualQualityPreference(VisualQualityPreference value) =>
      _write(AppMetaKeys.visualQuality, value.name);

  @override
  Future<VisualQuality?> autoVisualQuality() async =>
      VisualQuality.tryParse(await _read(AppMetaKeys.visualQualityAuto));

  @override
  Future<void> saveAutoVisualQuality(VisualQuality quality) =>
      _write(AppMetaKeys.visualQualityAuto, quality.name);

  @override
  Future<AutoQualityCeiling?> autoQualityCeiling() async {
    final tier = VisualQuality.tryParse(
      await _read(AppMetaKeys.visualQualityCeiling),
    );
    final since = DateTime.tryParse(
      await _read(AppMetaKeys.visualQualityCeilingAt) ?? '',
    );
    if (tier == null || since == null) return null;
    return AutoQualityCeiling(tier: tier, since: since.toUtc());
  }

  @override
  Future<void> saveAutoQualityCeiling(AutoQualityCeiling ceiling) =>
      _database.transaction(() async {
        await _write(AppMetaKeys.visualQualityCeiling, ceiling.tier.name);
        await _write(
          AppMetaKeys.visualQualityCeilingAt,
          ceiling.since.toUtc().toIso8601String(),
        );
      });

  @override
  Future<ParentGateRecord> parentGate() async {
    final failures = int.tryParse(
      await _read(AppMetaKeys.parentGateFailures) ?? '',
    );
    final lockedOut = await _read(AppMetaKeys.parentGateLockedOut) == '1';
    return ParentGateRecord(
      failures: failures == null || failures < 0 ? 0 : failures,
      lockedOut: lockedOut,
    );
  }

  @override
  Future<void> saveParentGate(ParentGateRecord record) =>
      _database.transaction(() async {
        await _write(AppMetaKeys.parentGateFailures, '${record.failures}');
        await _write(
          AppMetaKeys.parentGateLockedOut,
          record.lockedOut ? '1' : '0',
        );
      });
}
