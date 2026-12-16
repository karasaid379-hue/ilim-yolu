/// `RoundSummary` ile kayıt (`FinishedRound`) arasındaki alan tutarlılığı
/// (A4 P4, G13; karar 11 ve 16).
///
/// - `totalScore = max(0, rawScore + streakBonus)`;
/// - `overflow = max(0, totalScore − barCapacity)`;
/// - yıldızlar `ScoreBarGeometry` ile (tam sayı karşılaştırması: %30, %60, %80);
/// - kayıt, özetin sayılarını değiştirmeden taşır.
///
/// Tablo satırlarının "sonuç" sütunları belge örneklerinden (A 694 + 21 = 715,
/// B 747 + 21 = 768, kusursuz tur 1.000 + 105 = 1.105) ve %30/%60/%80
/// sınırlarından elle hesaplanmıştır; kodun kendi çıktısından türetilmemiştir.
library;

import 'dart:math' as math;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/finished_round_support.dart';

/// Tablo satırı: girdi (puan, ceza, bonus, soru sayısı) ve elle hesaplanmış
/// beklenen sonuç.
final class _Case {
  const _Case(
    this.label, {
    required this.n,
    required this.points,
    this.penalty = 0,
    this.bonus = 0,
    required this.raw,
    required this.total,
    required this.overflow,
    required this.stars,
  });

  final String label;
  final int n;
  final int points;
  final int penalty;
  final int bonus;
  final int raw;
  final int total;
  final int overflow;
  final int stars;
}

const _cases = [
  // Belge örnekleri (docs/03).
  _Case(
    'A',
    n: 10,
    points: 694,
    bonus: 21,
    raw: 694,
    total: 715,
    overflow: 0,
    stars: 2,
  ),
  _Case(
    'B',
    n: 10,
    points: 747,
    bonus: 21,
    raw: 747,
    total: 768,
    overflow: 0,
    stars: 2,
  ),
  _Case(
    'C kusursuz',
    n: 10,
    points: 1000,
    bonus: 105,
    raw: 1000,
    total: 1105,
    overflow: 105,
    stars: 3,
  ),
  // Yıldız sınırları, n = 10 (kapasite 1000).
  _Case('299', n: 10, points: 299, raw: 299, total: 299, overflow: 0, stars: 0),
  _Case('300', n: 10, points: 300, raw: 300, total: 300, overflow: 0, stars: 1),
  _Case('599', n: 10, points: 599, raw: 599, total: 599, overflow: 0, stars: 1),
  _Case('600', n: 10, points: 600, raw: 600, total: 600, overflow: 0, stars: 2),
  _Case('799', n: 10, points: 799, raw: 799, total: 799, overflow: 0, stars: 2),
  _Case('800', n: 10, points: 800, raw: 800, total: 800, overflow: 0, stars: 3),
  _Case(
    'tam kapasite',
    n: 10,
    points: 1000,
    raw: 1000,
    total: 1000,
    overflow: 0,
    stars: 3,
  ),
  _Case(
    'kapasite + 1',
    n: 10,
    points: 1001,
    raw: 1001,
    total: 1001,
    overflow: 1,
    stars: 3,
  ),
  // Kapasitesi 10'un katı olmayan turlar: eşikler tam sayıyla karşılaştırılır.
  _Case(
    'n=7 209',
    n: 7,
    points: 209,
    raw: 209,
    total: 209,
    overflow: 0,
    stars: 0,
  ),
  _Case(
    'n=7 210',
    n: 7,
    points: 210,
    raw: 210,
    total: 210,
    overflow: 0,
    stars: 1,
  ),
  _Case(
    'n=7 419',
    n: 7,
    points: 419,
    raw: 419,
    total: 419,
    overflow: 0,
    stars: 1,
  ),
  _Case(
    'n=7 420',
    n: 7,
    points: 420,
    raw: 420,
    total: 420,
    overflow: 0,
    stars: 2,
  ),
  _Case(
    'n=7 559',
    n: 7,
    points: 559,
    raw: 559,
    total: 559,
    overflow: 0,
    stars: 2,
  ),
  _Case(
    'n=7 560',
    n: 7,
    points: 560,
    raw: 560,
    total: 560,
    overflow: 0,
    stars: 3,
  ),
  _Case(
    'n=13 389',
    n: 13,
    points: 389,
    raw: 389,
    total: 389,
    overflow: 0,
    stars: 0,
  ),
  _Case(
    'n=13 390',
    n: 13,
    points: 390,
    raw: 390,
    total: 390,
    overflow: 0,
    stars: 1,
  ),
  _Case(
    'n=13 1039',
    n: 13,
    points: 1039,
    raw: 1039,
    total: 1039,
    overflow: 0,
    stars: 2,
  ),
  _Case(
    'n=13 1040',
    n: 13,
    points: 1040,
    raw: 1040,
    total: 1040,
    overflow: 0,
    stars: 3,
  ),
  // Küçük turlar: en yüksek toplam n=1 için 100, n=2 için 203.
  _Case(
    'n=1 en yüksek',
    n: 1,
    points: 100,
    raw: 100,
    total: 100,
    overflow: 0,
    stars: 3,
  ),
  _Case(
    'n=2 en yüksek',
    n: 2,
    points: 200,
    bonus: 3,
    raw: 200,
    total: 203,
    overflow: 3,
    stars: 3,
  ),
  // Eksi puan: ham negatif kalır, toplam 0'da durur (karar 11).
  _Case(
    'ham −20 + bonus 15',
    n: 10,
    points: 100,
    penalty: 120,
    bonus: 15,
    raw: -20,
    total: 0,
    overflow: 0,
    stars: 0,
  ),
  _Case(
    'ham −40 + bonus 60',
    n: 10,
    points: 100,
    penalty: 140,
    bonus: 60,
    raw: -40,
    total: 20,
    overflow: 0,
    stars: 0,
  ),
  _Case(
    'hepsi ceza',
    n: 10,
    points: 0,
    penalty: 330,
    raw: -330,
    total: 0,
    overflow: 0,
    stars: 0,
  ),
  _Case('boş tur', n: 10, points: 0, raw: 0, total: 0, overflow: 0, stars: 0),
];

/// [n] sonuç; puan, ceza ve bonus sonuçlara eşit dağıtılır (artan pay son
/// sonuca gider). Yalnız özet toplamlarını sınamak içindir.
List<QuestionOutcome> _spread(_Case c) {
  int share(int total, int i) =>
      total ~/ c.n + (i == c.n - 1 ? total % c.n : 0);
  return [
    for (var i = 0; i < c.n; i++)
      outcome(
        i,
        share(c.points, i) > 0 ? AnswerResult.correct : AnswerResult.wrong,
        points: share(c.points, i),
        penalty: share(c.penalty, i),
        bonus: share(c.bonus, i),
        streakAfter: i + 1,
        ms: 1500,
      ),
  ];
}

FinishedRound _record(RoundSummary summary, _Case c) =>
    FinishedRound.fromSummary(
      summary,
      configFor(questionCount: c.n, penalty: true),
      ScoringPolicy.forPreset(AgePreset.thirteenAndUp),
      profileId: 1,
      runId: 'tur-${c.label}',
      packVersion: '1.0.0',
      startedAt: DateTime.utc(2026, 12, 15, 9),
      finishedAt: DateTime.utc(2026, 12, 15, 9, 3),
      answers: answersFromOutcomes(_spread(c)),
    );

void main() {
  group('özet toplamları (elle hesaplanmış tablo)', () {
    for (final c in _cases) {
      test(c.label, () {
        final summary = RoundSummary.fromOutcomes(
          _spread(c),
          questionCount: c.n,
        );

        expect(summary.rawScore, c.raw);
        expect(summary.penaltyPoints, c.penalty);
        expect(summary.streakBonus, c.bonus);
        expect(summary.totalScore, c.total);
        expect(summary.barCapacity, c.n * 100);
        expect(summary.overflow, c.overflow);
        expect(summary.stars, c.stars);
      });
    }
  });

  group('değişmezler', () {
    test('toplam, taşma ve yıldız tanımları her satırda tutar', () {
      for (final c in _cases) {
        final s = RoundSummary.fromOutcomes(_spread(c), questionCount: c.n);
        final geometry = ScoreBarGeometry.forQuestions(
          rawScore: s.rawScore,
          streakBonus: s.streakBonus,
          questionCount: c.n,
        );

        expect(
          s.totalScore,
          math.max(0, s.rawScore + s.streakBonus),
          reason: c.label,
        );
        expect(s.totalScore, isNonNegative, reason: c.label);
        expect(
          s.overflow,
          math.max(0, s.totalScore - s.barCapacity),
          reason: c.label,
        );
        expect(s.stars, geometry.stars, reason: c.label);
        expect(s.totalScore, geometry.total, reason: c.label);
        expect(s.barCapacity, geometry.capacity, reason: c.label);
        expect(s.penaltyPoints, isNonNegative, reason: c.label);
        // Ceza ham puandan bir kez düşülür: ham = Σ puan − ceza.
        expect(s.rawScore, c.points - s.penaltyPoints, reason: c.label);
      }
    });

    test('taşma yalnız toplam kapasiteyi aşınca vardır', () {
      for (final c in _cases) {
        final s = RoundSummary.fromOutcomes(_spread(c), questionCount: c.n);
        expect(s.overflow > 0, s.totalScore > s.barCapacity, reason: c.label);
      }
    });
  });

  group('kayıt özetin sayılarını aynen taşır', () {
    for (final c in _cases) {
      test(c.label, () {
        final summary = RoundSummary.fromOutcomes(
          _spread(c),
          questionCount: c.n,
        );
        final round = _record(summary, c);

        expect(round.questionCount, c.n);
        expect(round.answers, hasLength(c.n));

        expect(round.rawScore, summary.rawScore);
        expect(round.streakBonus, summary.streakBonus);
        expect(round.totalScore, summary.totalScore);
        expect(round.barCapacity, summary.barCapacity);
        expect(round.penaltyPoints, summary.penaltyPoints);
        expect(round.correctCount, summary.correctCount);
        expect(round.wrongCount, summary.wrongCount);
        expect(round.lateCount, summary.timeoutCount);
        expect(round.bestStreak, summary.longestStreak);
        expect(round.averageResponseMs, summary.averageResponseMs);
        expect(round.medianCorrectMs, summary.medianCorrectMs);
        // Kayıttan taşma ve yıldız yeniden türetilince özetle aynı çıkar.
        expect(
          math.max(0, round.totalScore - round.barCapacity),
          summary.overflow,
        );
        expect(
          ScoreBarGeometry(
            rawScore: round.rawScore,
            streakBonus: round.streakBonus,
            capacity: round.barCapacity,
          ).stars,
          summary.stars,
        );
        expect(
          round.totalScore,
          math.max(0, round.rawScore + round.streakBonus),
        );
      });
    }
  });

  group('sayaçlar', () {
    test('doğru + yanlış + boş = soru sayısı', () {
      final outcomes = [
        outcome(0, AnswerResult.correct, points: 100, streakAfter: 1, ms: 500),
        outcome(1, AnswerResult.wrong, ms: 4000),
        outcome(2, AnswerResult.timeout),
        outcome(3, AnswerResult.correct, points: 90, streakAfter: 1, ms: 2000),
      ];
      final summary = RoundSummary.fromOutcomes(outcomes, questionCount: 4);
      final round = FinishedRound.fromSummary(
        summary,
        configFor(questionCount: 4),
        ScoringPolicy.forPreset(AgePreset.elevenToTwelve),
        profileId: 1,
        runId: 'tur-sayac',
        packVersion: '1.0.0',
        startedAt: DateTime.utc(2026, 12, 15, 9),
        finishedAt: DateTime.utc(2026, 12, 15, 9, 3),
        answers: answersFromOutcomes(outcomes),
      );

      expect(round.correctCount + round.wrongCount + round.lateCount, 4);
      expect(round.questionCount, 4);
      expect(round.answers, hasLength(4));
      expect(round.correctCount, 2);
      expect(round.wrongCount, 1);
      expect(round.lateCount, 1);
      // Süre dolan soru ortalamaya girmez: (500 + 4000 + 2000) / 3.
      expect(round.averageResponseMs, 2166);
      expect(round.medianCorrectMs, 1250);
    });
  });

  group('soru sayısı (kayıtta question_count)', () {
    test('fromOutcomes soru sayısını taşır; eşitlik ve metinde yer alır', () {
      final a = RoundSummary.fromOutcomes(const [], questionCount: 7);
      final b = RoundSummary.fromOutcomes(const [], questionCount: 8);
      expect(a.questionCount, 7);
      expect(a.barCapacity, 700);
      expect(a, isNot(b));
      expect(a.toString(), contains('7 soru'));
    });
  });
}
