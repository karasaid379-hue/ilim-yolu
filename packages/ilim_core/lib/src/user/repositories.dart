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

  /// Profili günceller.
  Future<void> update(Profile profile);

  /// Profili son kullanılan olarak işaretler.
  Future<void> markUsed(int id);

  /// Profili ve ona bağlı bütün veriyi siler.
  Future<void> delete(int id);

  /// Profilin ayarları; kayıtlı değilse varsayılanlar.
  Future<ProfileSettings> settingsFor(int profileId);

  /// Profilin ayarlarını kaydeder.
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

  /// Profilin son [rounds] turunda sorulan soru kimlikleri.
  Future<Set<String>> recentQuestionIds(int profileId, {int rounds = 3});
}
