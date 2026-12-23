/// Cihaz ayarları: profil başına değil, cihazda bir tane (user.db `app_meta`).
library;

import 'package:meta/meta.dart';

import 'auto_quality.dart';
import 'theme.dart';

/// Ebeveyn kapısının kalıcı durumu.
///
/// Bu kapı kimlik doğrulaması değildir; çocukların ayarları yanlışlıkla
/// değiştirmesini zorlaştırır (`docs/09-gizlilik-ve-magaza.md` §5).
/// Bekleme süresi kalıcı tutulmaz: yalnızca "bekleme var" bilgisi saklanır,
/// uygulama yeniden açılınca bekleme tam baştan başlar.
@immutable
final class ParentGateRecord {
  /// Bir kayıt oluşturur.
  const ParentGateRecord({this.failures = 0, this.lockedOut = false});

  /// İlk durum.
  static const ParentGateRecord initial = ParentGateRecord();

  /// Art arda yanlış cevap sayısı.
  final int failures;

  /// Bekleme sürüyor mu.
  final bool lockedOut;

  @override
  bool operator ==(Object other) =>
      other is ParentGateRecord &&
      other.failures == failures &&
      other.lockedOut == lockedOut;

  @override
  int get hashCode => Object.hash(failures, lockedOut);

  @override
  String toString() => 'ParentGateRecord($failures, lockedOut: $lockedOut)';
}

/// Cihaz ayarları deposu.
abstract interface class DeviceSettingsRepository {
  /// Görsel kalite tercihi; kayıt yoksa [VisualQualityPreference.auto].
  /// Önceki sürümlerde kaydedilmiş `high`, `balanced` ve `batterySaver`
  /// değerleri aynen okunur (göç gerekmez).
  Future<VisualQualityPreference> visualQualityPreference();

  /// Görsel kalite tercihini kaydeder.
  Future<void> saveVisualQualityPreference(VisualQualityPreference value);

  /// "Otomatik"in bu cihazda öğrendiği son kademe; yoksa `null` (Dengeli'den
  /// başlanır).
  Future<VisualQuality?> autoVisualQuality();

  /// "Otomatik"in öğrendiği kademeyi kaydeder.
  Future<void> saveAutoVisualQuality(VisualQuality quality);

  /// "Otomatik"in kalıcı tavanı (son iniş); yoksa ya da kayıt bozuksa
  /// `null`. Süresi dolmuş olabilir: geçerliliğine
  /// [AutoQualityPolicy.currentCeiling] karar verir.
  Future<AutoQualityCeiling?> autoQualityCeiling();

  /// "Otomatik"in kalıcı tavanını kaydeder.
  Future<void> saveAutoQualityCeiling(AutoQualityCeiling ceiling);

  /// Ebeveyn kapısının durumu; kayıt yoksa [ParentGateRecord.initial].
  Future<ParentGateRecord> parentGate();

  /// Ebeveyn kapısının durumunu kaydeder.
  Future<void> saveParentGate(ParentGateRecord record);
}
