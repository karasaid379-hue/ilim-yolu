/// Puanlama v2 ortak vektörleri (`test/fixtures/scoring_v2_vectors.json`).
///
/// Aynı dosyayı Dal 2 sunucusu da okur; ikisi de aynı puanı üretmelidir.
/// Örnekler `docs/03-puanlama-ve-siralama.md` ile birebirdir: Örnek A
/// 694 + 21 = 715, Örnek B 747 + 21 = 768, Örnek C 1.000 + 105 = 1.105.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/scoring_vectors.dart';

QuizMode _mode(Object? name) => QuizMode.values.byName(name! as String);

void main() {
  test('dosya sürümü ScoringPolicy.version ile aynı', () {
    expect(scoringVectors['scoring_version'], 2);
    expect(ScoringPolicy.version, scoringVectors['scoring_version']);
  });

  group('doğru cevap puanı (K1 sınır tablosu)', () {
    final rows = vectorList('correct_points');

    test('tabloda zorunlu sınırların hepsi var', () {
      final ms = rows.map((r) => r['ms']! as int).toSet();
      expect(
        ms,
        containsAll(<int>[
          0, 1000, 1001, 1112, 1113, 1225, 1226, 5500, 10000, 10001, //
          15000, 20000,
        ]),
      );
      final c = rows.map((r) => r['c']! as int).toSet();
      expect(c, {60, 80});
    });

    for (final row in rows) {
      final ms = row['ms']! as int;
      final c = row['c']! as int;
      test('$ms ms · c=$c · ${row['mode']} → ${row['points']}', () {
        final policy = ScoringPolicy(guaranteePercent: c);
        expect(
          policy.correctPoints(ms, mode: _mode(row['mode'])),
          row['points'],
        );
      });
    }

    test('bilinen yuvarlama sınırları (elle doğrulandı)', () {
      // c=60: x = ms − 1000; 1112 ms → 99,502 → 100; 1113 ms → 99,498 → 99.
      final c60 = ScoringPolicy(guaranteePercent: 60);
      expect(c60.correctPoints(1112, mode: QuizMode.classic), 100);
      expect(c60.correctPoints(1113, mode: QuizMode.classic), 99);
      // c=80: 1225 ms → 99,50 → 100; 1226 ms → 99,498 → 99.
      final c80 = ScoringPolicy(guaranteePercent: 80);
      expect(c80.correctPoints(1225, mode: QuizMode.classic), 100);
      expect(c80.correctPoints(1226, mode: QuizMode.classic), 99);
    });
  });

  group('süresiz doğru cevap', () {
    for (final row in vectorList('untimed_points')) {
      final ms = row['ms']! as int;
      final c = row['c']! as int;
      test('$ms ms · c=$c → ${row['points']}', () {
        expect(
          ScoringPolicy(guaranteePercent: c)
              .correctPoints(ms, mode: QuizMode.untimed),
          row['points'],
        );
      });
    }

    test('30 sn → 100 vektörü var', () {
      expect(
        vectorList('untimed_points')
            .any((r) => r['ms'] == 30000 && r['points'] == 100),
        isTrue,
      );
    });
  });

  group('ceza', () {
    for (final row in vectorList('penalty')) {
      test('${row['choices']} şık → ${row['penalty']}', () {
        expect(
          ScoringPolicy(guaranteePercent: 60)
              .penaltyFor(row['choices']! as int),
          row['penalty'],
        );
      });
    }
  });

  group('en yüksek toplam', () {
    final rows = vectorList('max_total');
    test('n = 1…5 vektörleri ve n ≥ 5 için 115n − 45', () {
      expect(
        [for (final r in rows.where((r) => (r['n']! as int) <= 5)) r['max']],
        [100, 203, 309, 418, 530],
      );
      for (final r in rows.where((r) => (r['n']! as int) >= 5)) {
        final n = r['n']! as int;
        expect(r['max'], 115 * n - 45, reason: 'n=$n');
      }
    });

    for (final r in rows) {
      test('n=${r['n']} → ${r['max']}', () {
        for (final c in [60, 80]) {
          expect(
            ScoringPolicy(guaranteePercent: c).maxTotal(r['n']! as int),
            r['max'],
          );
        }
      });
    }
  });

  group('örnek turlar (politika düzeyinde)', () {
    final examples = vectorList('examples');

    test('A, B, C belgedeki toplamlarla aynı', () {
      final totals = {
        for (final e in examples)
          e['name']: (e['expected']! as Map<String, Object?>)['totalScore'],
      };
      expect(totals, {'A': 715, 'B': 768, 'C': 1105});
      final raws = {
        for (final e in examples)
          e['name']: (e['expected']! as Map<String, Object?>)['rawScore'],
      };
      expect(raws, {'A': 694, 'B': 747, 'C': 1000});
      final bonuses = {
        for (final e in examples)
          e['name']: (e['expected']! as Map<String, Object?>)['streakBonus'],
      };
      expect(bonuses, {'A': 21, 'B': 21, 'C': 105});
    });

    for (final example in examples) {
      test('Örnek ${example['name']}: adım adım ve toplam', () {
        final policy = ScoringPolicy(guaranteePercent: example['c']! as int);
        final mode = _mode(example['mode']);
        final steps = (example['steps']! as List<Object?>)
            .cast<Map<String, Object?>>();
        final expected = example['expected']! as Map<String, Object?>;
        var raw = 0;
        var bonus = 0;
        var streak = 0;
        var longest = 0;
        for (final (i, step) in steps.indexed) {
          if (step['result'] == 'correct') {
            streak++;
            final points = policy.correctPoints(step['ms']! as int, mode: mode);
            expect(points, step['points'], reason: 'adım ${i + 1} puan');
            expect(
              policy.streakBonus(streak),
              step['bonus'],
              reason: 'adım ${i + 1} bonus',
            );
            raw += points;
            bonus += policy.streakBonus(streak);
          } else {
            streak = 0;
          }
          if (streak > longest) longest = streak;
        }
        expect(raw, expected['rawScore']);
        expect(bonus, expected['streakBonus']);
        expect(raw + bonus, expected['totalScore']);
        expect(longest, expected['longestStreak']);

        final bar = ScoreBarGeometry(
          rawScore: raw,
          streakBonus: bonus,
          capacity: expected['barCapacity']! as int,
        );
        expect(bar.total, expected['totalScore']);
        expect(bar.stars, expected['stars']);
        expect(bar.isOverflowing, (expected['overflow']! as int) > 0);
      });
    }

    test('Örnek A: bar %71,5 dolu ve 2 yıldız', () {
      final a = examples.firstWhere((e) => e['name'] == 'A');
      final e = a['expected']! as Map<String, Object?>;
      final bar = ScoreBarGeometry(
        rawScore: e['rawScore']! as int,
        streakBonus: e['streakBonus']! as int,
        capacity: 1000,
      );
      expect(bar.fillFraction, closeTo(0.715, 1e-12));
      expect(bar.stars, 2);
      expect(bar.isOverflowing, isFalse);
    });

    test('Örnek C: bar %110,5 (taşma hâli), taşma boyu 0,105', () {
      final c = examples.firstWhere((e) => e['name'] == 'C');
      final e = c['expected']! as Map<String, Object?>;
      final bar = ScoreBarGeometry(
        rawScore: e['rawScore']! as int,
        streakBonus: e['streakBonus']! as int,
        capacity: 1000,
      );
      expect(bar.total, 1105);
      expect(bar.ratio, closeTo(1.105, 1e-12));
      expect(bar.isFull, isTrue);
      expect(bar.isOverflowing, isTrue);
      expect(bar.overflowFraction, closeTo(0.105, 1e-12));
      expect(bar.stars, 3);
    });
  });

  group('puan barı katmanları (karar 11)', () {
    final rows = vectorList('bar_layers');

    test('ham −20 + bonus 15 → toplam 0, iki katman da 0', () {
      const g = ScoreBarGeometry(
        rawScore: -20,
        streakBonus: 15,
        capacity: 1000,
      );
      expect(g.total, 0);
      expect(g.rawFraction, 0);
      expect(g.bonusFraction, 0);
      expect(g.fillFraction, 0);
    });

    test('ham −40 + bonus 60 → toplam 20, görünen ham 0, görünen bonus 20', () {
      const g = ScoreBarGeometry(
        rawScore: -40,
        streakBonus: 60,
        capacity: 1000,
      );
      expect(g.total, 20);
      expect(g.rawFraction, 0);
      expect(g.bonusFraction, closeTo(0.020, 1e-12));
    });

    for (final row in rows) {
      final raw = row['raw']! as int;
      final bonus = row['bonus']! as int;
      final capacity = row['capacity']! as int;
      test('ham $raw + bonus $bonus / kapasite $capacity', () {
        final g = ScoreBarGeometry(
          rawScore: raw,
          streakBonus: bonus,
          capacity: capacity,
        );
        final total = row['total']! as int;
        final visibleRaw = row['visibleRaw']! as int;
        final visibleBonus = row['visibleBonus']! as int;
        expect(g.total, total);
        expect(g.stars, row['stars']);
        // Her durumda: görünen ham + görünen bonus = toplam.
        expect(visibleRaw + visibleBonus, total);
        // Katman uçları 0–1 aralığında ve birbirini tamamlar.
        expect(g.rawFraction, inInclusiveRange(0.0, 1.0));
        expect(g.bonusFraction, inInclusiveRange(0.0, 1.0));
        expect(g.rawFraction + g.bonusFraction, closeTo(g.fillFraction, 1e-12));
        if (total <= capacity) {
          // Bar sınırları içinde: oranlar görünen katmanlara birebir denk.
          expect(g.rawFraction * capacity, closeTo(visibleRaw, 1e-9));
          expect(g.bonusFraction * capacity, closeTo(visibleBonus, 1e-9));
        } else {
          expect(g.isOverflowing, isTrue);
          expect(g.fillFraction, 1.0);
          expect(g.overflowFraction, closeTo(total / capacity - 1, 1e-12));
        }
      });
    }
  });

  group('yıldız eşikleri %30 / %60 / %80 (tam sayı karşılaştırma)', () {
    for (final row in vectorList('stars')) {
      final total = row['total']! as int;
      final capacity = row['capacity']! as int;
      test('$total / $capacity → ${row['stars']} yıldız', () {
        final g = ScoreBarGeometry(
          rawScore: total,
          streakBonus: 0,
          capacity: capacity,
        );
        expect(g.stars, row['stars']);
      });
    }

    test('eşiğin tam üstü ve bir altı (kayan nokta tuzağı yok)', () {
      // 450/1500 = %30 tam, 449 değil.
      expect(
        const ScoreBarGeometry(
          rawScore: 449,
          streakBonus: 0,
          capacity: 1500,
        ).stars,
        0,
      );
      expect(
        const ScoreBarGeometry(
          rawScore: 450,
          streakBonus: 0,
          capacity: 1500,
        ).stars,
        1,
      );
      expect(
        const ScoreBarGeometry(
          rawScore: 1199,
          streakBonus: 0,
          capacity: 1500,
        ).stars,
        2,
      );
      expect(
        const ScoreBarGeometry(
          rawScore: 1200,
          streakBonus: 0,
          capacity: 1500,
        ).stars,
        3,
      );
    });
  });
}
