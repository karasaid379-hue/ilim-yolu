import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/scoring_vectors.dart';

void main() {
  group('StreakRules.bonusFor', () {
    test('politikanın v2 bonusuyla aynı: tek formül, iki sonuç olmaz', () {
      final policy = ScoringPolicy(guaranteePercent: 60);
      for (var k = 0; k <= 60; k++) {
        expect(StreakRules.bonusFor(k), policy.streakBonus(k), reason: 'k=$k');
      }
    });

    test('seri yokken ve negatif seride 0, tavanda step × cap', () {
      expect(StreakRules.bonusFor(-1), 0);
      expect(StreakRules.bonusFor(0), 0);
      expect(StreakRules.bonusFor(1), 0);
      expect(StreakRules.bonusFor(2), 3);
      expect(StreakRules.bonusFor(6), 15);
      expect(StreakRules.bonusFor(50), 15);
    });
  });

  group('StreakRules.badgeLevel', () {
    test('0 ve 1 görünmez, 2–6 kendisi, sonrası x6 tavan', () {
      // ilim_ui iy_streak_badge_test vakaları (0, 1, 2, 6, 10) dahil.
      expect(StreakRules.badgeLevel(0), 0);
      expect(StreakRules.badgeLevel(1), 0);
      expect(StreakRules.badgeLevel(2), 2);
      expect(StreakRules.badgeLevel(3), 3);
      expect(StreakRules.badgeLevel(4), 4);
      expect(StreakRules.badgeLevel(5), 5);
      expect(StreakRules.badgeLevel(6), 6);
      expect(StreakRules.badgeLevel(7), 6);
      expect(StreakRules.badgeLevel(8), 6);
      expect(StreakRules.badgeLevel(10), 6);
      expect(StreakRules.badgeLevel(50), 6);
    });

    test('rozet seviyesi seri ile azalmaz', () {
      var previous = 0;
      for (var k = 0; k <= 60; k++) {
        final level = StreakRules.badgeLevel(k);
        expect(level, greaterThanOrEqualTo(previous), reason: 'k=$k');
        previous = level;
      }
    });

    test('vektör dosyası: k = 1…8 rozet ve bonus', () {
      final policy = ScoringPolicy(guaranteePercent: 60);
      final rows = vectorList('streak');
      expect(rows, hasLength(8));
      for (final row in rows) {
        final k = row['k']! as int;
        expect(StreakRules.badgeLevel(k), row['badge'], reason: 'k=$k rozet');
        expect(policy.streakBonus(k), row['bonus'], reason: 'k=$k bonus');
      }
    });

    test(
      'belgelenen tablo: bonus 0,3,6,9,12,15,15,15 · rozet –,2,3,4,5,6,6,6',
      () {
        final policy = ScoringPolicy(guaranteePercent: 60);
        expect(
          [for (var k = 1; k <= 8; k++) policy.streakBonus(k)],
          [0, 3, 6, 9, 12, 15, 15, 15],
        );
        expect(
          [for (var k = 1; k <= 8; k++) StreakRules.badgeLevel(k)],
          [0, 2, 3, 4, 5, 6, 6, 6],
        );
      },
    );
  });
}
