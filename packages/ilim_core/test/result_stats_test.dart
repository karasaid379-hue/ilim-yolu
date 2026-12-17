import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/stats_support.dart';

void main() {
  test('ScoreReveal: sıra brüt, ceza, bonus; sonunda dökümle aynı', () {
    final round = statsRound('acilis');
    final breakdown = ScoreBreakdown.of(round);
    final start = ScoreReveal.at(
      breakdown,
      gross: 0,
      penalty: 0,
      bonusLanded: false,
    );
    expect(start.total, 0);
    final counted = ScoreReveal.at(
      breakdown,
      gross: 1,
      penalty: 0,
      bonusLanded: false,
    );
    expect(counted.total, breakdown.gross);
    final end = ScoreReveal.at(
      breakdown,
      gross: 1,
      penalty: 1,
      bonusLanded: true,
    );
    expect(
      (end.gross, end.penalty, end.bonus, end.total),
      (breakdown.gross, breakdown.penalty, breakdown.bonus, breakdown.total),
    );
  });
}
