import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/scoring_vectors.dart';

void main() {
  group('AgePreset.guaranteePercent', () {
    test('10 yaş ve altı 80, ötekiler 60', () {
      expect(AgePreset.upToTen.guaranteePercent, 80);
      expect(AgePreset.elevenToTwelve.guaranteePercent, 60);
      expect(AgePreset.thirteenAndUp.guaranteePercent, 60);
    });

    test('1–99 yaş: ≤10 yaş (1–3 Ebeveyn Eşliğinde dahil) 80, ötesi 60', () {
      for (var age = AgeRules.minAge; age <= AgeRules.maxAge; age++) {
        final expected = age <= 10 ? 80 : 60;
        expect(
          AgeRules.forAge(age).preset.guaranteePercent,
          expected,
          reason: '$age yaş',
        );
      }
    });

    test('1–3 yaş Ebeveyn Eşliğinde bandı 80 garanti payı alır', () {
      for (final age in [1, 2, 3]) {
        final rules = AgeRules.forAge(age);
        expect(rules.band, AgeBand.guided);
        expect(rules.preset.guaranteePercent, 80);
        expect(ScoringPolicy.forPreset(rules.preset).guaranteePercent, 80);
      }
    });
  });

  group('ScoringPolicy kurulumu', () {
    test('sürüm 2 kalır (henüz puanlanmış kayıt yok; ADR/PROGRESS notu)', () {
      expect(ScoringPolicy.version, 2);
    });

    test('forPreset garanti payını ön ayardan alır', () {
      expect(ScoringPolicy.forPreset(AgePreset.upToTen).guaranteePercent, 80);
      expect(
        ScoringPolicy.forPreset(AgePreset.elevenToTwelve).guaranteePercent,
        60,
      );
      expect(
        ScoringPolicy.forPreset(AgePreset.thirteenAndUp).guaranteePercent,
        60,
      );
    });

    test('seri adımı 3 ve tavan 5 (kayıtta saklanan alanlar)', () {
      final policy = ScoringPolicy(guaranteePercent: 60);
      expect(policy.guaranteePercent, 60);
      expect(policy.streakStep, 3);
      expect(policy.streakCap, 5);
      // Seri ayarı yaşa bağlı değildir.
      for (final preset in AgePreset.values) {
        final p = ScoringPolicy.forPreset(preset);
        expect(p.streakStep, 3);
        expect(p.streakCap, 5);
      }
    });
  });

  group('correctPoints', () {
    final c60 = ScoringPolicy(guaranteePercent: 60);
    final c80 = ScoringPolicy(guaranteePercent: 80);

    test('docs/03 hız tablosu (saniye tam sayı)', () {
      for (final row in vectorList('doc_speed_table')) {
        final ms = row['ms']! as int;
        expect(
          c60.correctPoints(ms, mode: QuizMode.classic),
          row['c60'],
          reason: 'c=60, $ms ms',
        );
        expect(
          c80.correctPoints(ms, mode: QuizMode.classic),
          row['c80'],
          reason: 'c=80, $ms ms',
        );
      }
    });

    test('negatif süre 1 sn toleransı gibi davranır (100)', () {
      expect(c60.correctPoints(-5, mode: QuizMode.classic), 100);
    });

    test('klasik ve rahat mod 10 sn içinde aynı puanı verir', () {
      for (final policy in [c60, c80]) {
        for (var ms = 0; ms <= 10000; ms += 137) {
          expect(
            policy.correctPoints(ms, mode: QuizMode.relaxed),
            policy.correctPoints(ms, mode: QuizMode.classic),
            reason: '$ms ms',
          );
        }
      }
    });

    test('puan hiç artmaz (azalan) ve [c, 100] aralığında kalır', () {
      for (final (policy, c) in [(c60, 60), (c80, 80)]) {
        var previous = 100;
        for (var ms = 0; ms <= 20000; ms++) {
          final p = policy.correctPoints(ms, mode: QuizMode.relaxed);
          expect(p, lessThanOrEqualTo(previous), reason: '$ms ms');
          expect(p, inInclusiveRange(c, 100), reason: '$ms ms');
          previous = p;
        }
      }
    });

    test('10 sn sonrası düz c × 100 (rahat mod bilinçli karar)', () {
      expect(c60.correctPoints(10001, mode: QuizMode.relaxed), 60);
      expect(c60.correctPoints(15000, mode: QuizMode.relaxed), 60);
      expect(c60.correctPoints(20000, mode: QuizMode.relaxed), 60);
      expect(c80.correctPoints(15000, mode: QuizMode.relaxed), 80);
      expect(c80.correctPoints(20000, mode: QuizMode.relaxed), 80);
    });

    test('süresizde her doğru cevap 100, hız ölçeği yok', () {
      for (final policy in [c60, c80]) {
        for (final ms in [0, 1000, 10000, 10001, 30000, 600000]) {
          expect(
            policy.correctPoints(ms, mode: QuizMode.untimed),
            100,
            reason: '$ms ms',
          );
        }
      }
    });
  });

  group('streakBonus', () {
    final policy = ScoringPolicy(guaranteePercent: 60);

    test('3 × min(k − 1, 5); k = 0 ve 1 bonus vermez', () {
      expect(policy.streakBonus(0), 0);
      expect(policy.streakBonus(1), 0);
      expect(policy.streakBonus(2), 3);
      expect(policy.streakBonus(3), 6);
      expect(policy.streakBonus(4), 9);
      expect(policy.streakBonus(5), 12);
      expect(policy.streakBonus(6), 15);
      expect(policy.streakBonus(7), 15);
      expect(policy.streakBonus(8), 15);
      expect(policy.streakBonus(1000), 15);
    });

    test('bonus yaşa (garanti payına) bağlı değildir', () {
      final c80 = ScoringPolicy(guaranteePercent: 80);
      for (var k = 0; k <= 12; k++) {
        expect(c80.streakBonus(k), policy.streakBonus(k), reason: 'k=$k');
      }
    });
  });

  group('penaltyFor', () {
    final policy = ScoringPolicy(guaranteePercent: 60);

    test(
      '2 şıkta ceza yok (v2 düzeltmesi 2026-12-15), 3 şıkta 50, 4 şıkta 33',
      () {
        expect(policy.penaltyFor(2), 0);
        expect(policy.penaltyFor(3), 50);
        expect(policy.penaltyFor(4), 33);
      },
    );

    test('ceza pozitif büyüklüktür (çıkarma motorda yapılır)', () {
      for (final n in [2, 3, 4]) {
        expect(policy.penaltyFor(n), greaterThanOrEqualTo(0));
      }
    });
  });

  group('maxTotal', () {
    final policy = ScoringPolicy(guaranteePercent: 60);

    test('n = 1…5: 100, 203, 309, 418, 530 (115n − 45 yalnız n ≥ 5)', () {
      expect(policy.maxTotal(1), 100);
      expect(policy.maxTotal(2), 203);
      expect(policy.maxTotal(3), 309);
      expect(policy.maxTotal(4), 418);
      expect(policy.maxTotal(5), 530);
      // 115n − 45 küçük n'de yanlıştır: n = 4 için 415 olurdu.
      expect(policy.maxTotal(4), isNot(115 * 4 - 45));
    });

    test('n ≥ 5 için 115n − 45 ve docs/03 tablosu', () {
      for (var n = 5; n <= 60; n++) {
        expect(policy.maxTotal(n), 115 * n - 45, reason: 'n=$n');
      }
      expect(policy.maxTotal(10), 1105);
      expect(policy.maxTotal(15), 1680);
      expect(policy.maxTotal(20), 2255);
      expect(policy.maxTotal(30), 3405);
      expect(policy.maxTotal(40), 4555);
      expect(policy.maxTotal(50), 5705);
    });

    test('100n + Σ seri bonusu ile tutarlı ve garanti payından bağımsız', () {
      final c80 = ScoringPolicy(guaranteePercent: 80);
      var bonusSum = 0;
      for (var n = 1; n <= 60; n++) {
        bonusSum += policy.streakBonus(n);
        expect(policy.maxTotal(n), 100 * n + bonusSum, reason: 'n=$n');
        expect(c80.maxTotal(n), policy.maxTotal(n), reason: 'n=$n');
      }
    });
  });
}
