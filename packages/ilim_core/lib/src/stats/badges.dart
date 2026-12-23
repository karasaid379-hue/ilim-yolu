/// Rozet kuralları. Kazanım kronolojik oynatmayla bulunur; aynı girdi her
/// zaman aynı kazandıran turu verir.
library;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import '../user/models.dart';
import 'answer_order.dart';
import 'leaderboards.dart';
import 'local_day.dart';
import 'mistakes.dart';
import 'round_rules.dart';

/// Rozetler. [code] kalıcıdır (veritabanında saklanır).
enum BadgeId {
  /// İlk Adım: ilk olağan tur.
  firstStep('first_step'),

  /// Seri Ustası: 5 art arda doğru.
  streakMaster('streak_master'),

  /// Seri Şampiyonu: 10 art arda doğru.
  streakChampion('streak_champion'),

  /// 7 Gün Serisi: art arda 7 yerel günde en az bir tur.
  sevenDays('seven_days'),

  /// Konu Ustası: konu grubu başına ayrı kazanılır.
  topicMaster('topic_master'),

  /// Sabırlı Okuyucu: 10 süresiz tur.
  patientReader('patient_reader');

  const BadgeId(this.code);

  /// Kalıcı kod.
  final String code;

  /// Koddan rozet; tanınmıyorsa `null`.
  static BadgeId? fromCode(String code) =>
      values.firstWhereOrNull((id) => id.code == code);
}

/// Rozet anahtarı: genel rozetlerde `detail` boş dizedir, Konu Ustası'nda
/// konu grubu kimliğidir.
typedef BadgeKey = (BadgeId id, String detail);

/// Rozeti kazandıran tur ve an.
typedef BadgeAward = ({String runId, DateTime at});

/// Tur ve bittiği yerel gün (kayıttaki `local_day`).
@immutable
final class DatedRound {
  /// Bir kayıt.
  const DatedRound({required this.round, required this.localDay});

  /// Tur.
  final FinishedRound round;

  /// Turun bittiği yerel gün; yeniden hesaplanmaz.
  final LocalDay localDay;
}

/// Rozet koşulları.
abstract final class BadgeRules {
  /// Seri Ustası'nın serisi.
  static const int streakMasterStreak = 5;

  /// Seri Şampiyonu'nun serisi.
  static const int streakChampionStreak = 10;

  /// Art arda gün sayısı.
  static const int consecutiveDays = 7;

  /// Konu Ustası'nda en az farklı soru.
  static const int topicMasterMinQuestions = 50;

  /// Konu Ustası'nda en az başarı (yüzde; ekranda kullanıcının yüzdesi olarak
  /// gösterilmez).
  static const int topicMasterPercent = 80;

  /// Sabırlı Okuyucu'nun tur sayısı.
  static const int patientReaderRounds = 10;

  /// Konu Ustası koşulu: soru başına ilk cevapların sayımı.
  static bool masters(TopicStat stat) =>
      stat.answered >= topicMasterMinQuestions &&
      stat.correct * 100 >= topicMasterPercent * stat.answered;

  /// [days] içinde en az [consecutiveDays] art arda gün var mı.
  static bool hasConsecutiveDays(Iterable<LocalDay> days) {
    final numbers = {for (final day in days) day.number}.toList()..sort();
    var run = 0;
    for (final (index, number) in numbers.indexed) {
      run = index > 0 && numbers[index - 1] == number - 1 ? run + 1 : 1;
      if (run >= consecutiveDays) return true;
    }
    return false;
  }

  /// [profileId]'nin kazandığı rozetler ve her birini ilk kazandıran tur.
  ///
  /// [rounds] herhangi bir sırada verilebilir; başka profilin turları yok
  /// sayılır. Koşullar her turun sonunda değerlendirilir:
  ///
  /// - İlk Adım ve seri rozetleri yalnız olağan turlardan;
  /// - 7 Gün Serisi tamamlanmış bütün turlardan;
  /// - Konu Ustası olağan turlarda soru başına ilk cevaptan;
  /// - Sabırlı Okuyucu [RoundRules.isStandardUntimed] turlardan.
  static Map<BadgeKey, BadgeAward> firstEarned(
    Iterable<DatedRound> rounds, {
    required int profileId,
    required TopicGroupOf groupOf,
  }) {
    final days = {
      for (final dated in rounds) dated.round.runId: dated.localDay.number,
    };
    final earned = <BadgeKey, BadgeAward>{};
    final seenQuestions = <String>{};
    final groups = <String, TopicStat>{};
    final playedDays = <int>{};
    var untimed = 0;

    for (final round in chronologicalRounds(
      rounds.map((dated) => dated.round),
      profileId: profileId,
    )) {
      void award(BadgeId id, [String detail = '']) => earned.putIfAbsent((
        id,
        detail,
      ), () => (runId: round.runId, at: round.finishedAt));

      if (RoundRules.isRegular(round)) {
        award(BadgeId.firstStep);
        if (round.bestStreak >= streakMasterStreak) {
          award(BadgeId.streakMaster);
        }
        if (round.bestStreak >= streakChampionStreak) {
          award(BadgeId.streakChampion);
        }
        final touched = <String>{};
        for (final answer in answersInOrder(round)) {
          if (!seenQuestions.add(answer.questionId)) continue;
          final topic = answer.topicId;
          final group = topic == null ? null : groupOf(topic);
          if (group == null) continue;
          groups[group] = (groups[group] ?? TopicStat.empty).add(
            correct: answer.correct,
          );
          touched.add(group);
        }
        for (final group in touched) {
          if (masters(groups[group]!)) award(BadgeId.topicMaster, group);
        }
      }

      if (RoundRules.isStandardUntimed(round) &&
          ++untimed >= patientReaderRounds) {
        award(BadgeId.patientReader);
      }

      final day = days[round.runId]!;
      playedDays.add(day);
      var first = day;
      while (playedDays.contains(first - 1)) {
        first--;
      }
      var last = day;
      while (playedDays.contains(last + 1)) {
        last++;
      }
      if (last - first + 1 >= consecutiveDays) award(BadgeId.sevenDays);
    }
    return earned;
  }
}
