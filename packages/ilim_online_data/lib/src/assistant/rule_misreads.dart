/// Kural ayrıştırıcısının metinde karşılığı olmadan doldurduğu alanlar (B5;
/// ADR 0024 §8.11).
///
/// - **"süre" → Sureler:** Dal 1 ayrıştırıcısı metni katlar (ü → u): "süre
///   uzun olsun" isteğindeki "süre", `sure` takma adıyla Sureler konusuna
///   eşleşir. Özgün yazımdaki "ü" iki sözcüğü ayırır.
///
/// Birleştirici bu alanları kullanıcının açık seçimi sayarsa istenmeyen bir
/// ayar kalır ya da model sonucuyla sahte bir çelişki doğar. Denetim, şüpheli
/// ifadeyi çıkarıp kuralı yeniden çalıştırır: alan yine bulunuyorsa başka bir
/// dayanağı vardır ve korunur.
library;

import 'package:ilim_core/ilim_core.dart'
    show
        IntentParseResult,
        Parsed,
        RuleBasedIntentParser,
        SelectedTopics,
        TopicCatalog,
        Unclear,
        trLower;
import 'package:ilim_online_contracts/ilim_online_contracts.dart'
    show normalizeAssistantText;

/// Kuralın yanlış okuduğu alanlar.
final class RuleMisreads {
  /// Bir kayıt oluşturur.
  const RuleMisreads({this.topics = const {}});

  /// Yanlış okunan alan yok.
  static const RuleMisreads none = RuleMisreads();

  /// Yalnız "süre" sözcüğüne dayanan konular.
  final Set<String> topics;
}

/// Yalnız zaman anlamı taşıyan biçimler. "süreler" ve hâl ekli öteki
/// biçimler "sureler" sözcüğünün yanlış yazımı da olabildiği için yoktur.
final RegExp _durationWord = RegExp(
  r'(?<![\p{L}\p{N}])süre(?:si|yi|sini)?(?![\p{L}\p{N}])',
  unicode: true,
);

/// [rule] sonucunda [text]te karşılığı olmayan alanlar. [rule], [text]in ham
/// kural sonucudur.
RuleMisreads ruleMisreads(
  String text, {
  required IntentParseResult rule,
  required RuleBasedIntentParser rules,
  required TopicCatalog catalog,
}) {
  if (rule is! Parsed) return RuleMisreads.none;
  final lower = trLower(normalizeAssistantText(text));

  // İfade çıkarılmış metnin kural sonucu; karşılaştırılamıyorsa null.
  IntentParseResult? without(RegExp phrase) {
    // Yer tutucu tek harftir: hiçbir konuya uymaz, komşu sözcükleri
    // birleştirmez.
    final masked = lower.replaceAll(phrase, 'x');
    if (masked == lower) return null;
    final result = rules.parseText(masked, catalog);
    final comparable =
        result is Parsed ||
        result is Unclear && result.suggestedTopicIds.isEmpty;
    return comparable ? result : null;
  }

  final topics = _topicIds(rule);
  final timeless = topics.isEmpty ? null : without(_durationWord);
  return RuleMisreads(
    topics: timeless == null
        ? const {}
        : topics.difference(_topicIds(timeless)),
  );
}

Set<String> _topicIds(IntentParseResult result) {
  final topics = result is Parsed ? result.intent.topics : null;
  return topics is SelectedTopics ? topics.ids.toSet() : const {};
}
