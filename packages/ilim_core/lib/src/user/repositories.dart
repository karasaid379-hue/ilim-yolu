/// Kullanıcı verisi depoları (user.db'nin arayüzleri).
library;

import '../stats/badges.dart';
import '../stats/leaderboards.dart';
import '../stats/local_day.dart';
import '../stats/mistakes.dart';
import 'models.dart';

/// [ProfileRepository.updateAvatarIfUnchanged] sonucu.
enum AvatarUpdateResult {
  /// Yeni avatar yazıldı.
  updated,

  /// Kayıttaki ham değer, çağıranın okuduğundan farklı (başka bir yazan oldu);
  /// hiçbir şey yazılmadı.
  conflict,

  /// Profil yok.
  notFound,

  /// Yazılacak değer yazılabilir bir avatar değil; hiçbir şey yazılmadı.
  invalid,
}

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
  /// ses). Oluşturulma ve son kullanım anı değişmez; son kullanım
  /// yalnızca [markUsed] ile yazılır.
  ///
  /// **Avatarı değiştirmez:** `Profile.avatarId` yok sayılır ve kayıttaki ham
  /// değer korunur. Avatar yalnızca [create] ve [updateAvatarIfUnchanged] ile
  /// değişir; böylece yalnız ad değişince avatar (okunamayan kayıt dahil)
  /// ezilemez.
  Future<void> update(Profile profile);

  /// Profilin avatarını, ham değeri hâlâ [expected] ise [next] ile değiştirir.
  ///
  /// [expected], çağıranın okuduğu **ham** `avatar_id` metnidir (okunamayan
  /// kayıt da olabilir; kullanıcı açıkça yeni avatar seçtiyse güncellenebilir).
  /// [next], yazılacak ham metindir. Tek işlemde sırasıyla: profil var mı
  /// ([AvatarUpdateResult.notFound]); kayıttaki değer [expected] mı
  /// ([AvatarUpdateResult.conflict]); [next] yazılabilir mi
  /// ([AvatarUpdateResult.invalid], bkz. `isWritableAvatarValue`; kaldırılmış
  /// parça yalnız [expected] içinde zaten varsa yazılabilir); sonra yazar
  /// ([AvatarUpdateResult.updated]). Eşzamanlı iki çağrıdan biri `conflict`
  /// alır. Hata durumunda mevcut değer aynen kalır.
  Future<AvatarUpdateResult> updateAvatarIfUnchanged(
    int profileId, {
    required String expected,
    required String next,
  });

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

  /// "En hızlı": her profilin süzgece uyan en iyi turu, cevaplarıyla (sırasız;
  /// tabloda yeri olmayan profil yoktur). Süzgeçler [scoreTotals] ile
  /// aynıdır. `FastestBoard.rank`, aynı süzgeçle, bu turlardan bütün geçmişten
  /// kurduğu tabloyu kurar.
  Future<List<FinishedRound>> fastestRounds({
    Set<String>? topicIds,
    DifficultyFilter difficulty = DifficultyFilter.all,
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
  ///
  /// [evaluatedRunId] verilirse o turun rozet değerlendirmesi de aynı
  /// işlemde tamamlanmış sayılır; başka bir turun bekleyen değerlendirmesine
  /// dokunulmaz.
  Future<void> award(Iterable<EarnedBadge> badges, {String? evaluatedRunId});

  /// Geçmiş turların rozetleri verilmiş mi (geri tarama tamam mı).
  Future<bool> historyComplete();

  /// Bir rozet değerlendirmesi eksik kaldı: sonraki açılışta geçmiş yeniden
  /// taranır.
  Future<void> markHistoryIncomplete();
}
