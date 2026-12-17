/// Niyet + kayıtlı ayarlar + seviye + bankadaki soru sayısı → tur ayarı.
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import '../content/levels.dart';
import '../content/question_selection.dart';
import '../content/repositories.dart';
import '../content/topic.dart';
import '../content/topic_selection.dart';
import '../round/review_round_question_source.dart';
import '../round/round_config.dart';
import '../user/age_rules.dart';
import '../user/models.dart';
import '../user/settings_policy.dart';
import 'intent_parser.dart';
import 'quiz_intent.dart';

/// Kayıtlı ayardan doldurulabilen alanlar.
enum SettingField {
  /// Konular.
  topics,

  /// Soru sayısı.
  questionCount,

  /// Zorluk.
  difficulty,

  /// Süre kipi.
  timeMode,
}

/// "Yarışman Hazır!" kartındaki bir not. Metinler uygulamanındır (ARB).
@immutable
sealed class RoundNotice {
  const RoundNotice();
}

/// Bankada istenenden az soru var: "20 soru istedin; bu seçimde 12 soru var".
final class FewQuestions extends RoundNotice {
  /// Bir not oluşturur.
  const FewQuestions({required this.requested, required this.available});

  /// İstenen.
  final int requested;

  /// Bankada olan.
  final int available;

  @override
  bool operator ==(Object other) =>
      other is FewQuestions &&
      other.requested == requested &&
      other.available == available;

  @override
  int get hashCode => Object.hash(FewQuestions, requested, available);

  @override
  String toString() => 'FewQuestions($requested, $available)';
}

/// Seviyeye uygun olmayan konular çıkarıldı; aynı gruptan uygun alt konular
/// önerilir (ör. Risale-i Nur → Bediüzzaman'ın hayatı).
final class LevelFiltered extends RoundNotice {
  /// Bir not oluşturur.
  LevelFiltered({
    required Iterable<String> removedTopicIds,
    Iterable<String> suggestedTopicIds = const [],
  }) : removedTopicIds = List.unmodifiable(removedTopicIds),
       suggestedTopicIds = List.unmodifiable(suggestedTopicIds);

  /// Çıkarılan alt konular.
  final List<String> removedTopicIds;

  /// Önerilen alt konular (turda olmayan, seviyeye uygun).
  final List<String> suggestedTopicIds;

  static const ListEquality<String> _equality = ListEquality<String>();

  @override
  bool operator ==(Object other) =>
      other is LevelFiltered &&
      _equality.equals(other.removedTopicIds, removedTopicIds) &&
      _equality.equals(other.suggestedTopicIds, suggestedTopicIds);

  @override
  int get hashCode => Object.hash(
    LevelFiltered,
    _equality.hash(removedTopicIds),
    _equality.hash(suggestedTopicIds),
  );

  @override
  String toString() =>
      'LevelFiltered(${removedTopicIds.join(', ')} → '
      '${suggestedTopicIds.join(', ')})';
}

/// Ayrıştırıcı sayıyı geçerli değere çekti (ör. 12 → 10).
final class CountAdjusted extends RoundNotice {
  /// Bir not oluşturur.
  const CountAdjusted({required this.requested, required this.adjusted});

  /// Kullanıcının yazdığı.
  final int requested;

  /// Kullanılan.
  final int adjusted;

  @override
  bool operator ==(Object other) =>
      other is CountAdjusted &&
      other.requested == requested &&
      other.adjusted == adjusted;

  @override
  int get hashCode => Object.hash(CountAdjusted, requested, adjusted);

  @override
  String toString() => 'CountAdjusted($requested → $adjusted)';
}

/// Belirtilmeyen alanlar kayıtlı ayardan geldi; kartta "kayıtlı ayarın".
final class FromSavedSetting extends RoundNotice {
  /// Bir not oluşturur.
  FromSavedSetting(Iterable<SettingField> fields)
    : fields = Set.unmodifiable(fields);

  /// Kayıtlı ayardan gelen alanlar.
  final Set<SettingField> fields;

  static const SetEquality<SettingField> _equality =
      SetEquality<SettingField>();

  @override
  bool operator ==(Object other) =>
      other is FromSavedSetting && _equality.equals(other.fields, fields);

  @override
  int get hashCode => Object.hash(FromSavedSetting, _equality.hash(fields));

  @override
  String toString() =>
      'FromSavedSetting(${fields.map((f) => f.name).join(', ')})';
}

/// Çözümleme sonucu.
@immutable
sealed class IntentResolution {
  const IntentResolution();
}

/// Kart gösterilebilir; tur [config] ile [Başla]'ya basılınca başlar.
final class RoundPlan extends IntentResolution {
  /// Bir plan oluşturur.
  RoundPlan(this.config, Iterable<RoundNotice> notices)
    : notices = List.unmodifiable(notices);

  /// Tur ayarı.
  final RoundConfig config;

  /// Karttaki notlar.
  final List<RoundNotice> notices;

  @override
  String toString() => 'RoundPlan($config, $notices)';
}

/// Seçimde hiç soru yok; Başla düğmesi gösterilmez.
final class NoQuestions extends IntentResolution {
  /// Bir sonuç oluşturur. [notices] nedeni açıklar (ör. [LevelFiltered]).
  NoQuestions(Iterable<RoundNotice> notices)
    : notices = List.unmodifiable(notices);

  /// Notlar.
  final List<RoundNotice> notices;

  @override
  String toString() => 'NoQuestions($notices)';
}

/// Tekrar edilecek yanlış yok: kart, boş tur ya da sahte tur oluşmaz.
final class ReviewEmpty extends IntentResolution {
  /// Sonuç.
  const ReviewEmpty();

  @override
  bool operator ==(Object other) => other is ReviewEmpty;

  @override
  int get hashCode => (ReviewEmpty).hashCode;

  @override
  String toString() => 'ReviewEmpty';
}

/// Niyeti ve kayıtlı ayarları tur ayarına çevirir.
final class IntentResolver {
  /// [questions] bankadaki soru sayısını verir. [review] verilmezse tekrar
  /// niyeti her zaman [ReviewEmpty] olur.
  const IntentResolver(this._questions, {this._review});

  final QuestionRepository _questions;
  final ReviewPlanner? _review;

  /// Rehber sonucunu çözer. `null` alanlar [saved]'dan doldurulur ve
  /// [FromSavedSetting] notuyla işaretlenir.
  ///
  /// Yanlış tekrarı [profileId] ister; konu yalnız niyette verilmişse
  /// sınırlanır (kayıtlı konu seçimi tekrarı daraltmaz).
  Future<IntentResolution> resolve(
    Parsed parsed, {
    required ProfileSettings saved,
    required AgeRules rules,
    required TopicCatalog catalog,
    int? profileId,
  }) async {
    final intent = parsed.intent;
    if (intent.kind == QuizIntentKind.reviewMistakes) {
      return _resolveReview(
        parsed,
        saved: saved,
        rules: rules,
        catalog: catalog,
        profileId: profileId,
      );
    }
    final fromSaved = <SettingField>{
      if (intent.topics == null) SettingField.topics,
      if (intent.questionCount == null) SettingField.questionCount,
      if (intent.difficulty == null) SettingField.difficulty,
      if (intent.timeMode == null) SettingField.timeMode,
    };
    final settings = saved.copyWith(
      topics: intent.topics,
      count: intent.questionCount,
      difficulty: intent.difficulty,
      mode: intent.timeMode,
    );
    return _resolve(
      settings,
      rules: rules,
      catalog: catalog,
      notices: [
        if ((parsed.requestedCount, intent.questionCount)
            case (final int requested, final int adjusted)
            when requested != adjusted)
          CountAdjusted(requested: requested, adjusted: adjusted),
        if (fromSaved.isNotEmpty) FromSavedSetting(fromSaved),
      ],
    );
  }

  /// Ana ekrandaki Başlat ve "bu tur için" ayarları: [settings] olduğu gibi
  /// kullanılır.
  Future<IntentResolution> resolveSettings(
    ProfileSettings settings, {
    required AgeRules rules,
    required TopicCatalog catalog,
  }) => _resolve(settings, rules: rules, catalog: catalog, notices: const []);

  Future<IntentResolution> _resolve(
    ProfileSettings settings, {
    required AgeRules rules,
    required TopicCatalog catalog,
    required List<RoundNotice> notices,
  }) async {
    final level = rules.contentLevel;
    final all = [...notices];
    final topics = _levelTopics(settings.topics, level, catalog, all);
    if (topics == null) return NoQuestions(all);

    // Tur kaynağı (`StandardRoundQuestionSource`) aynı kurucuyu kullanır;
    // böylece burada sayılan, turda gelen soru sayısıdır.
    final available = await _questions.count(
      QuestionCriteria.forRound(
        level: level,
        topics: topics,
        difficulty: settings.difficulty,
        count: settings.count,
      ),
    );
    if (available == 0) return NoQuestions(all);
    if (available < settings.count) {
      all.add(FewQuestions(requested: settings.count, available: available));
    }
    return RoundPlan(
      RoundConfig(
        topics: topics,
        difficulty: settings.difficulty,
        requestedCount: settings.count,
        availableCount: available,
        timeMode: settings.mode,
        penalty: SettingsPolicy.enforce(settings, rules).penalty,
        level: level,
        agePreset: rules.preset,
      ),
      all,
    );
  }

  /// Konu seçimini alt konulara açar ve seviyeye göre süzer; çıkarılanları
  /// [notices]'a yazar. Seçimden hiç konu kalmazsa `null`.
  TopicSelection? _levelTopics(
    TopicSelection selection,
    AgeLevel level,
    TopicCatalog catalog,
    List<RoundNotice> notices,
  ) {
    if (selection is! SelectedTopics) return TopicSelection.mixed;
    final ids = selection.ids;
    final expanded = <String>{};
    for (final id in ids) {
      // Paket güncellemesiyle kalkmış kimlikler sessizce düşer; kalan
      // yoksa aşağıda "soru yok" olur. Boş küme "Karışık" sayılmaz.
      if (catalog.groupById(id) != null || catalog.topicById(id) != null) {
        expanded.addAll(catalog.expand([id]));
      }
    }
    final allowed = [
      for (final id in expanded)
        if (catalog.topicById(id)!.isAvailableFor(level)) id,
    ];
    final removed = [
      for (final id in expanded)
        if (!allowed.contains(id)) id,
    ];
    if (removed.isNotEmpty) {
      final groups = {for (final id in removed) catalog.topicById(id)!.groupId};
      notices.add(
        LevelFiltered(
          removedTopicIds: removed,
          suggestedTopicIds: [
            for (final topic in catalog.topics)
              if (groups.contains(topic.groupId) &&
                  topic.isAvailableFor(level) &&
                  !allowed.contains(topic.id))
                topic.id,
          ],
        ),
      );
    }
    return allowed.isEmpty ? null : SelectedTopics(allowed);
  }

  Future<IntentResolution> _resolveReview(
    Parsed parsed, {
    required ProfileSettings saved,
    required AgeRules rules,
    required TopicCatalog catalog,
    required int? profileId,
  }) async {
    final planner = _review;
    if (planner == null || profileId == null) return const ReviewEmpty();
    final intent = parsed.intent;
    final fromSaved = <SettingField>{
      if (intent.questionCount == null) SettingField.questionCount,
      if (intent.timeMode == null) SettingField.timeMode,
    };
    final settings = saved.copyWith(
      count: intent.questionCount,
      mode: intent.timeMode,
    );
    final notices = <RoundNotice>[
      if ((parsed.requestedCount, intent.questionCount)
          case (final int requested, final int adjusted)
          when requested != adjusted)
        CountAdjusted(requested: requested, adjusted: adjusted),
      if (fromSaved.isNotEmpty) FromSavedSetting(fromSaved),
    ];
    final level = rules.contentLevel;
    final topics = _levelTopics(
      intent.topics ?? TopicSelection.mixed,
      level,
      catalog,
      notices,
    );
    if (topics == null) return NoQuestions(notices);
    final plan = await planner.plan(
      profileId: profileId,
      level: level,
      topics: topics,
      count: settings.count,
    );
    if (plan.isEmpty) return const ReviewEmpty();
    if (plan.isInsufficient) {
      notices.add(
        FewQuestions(
          requested: settings.count,
          available: plan.questions.length,
        ),
      );
    }
    return RoundPlan(
      RoundConfig(
        topics: topics,
        difficulty: Difficulty.mixed,
        requestedCount: settings.count,
        availableCount: plan.questions.length,
        timeMode: settings.mode,
        penalty: SettingsPolicy.enforce(settings, rules).penalty,
        level: level,
        agePreset: rules.preset,
        source: RoundSource.review,
      ),
      notices,
    );
  }
}
