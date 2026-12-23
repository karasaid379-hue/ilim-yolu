import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  final today = DateTime(2026, 3, 10, 9);
  RoundActivity at(int day, [int hour = 12, bool completed = true]) =>
      RoundActivity(
        localDay: LocalDay.of(DateTime(2026, 3, day, hour)),
        completed: completed,
      );

  test('hiç tur yoksa 0/5 ve seri 0', () {
    final progress = DailyProgress.compute(const [], today: today);
    expect(progress, DailyProgress.empty);
    expect(progress.goalReached, isFalse);
    expect(DailyProgress.dailyGoal, 5);
  });

  test('bugünkü tamamlanan turlar sayılır', () {
    final progress = DailyProgress.compute([
      at(10, 0),
      at(10, 8),
      at(10, 23),
    ], today: today);
    expect(progress.roundsToday, 3);
    expect(progress.streakDays, 1);
  });

  test('yarıda bırakılan tur sayılmaz, seri de başlatmaz', () {
    final progress = DailyProgress.compute([
      at(10, 8, false),
      at(9, 8, false),
    ], today: today);
    expect(progress, DailyProgress.empty);
  });

  test('tekrar turu da tamamlanmış tur olarak sayılır', () {
    // Kaynağı ne olursa olsun tamamlanan her tur bir etkinliktir.
    final progress = DailyProgress.compute([at(10)], today: today);
    expect(progress.roundsToday, 1);
  });

  test('gün sınırı: gece yarısından önce ve sonra ayrı günler', () {
    final progress = DailyProgress.compute([
      RoundActivity(localDay: LocalDay.of(DateTime(2026, 3, 9, 23, 59, 59))),
      RoundActivity(localDay: LocalDay.of(DateTime(2026, 3, 10))),
    ], today: today);
    expect(progress.roundsToday, 1);
    expect(progress.streakDays, 2);
  });

  test('art arda günler seriyi uzatır', () {
    final progress = DailyProgress.compute([
      at(10),
      at(9),
      at(8),
      at(8, 20),
      at(7),
    ], today: today);
    expect(progress.streakDays, 4);
  });

  test('atlanan gün seriyi sıfırlar', () {
    final progress = DailyProgress.compute([
      at(10),
      at(8),
      at(7),
    ], today: today);
    expect(progress.streakDays, 1);
  });

  test('bugün henüz tur yoksa dünkü seri sürer', () {
    final progress = DailyProgress.compute([at(9), at(8)], today: today);
    expect(progress.roundsToday, 0);
    expect(progress.streakDays, 2);
  });

  test('dünden önce kalan seri bugün sayılmaz', () {
    final progress = DailyProgress.compute([at(8), at(7)], today: today);
    expect(progress.streakDays, 0);
  });

  test('geleceğe tarihli kayıt yok sayılır', () {
    final progress = DailyProgress.compute([at(11), at(10)], today: today);
    expect(progress.roundsToday, 1);
    expect(progress.streakDays, 1);
  });

  test('ay ve yıl geçişi', () {
    final progress = DailyProgress.compute([
      RoundActivity(localDay: LocalDay.of(DateTime(2026, 1, 1, 10))),
      RoundActivity(localDay: LocalDay.of(DateTime(2025, 12, 31, 10))),
      RoundActivity(localDay: LocalDay.of(DateTime(2025, 12, 30, 10))),
    ], today: DateTime(2026, 1, 1, 18));
    expect(progress.streakDays, 3);
  });

  test('yaz saati geçişi günü kaydırmaz', () {
    // Saat dilimi ne olursa olsun yalnızca yıl/ay/gün okunur.
    final progress = DailyProgress.compute([
      RoundActivity(localDay: LocalDay.of(DateTime(2026, 3, 29, 1))),
      RoundActivity(localDay: LocalDay.of(DateTime(2026, 3, 28, 23))),
      RoundActivity(localDay: LocalDay.of(DateTime(2026, 3, 30, 0, 30))),
    ], today: DateTime(2026, 3, 30, 12));
    expect(progress.streakDays, 3);
    expect(progress.roundsToday, 1);
  });

  test('hedef 5 turda dolar', () {
    final progress = DailyProgress.compute([
      for (var h = 8; h < 13; h++) at(10, h),
    ], today: today);
    expect(progress.roundsToday, 5);
    expect(progress.goalReached, isTrue);
  });

  test('eşitlik ve toString', () {
    expect(
      const DailyProgress(roundsToday: 2, streakDays: 3),
      const DailyProgress(roundsToday: 2, streakDays: 3),
    );
    expect(
      const DailyProgress(roundsToday: 2, streakDays: 3).hashCode,
      const DailyProgress(roundsToday: 2, streakDays: 3).hashCode,
    );
    expect(
      const DailyProgress(roundsToday: 2, streakDays: 3).toString(),
      'DailyProgress(2/5, 3)',
    );
  });

  group('ParentGateRecord', () {
    test('başlangıç: hata yok, kilit yok', () {
      expect(ParentGateRecord.initial.failures, 0);
      expect(ParentGateRecord.initial.lockedOut, isFalse);
      expect(ParentGateRecord.initial, const ParentGateRecord());
    });

    test('eşitlik ve toString', () {
      const a = ParentGateRecord(failures: 2, lockedOut: true);
      expect(a, const ParentGateRecord(failures: 2, lockedOut: true));
      expect(
        a.hashCode,
        const ParentGateRecord(failures: 2, lockedOut: true).hashCode,
      );
      expect(a, isNot(const ParentGateRecord(failures: 2)));
      expect(a.toString(), 'ParentGateRecord(2, lockedOut: true)');
    });
  });

  test('göç öncesi (yerel an) ve sonrası (saklanan gün) aynı sonuç', () {
    // Eski kaynak `finished_at.toLocal()`, yeni kaynak `local_day` anahtarı.
    final times = [
      DateTime(2026, 3, 10, 9),
      DateTime(2026, 3, 10, 0),
      DateTime(2026, 3, 9, 23, 59, 59),
      DateTime(2026, 3, 8, 12),
      DateTime(2026, 3, 5, 12),
    ];
    final keys = [for (final time in times) LocalDay.keyOf(time)];
    final before = DailyProgress.compute([
      for (final time in times) RoundActivity(localDay: LocalDay.of(time)),
    ], today: today);
    final after = DailyProgress.compute([
      for (final key in keys) RoundActivity(localDay: LocalDay.parse(key)),
    ], today: today);
    expect(after, before);
    expect(after, const DailyProgress(roundsToday: 2, streakDays: 3));
  });
}
