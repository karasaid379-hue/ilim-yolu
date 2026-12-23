/// "Bu ayarları hatırla" kuralları (`docs/02-oyun-akisi.md` §3).
///
/// | Durum | Oturumda gelen ayarlar |
/// |---|---|
/// | İlk kullanım (kayıt yok) | Yaşa göre varsayılanlar, hatırla açık |
/// | Hatırla açık | Son kayıtlı ayarlar |
/// | Hatırla kapalı | Her oturumda varsayılanlar |
/// | "Bu tur için" | Yalnızca o tur değişir; hiçbir şey kaydedilmez |
library;

import 'age_rules.dart';
import 'models.dart';

/// Yarışma ayarlarının oturum başı ve kayıt kuralları. Saf işlevlerdir.
abstract final class SettingsPolicy {
  /// Yaşa göre varsayılan ayarlar: Karışık, Orta, 10 soru, eksi puan kapalı,
  /// hatırla açık; süre kipi [AgeRules.defaultTimeMode] (1–3 yaşta süresiz).
  static ProfileSettings defaultsFor(AgeRules rules) =>
      ProfileSettings(mode: rules.defaultTimeMode);

  /// Oturum açılınca kullanılacak ayarlar.
  ///
  /// [stored] profilin kayıtlı satırıdır; hiç kaydı yoksa (ilk kullanım)
  /// null. Hatırla kapalıysa kayıtlı yarışma ayarları yok sayılır ama
  /// kapalı tercihi korunur.
  static ProfileSettings initialFor({
    required AgeRules rules,
    ProfileSettings? stored,
  }) {
    if (stored == null) return defaultsFor(rules);
    if (!stored.remember) return defaultsFor(rules).copyWith(remember: false);
    return enforce(stored, rules);
  }

  /// Yaş kurallarını uygular: eksi puan seçeneği görünmeyen yaşta eksi puan
  /// her zaman kapalıdır.
  static ProfileSettings enforce(ProfileSettings settings, AgeRules rules) =>
      rules.penaltyVisible || !settings.penalty
      ? settings
      : settings.copyWith(penalty: false);

  /// Kaydedilecek satır.
  ///
  /// Hatırla tercihi ([ProfileSettings.remember]) her zaman yazılır. Yarışma
  /// ayarları yalnızca hatırla açıkken [current]'tan alınır; kapalıyken
  /// [stored]'daki son kayıtlı değerler (yoksa varsayılanlar) aynen kalır.
  /// "Bu tur için" yapılan değişiklikler bu işleve verilmez.
  static ProfileSettings toPersist({
    required ProfileSettings current,
    required AgeRules rules,
    ProfileSettings? stored,
  }) {
    if (current.remember) return enforce(current, rules);
    return enforce(
      stored ?? defaultsFor(rules),
      rules,
    ).copyWith(remember: false);
  }
}
