/// Tur akışının sabit süreleri (tuval `*-Soru.dc.html` ve `IyMotion`).
library;

import 'package:meta/meta.dart';

/// Geri sayım ve geri bildirim süreleri. Okuma süresi
/// `ReadingTimePolicy`'den, cevap süresi `QuizMode`'dan gelir.
@immutable
final class RoundTimings {
  /// Süreler. Varsayılan: 3 × 1000 ms geri sayım, 1300 ms geri bildirim.
  const RoundTimings({
    this.countdownSteps = 3,
    this.countdownStep = const Duration(milliseconds: 1000),
    this.feedbackHold = const Duration(milliseconds: 1300),
  }) : assert(countdownSteps >= 0, 'countdownSteps negatif olamaz');

  /// Geri sayımın adım sayısı (3 → "3, 2, 1"). 0 ise geri sayım yoktur.
  final int countdownSteps;

  /// Bir geri sayım adımının süresi.
  final Duration countdownStep;

  /// Cevaptan (ya da süre dolmasından) sonra geri bildirimin ekranda kaldığı
  /// süre.
  final Duration feedbackHold;

  @override
  bool operator ==(Object other) =>
      other is RoundTimings &&
      other.countdownSteps == countdownSteps &&
      other.countdownStep == countdownStep &&
      other.feedbackHold == feedbackHold;

  @override
  int get hashCode => Object.hash(countdownSteps, countdownStep, feedbackHold);

  @override
  String toString() =>
      'RoundTimings($countdownSteps × ${countdownStep.inMilliseconds} ms, '
      'geri bildirim ${feedbackHold.inMilliseconds} ms)';
}
