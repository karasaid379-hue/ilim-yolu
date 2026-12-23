/// Veritabanı açılamadığında ebeveyn kapısının kalıcı durumu.
library;

import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';

/// Kurtarma ekranının ebeveyn kapısı deposu: kapı normalde durumunu
/// user.db'de tutar, oysa bu ekran veritabanı açılmadan çalışır.
///
/// Durum [file] içindedir; `user/` klasörünün dışında olmalıdır ki veri
/// kenara alınınca ya da silinince bekleme sıfırlanmasın. Dosya yoksa
/// başlangıç durumudur (silmek için uygulama verisini temizlemek gerekir, o da
/// bütün kayıtları siler). Dosya okunamıyorsa kapı kilitli sayılır. Başlangıç
/// durumu dosya silinerek yazılır; böylece dolu diskte doğru cevap takılmaz.
///
/// Yalnız [parentGate] ve [saveParentGate] anlamlıdır; görsel ayarlar bu
/// ekranda yoktur.
final class FileParentGateStore implements DeviceSettingsRepository {
  /// [file] üzerinde bir depo.
  FileParentGateStore(this.file);

  /// Durum dosyası.
  final File file;

  @override
  Future<ParentGateRecord> parentGate() async {
    if (!file.existsSync()) return ParentGateRecord.initial;
    try {
      final json = jsonDecode(await file.readAsString());
      if (json case {'failures': final int failures, 'locked': final bool l}
          when failures >= 0) {
        return ParentGateRecord(failures: failures, lockedOut: l);
      }
    } on FormatException {
      // Aşağıda kilitli sayılır.
    } on FileSystemException {
      // Aşağıda kilitli sayılır.
    }
    return const ParentGateRecord(
      failures: ParentGateLogic.maxFailures,
      lockedOut: true,
    );
  }

  @override
  Future<void> saveParentGate(ParentGateRecord record) async {
    if (record == ParentGateRecord.initial) {
      if (file.existsSync()) await file.delete();
      return;
    }
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(
      jsonEncode({'failures': record.failures, 'locked': record.lockedOut}),
      flush: true,
    );
    await temporary.rename(file.path);
  }

  @override
  Future<VisualQualityPreference> visualQualityPreference() async =>
      VisualQualityPreference.auto;

  @override
  Future<void> saveVisualQualityPreference(
    VisualQualityPreference value,
  ) async {}

  @override
  Future<VisualQuality?> autoVisualQuality() async => null;

  @override
  Future<void> saveAutoVisualQuality(VisualQuality quality) async {}

  @override
  Future<AutoQualityCeiling?> autoQualityCeiling() async => null;

  @override
  Future<void> saveAutoQualityCeiling(AutoQualityCeiling ceiling) async {}
}
