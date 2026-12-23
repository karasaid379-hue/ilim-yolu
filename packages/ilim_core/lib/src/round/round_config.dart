/// Turun ayarı: A3 (ana ekran ve Akıllı Rehber) ile A4 (yarışma motoru)
/// arasındaki sözleşme.
library;

import 'dart:math';

import 'package:meta/meta.dart';

import '../content/levels.dart';
import '../content/topic_selection.dart';
import '../user/age_rules.dart';
import '../user/models.dart';

/// Bir turun bütün ayarı. Ad, yaş ve profil kimliği taşımaz.
@immutable
final class RoundConfig {
  /// Bir ayar oluşturur.
  ///
  /// [requestedCount] 10–50 arası 5'in katı olmalıdır; [availableCount]
  /// negatif olamaz. [penalty], ön ayar eksi puana izin vermiyorsa (13 yaş
  /// altı) zorla kapatılır.
  factory RoundConfig({
    required TopicSelection topics,
    required Difficulty difficulty,
    required int requestedCount,
    required int availableCount,
    required QuizMode timeMode,
    required bool penalty,
    required AgeLevel level,
    required AgePreset agePreset,
    RoundSource source = RoundSource.standard,
    Set<String> onlyQuestionIds = const {},
  }) {
    if (!ProfileSettings.isValidCount(requestedCount)) {
      throw ArgumentError.value(
        requestedCount,
        'requestedCount',
        '10–50 arası, 5 adımlı',
      );
    }
    RangeError.checkNotNegative(availableCount, 'availableCount');
    return RoundConfig._(
      topics: topics,
      difficulty: difficulty,
      requestedCount: requestedCount,
      availableCount: availableCount,
      timeMode: timeMode,
      penalty: penalty && agePreset.penaltyAvailable,
      level: level,
      agePreset: agePreset,
      source: source,
      onlyQuestionIds: Set.unmodifiable(onlyQuestionIds),
    );
  }

  const RoundConfig._({
    required this.topics,
    required this.difficulty,
    required this.requestedCount,
    required this.availableCount,
    required this.timeMode,
    required this.penalty,
    required this.level,
    required this.agePreset,
    required this.source,
    required this.onlyQuestionIds,
  });

  /// Konular. Seçili kipte seviyeye uygun alt konulara açılmış kimliklerdir.
  final TopicSelection topics;

  /// Zorluk.
  final Difficulty difficulty;

  /// İstenen soru sayısı.
  final int requestedCount;

  /// Bu seçimde bankadaki soru sayısı.
  final int availableCount;

  /// Süre kipi.
  final QuizMode timeMode;

  /// Yanlışa eksi puan (13 yaş altında her zaman kapalı).
  final bool penalty;

  /// İçerik seviyesi.
  final AgeLevel level;

  /// Puan ön ayarı.
  final AgePreset agePreset;

  /// Kaynak.
  final RoundSource source;

  /// Yalnız tekrar turunda: boş değilse tur bu soruların çözülmemiş
  /// yanlışlarıyla sınırlanır ve dolgu yapılmaz ("bu soruları tekrar çöz").
  final Set<String> onlyQuestionIds;

  /// Turda sorulacak soru sayısı: `min(requestedCount, availableCount)`.
  int get questionCount => min(requestedCount, availableCount);

  /// Bankada istenenden az soru var mı.
  bool get hasFewQuestions => availableCount < requestedCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoundConfig &&
          other.topics == topics &&
          other.difficulty == difficulty &&
          other.requestedCount == requestedCount &&
          other.availableCount == availableCount &&
          other.timeMode == timeMode &&
          other.penalty == penalty &&
          other.level == level &&
          other.agePreset == agePreset &&
          other.source == source &&
          other.onlyQuestionIds.length == onlyQuestionIds.length &&
          other.onlyQuestionIds.containsAll(onlyQuestionIds);

  @override
  int get hashCode => Object.hash(
    topics,
    difficulty,
    requestedCount,
    availableCount,
    timeMode,
    penalty,
    level,
    agePreset,
    source,
    Object.hashAllUnordered(onlyQuestionIds),
  );

  @override
  String toString() =>
      'RoundConfig($topics, ${difficulty.name}, $questionCount/'
      '$requestedCount, ${timeMode.name}, penalty: $penalty, '
      '${source.name})';
}
