/// Yarışma motorunun durumu ve tek bir sorunun sonucu.
library;

import 'package:meta/meta.dart';

/// Turun evresi.
enum RoundPhase {
  /// `start` çağrılmadı.
  notStarted,

  /// "3, 2, 1" geri sayımı.
  countdown,

  /// Okuma evresi: soru görünür, şıklar kilitli, puan saati çalışmaz.
  reading,

  /// Cevap evresi: şıklar dokunulabilir, cevap süresi işler.
  asking,

  /// Cevabın (ya da süre dolmasının) geri bildirimi.
  feedback,

  /// Ara verildi ("Devam Et" bekleniyor; tur kendiliğinden sürmez).
  paused,

  /// Tur bitti.
  finished,
}

/// Bir sorunun sonucu.
enum AnswerResult {
  /// Doğru şık.
  correct,

  /// Yanlış şık.
  wrong,

  /// Süre doldu (cevap yok).
  timeout,
}

/// Motorun anlık durumu.
@immutable
final class RoundState {
  /// Durum.
  const RoundState({
    required this.phase,
    required this.questionIndex,
    required this.streak,
  });

  /// Evre.
  final RoundPhase phase;

  /// Şu anki (ya da son) sorunun sırası (0'dan).
  final int questionIndex;

  /// Art arda doğru sayısı.
  final int streak;

  @override
  bool operator ==(Object other) =>
      other is RoundState &&
      other.phase == phase &&
      other.questionIndex == questionIndex &&
      other.streak == streak;

  @override
  int get hashCode => Object.hash(phase, questionIndex, streak);

  @override
  String toString() =>
      'RoundState(${phase.name}, soru $questionIndex, seri $streak)';
}

/// Bir sorunun puanlanmış sonucu.
@immutable
final class QuestionOutcome {
  /// Sonuç.
  const QuestionOutcome({
    required this.questionId,
    required this.result,
    required this.points,
    required this.penalty,
    required this.bonus,
    required this.streakAfter,
    this.chosenIndex,
    this.answerMs,
  });

  /// Soru kimliği.
  final String questionId;

  /// Doğru, yanlış ya da süre doldu.
  final AnswerResult result;

  /// Seçilen şık; süre dolduysa `null`.
  final int? chosenIndex;

  /// Cevap evresinin başından dokunuşa kadar geçen süre (ms; okuma, ara
  /// verme ve donma hariç); süre dolduysa `null`.
  final int? answerMs;

  /// Doğru cevabın puanı (yanlış ve süre dolmasında 0).
  final int points;

  /// Yanlışın cezası (pozitif büyüklük; yalnız eksi puan açıkken).
  final int penalty;

  /// Seri bonusu.
  final int bonus;

  /// Bu sorudan sonraki seri.
  final int streakAfter;

  @override
  bool operator ==(Object other) =>
      other is QuestionOutcome &&
      other.questionId == questionId &&
      other.result == result &&
      other.chosenIndex == chosenIndex &&
      other.answerMs == answerMs &&
      other.points == points &&
      other.penalty == penalty &&
      other.bonus == bonus &&
      other.streakAfter == streakAfter;

  @override
  int get hashCode => Object.hash(
    questionId,
    result,
    chosenIndex,
    answerMs,
    points,
    penalty,
    bonus,
    streakAfter,
  );

  @override
  String toString() =>
      'QuestionOutcome($questionId, ${result.name}, şık $chosenIndex, '
      '$answerMs ms, +$points −$penalty +$bonus, seri $streakAfter)';
}
