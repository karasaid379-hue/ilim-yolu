/// Akıllı Rehber'in ayrıştırıcı sözleşmesi (`docs/01-mimari.md`).
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import '../content/levels.dart';
import '../content/topic.dart';
import '../user/models.dart';
import 'quiz_intent.dart';

/// Akıllı Rehber'in bağlamı. Yalnızca cihazda kullanılır; hiçbir alanı
/// yapay zekâ sağlayıcısına gönderilmez. Ad ve yaş taşımaz.
@immutable
final class IntentContext {
  /// Bir bağlam oluşturur.
  const IntentContext({
    required this.level,
    required this.savedSettings,
    required this.catalog,
  });

  /// Profilin içerik seviyesi.
  final AgeLevel level;

  /// Profilin oturumdaki yarışma ayarları (belirtilmeyen alanlar buradan).
  final ProfileSettings savedSettings;

  /// Konu kataloğu: kimlikler, adlar, takma adlar, `min_level`.
  final TopicCatalog catalog;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IntentContext &&
          other.level == level &&
          other.savedSettings == savedSettings &&
          other.catalog == catalog;

  @override
  int get hashCode => Object.hash(level, savedSettings, catalog);

  @override
  String toString() => 'IntentContext';
}

/// Niyeti kimin anladığı.
enum IntentSource {
  /// Cihazdaki kural tabanlı ayrıştırıcı.
  rules,

  /// Dal 2'deki yapay zekâ ayrıştırıcısı.
  llm,
}

/// Niyet çözümleme sonucu.
@immutable
sealed class IntentParseResult {
  const IntentParseResult();

  /// Şema v3 JSON'u; altı anahtar her zaman yazılır.
  Map<String, Object?> toIntentJson();
}

/// Kurulabilir bir niyet anlaşıldı.
final class Parsed extends IntentParseResult {
  /// Bir sonuç oluşturur. [requestedCount], ayrıştırıcı sayıyı geçerli değere
  /// çektiyse kullanıcının yazdığı sayıdır (kartta bildirilir).
  const Parsed({
    required this.intent,
    required this.source,
    this.requestedCount,
    this.reportMisunderstanding,
  });

  /// Anlaşılan niyet.
  final QuizIntent intent;

  /// Kim anladı.
  final IntentSource source;

  /// Sayı geçerli değere çekildiyse kullanıcının yazdığı sayı; yoksa null.
  final int? requestedCount;

  /// "Yanlış anladı" bildirimi; Dal 1'de null, Dal 2'de yapay zekâ
  /// kaynaklı sonuçlarda dolu.
  final Future<void> Function()? reportMisunderstanding;

  /// Sayı ayrıştırıcı tarafından değiştirildi mi. Sayılardan biri yoksa
  /// (istenen ya da çekilen) değişiklik yoktur.
  bool get countAdjusted =>
      requestedCount != null &&
      intent.questionCount != null &&
      requestedCount != intent.questionCount;

  @override
  Map<String, Object?> toIntentJson() => intent.toJson();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Parsed &&
          other.intent == intent &&
          other.source == source &&
          other.requestedCount == requestedCount &&
          other.reportMisunderstanding == reportMisunderstanding;

  @override
  int get hashCode =>
      Object.hash(intent, source, requestedCount, reportMisunderstanding);

  @override
  String toString() => 'Parsed($intent, ${source.name})';
}

/// İstek anlaşılamadı. Uygulama sabit metin ve örnek çipler gösterir.
final class Unclear extends IntentParseResult {
  /// Bir sonuç oluşturur. [suggestedTopicIds], istek birden çok konuya eşit
  /// uyduğunda önerilecek konulardır; JSON'a yazılmaz.
  Unclear({Iterable<String> suggestedTopicIds = const []})
    : suggestedTopicIds = List.unmodifiable(suggestedTopicIds);

  /// Önerilecek konu kimlikleri.
  final List<String> suggestedTopicIds;

  @override
  Map<String, Object?> toIntentJson() => {
    for (final key in IntentJsonKeys.all) key: null,
    IntentJsonKeys.intent: IntentJsonKeys.unclear,
  };

  static const ListEquality<String> _equality = ListEquality<String>();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Unclear &&
          _equality.equals(other.suggestedTopicIds, suggestedTopicIds);

  @override
  int get hashCode => _equality.hash(suggestedTopicIds);

  @override
  String toString() => 'Unclear(${suggestedTopicIds.join(', ')})';
}

/// Rehber'in yapmadığı bir istek. Metinler uygulamanın sabit metinleridir.
final class Refused extends IntentParseResult {
  /// Bir sonuç oluşturur. [suggestedTopicIds] bilgi sorusunda önerilecek
  /// konulardır.
  Refused({required this.reason, Iterable<String> suggestedTopicIds = const []})
    : suggestedTopicIds = List.unmodifiable(suggestedTopicIds);

  /// Neden.
  final RefusalReason reason;

  /// Önerilecek konu kimlikleri.
  final List<String> suggestedTopicIds;

  @override
  Map<String, Object?> toIntentJson() => {
    for (final key in IntentJsonKeys.all) key: null,
    IntentJsonKeys.intent: IntentJsonKeys.refuse,
    IntentJsonKeys.topics: suggestedTopicIds.isEmpty
        ? null
        : (suggestedTopicIds.toList()..sort()),
    IntentJsonKeys.refusalReason: reason.jsonValue,
  };

  static const ListEquality<String> _equality = ListEquality<String>();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Refused &&
          other.reason == reason &&
          _equality.equals(other.suggestedTopicIds, suggestedTopicIds);

  @override
  int get hashCode => Object.hash(reason, _equality.hash(suggestedTopicIds));

  @override
  String toString() =>
      'Refused(${reason.name}, ${suggestedTopicIds.join(', ')})';
}

/// Doğal Türkçe komutu yarışma niyetine çeviren çözümleyici.
abstract interface class IntentParser {
  /// Çözümleyicinin benzersiz kimliği (`rules`, `llm`).
  String get id;

  /// [text] komutunu çözümler. Metin saklanmaz ve loglanmaz.
  Future<IntentParseResult> parse(String text, IntentContext context);
}
