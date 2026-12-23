/// Modüllere (Dal 2) açılan salt okunur profil bilgisi: profil anahtarı,
/// yaş, bu cihazdaki profil adları ve profillerin anahtar/yaş listesi
/// (ADR 0009, ADR 0023 §4).
///
/// Bu bilgiler yalnız cihazda kullanılır: yaş çevrimiçi anlama kuralında,
/// anahtar profil başına ayarda, adlar kişisel bilgi temizleyicisinde.
/// Modül bu yolla profili DEĞİŞTİREMEZ; profil nesnesinin kendisi (avatar,
/// tercihler, kimlik) de açılmaz.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:material_ui/material_ui.dart' show immutable;

import '../session/profile_providers.dart';

/// Etkin profilin modüllere açılan salt okunur görünümü. Ad içermez.
@immutable
final class ModuleProfile {
  /// Bir görünüm oluşturur.
  const ModuleProfile({required this.key, required this.age});

  /// Profilin bu cihazdaki kalıcı anahtarı. Profil silinip aynı yerel
  /// kimlikle yenisi oluşturulsa da anahtar değişir (oluşturulma anını
  /// içerir); böylece silinen profilin ayarı yeni profile geçmez.
  final String key;

  /// Profilde beyan edilen yaş.
  final int age;

  @override
  bool operator ==(Object other) =>
      other is ModuleProfile && other.key == key && other.age == age;

  @override
  int get hashCode => Object.hash(key, age);

  /// Değer yazılmaz (log güvenliği).
  @override
  String toString() => 'ModuleProfile';
}

/// [profile] için modül profil anahtarı.
String moduleProfileKey(Profile profile) =>
    'p${profile.id}-${profile.createdAt.toUtc().microsecondsSinceEpoch}';

/// Etkin profilin salt okunur görünümü; profil yoksa `null`.
final moduleProfileProvider = Provider<ModuleProfile?>(
  (ref) => ref.watch(
    activeProfileProvider.select(
      (profile) => profile == null
          ? null
          : ModuleProfile(key: moduleProfileKey(profile), age: profile.age),
    ),
  ),
);

/// Bu cihazdaki bütün profillerin adları (yalnız cihazda kullanılır).
final moduleDeviceProfileNamesProvider = FutureProvider<List<String>>(
  (ref) async => [
    for (final profile in await ref.watch(profileListProvider.future))
      profile.name,
  ],
);

/// Bu cihazdaki bütün profillerin salt okunur görünümü (anahtar ve yaş; ad
/// yok). Modül, yaşı 18'in altına düşen etkin olmayan profillerin saklı
/// ayarını temizlemek için okur (ADR 0023 §2).
final moduleDeviceProfilesProvider = FutureProvider<List<ModuleProfile>>(
  (ref) async => [
    for (final profile in await ref.watch(profileListProvider.future))
      ModuleProfile(key: moduleProfileKey(profile), age: profile.age),
  ],
);

/// Widget dışında (ör. ayrıştırıcıda) profil okumak için salt okunur
/// erişim.
abstract interface class ModuleProfileReader {
  /// Etkin profilin görünümü; profil yoksa `null`.
  ModuleProfile? activeProfile();

  /// Bu cihazdaki bütün profillerin adları.
  Future<List<String>> deviceProfileNames();

  /// Bu cihazdaki bütün profillerin salt okunur görünümü (anahtar, yaş).
  Future<List<ModuleProfile>> deviceProfiles();
}

/// Profil bilgisine ihtiyaç duyan modül ayrıştırıcısı. Uygulama
/// ayrıştırıcıyı Rehber'e bağlarken [attachProfiles] ile okuyucuyu verir.
abstract interface class ProfileAwareIntentParser implements IntentParser {
  /// Profil okuyucusunu bağlar.
  void attachProfiles(ModuleProfileReader profiles);
}

/// Riverpod sağlayıcılarından okuyan [ModuleProfileReader] (uygulama
/// başlatması kullanır; Dal 2'ye açılmaz).
final class ProviderModuleProfileReader implements ModuleProfileReader {
  /// [ref] canlı kalan bir sağlayıcının referansıdır.
  ProviderModuleProfileReader(this._ref);

  final Ref _ref;

  @override
  ModuleProfile? activeProfile() => _ref.read(moduleProfileProvider);

  @override
  Future<List<String>> deviceProfileNames() =>
      _ref.read(moduleDeviceProfileNamesProvider.future);

  @override
  Future<List<ModuleProfile>> deviceProfiles() =>
      _ref.read(moduleDeviceProfilesProvider.future);
}
