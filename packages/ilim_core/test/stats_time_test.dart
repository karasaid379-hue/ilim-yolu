/// Ortanca, İstanbul haftası ve yerel gün.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  group('medianMs', () {
    test('boş, tek, çift', () {
      expect(medianMs(const []), isNull);
      expect(medianMs([500]), 500);
      expect(medianMs([9, 1, 5]), 5);
      expect(medianMs([4, 1, 3, 2]), 2);
      expect(medianMs([3000, 4000]), 3500);
    });

    test('girdi değişmez', () {
      final values = [3, 1, 2];
      medianMs(values);
      expect(values, [3, 1, 2]);
    });
  });

  group('IstanbulWeek', () {
    // 2026-03-15 Pazar.
    final sundayNight = DateTime.utc(2026, 3, 15, 20, 59, 59);
    final mondayStart = DateTime.utc(2026, 3, 15, 21);

    test(
      'Pazar 23:59:59 İstanbul önceki hafta, Pazartesi 00:00 yeni hafta',
      () {
        final before = IstanbulWeek.of(sundayNight);
        final after = IstanbulWeek.of(mondayStart);
        expect(before.start, DateTime.utc(2026, 3, 8, 21));
        expect(before.end, mondayStart);
        expect(after.start, mondayStart);
        expect(before.contains(sundayNight), isTrue);
        expect(before.contains(mondayStart), isFalse);
        expect(after.contains(mondayStart), isTrue);
        expect(after.contains(sundayNight), isFalse);
        expect(before, isNot(after));
      },
    );

    test('yıl geçişi: 2025-12-29 Pazartesi haftası 2026-01-04 e kadar', () {
      final week = IstanbulWeek.of(DateTime.utc(2026, 1, 1, 12));
      expect(week.start, DateTime.utc(2025, 12, 28, 21));
      expect(week.end, DateTime.utc(2026, 1, 4, 21));
      expect(week, IstanbulWeek.of(DateTime.utc(2025, 12, 31, 23)));
      expect(
        week.hashCode,
        IstanbulWeek.of(DateTime.utc(2025, 12, 31, 23)).hashCode,
      );
      expect(week.toString(), 'IstanbulWeek(2025-12-28T21:00:00.000Z)');
    });

    test('yerel an verilirse UTC ye çevrilir', () {
      expect(
        IstanbulWeek.of(sundayNight.toLocal()),
        IstanbulWeek.of(sundayNight),
      );
    });
  });

  group('LocalDay', () {
    test('anahtar ve ardışık gün numarası', () {
      expect(LocalDay.keyOf(DateTime(2026, 3, 9, 23, 59, 59)), '2026-03-09');
      final last = LocalDay.of(DateTime(2025, 12, 31, 23, 59));
      final next = LocalDay.of(DateTime(2026));
      expect(next.number - last.number, 1);
      expect(next.compareTo(last), 1);
      expect(next.toString(), '2026-01-01');
    });

    test('parse saat diliminden bağımsız aynı günü verir', () {
      final day = LocalDay.parse('2026-03-29');
      expect(day, LocalDay.of(DateTime(2026, 3, 29, 1)));
      expect(day.hashCode, LocalDay.of(DateTime(2026, 3, 29)).hashCode);
      expect(day.key, '2026-03-29');
    });

    test('bozuk anahtar reddedilir', () {
      for (final key in ['', '2026-3-9', '2026-02-30', '2026-13-01', 'x']) {
        expect(() => LocalDay.parse(key), throwsFormatException, reason: key);
      }
    });
  });
}
