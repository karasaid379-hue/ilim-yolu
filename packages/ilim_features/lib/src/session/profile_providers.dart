/// Etkin profil ve ona bağlı yaş kuralları.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';

import '../data/data_providers.dart';
import '../parent_gate/parent_gate_dialog.dart' show ParentGatePassed;
import 'parent_gate_action.dart';

/// Saat. Yalnızca gösterim (günlük hedef, selam) içindir; puana girmez.
/// Testler sabit bir an verir.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Açılışta son kullanılan profil. `bootstrap` veritabanından okuyup verir;
/// profil yoksa `null` (profil oluşturma ekranı açılır).
final initialProfileProvider = Provider<Profile?>((ref) => null);

/// Etkin profil; yoksa `null`.
final activeProfileProvider = NotifierProvider<ActiveProfile, Profile?>(
  ActiveProfile.new,
);

/// Etkin profili tutar ve değiştirir.
class ActiveProfile extends Notifier<Profile?> {
  @override
  Profile? build() => ref.watch(initialProfileProvider);

  ProfileRepository get _profiles => ref.read(profileRepositoryProvider);

  /// Yeni profil oluşturur ve etkin yapar. [name] baştaki ve sondaki
  /// boşluklar atılarak kaydedilir.
  ///
  /// İlk profil kapısızdır; sonraki profiller için çağıran önce ebeveyn
  /// kapısından geçmelidir ([ParentGate]).
  /// [composed] verilirse (elle kurulmuş avatar) [avatar] yerine o yazılır;
  /// doğrulayıcıdan geçmeyen belirtim [ArgumentError] atar.
  Future<Profile> create({
    required String name,
    required int age,
    required AvatarId avatar,
    AvatarSpec? composed,
  }) async {
    if (AgeRules.checkName(name) != null) {
      throw ArgumentError('Ad geçersiz');
    }
    AgeRules.checkAge(age);
    final avatarId = composed == null
        ? avatar.slug
        : encodeComposedForWrite(composed);
    if (avatarId == null) throw ArgumentError('Avatar geçersiz');
    final profile = await _profiles.create(
      name: name.trim(),
      age: age,
      avatarId: avatarId,
    );
    state = profile;
    ref.invalidate(profileListProvider);
    return profile;
  }

  /// [id] profiline geçer.
  ///
  /// Profil değiştirme ebeveyn kapısındadır: çağıran önce
  /// [ParentGateAction.switchProfile] için kapıdan geçer ve kapının verdiği
  /// kanıtı [gate] ile gösterir (kanıtı yalnızca kapı üretir). Kapısız kalan
  /// geçişler bu yöntemi kullanmaz: açılışta son profil
  /// ([initialProfileProvider]), yeni profil oluşturulunca o profil
  /// ([create], kapısı zaten geçilmiştir) ve silmeden sonra kalan profil
  /// ([delete]).
  ///
  /// Profil bulunamazsa [StateError] fırlatır; etkin profil değişmez.
  Future<void> select(int id, {required ParentGatePassed gate}) async {
    if (gate.action != ParentGateAction.switchProfile) {
      throw ArgumentError.value(gate.action, 'gate', 'switchProfile değil');
    }
    if (await _profiles.byId(id) == null) {
      throw StateError('Profil bulunamadı');
    }
    await _profiles.markUsed(id);
    final profile = await _profiles.byId(id);
    if (profile == null) throw StateError('Profil bulunamadı');
    state = profile;
    ref.invalidate(profileListProvider);
  }

  /// [profile]'ı kaydeder (ad, yaş, tema tercihi, görünüm ve ses); etkin
  /// profilse durumu da günceller. **Avatara dokunmaz**: `profile.avatarId`
  /// yok sayılır ve kayıttaki ham değer korunur ([updateAvatar] değiştirir). Yaş değişince seviye depoda yeniden hesaplanır,
  /// tema "Otomatik" ise yaşa göre yeniden seçilir (`appThemeProvider`).
  ///
  /// Yaş değişikliği için çağıran önce ebeveyn kapısından geçmelidir.
  Future<void> save(Profile profile) async {
    if (AgeRules.checkName(profile.name) != null) {
      throw ArgumentError('Ad geçersiz');
    }
    AgeRules.checkAge(profile.age);
    await _profiles.update(profile.copyWith(name: profile.name.trim()));
    if (state?.id == profile.id) {
      final fresh = await _profiles.byId(profile.id);
      // Beklerken etkin profil değişmiş olabilir (yarış): yalnızca hâlâ
      // aynı profilse güncellenir.
      if (fresh != null && state?.id == profile.id) state = fresh;
    }
    ref.invalidate(profileListProvider);
  }

  /// [id] profilinin avatarını, ham kaydı hâlâ [expected] ise [next] ile
  /// değiştirir (B6): kullanıcının **açıkça** seçtiği yeni avatarı yazmanın
  /// tek yoludur; [save] avatara dokunmaz.
  ///
  /// Başarıda ([AvatarUpdateResult.updated]) etkin profilin durumu ve profil
  /// listesi tazelenir. Diğer sonuçlarda hiçbir şey yazılmaz ve durum
  /// değişmez.
  Future<AvatarUpdateResult> updateAvatar(
    int id, {
    required String expected,
    required String next,
  }) async {
    final result = await _profiles.updateAvatarIfUnchanged(
      id,
      expected: expected,
      next: next,
    );
    if (result != AvatarUpdateResult.updated) return result;
    if (state?.id == id) {
      final fresh = await _profiles.byId(id);
      if (fresh != null && state?.id == id) state = fresh;
    }
    ref.invalidate(profileListProvider);
    return result;
  }

  /// [id] profilini ve ona bağlı bütün veriyi bu cihazdaki veritabanından
  /// kaldırır. Etkin profil silindiyse son kullanılan profile geçilir;
  /// profil kalmadıysa durum `null` olur (profil oluşturma açılır, ilk
  /// profil kapısızdır).
  ///
  /// Çağıran önce ebeveyn kapısından geçmelidir.
  Future<void> delete(int id) async {
    await _profiles.delete(id);
    if (state?.id == id) {
      final next = await _profiles.lastUsed();
      if (next != null) await _profiles.markUsed(next.id);
      state = next == null ? null : await _profiles.byId(next.id);
    }
    ref.invalidate(profileListProvider);
  }
}

/// Etkin profilin yaş kuralları; profil yoksa `null`.
final ageRulesProvider = Provider<AgeRules?>((ref) {
  final age = ref.watch(activeProfileProvider.select((p) => p?.age));
  return age == null ? null : AgeRules.forAge(age);
});

/// Bu cihazdaki profiller, oluşturulma sırasıyla.
final profileListProvider = FutureProvider<List<Profile>>((ref) async {
  final list = await ref.watch(profileRepositoryProvider).all();
  return list..sort((a, b) {
    final byCreated = a.createdAt.compareTo(b.createdAt);
    return byCreated != 0 ? byCreated : a.id.compareTo(b.id);
  });
});
