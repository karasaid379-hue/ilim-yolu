/// Kullanıcı verisi değer sınıfları (user.db).
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import '../content/levels.dart';
import '../content/topic_selection.dart';
import 'appearance.dart';
import 'settings_policy.dart';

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
  }) => Profile(
    id: id,
    name: name ?? this.name,
    age: age ?? this.age,
    avatarId: avatarId ?? this.avatarId,
    createdAt: createdAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    themeChoice: themeChoice ?? this.themeChoice,
    appearance: appearance ?? this.appearance,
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
          other.appearance == appearance;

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

  /// Ham puan.
  final int points;

  /// Seri bonusu.
  final int bonus;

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
          other.bonus == bonus;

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
  );
}

/// Bitmiş tur. Puanlar `ilim_core` puanlamasından gelir; depolar hesaplamaz.
@immutable
final class FinishedRound {
  /// Bitmiş bir tur oluşturur. Koleksiyonlar kopyalanır.
  factory FinishedRound({
    required String runId,
    required int profileId,
    required Iterable<String> topicIds,
    required Difficulty difficulty,
    required int questionCount,
    required bool penalty,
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
    required Iterable<RoundAnswerRecord> answers,
  }) => FinishedRound._(
    runId: runId,
    profileId: profileId,
    topicIds: Set.unmodifiable(topicIds),
    difficulty: difficulty,
    questionCount: questionCount,
    penalty: penalty,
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
    answers: List.unmodifiable(answers),
  );

  const FinishedRound._({
    required this.runId,
    required this.profileId,
    required this.topicIds,
    required this.difficulty,
    required this.questionCount,
    required this.penalty,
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
  final bool penalty;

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

  /// Ham puan.
  final int rawScore;

  /// Seri bonusu.
  final int streakBonus;

  /// Toplam puan.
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

  /// Cevaplar.
  final List<RoundAnswerRecord> answers;

  static const DeepCollectionEquality _equality = DeepCollectionEquality();

  List<Object?> get _values => [
    runId,
    profileId,
    topicIds,
    difficulty,
    questionCount,
    penalty,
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
    answers,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinishedRound && _equality.equals(other._values, _values);

  @override
  int get hashCode => _equality.hash(_values);

  @override
  String toString() => 'FinishedRound($runId)';
}
