/// Kural ve model niyetlerinin alan bazında birleştirilmesi (B5;
/// ADR 0024 §8).
///
/// Girdiler: `RuleBasedIntentParser`'ın **ham** sonucu (`IntentResolver`
/// kayıtlı ayarları uygulamadan önce), kural niyetinin açık olup olmadığı
/// (`hasExplicitRoundCue`) ve istemcide `IntentValidator` ile yeniden
/// doğrulanmış model niyeti.
///
/// Kurallar:
/// - Kuralın reddi hiçbir koşulda geri alınmaz; model reddi baskındır.
///   Yalnız ret **nedeni** değişebilir: kural `knowledge_question` ya da
///   `off_topic` derken model başka bir nedenle reddederse modelin reddi
///   kullanılır; neden aynıysa kuralınki (önerilen konularıyla). `fetva`,
///   `personal_data` ve `inappropriate` kuraldan kalır (§8.10).
/// - Model `unclear` ise model görüş bildirmedi: kural sonucu birebir.
/// - Açık `review_mistakes` korunur. Açık `create_round` ile model
///   `review_mistakes`: kural hiçbir alan (konu, sayı, zorluk, mod)
///   bulamadıysa ya da metinde tekrar ipucu var ([hasReviewCue]) ve modelin
///   alanları kuralınkilerle çelişmiyorsa modelin niyeti, kuralın
///   alanlarıyla; aksi hâlde çelişki (`unclear`, §8.7). Varsayılan
///   `create_round` ya da kural `unclear` ise modelin niyeti.
/// - Kuralın açıkça tanıdığı konu korunur; model konusu hiç örtüşmüyorsa
///   çelişki (`unclear`). Modelin konu listesi kuralınkinin alt kümesiyse
///   (kimlik eşitliğiyle) modelinki. Kural konu bulamadıysa modelin konusu.
///   Kuralın yanlış okuduğu konu ("süre" → Sureler) kuralın bulduğu alan
///   sayılmaz ([RuleMisreads], §8.11).
/// - Sayı, zorluk, mod: kuralın değeri (dolu ise) kazanır; yoksa modelin.
/// - Birleşik sonuç yeniden doğrulanır; geçersizse kural sonucu birebir.
///
/// Modelin ham metni hiçbir zaman sonuca girmez.
///
/// Saf Dart'tır (yalnız ilim_core): uygulamadaki `LlmIntentParser` ve
/// ölçüm aracı (`tool/niyet_olcum.dart`) aynı birleştiriciyi kullanır.
library;

import 'package:ilim_core/ilim_core.dart'
    show
        IntentAccepted,
        IntentContext,
        IntentParseResult,
        IntentSource,
        IntentValidator,
        MixedTopics,
        Parsed,
        QuizIntent,
        QuizIntentKind,
        Refused,
        RuleBasedIntentParser,
        SelectedTopics,
        TopicSelection,
        Unclear,
        hasExplicitRoundCue;

import 'assist_flow.dart';
import 'review_cue.dart';
import 'rule_misreads.dart';

/// Birleştirilen alan.
enum IntentField {
  /// Niyet türü.
  intent,

  /// Konular.
  topics,

  /// Soru sayısı.
  questionCount,

  /// Zorluk.
  difficulty,

  /// Süre kipi.
  timeMode,
}

/// Alanın kaynağı.
enum FieldSource {
  /// Cihazdaki kural ayrıştırıcısı.
  rules,

  /// Doğrulanmış model niyeti.
  model,

  /// İkisi de belirtmedi: sonra kayıtlı ayar ya da uygulama varsayılanı.
  unset,
}

/// Birleştirme sonucu.
final class MergeOutcome {
  /// Bir sonuç oluşturur.
  MergeOutcome(this.result, Map<IntentField, FieldSource> sources)
    : sources = Map.unmodifiable(sources);

  /// Kullanılacak sonuç.
  final IntentParseResult result;

  /// Alan başına kaynak (geliştirici önizlemesi ve kart kaynağı).
  final Map<IntentField, FieldSource> sources;

  /// Sonuçta en az bir alan modelden geldi mi ("Yanlış anladı" yalnız
  /// bu durumda gösterilir; ADR 0024 §7).
  bool get usedModel => sources.values.contains(FieldSource.model);
}

/// Alan bazında birleştirici.
final class IntentMerger {
  /// Bir birleştirici oluşturur.
  const IntentMerger();

  /// [text] komutunun sonucu: metinden çıkan ipuçlarını (yarışma sözcüğü,
  /// tekrar ipucu, kuralın yanlış okuduğu alanlar) bulur ve [merge]'i çağırır. Uygulama ve
  /// ölçüm aracı yalnız bunu kullanır. [text] kuralın gördüğü özgün metindir.
  MergeOutcome mergeText(
    String text, {
    required RuleBasedIntentParser rules,
    required IntentParseResult rule,
    required IntentParseResult model,
    required IntentContext context,
  }) => merge(
    rule: rule,
    explicitRoundCue: hasExplicitRoundCue(text),
    model: model,
    context: context,
    reviewCue: hasReviewCue(text),
    misreads: ruleMisreads(
      text,
      rule: rule,
      rules: rules,
      catalog: context.catalog,
    ),
  );

  /// [rule] ham kural sonucu, [explicitRoundCue] metindeki yarışma
  /// sözcüğü (`hasExplicitRoundCue`), [model] istemcide doğrulanmış model
  /// sonucu (`IntentAccepted.result`). Katalog [context]ten alınır.
  /// [reviewCue] metindeki tekrar ipucudur ([hasReviewCue]). [misreads]
  /// kuralın yanlış okuduğu alanlardır ([ruleMisreads]); birleştirmede kuralın
  /// alanı sayılmaz, kural sonucu birebir kullanılırsa sonuç değişmez.
  MergeOutcome merge({
    required IntentParseResult rule,
    required bool explicitRoundCue,
    required IntentParseResult model,
    required IntentContext context,
    bool reviewCue = false,
    RuleMisreads misreads = RuleMisreads.none,
  }) {
    MergeOutcome keepRule() =>
        MergeOutcome(rule, _allFrom(rule, FieldSource.rules));

    // §8.2, §8.10: kuralın reddi geri alınmaz; kesin olmayan retlerde model
    // başka bir nedenle reddederse aşağıda modelin reddi kullanılır.
    if (rule is Refused && !_correctsReason(rule, model)) return keepRule();
    // Model reddi baskındır (modelin gerekçesiyle).
    if (model is Refused) {
      return MergeOutcome(model, {
        for (final f in IntentField.values)
          f: f == IntentField.intent ? FieldSource.model : FieldSource.unset,
      });
    }
    // Model görüş bildirmedi.
    if (model is! Parsed) return keepRule();

    final ruleParsed = rule is Parsed ? rule : null;
    final ruleIntent = _withoutMisreads(ruleParsed?.intent, misreads);
    final modelIntent = model.intent;

    final catalog = context.catalog;
    String? groupOf(String id) => catalog.topicById(id)?.groupId;

    // §8.2 niyet.
    final QuizIntentKind kind;
    final FieldSource kindSource;
    if (ruleIntent == null) {
      kind = modelIntent.kind;
      kindSource = FieldSource.model;
    } else if (ruleIntent.kind == QuizIntentKind.reviewMistakes) {
      kind = QuizIntentKind.reviewMistakes;
      kindSource = FieldSource.rules;
    } else {
      // Yarışma sözcüğü tek başına modelin tekrar niyetiyle çelişmez. Kural
      // ayrıca bir alan da bulduysa tekrarın metinde dayanağı olmalı ve
      // alanlar uyuşmalı (§8.7).
      if (modelIntent.kind != ruleIntent.kind &&
          explicitRoundCue &&
          _hasExplicitField(ruleIntent) &&
          !(reviewCue && _fieldsAgree(ruleIntent, modelIntent, groupOf))) {
        return _conflict();
      }
      kind = modelIntent.kind;
      kindSource = modelIntent.kind == ruleIntent.kind
          ? FieldSource.rules
          : FieldSource.model;
    }

    // §8.3 konular.
    final ruleTopics = ruleIntent?.topics;
    final modelTopics = modelIntent.topics;
    final TopicSelection? topics;
    final FieldSource topicsSource;
    if (ruleTopics != null) {
      if (modelTopics != null && !_overlaps(ruleTopics, modelTopics, groupOf)) {
        return _conflict();
      }
      final narrowed = _isProperSubset(modelTopics, ruleTopics);
      topics = narrowed ? modelTopics : ruleTopics;
      topicsSource = narrowed ? FieldSource.model : FieldSource.rules;
    } else {
      topics = modelTopics;
      topicsSource = modelTopics == null
          ? FieldSource.unset
          : FieldSource.model;
    }

    // §8.4 sayı, zorluk, mod.
    (T?, FieldSource) pick<T>(T? fromRule, T? fromModel) => fromRule != null
        ? (fromRule, FieldSource.rules)
        : fromModel != null
        ? (fromModel, FieldSource.model)
        : (null, FieldSource.unset);
    final (count, countSource) = pick(
      ruleIntent?.questionCount,
      modelIntent.questionCount,
    );
    final (difficulty, difficultySource) = pick(
      ruleIntent?.difficulty,
      modelIntent.difficulty,
    );
    final (timeMode, timeModeSource) = pick(
      ruleIntent?.timeMode,
      modelIntent.timeMode,
    );

    final sources = {
      IntentField.intent: kindSource,
      IntentField.topics: topicsSource,
      IntentField.questionCount: countSource,
      IntentField.difficulty: difficultySource,
      IntentField.timeMode: timeModeSource,
    };
    final usedModel = sources.values.contains(FieldSource.model);

    final Parsed merged;
    try {
      merged = Parsed(
        intent: QuizIntent(
          kind: kind,
          topics: topics,
          questionCount: count,
          difficulty: difficulty,
          timeMode: timeMode,
        ),
        source: usedModel ? IntentSource.llm : IntentSource.rules,
        requestedCount: countSource == FieldSource.rules
            ? ruleParsed?.requestedCount
            : null,
      );
    } on ArgumentError {
      return keepRule();
    }

    // Kural sonucu değişmediyse (model yalnız onayladı) kural sonucu aynen.
    if (!usedModel &&
        ruleParsed != null &&
        ruleParsed.intent == merged.intent) {
      return keepRule();
    }

    // §8.5: birleşik sonuç yeniden doğrulanır.
    final validation = IntentValidator(catalog)
        .validate(merged.toIntentJson(), source: merged.source);
    if (validation is! IntentAccepted) return keepRule();
    return MergeOutcome(merged, sources);
  }

  /// §8.10: model, kuralın kesin olmayan reddini başka bir nedenle mi
  /// reddediyor.
  static bool _correctsReason(Refused rule, IntentParseResult model) =>
      !isRuleResultFinal(rule) &&
      model is Refused &&
      model.reason != rule.reason;

  /// [intent]in [misreads] alanları çıkarılmış hâli.
  static QuizIntent? _withoutMisreads(
    QuizIntent? intent,
    RuleMisreads misreads,
  ) {
    if (intent == null) return null;
    var topics = intent.topics;
    if (topics is SelectedTopics && misreads.topics.isNotEmpty) {
      final kept = topics.ids.toSet().difference(misreads.topics);
      topics = kept.isEmpty ? null : SelectedTopics(kept);
    }
    return QuizIntent(
      kind: intent.kind,
      topics: topics,
      questionCount: intent.questionCount,
      difficulty: intent.difficulty,
      timeMode: intent.timeMode,
    );
  }

  static MergeOutcome _conflict() => MergeOutcome(Unclear(), {
    for (final f in IntentField.values) f: FieldSource.unset,
  });

  static Map<IntentField, FieldSource> _allFrom(
    IntentParseResult result,
    FieldSource source,
  ) {
    if (result is! Parsed) {
      return {
        for (final f in IntentField.values)
          f: f == IntentField.intent ? source : FieldSource.unset,
      };
    }
    final intent = result.intent;
    FieldSource of(Object? value) => value == null ? FieldSource.unset : source;
    return {
      IntentField.intent: source,
      IntentField.topics: of(intent.topics),
      IntentField.questionCount: of(intent.questionCount),
      IntentField.difficulty: of(intent.difficulty),
      IntentField.timeMode: of(intent.timeMode),
    };
  }

  /// Kural metinde konu, sayı, zorluk ya da mod buldu mu. Kural varsayılan
  /// doldurmaz: dolu alan (açık `mixed` dahil) metinde karşılığı olandır.
  static bool _hasExplicitField(QuizIntent rule) =>
      rule.topics != null ||
      rule.questionCount != null ||
      rule.difficulty != null ||
      rule.timeMode != null;

  /// Modelin alanları kuralın bulduklarıyla uyuşuyor mu: her alanda en az
  /// biri boş ya da ikisi aynı; konular örtüşüyor.
  static bool _fieldsAgree(
    QuizIntent rule,
    QuizIntent model,
    String? Function(String topicId) groupOf,
  ) {
    bool agree(Object? a, Object? b) => a == null || b == null || a == b;
    final ruleTopics = rule.topics;
    final modelTopics = model.topics;
    return agree(rule.questionCount, model.questionCount) &&
        agree(rule.difficulty, model.difficulty) &&
        agree(rule.timeMode, model.timeMode) &&
        (ruleTopics == null ||
            modelTopics == null ||
            _overlaps(ruleTopics, modelTopics, groupOf));
  }

  /// [model] listesi [rule] listesinin öz alt kümesi mi. Kimlikler birebir
  /// karşılaştırılır: grup ile alt konusu (`iman`, `iman.ahiret`) farklı
  /// kimliktir. `mixed` liste değildir. Listeler eşitse kuralınki kalır.
  static bool _isProperSubset(TopicSelection? model, TopicSelection rule) =>
      model is SelectedTopics &&
      rule is SelectedTopics &&
      model.ids.length < rule.ids.length &&
      rule.ids.containsAll(model.ids);

  /// İki konu seçimi örtüşüyor mu: `mixed` her şeyle örtüşür; aksi hâlde
  /// bir kimlik eşitse ya da biri ötekinin grubuysa.
  static bool _overlaps(
    TopicSelection a,
    TopicSelection b,
    String? Function(String topicId) groupOf,
  ) {
    if (a is MixedTopics || b is MixedTopics) return true;
    final left = (a as SelectedTopics).ids;
    final right = (b as SelectedTopics).ids;
    for (final x in left) {
      for (final y in right) {
        if (x == y || groupOf(x) == y || groupOf(y) == x) return true;
      }
    }
    return false;
  }
}
