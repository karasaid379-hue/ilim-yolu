/// Niyet JSON'unun (şema v3) doğrulanması ve sonuca çevrilmesi.
///
/// Kurallar `content/schema/niyet.schema.json` ile aynıdır (eşdeğerlik testi:
/// `test/intent_validator_test.dart`); ek olarak konu kimlikleri katalogda
/// aranır ve kısa adlar tam kimliğe çevrilir. Sınır dışı sayı reddedilir,
/// yuvarlanmaz: yuvarlamak ayrıştırıcının işidir (ADR 0015).
library;

import 'package:meta/meta.dart';

import '../content/topic.dart';
import '../content/topic_selection.dart';
import '../user/models.dart';
import 'intent_parser.dart';
import 'quiz_intent.dart';

/// Doğrulama hata kodu.
enum IntentErrorCode {
  /// Zorunlu anahtar yok (`null` değerden ayrıdır).
  missingField,

  /// Şemada tanımlanmayan anahtar.
  unknownField,

  /// `null` olamayan alan `null`.
  nullNotAllowed,

  /// Değerin türü yanlış (ör. sayı yerine metin).
  invalidType,

  /// İzin verilen değerlerden biri değil.
  invalidEnum,

  /// Sayı veya liste uzunluğu sınır dışında.
  outOfRange,

  /// Konu kimliği katalogda yok, biçimi geçersiz ya da kısa ad birden çok
  /// konuya uyuyor.
  unknownTopic,

  /// Alanlar birbiriyle çelişiyor (ör. `refuse` iken `refusal_reason` boş).
  inconsistent,
}

/// Tek bir doğrulama hatası. Alan değeri taşımaz: model çıktısı kullanıcı
/// metnini yansıtabilir, hata loglansa da metin düşmesin.
@immutable
final class IntentError {
  /// Bir hata oluşturur.
  const IntentError(this.code, this.field);

  /// Kod.
  final IntentErrorCode code;

  /// Alan adı (JSON anahtarı); kök için boş.
  final String field;

  @override
  bool operator ==(Object other) =>
      other is IntentError && other.code == code && other.field == field;

  @override
  int get hashCode => Object.hash(code, field);

  @override
  String toString() => 'IntentError(${code.name}, $field)';
}

/// Doğrulama sonucu.
@immutable
sealed class IntentValidation {
  const IntentValidation();
}

/// Niyet geçerli; [result] karta götürülebilir.
final class IntentAccepted extends IntentValidation {
  /// Geçerli sonuç.
  const IntentAccepted(this.result);

  /// Doğrulanmış ve konu kimlikleri tam kimliğe çevrilmiş sonuç.
  final IntentParseResult result;

  @override
  bool operator ==(Object other) =>
      other is IntentAccepted && other.result == result;

  @override
  int get hashCode => result.hashCode;

  @override
  String toString() => 'IntentAccepted($result)';
}

/// Niyet geçersiz; karta ulaşmaz.
final class IntentRejected extends IntentValidation {
  /// Hatalarla ret.
  IntentRejected(Iterable<IntentError> errors)
    : errors = List.unmodifiable(errors);

  /// Bütün hatalar (en az bir).
  final List<IntentError> errors;

  /// Hata kodları.
  Set<IntentErrorCode> get codes => {for (final e in errors) e.code};

  @override
  String toString() => 'IntentRejected(${errors.join(', ')})';
}

/// Niyet JSON'unu şema v3'e ve konu kataloğuna göre doğrular.
final class IntentValidator {
  /// [catalog] konu kimliklerinin kaynağıdır.
  const IntentValidator(this.catalog);

  /// Konu kataloğu.
  final TopicCatalog catalog;

  /// Dizideki en çok konu sayısı.
  static const int maxTopics = 12;

  static final RegExp _topicPattern = RegExp(r'^[a-z_]+(\.[a-z_]+)?$');

  static const List<String> _intentValues = [
    'create_round',
    'review_mistakes',
    IntentJsonKeys.unclear,
    IntentJsonKeys.refuse,
  ];

  /// [json] (`jsonDecode` çıktısı) değerini doğrular. Geçerliyse sonuç
  /// [source] ile işaretlenir.
  IntentValidation validate(
    Object? json, {
    IntentSource source = IntentSource.rules,
  }) {
    if (json is! Map<String, Object?>) {
      return IntentRejected(const [
        IntentError(IntentErrorCode.invalidType, ''),
      ]);
    }
    final errors = <IntentError>[];
    void fail(IntentErrorCode code, String field) =>
        errors.add(IntentError(code, field));

    for (final key in json.keys) {
      if (!IntentJsonKeys.all.contains(key)) {
        fail(IntentErrorCode.unknownField, key);
      }
    }
    for (final key in IntentJsonKeys.all) {
      if (!json.containsKey(key)) fail(IntentErrorCode.missingField, key);
    }

    final intent = _intent(json, fail);
    final topics = _topics(json, fail);
    final count = _count(json, fail);
    final difficulty = _enum(
      json,
      IntentJsonKeys.difficulty,
      difficultyFromJson,
      fail,
    );
    final timeMode = _enum(
      json,
      IntentJsonKeys.timeMode,
      timeModeFromJson,
      fail,
    );
    final reason = _enum(
      json,
      IntentJsonKeys.refusalReason,
      RefusalReason.fromJson,
      fail,
    );

    if (intent != null) {
      _checkConsistency(json, intent, fail);
    }
    if (errors.isNotEmpty || intent == null) return IntentRejected(errors);

    final IntentParseResult result;
    switch (intent) {
      case IntentJsonKeys.unclear:
        result = Unclear();
      case IntentJsonKeys.refuse:
        result = Refused(
          reason: reason!,
          suggestedTopicIds: topics?.ids ?? const <String>[],
        );
      default:
        result = Parsed(
          intent: QuizIntent(
            kind: QuizIntentKind.fromJson(intent)!,
            topics: topics,
            questionCount: count,
            difficulty: difficulty,
            timeMode: timeMode,
          ),
          source: source,
        );
    }
    return IntentAccepted(result);
  }

  /// Grup kimliği, alt konu kimliği veya kısa adı (`namaz`) katalogdaki tam
  /// kimliğe çevirir. Bilinmiyorsa ya da kısa ad birden çok alt konuya
  /// uyuyorsa null: tahmin yürütülmez.
  String? resolveTopicId(String id) {
    if (catalog.groupById(id) != null || catalog.topicById(id) != null) {
      return id;
    }
    if (id.contains('.')) return null;
    final matches = [
      for (final topic in catalog.topics)
        if (topic.id.substring(topic.id.indexOf('.') + 1) == id) topic.id,
    ];
    return matches.length == 1 ? matches.single : null;
  }

  String? _intent(
    Map<String, Object?> json,
    void Function(IntentErrorCode, String) fail,
  ) {
    const field = IntentJsonKeys.intent;
    if (!json.containsKey(field)) return null;
    final value = json[field];
    if (value == null) {
      fail(IntentErrorCode.nullNotAllowed, field);
      return null;
    }
    if (value is! String) {
      fail(IntentErrorCode.invalidType, field);
      return null;
    }
    if (!_intentValues.contains(value)) {
      fail(IntentErrorCode.invalidEnum, field);
      return null;
    }
    return value;
  }

  TopicSelection? _topics(
    Map<String, Object?> json,
    void Function(IntentErrorCode, String) fail,
  ) {
    const field = IntentJsonKeys.topics;
    final value = json[field];
    switch (value) {
      case null:
        return null;
      case String():
        if (value == IntentJsonKeys.mixedTopics) return TopicSelection.mixed;
        fail(IntentErrorCode.invalidEnum, field);
        return null;
      case List<Object?>():
        if (value.isEmpty || value.length > maxTopics) {
          fail(IntentErrorCode.outOfRange, field);
          return null;
        }
        final resolved = <String>[];
        var valid = true;
        for (final (index, item) in value.indexed) {
          if (item is! String) {
            fail(IntentErrorCode.invalidType, field);
            valid = false;
            continue;
          }
          if (value.take(index).contains(item)) {
            fail(IntentErrorCode.inconsistent, field);
            valid = false;
            continue;
          }
          final id = _topicPattern.hasMatch(item) ? resolveTopicId(item) : null;
          if (id == null) {
            fail(IntentErrorCode.unknownTopic, field);
            valid = false;
            continue;
          }
          // Kısa ad ile tam kimlik aynı konuysa bir kez sayılır.
          if (!resolved.contains(id)) resolved.add(id);
        }
        return valid ? SelectedTopics(resolved) : null;
      default:
        fail(IntentErrorCode.invalidType, field);
        return null;
    }
  }

  int? _count(
    Map<String, Object?> json,
    void Function(IntentErrorCode, String) fail,
  ) {
    const field = IntentJsonKeys.questionCount;
    final value = json[field];
    if (value == null) return null;
    // JSON Schema'daki "integer" gibi: 20.0 da tam sayıdır.
    final int count;
    if (value is int) {
      count = value;
    } else if (value is double && value.isFinite && value == value.truncate()) {
      count = value.toInt();
    } else {
      fail(IntentErrorCode.invalidType, field);
      return null;
    }
    if (!ProfileSettings.isValidCount(count)) {
      fail(IntentErrorCode.outOfRange, field);
      return null;
    }
    return count;
  }

  T? _enum<T>(
    Map<String, Object?> json,
    String field,
    T? Function(Object?) parse,
    void Function(IntentErrorCode, String) fail,
  ) {
    final value = json[field];
    if (value == null) return null;
    final parsed = parse(value);
    if (parsed == null) {
      fail(
        value is String
            ? IntentErrorCode.invalidEnum
            : IntentErrorCode.invalidType,
        field,
      );
    }
    return parsed;
  }

  void _checkConsistency(
    Map<String, Object?> json,
    String intent,
    void Function(IntentErrorCode, String) fail,
  ) {
    final refuse = intent == IntentJsonKeys.refuse;
    final reason = json[IntentJsonKeys.refusalReason];
    if (refuse && reason == null) {
      fail(IntentErrorCode.inconsistent, IntentJsonKeys.refusalReason);
    }
    if (!refuse && reason != null) {
      fail(IntentErrorCode.inconsistent, IntentJsonKeys.refusalReason);
    }
    if (!refuse && intent != IntentJsonKeys.unclear) return;

    for (final field in const [
      IntentJsonKeys.questionCount,
      IntentJsonKeys.difficulty,
      IntentJsonKeys.timeMode,
    ]) {
      if (json[field] != null) fail(IntentErrorCode.inconsistent, field);
    }
    final topics = json[IntentJsonKeys.topics];
    // Konu önerisi yalnızca bilgi sorusu reddinde vardır; öteki ret
    // türlerinde ve anlaşılamadıda konu yazılmaz.
    final suggestsTopics =
        refuse && reason == RefusalReason.knowledgeQuestion.jsonValue;
    if (topics == IntentJsonKeys.mixedTopics ||
        (!suggestsTopics && topics != null)) {
      fail(IntentErrorCode.inconsistent, IntentJsonKeys.topics);
    }
  }
}
