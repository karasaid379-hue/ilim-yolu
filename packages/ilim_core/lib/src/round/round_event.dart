/// Yarışma motorunun olayları. Arayüz (ses, titreşim, animasyon) bu olaylara
/// tepki verir; puanı yeniden hesaplamaz.
library;

import 'package:meta/meta.dart';

import 'round_assist.dart';
import 'round_state.dart';
import 'round_summary.dart';

/// Motorun ürettiği olay.
@immutable
sealed class RoundEvent {
  const RoundEvent();
}

/// Geri sayımın bir adımı ("3", "2", "1").
final class CountdownStep extends RoundEvent {
  /// Olay.
  const CountdownStep(this.step);

  /// Gösterilen sayı.
  final int step;

  @override
  bool operator ==(Object other) =>
      other is CountdownStep && other.step == step;

  @override
  int get hashCode => Object.hash(CountdownStep, step);

  @override
  String toString() => 'CountdownStep($step)';
}

/// [index]. sorunun okuma evresi başladı; [duration] sonra (ya da "Hazırım"
/// veya sesli okuma bitince) cevap evresi başlar. Ekran okuyucu yardımında
/// ([RoundAssist]) evre süresizdir: [duration] yalnız formül süresidir
/// (bilgi), sınır yoktur ve cevap evresini "Hazırım" başlatır.
final class ReadingStarted extends RoundEvent {
  /// Olay.
  const ReadingStarted(this.index, this.duration);

  /// Soru sırası.
  final int index;

  /// Okuma süresi.
  final Duration duration;

  @override
  bool operator ==(Object other) =>
      other is ReadingStarted &&
      other.index == index &&
      other.duration == duration;

  @override
  int get hashCode => Object.hash(ReadingStarted, index, duration);

  @override
  String toString() => 'ReadingStarted($index, ${duration.inMilliseconds} ms)';
}

/// [index]. sorunun cevap evresi başladı: şıklar dokunulabilir, cevap saati
/// bu andan işler.
final class AskingStarted extends RoundEvent {
  /// Olay.
  const AskingStarted(this.index);

  /// Soru sırası.
  final int index;

  @override
  bool operator ==(Object other) =>
      other is AskingStarted && other.index == index;

  @override
  int get hashCode => Object.hash(AskingStarted, index);

  @override
  String toString() => 'AskingStarted($index)';
}

/// [index]. soru sonuçlandı (doğru, yanlış ya da süre doldu).
final class AnswerResolved extends RoundEvent {
  /// Olay.
  const AnswerResolved(this.index, this.outcome);

  /// Soru sırası.
  final int index;

  /// Sonuç.
  final QuestionOutcome outcome;

  @override
  bool operator ==(Object other) =>
      other is AnswerResolved &&
      other.index == index &&
      other.outcome == outcome;

  @override
  int get hashCode => Object.hash(AnswerResolved, index, outcome);

  @override
  String toString() => 'AnswerResolved($index, $outcome)';
}

/// Seri bonusu damlası (yalnız bonus > 0 iken).
final class BonusDropped extends RoundEvent {
  /// Olay.
  const BonusDropped(this.amount);

  /// Bonus.
  final int amount;

  @override
  bool operator ==(Object other) =>
      other is BonusDropped && other.amount == amount;

  @override
  int get hashCode => Object.hash(BonusDropped, amount);

  @override
  String toString() => 'BonusDropped($amount)';
}

/// Toplam ilk kez kapasiteye ulaştı ("Doldu!"). Turda bir kez.
final class BarFilled extends RoundEvent {
  /// Olay.
  const BarFilled();

  @override
  bool operator ==(Object other) => other is BarFilled;

  @override
  int get hashCode => (BarFilled).hashCode;

  @override
  String toString() => 'BarFilled()';
}

/// Toplam ilk kez kapasiteyi aştı (taşma). Turda bir kez.
final class BarOverflowed extends RoundEvent {
  /// Olay.
  const BarOverflowed();

  @override
  bool operator ==(Object other) => other is BarOverflowed;

  @override
  int get hashCode => (BarOverflowed).hashCode;

  @override
  String toString() => 'BarOverflowed()';
}

/// Tur bitti.
final class RoundFinished extends RoundEvent {
  /// Olay.
  const RoundFinished(this.summary);

  /// Son özet.
  final RoundSummary summary;

  @override
  bool operator ==(Object other) =>
      other is RoundFinished && other.summary == summary;

  @override
  int get hashCode => Object.hash(RoundFinished, summary);

  @override
  String toString() => 'RoundFinished($summary)';
}

/// Ara verildi ("Devam Et" katmanı).
final class RoundPaused extends RoundEvent {
  /// Olay.
  const RoundPaused();

  @override
  bool operator ==(Object other) => other is RoundPaused;

  @override
  int get hashCode => (RoundPaused).hashCode;

  @override
  String toString() => 'RoundPaused()';
}

/// Devam edildi; zamanlayıcılar kalan süreden sürer.
final class RoundResumed extends RoundEvent {
  /// Olay.
  const RoundResumed();

  @override
  bool operator ==(Object other) => other is RoundResumed;

  @override
  int get hashCode => (RoundResumed).hashCode;

  @override
  String toString() => 'RoundResumed()';
}
