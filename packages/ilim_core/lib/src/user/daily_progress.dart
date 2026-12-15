/// Günlük hedef ve gün serisi (`docs/02-oyun-akisi.md` §2).
///
/// - Günlük hedef: o gün tamamlanan tur sayısı / [DailyProgress.dailyGoal].
///   Yarıda bırakılan tur sayılmaz; tekrar turu sayılır.
/// - Seri: art arda yerel günlerde en az bir tamamlanmış tur; bir gün
///   atlanırsa seri sıfırlanır. Bugün henüz tur yoksa dünkü seri sürer.
/// - Gün sınırı cihazın yerel saat dilimiyle gece yarısıdır. Bu yalnızca
///   gösterim içindir; cihaz saati puan hesabına girmez.
library;

import 'package:meta/meta.dart';

/// Bir turun günlük hedef için gereken bilgisi.
@immutable
final class RoundActivity {
  /// Bir kayıt oluşturur. [localTime] turun bittiği (ya da bırakıldığı) yerel
  /// andır; yalnızca yıl, ay ve gün okunur.
  const RoundActivity({required this.localTime, this.completed = true});

  /// Yerel an.
  final DateTime localTime;

  /// Tur tamamlandı mı (yarıda bırakılan tur sayılmaz).
  final bool completed;
}

/// Bugünkü tur sayısı ve gün serisi.
@immutable
final class DailyProgress {
  /// Bir özet oluşturur.
  const DailyProgress({required this.roundsToday, required this.streakDays});

  /// Hiç tur yokken: 0/5 ve "Seri 0".
  static const DailyProgress empty = DailyProgress(
    roundsToday: 0,
    streakDays: 0,
  );

  /// Günlük hedef (tasarım tuvalindeki değer).
  static const int dailyGoal = 5;

  /// [activities] ve bugünün yerel tarihi [today] ile özeti hesaplar.
  factory DailyProgress.compute(
    Iterable<RoundActivity> activities, {
    required DateTime today,
  }) {
    final todayKey = _dayKey(today);
    var roundsToday = 0;
    final days = <int>{};
    for (final activity in activities) {
      if (!activity.completed) continue;
      final key = _dayKey(activity.localTime);
      if (key > todayKey) continue;
      days.add(key);
      if (key == todayKey) roundsToday++;
    }
    var cursor = days.contains(todayKey) ? todayKey : todayKey - 1;
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor--;
    }
    return DailyProgress(roundsToday: roundsToday, streakDays: streak);
  }

  /// Bugün tamamlanan tur sayısı.
  final int roundsToday;

  /// Art arda tur oynanan gün sayısı.
  final int streakDays;

  /// Günlük hedefe ulaşıldı mı.
  bool get goalReached => roundsToday >= dailyGoal;

  // Yaz saati geçişlerinden etkilenmeyen gün numarası.
  static int _dayKey(DateTime local) => DateTime.utc(
    local.year,
    local.month,
    local.day,
  ).difference(DateTime.utc(1970)).inDays;

  @override
  bool operator ==(Object other) =>
      other is DailyProgress &&
      other.roundsToday == roundsToday &&
      other.streakDays == streakDays;

  @override
  int get hashCode => Object.hash(roundsToday, streakDays);

  @override
  String toString() => 'DailyProgress($roundsToday/$dailyGoal, $streakDays)';
}
