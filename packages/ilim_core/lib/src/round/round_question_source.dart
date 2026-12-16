/// Turun sorularını yükleyen kaynak (K4, G12).
library;

import '../content/question.dart';
import '../content/question_selection.dart';
import '../content/repositories.dart';
import '../user/models.dart';
import '../user/repositories.dart';
import 'round_config.dart';

/// Bir turun sorularını sorulacakları sırayla verir.
abstract interface class RoundQuestionSource {
  /// [config] için soruları yükler. [profileId] yalnız son turların
  /// geçmişini bulmak içindir; ayara girmez.
  ///
  /// Desteklenmeyen kaynakta [UnsupportedRoundSourceException] atar.
  Future<List<Question>> load(RoundConfig config, {required int profileId});
}

/// Kaynak kayıtlı değil (ör. yanlışların tekrarı A5'ten önce).
final class UnsupportedRoundSourceException implements Exception {
  /// Bir hata oluşturur.
  const UnsupportedRoundSourceException(this.source);

  /// Desteklenmeyen kaynak.
  final RoundSource source;

  @override
  String toString() =>
      'UnsupportedRoundSourceException: ${source.name} kaynağı kayıtlı değil';
}

/// Olağan tur: profilin son 5 turunu alır, ölçütü
/// [QuestionCriteria.forRound] ile kurar ve [QuestionRepository.pick]'in
/// döndürdüğünü olduğu gibi verir.
///
/// Paket değiştiği için depo daha az soru döndürürse liste o kadar olur;
/// doldurma yapılmaz.
final class StandardRoundQuestionSource implements RoundQuestionSource {
  /// Bir kaynak oluşturur.
  const StandardRoundQuestionSource(this._questions, this._rounds);

  final QuestionRepository _questions;
  final RoundRepository _rounds;

  /// Tazelik için bakılan son tur sayısı (S3).
  static const int recentRoundCount = 5;

  @override
  Future<List<Question>> load(
    RoundConfig config, {
    required int profileId,
  }) async {
    switch (config.source) {
      case RoundSource.standard:
        break;
      case RoundSource.review:
        // Depolara dokunmadan: tekrar kaynağı ayrı bir modülle gelir.
        throw UnsupportedRoundSourceException(config.source);
    }
    final recentRounds = await _rounds.recentRoundQuestionIds(
      profileId,
      rounds: recentRoundCount,
    );
    return _questions.pick(
      QuestionCriteria.forRound(
        level: config.level,
        topics: config.topics,
        difficulty: config.difficulty,
        count: config.questionCount,
        recentRounds: recentRounds,
      ),
    );
  }
}
