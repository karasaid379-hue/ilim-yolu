/// Yarışma ayarları: oturum ayarı, "bu tur için" geçici ayarı ve kayıt.
///
/// Hatırla tablosu (`docs/02-oyun-akisi.md` §3) [SettingsPolicy]'dedir; bu
/// dosya yalnızca onu depoya ve oturuma bağlar.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';

import '../data/data_providers.dart';
import 'profile_providers.dart';

/// Etkin profilin bu oturumdaki yarışma ayarları.
///
/// Açılışta [SettingsPolicy.initialFor] ile gelir: ilk kullanımda ve hatırla
/// kapalıyken yaşa göre varsayılanlar, açıkken son kayıtlı ayarlar.
final sessionSettingsProvider =
    AsyncNotifierProvider<SessionSettings, ProfileSettings>(
      SessionSettings.new,
    );

/// Oturum ayarlarını tutar ve kaydeder.
class SessionSettings extends AsyncNotifier<ProfileSettings> {
  ProfileSettings? _stored;

  @override
  Future<ProfileSettings> build() async {
    // Yalnızca profil kimliği ve yaşı değişince yeniden kurulur (son
    // kullanılma anı değişince oturum ayarı sıfırlanmasın).
    final key = ref.watch(
      activeProfileProvider.select((p) => p == null ? null : (p.id, p.age)),
    );
    if (key == null) return ProfileSettings();
    final (id, age) = key;
    _stored = await ref.read(profileRepositoryProvider).settingsFor(id);
    return SettingsPolicy.initialFor(
      rules: AgeRules.forAge(age),
      stored: _stored,
    );
  }

  /// Ayarlar ekranında "Kaydet": oturum ayarı [current] olur; depoya
  /// [SettingsPolicy.toPersist] satırı yazılır (hatırla her zaman, yarışma
  /// ayarları yalnızca hatırla açıkken).
  Future<void> save(ProfileSettings current) async {
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;
    final rules = AgeRules.forAge(profile.age);
    final row = SettingsPolicy.toPersist(
      current: current,
      rules: rules,
      stored: _stored,
    );
    await ref.read(profileRepositoryProvider).saveSettings(profile.id, row);
    _stored = row;
    state = AsyncData(SettingsPolicy.enforce(current, rules));
  }

  /// Yaşa göre varsayılanlar (hatırla tercihi korunur). Kaydetmez.
  ProfileSettings defaults() {
    final profile = ref.read(activeProfileProvider);
    final rules = profile == null ? null : AgeRules.forAge(profile.age);
    final remember = state.value?.remember ?? true;
    final base = rules == null
        ? ProfileSettings()
        : SettingsPolicy.defaultsFor(rules);
    return base.copyWith(remember: remember);
  }
}

/// "Bu tur için" ayarı: Akıllı Rehber kartındaki [Değiştir] ile açılan
/// ayarlar ekranı buraya yazar. Kayıtlı ayarlar değişmez; profil değişince
/// ya da [RoundOverride.clear] ile silinir.
final roundOverrideProvider = NotifierProvider<RoundOverride, ProfileSettings?>(
  RoundOverride.new,
);

/// "Bu tur için" geçici ayarını tutar.
class RoundOverride extends Notifier<ProfileSettings?> {
  @override
  ProfileSettings? build() {
    ref.watch(activeProfileProvider.select((p) => p?.id));
    return null;
  }

  /// Yalnızca sıradaki tur için ayar.
  void set(ProfileSettings settings) => state = settings;

  /// Geçici ayarı bırakır.
  void clear() => state = null;
}
