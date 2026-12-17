/// Bir turun hangi hesaba girdiğinin tek tanımı. Sıralama, rozet ve depo
/// bayrakları (`counts_toward_score`, `speed_eligible`) bu kuralları kullanır.
///
/// `FinishedRound` her zaman tamamlanmış turdur; yarıda bırakılan tur kayda
/// geçmez.
library;

import '../user/models.dart';

/// Tur tanımları.
abstract final class RoundRules {
  /// "En hızlı" turunun soru sayısı.
  static const int fastestQuestionCount = 10;

  /// "En hızlı" için en az doğru (turun tamamında).
  static const int fastestMinCorrect = 8;

  /// "En hızlı"da filtreye uyan en az doğru cevap.
  static const int fastestMinFilteredCorrect = 2;

  /// "Sabırlı Okuyucu" turunun en az soru sayısı.
  static const int untimedBadgeMinQuestions = 10;

  /// Olağan (yanlış tekrarı olmayan) tur: İlk Adım ve seri rozetleri.
  static bool isRegular(FinishedRound round) =>
      round.source != RoundSource.review;

  /// Genel ve haftalık puana girer mi: olağan klasik ya da rahat tur.
  static bool countsTowardScore(FinishedRound round) =>
      isRegular(round) && round.mode != QuizMode.untimed;

  /// Turun genel puana kattığı: sayılan turda toplamı, değilse 0.
  static int scoreContribution(FinishedRound round) =>
      countsTowardScore(round) ? round.totalScore : 0;

  /// Hız standardı: olağan, 10 soru, klasik, ara verilmemiş.
  ///
  /// Puanlama ayarı saklanmamış eski kayıtta (`guaranteePercent == null`, şema
  /// v4 öncesi) ara verme bilgisi güvenilir değildir; belirsiz kayıt hız
  /// rekoru olamaz.
  static bool isSpeedStandard(FinishedRound round) =>
      isRegular(round) &&
      round.questionCount == fastestQuestionCount &&
      round.mode == QuizMode.classic &&
      !round.paused &&
      round.guaranteePercent != null;

  /// "En hızlı" tablosuna aday mı: hız standardı ve en az 8 doğru.
  static bool qualifiesForFastest(FinishedRound round) =>
      isSpeedStandard(round) && round.correctCount >= fastestMinCorrect;

  /// "Sabırlı Okuyucu"ya sayılan tur: olağan, süresiz, en az 10 soru.
  static bool isStandardUntimed(FinishedRound round) =>
      isRegular(round) &&
      round.mode == QuizMode.untimed &&
      round.questionCount >= untimedBadgeMinQuestions;
}
