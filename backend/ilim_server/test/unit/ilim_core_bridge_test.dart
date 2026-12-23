/// Sunucu paketinden `ilim_core` puanlamasına köprü testi (B0 Görev 10).
///
/// `packages/ilim_core/test/fixtures/scoring_v2_vectors.json` dosyasındaki
/// BÜTÜN bölümleri, sunucunun kullanacağı aynı API'lerle koşar
/// (`ScoringPolicy`, `StreakRules`, `RoundScorer.replay`, `ScoreBarGeometry`).
/// Dal 1'deki `scoring_vectors_test.dart` dosyasının ayna kopyasıdır; o test
/// değişmez, yalnız okunur. Üretim kodu yoktur: istemci yükünü sunucu
/// modeline çeviren dönüştürücü B2'de yazılır.
///
/// `bar_layers` da kapsanır: `ScoreBarGeometry` arayüze (Flutter) bağlı değil,
/// `ilim_core` içinde saf Dart'tır; bu yüzden dışarıda bırakılmaz.
///
/// Dosyadaki her vektör için sayaç tutulur; son test, koşulan vaka sayısının
/// dosyadaki vektör sayısına eşit olduğunu doğrular. Dosyaya yeni bir bölüm
/// eklenirse, bu test onu bilmediği için kırılır (sessiz atlama olmaz).
library;

import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../support/paths.dart';

/// Vektör dosyasının bu testin bildiği liste bölümleri.
const _knownListSections = {
  'doc_speed_table',
  'correct_points',
  'untimed_points',
  'streak',
  'penalty',
  'max_total',
  'examples',
  'bar_layers',
  'stars',
};

/// Liste olmayan, bilinen üst düzey alanlar.
const _knownScalarKeys = {'scoring_version', 'description', 'formula'};

late Map<String, Object?> _vectors;
final Map<String, int> _executed = {for (final k in _knownListSections) k: 0};

List<Map<String, Object?>> _rows(String section) =>
    (_vectors[section]! as List<Object?>).cast<Map<String, Object?>>();

QuizMode _mode(Object? name) => QuizMode.values.byName(name! as String);

/// Tek doğru cevabı sunucunun yapacağı gibi `RoundScorer.replay` ile puanlar.
QuestionOutcome _replaySingleCorrect(
  ScoringPolicy policy,
  QuizMode mode,
  int ms,
) {
  final replay = RoundScorer.replay(
    [
      AnswerInput(
        questionId: 'q1',
        choiceCount: 4,
        correctIndex: 0,
        chosenIndex: 0,
        answerMs: ms,
      ),
    ],
    policy,
    mode: mode,
    penalty: false,
  );
  return replay.outcomes.single;
}

void main() {
  setUpAll(() async {
    final core = await ilimCoreRoot();
    final file = File(
      p.join(core.path, 'test', 'fixtures', 'scoring_v2_vectors.json'),
    );
    expect(file.existsSync(), isTrue, reason: 'Vektör dosyası bulunamadı');
    _vectors = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  });

  test('dosya sürümü ScoringPolicy.version ile aynı ve bölümler tanınıyor', () {
    expect(_vectors['scoring_version'], 2);
    expect(ScoringPolicy.version, _vectors['scoring_version']);
    final unknown = _vectors.keys
        .where(
          (k) =>
              !_knownListSections.contains(k) && !_knownScalarKeys.contains(k),
        )
        .toList();
    expect(
      unknown,
      isEmpty,
      reason: 'Vektör dosyasında bu testin bilmediği bölüm var: $unknown',
    );
    for (final section in _knownListSections) {
      expect(_vectors[section], isA<List<Object?>>(), reason: section);
    }
  });

  group('doc_speed_table (docs/03 hız tablosu)', () {
    test('her satır c=60 ve c=80 için', () {
      final c60 = ScoringPolicy(guaranteePercent: 60);
      final c80 = ScoringPolicy(guaranteePercent: 80);
      for (final row in _rows('doc_speed_table')) {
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
        _executed['doc_speed_table'] = _executed['doc_speed_table']! + 1;
      }
    });
  });

  group('correct_points (K1 sınır tablosu)', () {
    final rows = <Map<String, Object?>>[];
    setUpAll(() => rows.addAll(_rows('correct_points')));

    test('politika düzeyinde her satır', () {
      expect(rows, isNotEmpty);
      for (final row in rows) {
        final policy = ScoringPolicy(guaranteePercent: row['c']! as int);
        expect(
          policy.correctPoints(row['ms']! as int, mode: _mode(row['mode'])),
          row['points'],
          reason: '${row['ms']} ms c=${row['c']} ${row['mode']}',
        );
      }
    });

    test('RoundScorer.replay ile: sınır içinde aynı puan, sınır aşılırsa süre '
        'doldu (reddedilmez)', () {
      for (final row in rows) {
        final policy = ScoringPolicy(guaranteePercent: row['c']! as int);
        final mode = _mode(row['mode']);
        final ms = row['ms']! as int;
        final limit = mode.answerSeconds == null
            ? null
            : mode.answerSeconds! * 1000;
        final outcome = _replaySingleCorrect(policy, mode, ms);
        final reason = '$ms ms c=${row['c']} ${row['mode']}';
        if (limit == null || ms <= limit) {
          expect(outcome.result, AnswerResult.correct, reason: reason);
          expect(outcome.points, row['points'], reason: reason);
        } else {
          expect(outcome.result, AnswerResult.timeout, reason: reason);
          expect(outcome.points, 0, reason: reason);
        }
        _executed['correct_points'] = _executed['correct_points']! + 1;
      }
    });

    test('bilinen yuvarlama sınırları', () {
      final c60 = ScoringPolicy(guaranteePercent: 60);
      expect(c60.correctPoints(1112, mode: QuizMode.classic), 100);
      expect(c60.correctPoints(1113, mode: QuizMode.classic), 99);
      final c80 = ScoringPolicy(guaranteePercent: 80);
      expect(c80.correctPoints(1225, mode: QuizMode.classic), 100);
      expect(c80.correctPoints(1226, mode: QuizMode.classic), 99);
    });
  });

  group('untimed_points', () {
    test('politika ve RoundScorer.replay: süresizde her doğru 100', () {
      final rows = _rows('untimed_points');
      expect(rows, isNotEmpty);
      for (final row in rows) {
        final ms = row['ms']! as int;
        final policy = ScoringPolicy(guaranteePercent: row['c']! as int);
        expect(
          policy.correctPoints(ms, mode: QuizMode.untimed),
          row['points'],
          reason: '$ms ms c=${row['c']}',
        );
        final outcome = _replaySingleCorrect(policy, QuizMode.untimed, ms);
        expect(outcome.result, AnswerResult.correct, reason: '$ms ms');
        expect(outcome.points, row['points'], reason: '$ms ms');
        _executed['untimed_points'] = _executed['untimed_points']! + 1;
      }
      expect(
        rows.any((r) => r['ms'] == 30000 && r['points'] == 100),
        isTrue,
        reason: '30 sn → 100 vektörü olmalı',
      );
    });
  });

  group('streak', () {
    test('seri bonusu ve rozet seviyesi (k = 1…8)', () {
      final policy = ScoringPolicy(guaranteePercent: 60);
      final rows = _rows('streak');
      expect(rows, hasLength(8));
      for (final row in rows) {
        final k = row['k']! as int;
        expect(policy.streakBonus(k), row['bonus'], reason: 'k=$k bonus');
        expect(StreakRules.badgeLevel(k), row['badge'], reason: 'k=$k rozet');
        _executed['streak'] = _executed['streak']! + 1;
      }
    });
  });

  group('penalty', () {
    test('şık sayısına göre ceza; RoundScorer.replay yanlışta uygular', () {
      final rows = _rows('penalty');
      expect(rows, isNotEmpty);
      for (final row in rows) {
        final choices = row['choices']! as int;
        final policy = ScoringPolicy(guaranteePercent: 60);
        expect(
          policy.penaltyFor(choices),
          row['penalty'],
          reason: '$choices şık',
        );
        final replay = RoundScorer.replay(
          [
            AnswerInput(
              questionId: 'q1',
              choiceCount: choices,
              correctIndex: 0,
              chosenIndex: 1,
              answerMs: 2000,
            ),
          ],
          policy,
          mode: QuizMode.classic,
          penalty: true,
        );
        expect(replay.outcomes.single.result, AnswerResult.wrong);
        expect(replay.outcomes.single.penalty, row['penalty']);
        // Ceza kapalıyken yanlış cevap puan düşürmez.
        final off = RoundScorer.replay(
          [
            AnswerInput(
              questionId: 'q1',
              choiceCount: choices,
              correctIndex: 0,
              chosenIndex: 1,
              answerMs: 2000,
            ),
          ],
          policy,
          mode: QuizMode.classic,
          penalty: false,
        );
        expect(off.outcomes.single.penalty, 0);
        _executed['penalty'] = _executed['penalty']! + 1;
      }
    });
  });

  group('max_total', () {
    test('n = 1…5 vektörleri ve n ≥ 5 için 115n − 45', () {
      final rows = _rows('max_total');
      expect(
        [for (final r in rows.where((r) => (r['n']! as int) <= 5)) r['max']],
        [100, 203, 309, 418, 530],
      );
      for (final r in rows) {
        final n = r['n']! as int;
        if (n >= 5) expect(r['max'], 115 * n - 45, reason: 'n=$n');
        for (final c in [60, 80]) {
          expect(
            ScoringPolicy(guaranteePercent: c).maxTotal(n),
            r['max'],
            reason: 'n=$n c=$c',
          );
        }
        _executed['max_total'] = _executed['max_total']! + 1;
      }
    });
  });

  group('examples (A, B, C: adım adım ve tur özeti)', () {
    test('A, B, C belgedeki toplamlarla aynı (715, 768, 1.105)', () {
      final totals = {
        for (final e in _rows('examples'))
          e['name']: (e['expected']! as Map<String, Object?>)['totalScore'],
      };
      expect(totals, {'A': 715, 'B': 768, 'C': 1105});
    });

    test('RoundScorer.replay özeti beklenen değerlerle birebir', () {
      final examples = _rows('examples');
      expect(examples, isNotEmpty);
      for (final example in examples) {
        final name = example['name']! as String;
        final policy = ScoringPolicy(guaranteePercent: example['c']! as int);
        final mode = _mode(example['mode']);
        final steps = (example['steps']! as List<Object?>)
            .cast<Map<String, Object?>>();
        final expected = example['expected']! as Map<String, Object?>;

        final answers = [
          for (final (i, step) in steps.indexed)
            AnswerInput(
              questionId: 'q$i',
              choiceCount: 4,
              correctIndex: 0,
              chosenIndex: switch (step['result']) {
                'correct' => 0,
                'wrong' => 1,
                _ => null,
              },
              answerMs: step['ms'] as int?,
            ),
        ];
        final replay = RoundScorer.replay(
          answers,
          policy,
          mode: mode,
          penalty: false,
        );

        for (final (i, step) in steps.indexed) {
          final o = replay.outcomes[i];
          expect(o.points, step['points'], reason: '$name adım ${i + 1} puan');
          expect(o.bonus, step['bonus'], reason: '$name adım ${i + 1} bonus');
          expect(
            o.streakAfter,
            step['streak'],
            reason: '$name adım ${i + 1} seri',
          );
        }
        final s = replay.summary;
        expect(s.rawScore, expected['rawScore'], reason: name);
        expect(s.streakBonus, expected['streakBonus'], reason: name);
        expect(s.penaltyPoints, expected['penaltyPoints'], reason: name);
        expect(s.totalScore, expected['totalScore'], reason: name);
        expect(s.barCapacity, expected['barCapacity'], reason: name);
        expect(s.overflow, expected['overflow'], reason: name);
        expect(s.correctCount, expected['correctCount'], reason: name);
        expect(s.wrongCount, expected['wrongCount'], reason: name);
        expect(s.timeoutCount, expected['timeoutCount'], reason: name);
        expect(s.longestStreak, expected['longestStreak'], reason: name);
        expect(s.stars, expected['stars'], reason: name);
        expect(
          s.averageResponseMs,
          expected['averageResponseMs'],
          reason: name,
        );
        expect(s.medianCorrectMs, expected['medianCorrectMs'], reason: name);
        _executed['examples'] = _executed['examples']! + 1;
      }
    });

    test('Örnek A ve Örnek C bar geometrisi', () {
      final a = _rows('examples').firstWhere((e) => e['name'] == 'A');
      final ea = a['expected']! as Map<String, Object?>;
      final barA = ScoreBarGeometry(
        rawScore: ea['rawScore']! as int,
        streakBonus: ea['streakBonus']! as int,
        capacity: 1000,
      );
      expect(barA.fillFraction, closeTo(0.715, 1e-12));
      expect(barA.stars, 2);
      expect(barA.isOverflowing, isFalse);

      final c = _rows('examples').firstWhere((e) => e['name'] == 'C');
      final ec = c['expected']! as Map<String, Object?>;
      final barC = ScoreBarGeometry(
        rawScore: ec['rawScore']! as int,
        streakBonus: ec['streakBonus']! as int,
        capacity: 1000,
      );
      expect(barC.total, 1105);
      expect(barC.isOverflowing, isTrue);
      expect(barC.overflowFraction, closeTo(0.105, 1e-12));
      expect(barC.stars, 3);
    });
  });

  group('bar_layers (puan barı katmanları)', () {
    test('her satır: toplam, yıldız, görünen katmanlar, taşma', () {
      final rows = _rows('bar_layers');
      expect(rows, isNotEmpty);
      for (final row in rows) {
        final raw = row['raw']! as int;
        final bonus = row['bonus']! as int;
        final capacity = row['capacity']! as int;
        final g = ScoreBarGeometry(
          rawScore: raw,
          streakBonus: bonus,
          capacity: capacity,
        );
        final reason = 'ham $raw + bonus $bonus / kapasite $capacity';
        final total = row['total']! as int;
        final visibleRaw = row['visibleRaw']! as int;
        final visibleBonus = row['visibleBonus']! as int;
        expect(g.total, total, reason: reason);
        expect(g.stars, row['stars'], reason: reason);
        expect(g.visibleRaw, visibleRaw, reason: 'visibleRaw: $reason');
        expect(g.visibleBonus, visibleBonus, reason: 'visibleBonus: $reason');
        expect(visibleRaw + visibleBonus, total, reason: reason);
        expect(g.rawFraction, inInclusiveRange(0.0, 1.0), reason: reason);
        expect(g.bonusFraction, inInclusiveRange(0.0, 1.0), reason: reason);
        expect(
          g.rawFraction + g.bonusFraction,
          closeTo(g.fillFraction, 1e-12),
          reason: reason,
        );
        if (total <= capacity) {
          expect(
            g.rawFraction * capacity,
            closeTo(visibleRaw, 1e-9),
            reason: reason,
          );
          expect(
            g.bonusFraction * capacity,
            closeTo(visibleBonus, 1e-9),
            reason: reason,
          );
        } else {
          expect(g.isOverflowing, isTrue, reason: reason);
          expect(g.fillFraction, 1.0, reason: reason);
          expect(
            g.overflowFraction,
            closeTo(total / capacity - 1, 1e-12),
            reason: reason,
          );
        }
        expect(row['overflow'], g.isOverflowing ? total - capacity : 0);
        _executed['bar_layers'] = _executed['bar_layers']! + 1;
      }
    });
  });

  group('stars (%30 / %60 / %80 eşikleri)', () {
    test('her satır', () {
      final rows = _rows('stars');
      expect(rows, isNotEmpty);
      for (final row in rows) {
        final total = row['total']! as int;
        final capacity = row['capacity']! as int;
        final g = ScoreBarGeometry(
          rawScore: total,
          streakBonus: 0,
          capacity: capacity,
        );
        expect(g.stars, row['stars'], reason: '$total / $capacity');
        _executed['stars'] = _executed['stars']! + 1;
      }
    });

    test('eşiğin tam üstü ve bir altı (kayan nokta tuzağı yok)', () {
      int stars(int total) => ScoreBarGeometry(
        rawScore: total,
        streakBonus: 0,
        capacity: 1500,
      ).stars;
      expect(stars(449), 0);
      expect(stars(450), 1);
      expect(stars(1199), 2);
      expect(stars(1200), 3);
    });
  });

  group('IstanbulWeek sınırları (Pazartesi 00:00, UTC+3)', () {
    // 2026-12-20 bir Pazar. Pazartesi 00:00 İstanbul = Pazar 21:00 UTC.
    test('Pazar 20:59:59Z hâlâ eski haftadadır', () {
      final week = IstanbulWeek.of(DateTime.utc(2026, 12, 20, 20, 59, 59));
      expect(week.start, DateTime.utc(2026, 12, 13, 21));
      expect(week.end, DateTime.utc(2026, 12, 20, 21));
      expect(week.contains(DateTime.utc(2026, 12, 20, 20, 59, 59)), isTrue);
    });

    test('Pazar 21:00:00Z yeni haftanın ilk anıdır', () {
      final week = IstanbulWeek.of(DateTime.utc(2026, 12, 20, 21));
      expect(week.start, DateTime.utc(2026, 12, 20, 21));
      expect(week.end, DateTime.utc(2026, 12, 27, 21));
      expect(week.contains(DateTime.utc(2026, 12, 20, 21)), isTrue);
    });

    test('iki ardışık an farklı haftalardır, ama haftalar bitişiktir', () {
      final before = IstanbulWeek.of(DateTime.utc(2026, 12, 20, 20, 59, 59));
      final after = IstanbulWeek.of(DateTime.utc(2026, 12, 20, 21));
      expect(before, isNot(after));
      expect(before.end, after.start);
      expect(before.contains(DateTime.utc(2026, 12, 20, 21)), isFalse);
      expect(
        after.contains(DateTime.utc(2026, 12, 20, 20, 59, 59, 999)),
        isFalse,
      );
    });

    test('yerel (UTC olmayan) DateTime aynı anı aynı haftaya koyar', () {
      final utc = DateTime.utc(2026, 12, 20, 21);
      final local = utc.toLocal();
      expect(IstanbulWeek.of(local), IstanbulWeek.of(utc));
    });
  });

  // Dosyadaki bütün testlerin SONUNDA koşar (bir dosyada testler sıralıdır).
  test('sayı denetimi: dosyadaki her vektör için en az bir vaka koşuldu', () {
    for (final section in _knownListSections) {
      final inFile = _rows(section).length;
      expect(inFile, greaterThan(0), reason: '$section boş');
      expect(
        _executed[section],
        greaterThanOrEqualTo(inFile),
        reason:
            '$section: dosyada $inFile vektör var, '
            '${_executed[section]} vaka koşuldu',
      );
    }
    final total = _knownListSections
        .map((s) => _rows(s).length)
        .fold<int>(0, (a, b) => a + b);
    final executed = _executed.values.fold<int>(0, (a, b) => a + b);
    expect(executed, greaterThanOrEqualTo(total));
  });
}
