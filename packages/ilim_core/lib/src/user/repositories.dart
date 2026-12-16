/// Kullanıcı verisi depoları (user.db'nin arayüzleri).
library;

import 'models.dart';

/// Profiller ve ayarları.
abstract interface class ProfileRepository {
  /// Bütün profiller.
  Future<List<Profile>> all();

  /// Kimliği verilen profil; yoksa null.
  Future<Profile?> byId(int id);

  /// En son kullanılan profil; hiç profil yoksa null.
  Future<Profile?> lastUsed();

  /// Yeni profil oluşturur.
  Future<Profile> create({
    required String name,
    required int age,
    required String avatarId,
    ThemeChoice themeChoice = ThemeChoice.auto,
  });

  /// Profili günceller (ad, yaş, seviye, tema tercihi, görünüm tercihleri,
  /// avatar). Oluşturulma ve son kullanım anı değişmez; son kullanım
  /// yalnızca [markUsed] ile yazılır.
  Future<void> update(Profile profile);

  /// Profili son kullanılan olarak işaretler.
  Future<void> markUsed(int id);

  /// Profili ve ona bağlı bütün veriyi siler.
  Future<void> delete(int id);

  /// Profilin kayıtlı ayar satırı; hiç kaydedilmediyse (ilk kullanım) null.
  ///
  /// Oturumda kullanılacak ayar `SettingsPolicy.initialFor` ile bulunur.
  Future<ProfileSettings?> settingsFor(int profileId);

  /// Profilin ayar satırını yazar. Yazılacak değer
  /// `SettingsPolicy.toPersist` ile hesaplanır: hatırla tercihi her zaman,
  /// yarışma ayarları yalnızca hatırla açıkken değişir.
  Future<void> saveSettings(int profileId, ProfileSettings settings);
}

/// Bitmiş turlar.
abstract interface class RoundRepository {
  /// Turu, cevapları ve giden kutusu kaydını tek işlemde yazar.
  Future<void> saveFinished(FinishedRound round);

  /// Kimliği verilen tur; yoksa null.
  Future<FinishedRound?> byRunId(String runId);

  /// Profilin turları, yeniden eskiye.
  Future<List<FinishedRound>> history(int profileId, {int limit = 50});

  /// Profilin son [rounds] bitmiş turunda sorulan soru kimlikleri, tur
  /// başına bir küme, yeniden eskiye (0. en yeni; sıra [history] ile aynı).
  /// Doğru, yanlış ve süresi dolan bütün cevaplar sayılır. Negatif [rounds]
  /// [RangeError] verir.
  Future<List<Set<String>>> recentRoundQuestionIds(
    int profileId, {
    int rounds = 5,
  });

  /// Profilin bitmiş turlarının bitiş anları (UTC), yeniden eskiye.
  /// [since] verilirse yalnızca o andan sonrakiler. Günlük hedef ve gün
  /// serisi için (`DailyProgress`).
  Future<List<DateTime>> finishedTimes(int profileId, {DateTime? since});
}
