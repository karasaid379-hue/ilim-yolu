import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

ScoreBarGeometry _g(int raw, int bonus, [int capacity = 1000]) =>
    ScoreBarGeometry(rawScore: raw, streakBonus: bonus, capacity: capacity);

Map<String, Object?> _sharedScore() {
  var dir = Directory.current;
  while (!File('${dir.path}/design/tokens/ilim-yolu.tokens.json')
      .existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) fail('depo kökü bulunamadı');
    dir = parent;
  }
  final json = jsonDecode(
    File('${dir.path}/design/tokens/ilim-yolu.tokens.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return (json['shared']! as Map<String, Object?>)['score']!
      as Map<String, Object?>;
}

void main() {
  group('sabitler tokens.json ile aynı', () {
    final score = _sharedScore();
    test('soru başına kapasite', () {
      expect(scoreBarCapacityPerQuestion, score['barCapacityPerQuestion']);
    });
    test('yıldız eşikleri %30/%60/%80', () {
      expect(scoreStarThresholds, score['starThresholds']);
      expect(scoreStarThresholds, [0.3, 0.6, 0.8]);
    });
  });

  group('kapasite', () {
    test('soru sayısı × 100', () {
      expect(ScoreBarGeometry.capacityForQuestions(10), 1000);
      expect(ScoreBarGeometry.capacityForQuestions(50), 5000);
      expect(ScoreBarGeometry.capacityForQuestions(0), 100);
      final g = ScoreBarGeometry.forQuestions(
        rawScore: 300,
        streakBonus: 0,
        questionCount: 15,
      );
      expect(g.capacity, 1500);
      expect(g.sliceCount, 15);
    });

    test('dilim sayısı = kapasite / 100, çizgiler iki uç hariç', () {
      final g = _g(0, 0);
      expect(g.sliceCount, 10);
      expect(g.sliceBoundaries, hasLength(9));
      expect(g.sliceBoundaries.first, closeTo(0.1, 1e-12));
      expect(g.sliceBoundaries.last, closeTo(0.9, 1e-12));
      expect(_g(0, 0, 100).sliceBoundaries, isEmpty);
      expect(_g(0, 0, 50).sliceCount, 1);
    });
  });

  group('katmanlar', () {
    test('boş bar', () {
      final g = _g(0, 0);
      expect(g.total, 0);
      expect(g.rawFraction, 0);
      expect(g.fillFraction, 0);
      expect(g.bonusFraction, 0);
      expect(g.isFull, isFalse);
      expect(g.isOverflowing, isFalse);
      expect(g.overflowFraction, 0);
      expect(g.stars, 0);
    });

    test('örnek A: 694 + 21 = 715 / 1000 → 0.715, 2 yıldız', () {
      final g = _g(694, 21);
      expect(g.total, 715);
      expect(g.rawFraction, closeTo(0.694, 1e-12));
      expect(g.fillFraction, closeTo(0.715, 1e-12));
      expect(g.bonusFraction, closeTo(0.021, 1e-12));
      expect(g.stars, 2);
      expect(g.starsReached, [true, true, false]);
      expect(g.frontFraction, closeTo(0.715, 1e-12));
    });

    test('toplam = kapasite → uçtan uca dolu (1.0), taşma yok', () {
      for (final (raw, bonus) in [(1000, 0), (900, 100), (985, 15)]) {
        final g = _g(raw, bonus);
        expect(g.fillFraction, 1.0, reason: '$raw + $bonus');
        expect(g.isFull, isTrue);
        expect(g.isOverflowing, isFalse);
        expect(g.overflowFraction, 0);
        expect(g.rawFraction + g.bonusFraction, closeTo(1.0, 1e-12));
        expect(g.stars, 3);
      }
    });

    test('örnek C: 1000 + 105 = 1105 → taşma oranı 0.105', () {
      final g = _g(1000, 105);
      expect(g.total, 1105);
      expect(g.isFull, isTrue);
      expect(g.isOverflowing, isTrue);
      expect(g.fillFraction, 1.0);
      expect(g.rawFraction, 1.0);
      expect(g.bonusFraction, 0);
      expect(g.overflowFraction, closeTo(0.105, 1e-12));
      expect(g.frontFraction, 1.0);
      expect(g.ratio, closeTo(1.105, 1e-12));
    });

    test('taşma: ham puan kapasitenin altında, bonusla aşıyor', () {
      final g = _g(968, 105);
      expect(g.rawFraction, closeTo(0.968, 1e-12));
      expect(g.bonusFraction, closeTo(0.032, 1e-12));
      expect(g.fillFraction, 1.0);
      expect(g.overflowFraction, closeTo(0.073, 1e-12));
    });

    test('taşma katmanı en çok barın tam boyu', () {
      expect(_g(2500, 0).overflowFraction, 1.0);
    });

    test('eksi ham puan ve eksi bonus sıfıra kırpılır', () {
      final g = _g(-40, 10);
      expect(g.total, 0);
      expect(g.rawFraction, 0);
      expect(g.fillFraction, 0);
      expect(g.bonusFraction, 0);
      final h = _g(100, -5);
      expect(h.total, 100);
      expect(h.bonusFraction, 0);
    });
  });

  group('yıldız eşikleri', () {
    test('eşiğin tam üstünde yanar, bir puan altında yanmaz', () {
      expect(_g(300, 0).stars, 1);
      expect(_g(299, 0).stars, 0);
      expect(_g(590, 10).stars, 2);
      expect(_g(599, 0).stars, 1);
      expect(_g(800, 0).stars, 3);
      expect(_g(799, 0).stars, 2);
    });

    test('kapasite ne olursa olsun oran kullanılır', () {
      expect(_g(450, 0, 1500).stars, 1);
      expect(_g(1200, 0, 1500).stars, 3);
      expect(_g(1199, 0, 1500).stars, 2);
      expect(_g(2400, 0, 4000).stars, 2);
    });
  });

  test('eşitlik ve metin', () {
    expect(_g(1, 2), _g(1, 2));
    expect(_g(1, 2).hashCode, _g(1, 2).hashCode);
    expect(_g(1, 2), isNot(_g(1, 3)));
    expect(_g(1, 2).toString(), contains('capacity: 1000'));
  });
}
