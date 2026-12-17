/// Kullanıcı verisi değer sınıfları (user.db).
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import '../content/levels.dart';
import '../content/topic_selection.dart';
import '../round/round_config.dart';
import '../round/round_summary.dart';
import '../scoring/scoring_policy.dart';
import 'appearance.dart';
import 'settings_policy.dart';
import 'sound_prefs.dart';

/// Yarışma modu (cevap süresi).
enum QuizMode {
  /// Klasik, 10 saniye.
  classic(10),

  /// Rahat, 20 saniye.
  relaxed(20),

  /// Süresiz.
  untimed(null);

  const QuizMode(this.answerSeconds);

  /// Cevap süresi (saniye); süresizde null.
  final int? answerSeconds;
}

/// Turun kaynağı.
enum RoundSource {
  /// Olağan tur.
  standard,

  /// Yanlışların tekrarı; sıralamaya girmez.
  review,
}

/// Tema tercihi.
enum ThemeChoice {
  /// Yaşa göre.
  auto,

  /// Oyun.
  oyun,

  /// Cam.
  cam,

  /// Modern.
  modern,
}

/// Cihazdaki bir profil. Yalnızca cihazda kalır.
@immutable
final class Profile {
  /// Bir profil oluşturur.
  const Profile({
    required this.id,
    required this.name,
    required this.age,
    required this.avatarId,
    required this.createdAt,
    required this.lastUsedAt,
    this.themeChoice = ThemeChoice.auto,
    this.appearance = const AppearancePrefs(),
    this.sound = const SoundPrefs(),
  });

  /// Yerel kimlik.
  final int id;

  /// Ad.
  final String name;

  /// Yaş.
  final int age;

  /// Avatar kimliği.
  final String avatarId;

  /// Oluşturulma anı.
  final DateTime createdAt;

  /// Son kullanılma anı.
  final DateTime lastUsedAt;

  /// Tema tercihi.
  final ThemeChoice themeChoice;

  /// Görünüm ve erişilebilirlik tercihleri (profil başına).
  final AppearancePrefs appearance;

  /// Ses, sesli okuma ve titreşim tercihleri (profil başına, yalnız cihazda).
  final SoundPrefs sound;

  /// Yaşa karşılık gelen seviye.
  AgeLevel get level => AgeLevel.fromAge(age);

  /// Verilen alanları değiştirilmiş kopya.
  Profile copyWith({
    String? name,
    int? age,
    String? avatarId,
    DateTime? lastUsedAt,
    ThemeChoice? themeChoice,
    AppearancePrefs? appearance,
    SoundPrefs? sound,
  }) => Profile(
    id: id,
    name: name ?? this.name,
    age: age ?? this.age,
    avatarId: avatarId ?? this.avatarId,
    createdAt: createdAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    themeChoice: themeChoice ?? this.themeChoice,
    appearance: appearance ?? this.appearance,
    sound: sound ?? this.sound,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Profile &&
          other.id == id &&
          other.name == name &&
          other.age == age &&
          other.avatarId == avatarId &&
          other.createdAt == createdAt &&
          other.lastUsedAt == lastUsedAt &&
          other.themeChoice == themeChoice &&
          other.appearance == appearance &&
          other.sound == sound;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    age,
    avatarId,
    createdAt,
    lastUsedAt,
    themeChoice,
    appearance,
    sound,
  );

  // Ad ve yaş bilerek yazılmaz: loglara kişisel veri düşmesin.
  @override
  String toString() => 'Profile($id)';
}

/// Bir profilin yarışma ayarları ve "hatırla" tercihi.
///
/// Oturumda hangi ayarın geleceği ve neyin kaydedileceği [SettingsPolicy]
/// kurallarıyla belirlenir.
@immutable
final class ProfileSettings {
  /// Ayar oluşturur; varsayılanlar `docs/02-oyun-akisi.md` §3'tür.
  ///
  /// [count] 10–50 arasında ve 5'in katı olmalıdır.
  factory ProfileSettings({
    TopicSelection topics = TopicSelection.mixed,
    Difficulty difficulty = Difficulty.medium,
    int count = 10,
    QuizMode mode = QuizMode.classic,
    bool penalty = false,
    bool remember = true,
  }) {
    if (!isValidCount(count)) {
      throw ArgumentError.value(count, 'count', '10–50 arası, 5 adımlı');
    }
    return ProfileSettings._(
      topics: topics,
      difficulty: difficulty,
      count: count,
      mode: mode,
      penalty: penalty,
      remember: remember,
    );
  }

  const ProfileSettings._({
    required this.topics,
    required this.difficulty,
    required this.count,
    required this.mode,
    required this.penalty,
    required this.remember,
  });

  /// En az soru sayısı.
  static const int minCount = 10;

  /// En çok soru sayısı.
  static const int maxCount = 50;

  /// Soru sayısı adımı.
  static const int countStep = 5;

  /// [count] geçerli bir soru sayısı mı (10–50, 5'in katı).
  static bool isValidCount(int count) =>
      count >= minCount && count <= maxCount && count % countStep == 0;

  /// Konu seçimi.
  final TopicSelection topics;

  /// Zorluk.
  final Difficulty difficulty;

  /// Soru sayısı.
  final int count;

  /// Mod (cevap süresi).
  final QuizMode mode;

  /// Yanlışa eksi puan.
  final bool penalty;

  /// Ayarlar hatırlansın mı. Bu bayrak her zaman kaydedilir; öteki alanlar
  /// yalnızca açıkken ([SettingsPolicy.toPersist]).
  final bool remember;

  /// Verilen alanları değiştirilmiş kopya.
  ProfileSettings copyWith({
    TopicSelection? topics,
    Difficulty? difficulty,
    int? count,
    QuizMode? mode,
    bool? penalty,
    bool? remember,
  }) => ProfileSettings(
    topics: topics ?? this.topics,
    difficulty: difficulty ?? this.difficulty,
    count: count ?? this.count,
    mode: mode ?? this.mode,
    penalty: penalty ?? this.penalty,
    remember: remember ?? this.remember,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileSettings &&
          other.topics == topics &&
          other.difficulty == difficulty &&
          other.count == count &&
          other.mode == mode &&
          other.penalty == penalty &&
          other.remember == remember;

  @override
  int get hashCode =>
      Object.hash(topics, difficulty, count, mode, penalty, remember);

  @override
  String toString() =>
      'ProfileSettings($topics, ${difficulty.name}, $count, ${mode.name}, '
      'penalty: $penalty, remember: $remember)';
}

/// Turdaki tek cevabın kaydı.
@immutable
final class RoundAnswerRecord {
  /// Bir cevap kaydı oluşturur.
  const RoundAnswerRecord({
    required this.index,
    required this.questionId,
    required this.choice,
    required this.correct,
    required this.readingMs,
    required this.answerMs,
    required this.points,
    required this.bonus,
    this.topicId,
    this.difficulty,
  });

  /// Turdaki sıra (0'dan).
  final int index;

  /// Soru kimliği.
  final String questionId;

  /// Seçilen şık; süre dolduysa null.
  final int? choice;

  /// Doğru mu.
  final bool correct;

  /// Okuma süresi (ms).
  final int readingMs;

  /// Cevap süresi (ms, monotonik saatle).
  final int answerMs;

  /// Ham puana net katkı: doğru puanı − soru cezası (eksi olabilir).
  final int points;

  /// Seri bonusu.
  final int bonus;

  /// Sorunun alt konusu. Eski ya da pakette kalmamış kayıtta `null`.
  /// Giden kutusu yüküne girmez.
  final String? topicId;

  /// Sorunun zorluğu (karışık olamaz); bilinmiyorsa `null`. Giden kutusu
  /// yüküne girmez.
  final Difficulty? difficulty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoundAnswerRecord &&
          other.index == index &&
          other.questionId == questionId &&
          other.choice == choice &&
          other.correct == correct &&
          other.readingMs == readingMs &&
          other.answerMs == answerMs &&
          other.points == points &&
          other.bonus == bonus &&
          other.topicId == topicId &&
          other.difficulty == difficulty;

  @override
  int get hashCode => Object.hash(
    index,
    questionId,
    choice,
    correct,
    readingMs,
    answerMs,
    points,
    bonus,
    topicId,
    difficulty,
  );

  // Okuma süresi yazılmaz: 10 yaş ve altını ele verir.
  @override
  String toString() => 'RoundAnswerRecord($index, $questionId)';
}

/// Bitmiş tur. Puanlar `ilim_core` puanlamasından gelir; depolar hesaplamaz.
///
/// Her tur kendi puanlama ayarını taşır ([scoringVersion],
/// [guaranteePercent], [penaltyEnabled], [streakStep], [streakCap]; karar 15):
/// Dal 2 sunucusu puanı yaş bandından değil, bu alanlardan yeniden hesaplar.
/// Yaş ve seviye yazılmaz.
@immutable
final class FinishedRound {
  /// Bitmiş bir tur oluşturur. Koleksiyonlar kopyalanır.
  factory FinishedRound({
    required String runId,
    required int profileId,
    required Iterable<String> topicIds,
    required Difficulty difficulty,
    required int questionCount,
    required bool penaltyEnabled,
    required QuizMode mode,
    required RoundSource source,
    required String packVersion,
    required DateTime startedAt,
    required DateTime finishedAt,
    required bool paused,
    required int rawScore,
    required int streakBonus,
    required int totalScore,
    required int barCapacity,
    required int correctCount,
    required int wrongCount,
    required int lateCount,
    required int bestStreak,
    required int? medianCorrectMs,
    required int scoringVersion,
    required int penaltyPoints,
    required int? averageResponseMs,
    required int? guaranteePercent,
    required int streakStep,
    required int streakCap,
    required Iterable<RoundAnswerRecord> answers,
  }) => FinishedRound._(
    runId: runId,
    profileId: profileId,
    topicIds: Set.unmodifiable(topicIds),
    difficulty: difficulty,
    questionCount: questionCount,
    penaltyEnabled: penaltyEnabled,
    mode: mode,
    source: source,
    packVersion: packVersion,
    startedAt: startedAt,
    finishedAt: finishedAt,
    paused: paused,
    rawScore: rawScore,
    streakBonus: streakBonus,
    totalScore: totalScore,
    barCapacity: barCapacity,
    correctCount: correctCount,
    wrongCount: wrongCount,
    lateCount: lateCount,
    bestStreak: bestStreak,
    medianCorrectMs: medianCorrectMs,
    scoringVersion: scoringVersion,
    penaltyPoints: penaltyPoints,
    averageResponseMs: averageResponseMs,
    guaranteePercent: guaranteePercent,
    streakStep: streakStep,
    streakCap: streakCap,
    answers: List.unmodifiable(answers),
  );

  /// Motorun özetinden kayıt. Özet ile kayıt arasındaki ad eşlemesi yalnız
  /// burada yapılır (K5):
  ///
  /// - `timeoutCount → lateCount`, `longestStreak → bestStreak`,
  ///   `wasPaused → paused`;
  /// - `config.timeMode → mode`, `config.penalty → penaltyEnabled`;
  /// - puanlama ayarı (`scoringVersion`, `guaranteePercent`, `streakStep`,
  ///   `streakCap`) [policy]'den okunur, yaş ön ayarından değil.
  ///
  /// `questionCount` özetteki oynanan soru sayısıdır
  /// ([RoundSummary.questionCount]; kapasiteden geri türetilmez), ayardaki
  /// sayı değil: paket daha az soru verdiyse kayıt gerçeği yazar. Profil kimliği
  /// [RoundConfig]'e girmez; ayrı parametredir.
  factory FinishedRound.fromSummary(
    RoundSummary summary,
    RoundConfig config,
    ScoringPolicy policy, {
    required int profileId,
    required String runId,
    required String packVersion,
    required DateTime startedAt,
    required DateTime finishedAt,
    required Iterable<RoundAnswerRecord> answers,
  }) => FinishedRound(
    runId: runId,
    profileId: profileId,
    topicIds: config.topics.ids,
    difficulty: config.difficulty,
    questionCount: summary.questionCount,
    penaltyEnabled: config.penalty,
    mode: config.timeMode,
    source: config.source,
    packVersion: packVersion,
    startedAt: startedAt,
    finishedAt: finishedAt,
    paused: summary.wasPaused,
    rawScore: summary.rawScore,
    streakBonus: summary.streakBonus,
    totalScore: summary.totalScore,
    barCapacity: summary.barCapacity,
    correctCount: summary.correctCount,
    wrongCount: summary.wrongCount,
    lateCount: summary.timeoutCount,
    bestStreak: summary.longestStreak,
    medianCorrectMs: summary.medianCorrectMs,
    scoringVersion: policy.scoringVersion,
    penaltyPoints: summary.penaltyPoints,
    averageResponseMs: summary.averageResponseMs,
    guaranteePercent: policy.guaranteePercent,
    streakStep: policy.streakStep,
    streakCap: policy.streakCap,
    answers: answers,
  );

  const FinishedRound._({
    required this.runId,
    required this.profileId,
    required this.topicIds,
    required this.difficulty,
    required this.questionCount,
    required this.penaltyEnabled,
    required this.mode,
    required this.source,
    required this.packVersion,
    required this.startedAt,
    required this.finishedAt,
    required this.paused,
    required this.rawScore,
    required this.streakBonus,
    required this.totalScore,
    required this.barCapacity,
    required this.correctCount,
    required this.wrongCount,
    required this.lateCount,
    required this.bestStreak,
    required this.medianCorrectMs,
    required this.scoringVersion,
    required this.penaltyPoints,
    required this.averageResponseMs,
    required this.guaranteePercent,
    required this.streakStep,
    required this.streakCap,
    required this.answers,
  });

  /// Turun benzersiz kimliği (UUID).
  final String runId;

  /// Profil kimliği.
  final int profileId;

  /// Seçili alt konular; boş küme Karışık.
  final Set<String> topicIds;

  /// Zorluk ayarı.
  final Difficulty difficulty;

  /// Turda sorulan soru sayısı.
  final int questionCount;

  /// Eksi puan açık mıydı.
  final bool penaltyEnabled;

  /// Mod.
  final QuizMode mode;

  /// Kaynak.
  final RoundSource source;

  /// Soru paketi sürümü.
  final String packVersion;

  /// Başlangıç anı.
  final DateTime startedAt;

  /// Bitiş anı.
  final DateTime finishedAt;

  /// Ara verildi mi.
  final bool paused;

  /// Ham puan: doğru puanları eksi cezalar (eksi olabilir).
  final int rawScore;

  /// Seri bonusu.
  final int streakBonus;

  /// Toplam puan: `max(0, ham + bonus)`.
  final int totalScore;

  /// Bar kapasitesi.
  final int barCapacity;

  /// Doğru sayısı.
  final int correctCount;

  /// Yanlış sayısı.
  final int wrongCount;

  /// Süresi dolan sayısı.
  final int lateCount;

  /// En uzun seri.
  final int bestStreak;

  /// Doğru cevapların ortanca süresi (ms); doğru yoksa null.
  final int? medianCorrectMs;

  /// Puanlama sürümü ([ScoringPolicy.version]).
  final int scoringVersion;

  /// Cezaların toplamı (pozitif, bilgi amaçlı; ham puandan zaten
  /// düşülmüştür, toplama ayrıca girmez).
  final int penaltyPoints;

  /// Doğru ve yanlış cevapların ortalama süresi (ms); cevap yoksa null.
  final int? averageResponseMs;

  /// Garanti payı `c` (yüzde). Şema v4'ten önceki kayıtlarda null.
  final int? guaranteePercent;

  /// Seri bonusunun adımı.
  final int streakStep;

  /// Seri bonusunun adım tavanı.
  final int streakCap;

  /// Cevaplar.
  final List<RoundAnswerRecord> answers;

  static const DeepCollectionEquality _equality = DeepCollectionEquality();

  List<Object?> get _values => [
    runId,
    profileId,
    topicIds,
    difficulty,
    questionCount,
    penaltyEnabled,
    mode,
    source,
    packVersion,
    startedAt,
    finishedAt,
    paused,
    rawScore,
    streakBonus,
    totalScore,
    barCapacity,
    correctCount,
    wrongCount,
    lateCount,
    bestStreak,
    medianCorrectMs,
    scoringVersion,
    penaltyPoints,
    averageResponseMs,
    guaranteePercent,
    streakStep,
    streakCap,
    answers,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinishedRound && _equality.equals(other._values, _values);

  @override
  int get hashCode => _equality.hash(_values);

  @override
  // Puan ayarı yazılmaz: garanti payı 80, kullanıcının 10 yaş ve altında
  // olduğunu ele verir (çocuk gizliliği; loglara düşmesin).
  String toString() => 'FinishedRound($runId)';
}
