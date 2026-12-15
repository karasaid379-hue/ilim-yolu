/// Akıllı Rehber niyeti (şema v3, `docs/adr/0015-niyet-semasi-v3.md`).
library;

import 'package:meta/meta.dart';

import '../content/levels.dart';
import '../content/topic_selection.dart';
import '../user/models.dart';

/// Niyet JSON'unun anahtarları; her biri her zaman yazılır.
abstract final class IntentJsonKeys {
  /// Niyet türü.
  static const String intent = 'intent';

  /// Konular.
  static const String topics = 'topics';

  /// Soru sayısı.
  static const String questionCount = 'question_count';

  /// Zorluk.
  static const String difficulty = 'difficulty';

  /// Süre kipi.
  static const String timeMode = 'time_mode';

  /// Reddetme nedeni.
  static const String refusalReason = 'refusal_reason';

  /// Altı anahtar, şemadaki sırayla.
  static const List<String> all = [
    intent,
    topics,
    questionCount,
    difficulty,
    timeMode,
    refusalReason,
  ];

  /// `topics` alanında "açıkça bütün konular" değeri.
  static const String mixedTopics = 'mixed';

  /// `intent` alanında "anlaşılamadı" değeri.
  static const String unclear = 'unclear';

  /// `intent` alanında "reddedildi" değeri.
  static const String refuse = 'refuse';
}

/// Kurulabilir niyet türü. JSON'daki `unclear` ve `refuse` bu türde yoktur;
/// onlar `Unclear` ve `Refused` sonuçlarıdır.
enum QuizIntentKind {
  /// Yeni yarışma.
  createRound('create_round'),

  /// Cihazdaki geçmiş yanlışlardan tekrar.
  reviewMistakes('review_mistakes');

  const QuizIntentKind(this.jsonValue);

  /// JSON değeri.
  final String jsonValue;

  /// JSON değerinden tür; tanınmıyorsa null.
  static QuizIntentKind? fromJson(Object? value) {
    for (final kind in values) {
      if (kind.jsonValue == value) return kind;
    }
    return null;
  }
}

/// Reddetme nedeni.
enum RefusalReason {
  /// Dinî hüküm (fetva) sorusu: bir hocaya veya Diyanet İşleri
  /// Başkanlığı'nın resmî kanallarına yönlendirilir.
  fetva('fetva'),

  /// Bilgi sorusu: cevaplanmaz, o konuda yarışma önerilir.
  knowledgeQuestion('knowledge_question'),

  /// Konu dışı istek.
  offTopic('off_topic'),

  /// Kişisel veri isteği.
  personalData('personal_data'),

  /// Uygunsuz istek.
  inappropriate('inappropriate');

  const RefusalReason(this.jsonValue);

  /// JSON değeri.
  final String jsonValue;

  /// JSON değerinden neden; tanınmıyorsa null.
  static RefusalReason? fromJson(Object? value) {
    for (final reason in values) {
      if (reason.jsonValue == value) return reason;
    }
    return null;
  }
}

/// Zorluğun niyet JSON'undaki değeri (`easy`, `medium`, `hard`, `mixed`).
String difficultyToJson(Difficulty difficulty) => difficulty.name;

/// Niyet JSON'undaki zorluk değerinden zorluk; tanınmıyorsa null.
Difficulty? difficultyFromJson(Object? value) {
  for (final difficulty in Difficulty.values) {
    if (difficulty.name == value) return difficulty;
  }
  return null;
}

/// Süre kipinin niyet JSON'undaki değeri (`classic`, `relaxed`, `untimed`).
String timeModeToJson(QuizMode mode) => mode.name;

/// Niyet JSON'undaki süre değerinden kip; tanınmıyorsa null.
QuizMode? timeModeFromJson(Object? value) {
  for (final mode in QuizMode.values) {
    if (mode.name == value) return mode;
  }
  return null;
}

/// Konu seçiminin niyet JSON'undaki değeri: null, `"mixed"` veya sıralı dizi.
Object? topicsToJson(TopicSelection? topics) => switch (topics) {
  null => null,
  MixedTopics() => IntentJsonKeys.mixedTopics,
  SelectedTopics(:final ids) => ids.toList()..sort(),
};

/// Kurulabilir bir yarışma niyeti. `null` alan "belirtilmedi" demektir;
/// çözümleyici onu kayıtlı ayarla doldurur.
@immutable
final class QuizIntent {
  /// Bir niyet oluşturur. [questionCount] verilirse 10–50 arası 5'in katı
  /// olmalıdır; sayıyı geçerli değere çekmek ayrıştırıcının işidir.
  factory QuizIntent({
    required QuizIntentKind kind,
    TopicSelection? topics,
    int? questionCount,
    Difficulty? difficulty,
    QuizMode? timeMode,
  }) {
    if (questionCount != null && !ProfileSettings.isValidCount(questionCount)) {
      throw ArgumentError.value(
        questionCount,
        'questionCount',
        '10–50 arası, 5 adımlı',
      );
    }
    return QuizIntent._(
      kind: kind,
      topics: topics,
      questionCount: questionCount,
      difficulty: difficulty,
      timeMode: timeMode,
    );
  }

  const QuizIntent._({
    required this.kind,
    required this.topics,
    required this.questionCount,
    required this.difficulty,
    required this.timeMode,
  });

  /// Niyet türü.
  final QuizIntentKind kind;

  /// Konular: null belirtilmedi, [MixedTopics] açıkça bütün konular.
  final TopicSelection? topics;

  /// Soru sayısı; null belirtilmedi.
  final int? questionCount;

  /// Zorluk; null belirtilmedi.
  final Difficulty? difficulty;

  /// Süre kipi; null belirtilmedi.
  final QuizMode? timeMode;

  /// Şema v3 JSON'u; altı anahtar her zaman yazılır.
  Map<String, Object?> toJson() => {
    IntentJsonKeys.intent: kind.jsonValue,
    IntentJsonKeys.topics: topicsToJson(topics),
    IntentJsonKeys.questionCount: questionCount,
    IntentJsonKeys.difficulty: difficulty == null
        ? null
        : difficultyToJson(difficulty!),
    IntentJsonKeys.timeMode: timeMode == null
        ? null
        : timeModeToJson(timeMode!),
    IntentJsonKeys.refusalReason: null,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizIntent &&
          other.kind == kind &&
          other.topics == topics &&
          other.questionCount == questionCount &&
          other.difficulty == difficulty &&
          other.timeMode == timeMode;

  @override
  int get hashCode =>
      Object.hash(kind, topics, questionCount, difficulty, timeMode);

  @override
  String toString() => 'QuizIntent(${toJson()})';
}

/// [requested] sayısını en yakın geçerli soru sayısına çeker: 10'dan küçük
/// 10, 50'den büyük 50, arada en yakın 5'in katı (12 → 10, 13 → 15,
/// 23 → 25). Doğrulayıcı yuvarlamaz; bunu ayrıştırıcılar kullanır
/// ve değişikliği `Parsed.requestedCount` ile bildirir (ADR 0015).
int nearestValidCount(int requested) {
  if (requested <= ProfileSettings.minCount) return ProfileSettings.minCount;
  if (requested >= ProfileSettings.maxCount) return ProfileSettings.maxCount;
  const step = ProfileSettings.countStep;
  final lower = requested - requested % step;
  return requested - lower < (step + 1) ~/ 2 ? lower : lower + step;
}
