/// Kullanıcı verisi depoları (user.db'nin arayüzleri).
library;

import '../stats/badges.dart';
import '../stats/leaderboards.dart';
import '../stats/local_day.dart';
import '../stats/mistakes.dart';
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

/// Geçmiş sayfasının imleci: son görülen turun bitişi ve kimliği.
typedef RoundCursor = ({DateTime finishedAt, String runId});

/// Geçmiş, sıralama ve istatistik sorguları. Büyük geçmiş belleğe alınmaz;
/// toplulaştırma depodadır. Her sorgunun anlamı `ilim_core`'daki saf
/// karşılığıyla aynıdır.
abstract interface class RoundStatsRepository {
  /// Profilin bir geçmiş sayfası: `finishedAt` azalan, `runId` azalan.
  /// [before] verilirse yalnız ondan sonrakiler (daha eskiler).
  ///
  /// Cevaplar yüklenmez (`answers` boştur); ayrıntı için
  /// [RoundRepository.byRunId].
  Future<List<FinishedRound>> page(
    int profileId, {
    RoundCursor? before,
    int limit = 30,
  });

  /// Profil başına puan toplamı (`ScoreBoard.totals`). [topicIds] konu
  /// grubunun alt konularıdır; [since] dahil, [until] hariçtir.
  Future<Map<int, int>> scoreTotals({
    Set<String>? topicIds,
    DifficultyFilter difficulty = DifficultyFilter.all,
    DateTime? since,
    DateTime? until,
  });

  /// Alt konu başına ilk cevap sayımı (`MistakeRules.topicStats`); Konu
  /// Ustası ilerlemesi için.
  Future<Map<String, TopicStat>> topicStats(int profileId, {DateTime? since});

  /// "En hızlı" adayları (`RoundRules.qualifiesForFastest`), bütün
  /// profiller, cevaplarıyla.
  Future<List<FinishedRound>> speedCandidates({
    DateTime? since,
    DateTime? until,
  });

  /// Profilin "Sabırlı Okuyucu"ya sayılan tur sayısı
  /// (`RoundRules.isStandardUntimed`).
  Future<int> standardUntimedCount(int profileId);

  /// Profilin tur oynadığı yerel günler (kayıttaki gün), her tur için bir.
  Future<List<LocalDay>> localDays(int profileId);
}

/// Yanlış ve zayıf konu sorguları.
abstract interface class MistakeRepository {
  /// Çözülmemiş yanlışlar, en yeniden eskiye (`MistakeRules.unresolved`).
  Future<List<String>> unresolvedQuestionIds(int profileId);

  /// [now]'a göre zayıf alt konular (`MistakeRules.weakTopics`).
  Future<List<String>> weakTopicIds(int profileId, {required DateTime now});
}

/// Kazanılmış bir rozet.
typedef EarnedBadge = ({
  int profileId,
  BadgeId id,
  String detail,
  String runId,
  DateTime earnedAt,
});

/// Rozetler.
abstract interface class BadgeRepository {
  /// Profilin rozetleri.
  Future<List<EarnedBadge>> earned(int profileId);

  /// Verilen turun kazandırdığı rozetler.
  Future<List<EarnedBadge>> byRunId(String runId);

  /// Rozetleri yazar. Aynı `(profileId, id, detail)` zaten varsa değişmez.
  Future<void> award(Iterable<EarnedBadge> badges);

  /// Geçmiş turların rozetleri verilmiş mi (geri tarama tamam mı).
  Future<bool> historyComplete();

  /// Bir rozet değerlendirmesi eksik kaldı: sonraki açılışta geçmiş yeniden
  /// taranır.
  Future<void> markHistoryIncomplete();
}
