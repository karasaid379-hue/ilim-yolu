import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

const _groups = ['g1', 'g2', 'g3', 'g4', 'g5'];
const _topicsPerGroup = 3;
const _seeds = 1000;

/// Her grupta [_topicsPerGroup] alt konu, her konuda her zorluktan
/// [perCell] kukla aday.
List<QuestionCandidate> _bank({
  int perCell = 4,
  List<String> groups = _groups,
}) => [
  for (final group in groups)
    for (var t = 0; t < _topicsPerGroup; t++)
      for (final difficulty in Difficulty.concrete)
        for (var i = 0; i < perCell; i++)
          QuestionCandidate(
            id: '$group.$t.${difficulty.name}.$i',
            topicId: '$group.$t',
            groupId: group,
            difficulty: difficulty,
          ),
];

/// Grup kimliği alt konu kimliğinin ilk parçasıdır (`g1.0` → `g1`).
QuestionCandidate _candidate(
  String id,
  String topicId, [
  Difficulty difficulty = Difficulty.easy,
]) => QuestionCandidate(
  id: id,
  topicId: topicId,
  groupId: topicId.split('.').first,
  difficulty: difficulty,
);

/// [recent] en yeni tek turdur; [recentRounds] ondan sonra gelir (0. en yeni).
QuestionCriteria _criteria({
  required int count,
  Difficulty difficulty = Difficulty.mixed,
  Iterable<String> topicIds = const [],
  Iterable<String> recent = const [],
  List<Set<String>> recentRounds = const [],
}) => QuestionCriteria.forRound(
  level: AgeLevel.genc,
  count: count,
  difficulty: difficulty,
  topics: topicIds.isEmpty ? TopicSelection.mixed : SelectedTopics(topicIds),
  recentRounds: [if (recent.isNotEmpty) recent.toSet(), ...recentRounds],
);

List<QuestionCandidate> _sample(
  List<QuestionCandidate> bank,
  QuestionCriteria criteria,
  int seed,
) {
  final byId = {for (final c in bank) c.id: c};
  final ids = QuestionSampler(random: Random(seed)).sample(bank, criteria);
  return [for (final id in ids) byId[id]!];
}

Map<K, int> _counts<K>(
  Iterable<QuestionCandidate> picked,
  K Function(QuestionCandidate) key,
) {
  final result = <K, int>{};
  for (final candidate in picked) {
    result.update(key(candidate), (n) => n + 1, ifAbsent: () => 1);
  }
  return result;
}

int _spread(Iterable<int> counts) => counts.reduce(max) - counts.reduce(min);

/// Kolay, orta, zor sayıları.
List<int> _byDifficulty(Iterable<QuestionCandidate> picked) => [
  for (final d in Difficulty.concrete)
    picked.where((c) => c.difficulty == d).length,
];

/// Karışık zorlukta `n` sorunun kotası: her zorluğa `⌊n/3⌋`, kalan kolaydan
/// başlayarak (karar 14).
List<int> _quota(int n) => [
  for (final (index, _) in Difficulty.concrete.indexed)
    n ~/ 3 + (index < n % 3 ? 1 : 0),
];

/// Tavan: birim başına `max(1, ⌊0,4n⌋)` (karar 6).
int _cap(int n) => max(1, n * 4 ~/ 10);

void _expectSortedByDifficulty(List<QuestionCandidate> picked, String reason) {
  final order = picked.map((c) => c.difficulty.index).toList();
  expect(order, [...order]..sort(), reason: reason);
}

void _expectWellFormed(
  List<QuestionCandidate> picked,
  int length,
  String reason,
) {
  expect(picked, hasLength(length), reason: reason);
  expect(picked.map((c) => c.id).toSet(), hasLength(length), reason: reason);
  _expectSortedByDifficulty(picked, reason);
}

/// [difficulties] zorluk sayılarını koruyan bütün dağılımlar arasında, kare
/// toplamı en küçük (en dengeli) grup toplamları. Kaba kuvvet.
List<int> _bestGroupTotals(List<List<int>> supply, List<int> difficulties) {
  List<int>? best;
  var bestScore = -1;
  void search(int d, List<int> totals) {
    if (d == difficulties.length) {
      final score = totals.fold(0, (sum, n) => sum + n * n);
      if (best == null || score < bestScore) {
        best = totals;
        bestScore = score;
      }
      return;
    }
    for (var a = 0; a <= supply[0][d]; a++) {
      for (var b = 0; b <= supply[1][d]; b++) {
        final c = difficulties[d] - a - b;
        if (c < 0 || c > supply[2][d]) continue;
        search(d + 1, [totals[0] + a, totals[1] + b, totals[2] + c]);
      }
    }
  }

  search(0, [0, 0, 0]);
  return best!;
}

/// Dört alt konunun (ilk ikisi bir grup, son ikisi diğeri) sayıları için
/// (tavan aşımı, grup kare toplamı, alt konu kare toplamı). Öncelik sırası bu
/// sıradır: tavan > grup dengesi > alt konu dengesi (karar 6).
///
/// [capped] alt konu tavanının uygulandığı (3 ve üstü uygun alt konu) durumdur.
(int, int, int) _score(
  List<int> topics, {
  required int cap,
  required bool capped,
}) {
  final a = topics[0] + topics[1];
  final b = topics[2] + topics[3];
  final excess = capped ? topics.fold(0, (sum, n) => sum + max(0, n - cap)) : 0;
  return (excess, a * a + b * b, topics.fold(0, (sum, n) => sum + n * n));
}

bool _lessScore((int, int, int) x, (int, int, int) y) {
  if (x.$1 != y.$1) return x.$1 < y.$1;
  if (x.$2 != y.$2) return x.$2 < y.$2;
  return x.$3 < y.$3;
}

/// [difficulties] zorluk sayılarını koruyan bütün dağılımların en küçük
/// [_score] değeri. Kaba kuvvet.
(int, int, int) _bestTopicScore(
  List<List<int>> supply,
  List<int> difficulties, {
  required int cap,
  required bool capped,
}) {
  (int, int, int)? best;
  void search(int d, List<int> topics) {
    if (d == difficulties.length) {
      final score = _score(topics, cap: cap, capped: capped);
      final current = best;
      if (current == null || _lessScore(score, current)) best = score;
      return;
    }
    for (var a = 0; a <= supply[0][d]; a++) {
      for (var b = 0; b <= supply[1][d]; b++) {
        for (var c = 0; c <= supply[2][d]; c++) {
          final e = difficulties[d] - a - b - c;
          if (e < 0 || e > supply[3][d]) continue;
          search(d + 1, [
            topics[0] + a,
            topics[1] + b,
            topics[2] + c,
            topics[3] + e,
          ]);
        }
      }
    }
  }

  search(0, [0, 0, 0, 0]);
  return best!;
}

/// Üç grup × üç alt konuya yayılmış, zorluk başına verilen sayıda aday.
/// Zorluğu olmayan ya da az olan banka kurmak için.
const _spreadTopics = [
  'g1.0',
  'g2.0',
  'g3.0',
  'g1.1',
  'g2.1',
  'g3.1',
  'g1.2',
  'g2.2',
  'g3.2',
];

List<QuestionCandidate> _supply({int easy = 0, int medium = 0, int hard = 0}) {
  final supply = {
    Difficulty.easy: easy,
    Difficulty.medium: medium,
    Difficulty.hard: hard,
  };
  return [
    for (final MapEntry(key: difficulty, value: amount) in supply.entries)
      for (var i = 0; i < amount; i++)
        _candidate(
          '${difficulty.name}.$i',
          _spreadTopics[i % _spreadTopics.length],
          difficulty,
        ),
  ];
}

/// [from] dahil, [to] hariç tam sayılar.
List<int> _range(int from, int to) => [for (var i = from; i < to; i++) i];

/// `prefix` + numara biçiminde kimlikler kümesi.
Set<String> _ids(String prefix, Iterable<int> range) => {
  for (final i in range) '$prefix$i',
};

/// Sorulacağı sıraya göre basamaklar: ilk basamak hiç sorulmamışlar, sonra en
/// eski tur, en son basamak en yeni tur. Seçimin ilk [n] soruyu bu sırayla
/// tükettiğini doğrular (karar S3).
void _expectReleaseOrder(
  Iterable<QuestionCandidate> picked,
  List<Set<String>> release,
  int n,
  String reason,
) {
  final ids = picked.map((c) => c.id).toSet();
  var remaining = n;
  for (final (index, tier) in release.indexed) {
    final want = min(remaining, tier.length);
    expect(
      ids.intersection(tier),
      hasLength(want),
      reason: '$reason, basamak $index',
    );
    remaining -= want;
  }
}

/// Rastgele bir banka ve ölçüt; çarpık alt konular, eksik zorluklar, yinelenen
/// adaylar ve her sorunun son turlarda olabildiği geçmiş içerir.
({List<QuestionCandidate> bank, QuestionCriteria criteria}) _randomScenario(
  int seed,
) {
  final random = Random(seed * 7919 + 13);
  final bank = <QuestionCandidate>[];
  final topics = <String>[];
  final groups = 1 + random.nextInt(5);
  for (var g = 0; g < groups; g++) {
    final topicCount = 1 + random.nextInt(3);
    for (var t = 0; t < topicCount; t++) {
      final topic = 'g$g.$t';
      topics.add(topic);
      for (final difficulty in Difficulty.concrete) {
        final supply = random.nextInt(4) == 0 ? 0 : random.nextInt(6);
        for (var i = 0; i < supply; i++) {
          bank.add(
            _candidate('$topic.${difficulty.name}.$i', topic, difficulty),
          );
        }
      }
    }
  }
  if (random.nextInt(3) == 0) {
    // Tek alt konuda yığılma.
    final topic = topics[random.nextInt(topics.length)];
    for (var i = 0; i < 20; i++) {
      bank.add(
        _candidate(
          '$topic.x.$i',
          topic,
          Difficulty.concrete[random.nextInt(3)],
        ),
      );
    }
  }
  if (bank.isNotEmpty && random.nextInt(5) == 0) {
    bank.addAll(bank.take(3));
  }

  final difficulty =
      Difficulty.values[random.nextInt(Difficulty.values.length)];
  var selected = <String>{};
  if (random.nextInt(10) < 3) {
    selected = {
      for (final topic in topics)
        if (random.nextBool()) topic,
      if (random.nextInt(10) == 0) 'yok.konu',
    };
  }
  final rounds = random.nextInt(6);
  final allIds = {for (final c in bank) c.id}.toList();
  final everythingRecent = random.nextInt(6) == 0;
  final recentRounds = [
    for (var r = 0; r < rounds; r++)
      {
        for (final id in allIds)
          if (everythingRecent && r == 0 || random.nextInt(100) < 35) id,
      },
  ];
  return (
    bank: bank,
    criteria: _criteria(
      count: random.nextInt(51),
      difficulty: difficulty,
      topicIds: selected,
      recentRounds: recentRounds,
    ),
  );
}

void main() {
  final bank = _bank();

  group('S0: sayı her zaman min(n, havuz)', () {
    const counts = [1, 2, 3, 4, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50];

    void check(
      String name,
      List<QuestionCandidate> candidates, {
      List<Set<String>> Function(Random random)? recentFor,
    }) {
      test('$_seeds tohum: $name', () {
        for (var seed = 0; seed < _seeds; seed++) {
          final n = counts[seed % counts.length];
          final difficulty = Difficulty
              .values[(seed ~/ counts.length) % Difficulty.values.length];
          final pool = difficulty == Difficulty.mixed
              ? candidates.length
              : candidates.where((c) => c.difficulty == difficulty).length;
          final picked = _sample(
            candidates,
            _criteria(
              count: n,
              difficulty: difficulty,
              recentRounds: recentFor?.call(Random(seed)) ?? const [],
            ),
            seed,
          );
          _expectWellFormed(
            picked,
            min(n, pool),
            'tohum $seed, n=$n, $difficulty, havuz=$pool',
          );
          if (difficulty != Difficulty.mixed) {
            expect(picked.map((c) => c.difficulty), everyElement(difficulty));
          }
        }
      });
    }

    // Tek alt konuda 20 soru, diğer sekiz alt konunun her birinde 1 soru.
    final skewed = [
      for (var i = 0; i < 20; i++)
        _candidate('big.$i', 'g1.0', Difficulty.concrete[i % 3]),
      for (var g = 2; g <= 5; g++)
        for (var t = 0; t < 2; t++)
          _candidate('small.$g.$t', 'g$g.$t', Difficulty.concrete[(g + t) % 3]),
    ];
    check('çarpık banka: tek alt konuda 20, diğerlerinde 1', skewed);

    // Orta zorlukta hiç soru yok.
    final missing = [
      for (final group in ['g1', 'g2', 'g3'])
        for (var t = 0; t < 2; t++)
          for (final difficulty in [Difficulty.easy, Difficulty.hard])
            for (var i = 0; i < 4; i++)
              _candidate(
                '$group.$t.${difficulty.name}.$i',
                '$group.$t',
                difficulty,
              ),
    ];
    check('eksik zorluk: orta yok', missing);

    // Bütün sorular son 5 turun en az birinde sorulmuş.
    List<Set<String>> allRecent(Random random) {
      final rounds = List.generate(5, (_) => <String>{});
      for (final candidate in bank) {
        rounds[random.nextInt(5)].add(candidate.id);
        if (random.nextBool()) rounds[random.nextInt(5)].add(candidate.id);
      }
      return rounds;
    }

    check('bütün sorular son turlarda', bank, recentFor: allRecent);
    check(
      'çarpık banka ve hepsi son turlarda',
      skewed,
      recentFor: (random) {
        final rounds = List.generate(5, (_) => <String>{});
        for (final candidate in skewed) {
          rounds[random.nextInt(5)].add(candidate.id);
        }
        return rounds;
      },
    );

    test('1500 tohum: rastgele bankalar, ölçütler ve geçmişler', () {
      for (var seed = 0; seed < 1500; seed++) {
        final (:bank, :criteria) = _randomScenario(seed);
        final byId = {for (final c in bank) c.id: c};
        final pool = [
          for (final c in byId.values)
            if ((criteria.topicIds.isEmpty ||
                    criteria.topicIds.contains(c.topicId)) &&
                (criteria.difficulty == Difficulty.mixed ||
                    criteria.difficulty == c.difficulty))
              c,
        ];
        final picked = _sample(bank, criteria, seed);
        final reason =
            'tohum $seed, n=${criteria.count}, '
            '${criteria.difficulty}, havuz=${pool.length}';
        _expectWellFormed(picked, min(criteria.count, pool.length), reason);
        expect(
          picked.map((c) => c.id).toSet().difference({
            for (final c in pool) c.id,
          }),
          isEmpty,
          reason: 'havuz dışı soru: $reason',
        );
        if (criteria.difficulty == Difficulty.mixed) {
          // Zorluk kotası her şeyden önce gelir: her zorluk, kotası ve
          // havuzundaki sayının küçüğü kadar soru alır.
          final quota = _quota(min(criteria.count, pool.length));
          final supply = _byDifficulty(pool);
          final got = _byDifficulty(picked);
          for (var d = 0; d < 3; d++) {
            expect(
              got[d],
              greaterThanOrEqualTo(min(quota[d], supply[d])),
              reason: '$reason, zorluk $d, kota $quota, havuz $supply',
            );
          }
        }
      }
    });
  });

  group('S1: zorluk kotası', () {
    // Karar 14: küçük turlarda beklenen dağılım (kolay, orta, zor).
    const small = {
      1: [1, 0, 0],
      2: [1, 1, 0],
      3: [1, 1, 1],
      4: [2, 1, 1],
      5: [2, 2, 1],
    };
    for (final MapEntry(key: n, value: expected) in small.entries) {
      test('n=$n → $expected (kolaydan başlayarak)', () {
        for (var seed = 0; seed < 200; seed++) {
          final picked = _sample(bank, _criteria(count: n), seed);
          _expectWellFormed(picked, n, 'tohum $seed');
          expect(_byDifficulty(picked), expected, reason: 'tohum $seed');
        }
      });
    }

    test('n ≥ 6: her zorluk en az ⌊n/3⌋, kalan kolaydan başlayarak', () {
      for (var n = 6; n <= 50; n++) {
        for (var seed = 0; seed < 20; seed++) {
          final picked = _sample(bank, _criteria(count: n), seed);
          final got = _byDifficulty(picked);
          expect(got, everyElement(greaterThanOrEqualTo(n ~/ 3)));
          expect(got, _quota(n), reason: 'n=$n, tohum $seed');
          _expectWellFormed(picked, n, 'n=$n, tohum $seed');
        }
      }
    });

    group('eksik ya da yetersiz zorlukta yedek (kolay/zor en yakına, orta '
        'önce kolaya sonra zora)', () {
      // (n, kolay, orta, zor havuzu) → beklenen kolay/orta/zor.
      const cases = <(int, (int, int, int), List<int>)>[
        // n=1: kolay yoksa en yakın zorluk.
        (1, (0, 20, 20), [0, 1, 0]),
        (1, (0, 0, 20), [0, 0, 1]),
        (1, (20, 0, 0), [1, 0, 0]),
        // n=2: orta eksik → önce kolay.
        (2, (20, 0, 20), [2, 0, 0]),
        (2, (1, 0, 20), [1, 0, 1]),
        // n=2: kolay eksik → en yakın olan orta.
        (2, (0, 20, 20), [0, 2, 0]),
        (2, (0, 0, 20), [0, 0, 2]),
        (2, (20, 20, 0), [1, 1, 0]),
        // n=3: zor eksik → orta; orta eksik → kolay; kolay eksik → orta.
        (3, (20, 20, 0), [1, 2, 0]),
        (3, (20, 0, 20), [2, 0, 1]),
        (3, (1, 0, 20), [1, 0, 2]),
        (3, (0, 20, 20), [0, 2, 1]),
        (3, (0, 0, 20), [0, 0, 3]),
        // n=6: yetersiz (eksik değil) zorluk da aynı kuralla tamamlanır.
        (6, (20, 20, 1), [2, 3, 1]),
        (6, (1, 20, 20), [1, 3, 2]),
        (6, (20, 1, 20), [3, 1, 2]),
      ];
      for (final (n, (easy, medium, hard), expected) in cases) {
        test(
          'n=$n, havuz kolay/orta/zor = $easy/$medium/$hard → $expected',
          () {
            final candidates = _supply(easy: easy, medium: medium, hard: hard);
            for (var seed = 0; seed < 100; seed++) {
              final picked = _sample(candidates, _criteria(count: n), seed);
              // Sayı yine n: yedek soru sayısını düşürmez.
              _expectWellFormed(picked, n, 'tohum $seed');
              expect(_byDifficulty(picked), expected, reason: 'tohum $seed');
            }
          },
        );
      }

      test('havuz n’den küçükse olan kadarı, hiçbir zorluk atlanmaz', () {
        final candidates = _supply(easy: 1, hard: 1);
        for (var seed = 0; seed < 50; seed++) {
          final picked = _sample(candidates, _criteria(count: 3), seed);
          _expectWellFormed(picked, 2, 'tohum $seed');
          expect(_byDifficulty(picked), [1, 0, 1]);
        }
      });
    });

    test('kota toplam havuza göre: soruları son turlarda olan zorluk da '
        'kotasını alır', () {
      // Zorun 4 sorusunun hepsi en son turda sorulmuş; kolay ve ortada hiç
      // sorulmamış çok soru var. Kota tazeliğe bakarsa zor 0 olurdu.
      final candidates = [
        for (var i = 0; i < 20; i++) _candidate('e$i', 'g1.0'),
        for (var i = 0; i < 20; i++)
          _candidate('m$i', 'g1.0', Difficulty.medium),
        for (var i = 0; i < 4; i++) _candidate('h$i', 'g1.0', Difficulty.hard),
      ];
      final recent = [_ids('h', _range(0, 4))];
      for (var seed = 0; seed < 100; seed++) {
        final nine = _sample(
          candidates,
          _criteria(count: 9, recentRounds: recent),
          seed,
        );
        expect(_byDifficulty(nine), [3, 3, 3], reason: 'tohum $seed');
        // Kota 5 ama zorun yalnız 4 sorusu var: hepsi alınır, açık orta'ya.
        final fifteen = _sample(
          candidates,
          _criteria(count: 15, recentRounds: recent),
          seed,
        );
        expect(_byDifficulty(fifteen), [5, 6, 4], reason: 'tohum $seed');
      }
    });

    test('tek zorluk istenince kota yok, hepsi o zorluktan', () {
      for (final difficulty in Difficulty.concrete) {
        for (var n = 1; n <= 12; n++) {
          final picked = _sample(
            bank,
            _criteria(count: n, difficulty: difficulty),
            n,
          );
          _expectWellFormed(picked, n, '$difficulty n=$n');
          expect(picked.map((c) => c.difficulty), everyElement(difficulty));
        }
      }
    });
  });

  group('S2: grup ve alt konu tavanı', () {
    test('300 tohum: 5 grup, 15 alt konu: hiçbiri ⌊0,4n⌋ (en az 1) '
        'sayısını aşmaz', () {
      for (var seed = 0; seed < 300; seed++) {
        final n = 1 + seed % 50;
        final difficulty = Difficulty.values[(seed ~/ 50) % 4];
        final picked = _sample(
          bank,
          _criteria(count: n, difficulty: difficulty),
          seed,
        );
        final reason = 'tohum $seed, n=$n, $difficulty';
        _expectWellFormed(picked, n, reason);
        expect(
          _counts(picked, (c) => c.groupId).values,
          everyElement(lessThanOrEqualTo(_cap(n))),
          reason: 'grup, $reason',
        );
        expect(
          _counts(picked, (c) => c.topicId).values,
          everyElement(lessThanOrEqualTo(_cap(n))),
          reason: 'alt konu, $reason',
        );
      }
    });

    test('küçük n: n=1, 2, 3 her birim en çok 1 soru (farklı grup ve alt '
        'konu)', () {
      for (final n in [1, 2, 3]) {
        for (var seed = 0; seed < 200; seed++) {
          final picked = _sample(bank, _criteria(count: n), seed);
          expect(_counts(picked, (c) => c.groupId).values, everyElement(1));
          expect(_counts(picked, (c) => c.topicId).values, everyElement(1));
        }
      }
    });

    test('3 uygun grup: tavan elverdikçe 40%, elvermediğinde (n=4, 7) en '
        'dengeli dağılım', () {
      // 3 grup × 3 alt konu. n=4 ve n=7'de 3 × tavan < n; o zaman tavan
      // sayıyı düşürmez, dağılım olabildiğince eşit olur.
      final three = _bank(groups: ['g1', 'g2', 'g3']);
      const expected = {
        4: [1, 1, 2],
        7: [2, 2, 3],
        8: [2, 3, 3],
        10: [3, 3, 4],
        13: [4, 4, 5],
        20: [6, 7, 7],
      };
      for (final MapEntry(key: n, value: sorted) in expected.entries) {
        for (var seed = 0; seed < 100; seed++) {
          final picked = _sample(three, _criteria(count: n), seed);
          _expectWellFormed(picked, n, 'n=$n, tohum $seed');
          final groups = _counts(picked, (c) => c.groupId);
          expect(groups, hasLength(3));
          expect(
            groups.values.toList()..sort(),
            sorted,
            reason: 'n=$n, tohum $seed',
          );
        }
      }
    });

    test('2 uygun grup: tavan yok, fark en çok 1', () {
      final two = _bank(groups: ['g1', 'g2']);
      for (var seed = 0; seed < 300; seed++) {
        final n = 10 + seed % 41;
        final picked = _sample(two, _criteria(count: n), seed);
        final groups = _counts(picked, (c) => c.groupId);
        expect(groups, hasLength(2));
        expect(_spread(groups.values), n.isEven ? 0 : 1, reason: 'n=$n, $seed');
      }
    });

    test('2 uygun grup, biri azsa arz izin verdiği kadar eşit: 3 + 7', () {
      // g1 yalnızca 3 soru; kalan 7 g2'den gelir (sayı düşmez).
      final candidates = [
        for (var i = 0; i < 3; i++) _candidate('a$i', 'g1.0'),
        for (var i = 0; i < 20; i++) _candidate('b$i', 'g2.0'),
      ];
      for (var seed = 0; seed < 100; seed++) {
        final picked = _sample(
          candidates,
          _criteria(count: 10, difficulty: Difficulty.easy),
          seed,
        );
        expect(_counts(picked, (c) => c.groupId), {'g1': 3, 'g2': 7});
      }
    });

    test('1 uygun grup: bütün sorular o gruptan', () {
      final one = _bank(groups: ['g1']);
      for (var seed = 0; seed < 100; seed++) {
        final picked = _sample(one, _criteria(count: 20), seed);
        _expectWellFormed(picked, 20, 'tohum $seed');
        expect(picked.map((c) => c.groupId), everyElement('g1'));
      }
    });

    test('3 birim ama biri çok az: tavan sayıyı düşürmez (S0)', () {
      // g3'te yalnız 1 soru var. g1 + g2 en çok 4 + 4 verse 9 olurdu; 10 soru
      // için biri 5'e çıkar. Tavan yumuşaktır.
      final candidates = [
        for (var i = 0; i < 20; i++) _candidate('a$i', 'g1.0'),
        for (var i = 0; i < 20; i++) _candidate('b$i', 'g2.0'),
        _candidate('c0', 'g3.0'),
      ];
      for (var seed = 0; seed < 200; seed++) {
        final picked = _sample(
          candidates,
          _criteria(count: 10, difficulty: Difficulty.easy),
          seed,
        );
        _expectWellFormed(picked, 10, 'tohum $seed');
        final groups = _counts(picked, (c) => c.groupId);
        expect(groups['g3'], 1);
        expect(groups.values.toList()..sort(), [1, 4, 5]);
      }
    });

    test('zorluk kotası tavandan önce gelir: orta ve zor yalnız A '
        'alt konusunda', () {
      // Üç grup, her biri tek alt konu; tavan n=10 için 4. Orta ve zor
      // sorular yalnız A'da: kota (3 + 3) gereği A en az 6 soru verir. Kolay 4
      // soru tavanı daha da aşmamak için B ve C'den gelir.
      final candidates = [
        for (var i = 0; i < 10; i++) _candidate('a.e$i', 'A.0'),
        for (var i = 0; i < 10; i++) _candidate('b.e$i', 'B.0'),
        for (var i = 0; i < 10; i++) _candidate('c.e$i', 'C.0'),
        for (var i = 0; i < 10; i++)
          _candidate('a.m$i', 'A.0', Difficulty.medium),
        for (var i = 0; i < 10; i++)
          _candidate('a.h$i', 'A.0', Difficulty.hard),
      ];
      for (var seed = 0; seed < 200; seed++) {
        final picked = _sample(candidates, _criteria(count: 10), seed);
        _expectWellFormed(picked, 10, 'tohum $seed');
        expect(_byDifficulty(picked), [4, 3, 3], reason: 'tohum $seed');
        expect(_counts(picked, (c) => c.groupId), {
          'A': 6,
          'B': 2,
          'C': 2,
        }, reason: 'tohum $seed');
      }
    });

    test('tavan tazelikten önce gelir: grup düzeyi', () {
      // g1'in 6 alt konusunda 30 yeni soru var, g2 ve g3'ün soruları son
      // turda sorulmuş. Tazelik g1'den 10 soru isterdi; grup tavanı 4'tür.
      final candidates = [
        for (var t = 0; t < 6; t++)
          for (var i = 0; i < 5; i++) _candidate('a$t.$i', 'g1.$t'),
        for (var i = 0; i < 10; i++) _candidate('b$i', 'g2.0'),
        for (var i = 0; i < 10; i++) _candidate('c$i', 'g3.0'),
      ];
      final recent = [
        {
          for (var i = 0; i < 10; i++) ...['b$i', 'c$i'],
        },
      ];
      for (var seed = 0; seed < 200; seed++) {
        final picked = _sample(
          candidates,
          _criteria(
            count: 10,
            difficulty: Difficulty.easy,
            recentRounds: recent,
          ),
          seed,
        );
        _expectWellFormed(picked, 10, 'tohum $seed');
        // g1'den en fazla (tavan kadar) yeni soru, kalanı eşit bölüşülür.
        expect(_counts(picked, (c) => c.groupId), {
          'g1': 4,
          'g2': 3,
          'g3': 3,
        }, reason: 'tohum $seed');
      }
    });

    test('tavan tazelikten önce gelir: alt konu düzeyi', () {
      // Yeni soruların hepsi g1.a'da (10 tane); öteki 5 alt konuda yalnız
      // son turda sorulmuş sorular var. Alt konu tavanı 4: g1.a tam 4 soru
      // verir (tazelik tavana kadar kazanır), kalan 6 soru grup dengesiyle
      // g1'den 1, g2'den 5 gelir.
      final candidates = [
        for (var i = 0; i < 10; i++) _candidate('fresh$i', 'g1.a'),
        for (final topic in ['g1.b', 'g1.c', 'g2.d', 'g2.e', 'g2.f'])
          for (var i = 0; i < 6; i++) _candidate('$topic#$i', topic),
      ];
      final recent = [
        {
          for (final c in candidates)
            if (!c.id.startsWith('fresh')) c.id,
        },
      ];
      for (var seed = 0; seed < 200; seed++) {
        final picked = _sample(
          candidates,
          _criteria(
            count: 10,
            difficulty: Difficulty.easy,
            recentRounds: recent,
          ),
          seed,
        );
        _expectWellFormed(picked, 10, 'tohum $seed');
        final topics = _counts(picked, (c) => c.topicId);
        expect(topics['g1.a'], 4, reason: 'tohum $seed');
        final groups = _counts(picked, (c) => c.groupId);
        expect(groups, {'g1': 5, 'g2': 5}, reason: 'tohum $seed');
        expect(
          _spread([
            for (final t in ['g2.d', 'g2.e', 'g2.f']) topics[t] ?? 0,
          ]),
          lessThanOrEqualTo(1),
          reason: 'tohum $seed',
        );
      }
    });
  });

  group('S3: son 5 tur', () {
    // 20 soruluk tek alt konu, yalnız kolay: tavan ve kota karışmaz.
    final ladder = [for (var i = 0; i < 20; i++) _candidate('q$i', 'g1.0')];
    final fresh = _ids('q', _range(0, 4));
    final fiveAgo = _ids('q', _range(4, 7)); // recentRounds[4]
    final fourAgo = _ids('q', _range(7, 11)); // recentRounds[3]
    final threeAgo = _ids('q', _range(11, 14)); // recentRounds[2]
    final twoAgo = _ids('q', _range(14, 17)); // recentRounds[1]
    final last = _ids('q', _range(17, 20)); // recentRounds[0]

    test('önce hiç sorulmamışlar, sonra en eski turunkiler, en yeni tur '
        'en sona', () {
      final recentRounds = [last, twoAgo, threeAgo, fourAgo, fiveAgo];
      final release = [fresh, fiveAgo, fourAgo, threeAgo, twoAgo, last];
      for (var n = 1; n <= 20; n++) {
        for (var seed = 0; seed < 50; seed++) {
          final picked = _sample(
            ladder,
            _criteria(
              count: n,
              difficulty: Difficulty.easy,
              recentRounds: recentRounds,
            ),
            seed,
          );
          _expectWellFormed(picked, n, 'n=$n, tohum $seed');
          _expectReleaseOrder(picked, release, n, 'n=$n, tohum $seed');
        }
      }
    });

    test('5’ten az tur: önce hiç sorulmamışlar, sonra eski tur, sonra yeni '
        'tur', () {
      final recentRounds = [
        _ids('q', _range(12, 20)), // 0: en yeni
        _ids('q', _range(6, 12)), // 1
      ];
      final release = [
        _ids('q', _range(0, 6)),
        _ids('q', _range(6, 12)),
        _ids('q', _range(12, 20)),
      ];
      for (var n = 1; n <= 20; n++) {
        for (var seed = 0; seed < 30; seed++) {
          final picked = _sample(
            ladder,
            _criteria(
              count: n,
              difficulty: Difficulty.easy,
              recentRounds: recentRounds,
            ),
            seed,
          );
          _expectReleaseOrder(picked, release, n, 'n=$n, tohum $seed');
        }
      }
    });

    test('Karışık zorlukta her zorluk kendi içinde aynı sırayla serbest '
        'kalır', () {
      // Her zorlukta 6 soru: 2 hiç sorulmamış, 2'si 5 tur önce, 2'si 4 tur önce.
      final candidates = [
        for (final d in Difficulty.concrete)
          for (var i = 0; i < 6; i++) _candidate('${d.name}.$i', 'g1.0', d),
      ];
      Set<String> of(Iterable<int> range) => {
        for (final d in Difficulty.concrete)
          for (final i in range) '${d.name}.$i',
      };
      final recentRounds = [
        <String>{},
        <String>{},
        <String>{},
        of(_range(4, 6)),
        of(_range(2, 4)),
      ];
      for (final n in [3, 6, 9, 12, 15, 18]) {
        for (var seed = 0; seed < 50; seed++) {
          final picked = _sample(
            candidates,
            _criteria(count: n, recentRounds: recentRounds),
            seed,
          );
          expect(_byDifficulty(picked), [n ~/ 3, n ~/ 3, n ~/ 3]);
          for (final d in Difficulty.concrete) {
            final ofDifficulty = picked.where((c) => c.difficulty == d);
            _expectReleaseOrder(
              ofDifficulty,
              [
                {
                  for (final i in [0, 1]) '${d.name}.$i',
                },
                {
                  for (final i in [2, 3]) '${d.name}.$i',
                },
                {
                  for (final i in [4, 5]) '${d.name}.$i',
                },
              ],
              n ~/ 3,
              'n=$n, $d, tohum $seed',
            );
          }
        }
      }
    });

    test('bir soru birden çok turdaysa yaşı onu içeren en yeni turdur', () {
      // a: 0. ve 3. turda (yaşı 0), b: 3. turda, e: 4. turda, f: 1. turda.
      final candidates = [
        for (final id in ['a', 'b', 'c', 'd', 'e', 'f']) _candidate(id, 'g1.0'),
      ];
      final recentRounds = [
        {'a'},
        {'f'},
        <String>{},
        {'a', 'b'},
        {'e'},
      ];
      // Serbest bırakma sırası: c,d | e | b | f | a.
      const expected = {
        3: {'c', 'd', 'e'},
        4: {'c', 'd', 'e', 'b'},
        5: {'c', 'd', 'e', 'b', 'f'},
        6: {'a', 'b', 'c', 'd', 'e', 'f'},
      };
      for (final MapEntry(key: n, value: ids) in expected.entries) {
        for (var seed = 0; seed < 100; seed++) {
          final picked = _sample(
            candidates,
            _criteria(
              count: n,
              difficulty: Difficulty.easy,
              recentRounds: recentRounds,
            ),
            seed,
          );
          expect(
            picked.map((c) => c.id).toSet(),
            ids,
            reason: 'n=$n, tohum $seed',
          );
        }
      }
    });

    test('$_seeds tohum: son turlarda sorulmamışlar önce', () {
      for (var seed = 0; seed < _seeds; seed++) {
        final recent = _sample(
          bank,
          _criteria(count: 30),
          seed,
        ).map((c) => c.id).toSet();
        final picked = _sample(
          bank,
          _criteria(count: 20, recent: recent),
          seed + 1,
        );
        expect(picked, hasLength(20));
        expect(picked.where((c) => recent.contains(c.id)), isEmpty);
      }
    });

    test('birkaç turda toplam 60 soru sorulmuşsa 20 yeni soru yine yeni '
        'sorulardan gelir', () {
      for (var seed = 0; seed < 300; seed++) {
        final rounds = [
          for (var r = 0; r < 3; r++)
            _sample(
              bank,
              _criteria(count: 20),
              seed * 3 + r,
            ).map((c) => c.id).toSet(),
        ];
        final asked = rounds.expand((r) => r).toSet();
        final picked = _sample(
          bank,
          _criteria(count: 20, recentRounds: rounds),
          seed + 1,
        );
        expect(picked, hasLength(20));
        expect(picked.where((c) => asked.contains(c.id)), isEmpty);
      }
    });

    // BEKLENTİ DEĞİŞİKLİĞİ 2/2 (A4 P3, karar 6 ve öncelik sırası: zorluk
    // kotası > grup/alt konu tavanı > tazelik > grup dengesi > alt konu
    // dengesi). Eski beklenti "bütün yeni sorular her zaman seçilir" idi;
    // yeni sorular tek alt konuda (g1.0) toplanmış olduğundan %40 tavanı
    // (n=12 için 4) onları 6'dan 4'e düşürür. Sayı yine n, tazelik tavan
    // elverdiği kadar uygulanır.
    test('yeni soru yetmezse eskilerle tamamlanır; tavan elverdiği kadar '
        'yeni soru seçilir', () {
      final small = _bank(perCell: 2, groups: ['g1', 'g2']);
      // 36 adayın 30'u son turlarda sorulmuş; yeni 6 soru g1.0'ın hepsi.
      final recent = small.skip(6).map((c) => c.id).toSet();
      final fresh = small.take(6).map((c) => c.id).toSet();
      expect({for (final c in small.take(6)) c.topicId}, {'g1.0'});
      for (var seed = 0; seed < 200; seed++) {
        final picked = _sample(
          small,
          _criteria(count: 12, recent: recent),
          seed,
        );
        final ids = picked.map((c) => c.id).toSet();
        expect(ids, hasLength(12));
        // Eski beklenti: expect(ids, containsAll(fresh)).
        expect(ids.intersection(fresh), hasLength(4), reason: 'tohum $seed');
        expect(_counts(picked, (c) => c.groupId), {
          'g1': 6,
          'g2': 6,
        }, reason: 'tohum $seed');
        expect(_byDifficulty(picked), [4, 4, 4]);
        _expectSortedByDifficulty(picked, 'tohum $seed');
      }
    });
  });

  group('genel', () {
    test('$_seeds tohum: Karışık n=10 her gruptan 2, tekrar yok', () {
      for (var seed = 0; seed < _seeds; seed++) {
        for (final difficulty in Difficulty.values) {
          final picked = _sample(
            bank,
            _criteria(count: 10, difficulty: difficulty),
            seed,
          );
          expect(picked, hasLength(10), reason: 'tohum $seed');
          expect(picked.map((c) => c.id).toSet(), hasLength(10));
          expect(_counts(picked, (c) => c.groupId), {
            for (final group in _groups) group: 2,
          }, reason: 'tohum $seed, $difficulty');
          // Alt konular da sırayla dağılır: aynı konudan iki soru gelmez.
          expect(_counts(picked, (c) => c.topicId).values, everyElement(1));
          if (difficulty != Difficulty.mixed) {
            expect(picked.map((c) => c.difficulty), everyElement(difficulty));
          }
        }
      }
    });

    test('$_seeds tohum: grup farkı en çok 1', () {
      for (var seed = 0; seed < _seeds; seed++) {
        final count = 10 + seed % 41;
        final picked = _sample(bank, _criteria(count: count), seed);
        expect(picked, hasLength(count));
        expect(picked.map((c) => c.id).toSet(), hasLength(count));
        final groups = _counts(picked, (c) => c.groupId);
        expect(groups, hasLength(_groups.length));
        expect(_spread(groups.values), lessThanOrEqualTo(1), reason: '$seed');
      }
    });

    // BEKLENTİ DEĞİŞİKLİĞİ 1/2 (A4 P3, karar 6: %40 tavanı hem konu grubuna
    // hem alt konuya uygulanır; öncelik tavan > grup dengesi). Seçili üç alt
    // konu (g1.0, g1.1, g3.2) uygun birim sayısını 3 yapar: alt konu tavanı
    // ⌊0,4 × 20⌋ = 8. Eskiden g3 yalnız bir alt konuyla 10 soru verip gruplar
    // 10/10 olurdu (`_spread == 0`); artık g3.2 en çok 8 verir, g1 12 verir ve
    // g1 içinde alt konular 6/6 dağılır. Seçili konuların dışından soru
    // gelmemesi, sayının 20 olması ve tekrarın olmaması aynen korunur.
    test('$_seeds tohum: seçili konuların dışından soru gelmez', () {
      const selected = {'g1.0', 'g1.1', 'g3.2'};
      for (var seed = 0; seed < _seeds; seed++) {
        final picked = _sample(
          bank,
          _criteria(count: 20, topicIds: selected),
          seed,
        );
        expect(picked, hasLength(20));
        expect(picked.map((c) => c.id).toSet(), hasLength(20));
        expect(picked.map((c) => c.topicId).toSet(), selected);
        // Eski beklenti: expect(_spread(_counts(picked, groupId).values), 0).
        expect(_counts(picked, (c) => c.topicId), {
          'g1.0': 6,
          'g1.1': 6,
          'g3.2': 8,
        }, reason: 'tohum $seed');
      }
    });

    test('$_seeds tohum: mixed n=20 7/7/6 ve kolaydan zora', () {
      for (var seed = 0; seed < _seeds; seed++) {
        final picked = _sample(bank, _criteria(count: 20), seed);
        expect(picked.map((c) => c.difficulty), [
          ...List.filled(7, Difficulty.easy),
          ...List.filled(7, Difficulty.medium),
          ...List.filled(6, Difficulty.hard),
        ], reason: 'tohum $seed');
      }
    });

    test('karışık kota n=10 → 4/3/3, n=15 → 5/5/5', () {
      for (final (count, expected) in [
        (10, [4, 3, 3]),
        (15, [5, 5, 5]),
      ]) {
        final counts = _counts(
          _sample(bank, _criteria(count: count), 1),
          (c) => c.difficulty,
        );
        expect([for (final d in Difficulty.concrete) counts[d]], expected);
      }
    });

    test('zorluk kotası yetmezse açık yakın zorluğa aktarılır', () {
      QuestionCandidate candidate(Difficulty difficulty, int i) =>
          QuestionCandidate(
            id: '${difficulty.name}.$i',
            topicId: 'g1.0',
            groupId: 'g1',
            difficulty: difficulty,
          );
      final uneven = [
        for (var i = 0; i < 10; i++) candidate(Difficulty.easy, i),
        for (var i = 0; i < 10; i++) candidate(Difficulty.medium, i),
        candidate(Difficulty.hard, 0),
      ];
      for (var seed = 0; seed < 50; seed++) {
        final picked = _sample(uneven, _criteria(count: 15), seed);
        final counts = _counts(picked, (c) => c.difficulty);
        expect(picked, hasLength(15));
        expect(counts[Difficulty.hard], 1);
        // Zorun açığı önce ortadan karşılanır.
        expect(counts[Difficulty.medium], 9);
        expect(counts[Difficulty.easy], 5);
        final order = picked.map((c) => c.difficulty.index).toList();
        expect(order, [...order]..sort());
      }
    });

    test('$_seeds tohum: yalnız kolayı olan grup da dengeli pay alır', () {
      final uneven = [
        for (final group in _groups)
          for (final difficulty in Difficulty.concrete)
            if (group == 'g1'
                ? difficulty == Difficulty.easy
                : difficulty != Difficulty.mixed)
              for (var i = 0; i < 10; i++)
                QuestionCandidate(
                  id: '$group.${difficulty.name}.$i',
                  topicId: '$group.0',
                  groupId: group,
                  difficulty: difficulty,
                ),
      ];
      for (var seed = 0; seed < _seeds; seed++) {
        final picked = _sample(uneven, _criteria(count: 10), seed);
        expect(_counts(picked, (c) => c.groupId), {
          for (final group in _groups) group: 2,
        }, reason: 'tohum $seed');
        // Grup dengesi zorluk kotasını bozmaz.
        final counts = _counts(picked, (c) => c.difficulty);
        expect([for (final d in Difficulty.concrete) counts[d]], [4, 3, 3]);
      }
    });

    test('$_seeds tohum: düzensiz bankada grup dağılımı en dengeli olan', () {
      for (var seed = 0; seed < _seeds; seed++) {
        final random = Random(seed);
        // Üç grup × üç zorluk hücresinde 0–3 aday.
        final supply = [
          for (var g = 0; g < 3; g++)
            [for (var d = 0; d < 3; d++) random.nextInt(4)],
        ];
        final uneven = [
          for (var g = 0; g < 3; g++)
            for (var d = 0; d < 3; d++)
              for (var i = 0; i < supply[g][d]; i++)
                QuestionCandidate(
                  id: '$g.$d.$i',
                  topicId: 'g$g.0',
                  groupId: 'g$g',
                  difficulty: Difficulty.concrete[d],
                ),
        ];
        final count = 1 + random.nextInt(9);
        final picked = _sample(uneven, _criteria(count: count), seed);
        expect(picked, hasLength(min(count, uneven.length)), reason: '$seed');
        expect(picked.map((c) => c.id).toSet(), hasLength(picked.length));

        int squares(Iterable<int> totals) =>
            totals.fold(0, (sum, n) => sum + n * n);
        final difficulties = [
          for (final d in Difficulty.concrete)
            picked.where((c) => c.difficulty == d).length,
        ];
        expect(
          squares(_counts(picked, (c) => c.groupId).values),
          squares(_bestGroupTotals(supply, difficulties)),
          reason: 'tohum $seed, aday $supply',
        );
      }
    });

    test('$_seeds tohum: zorluğu eksik alt konu varken de konular dengeli', () {
      final uneven = [
        for (final (topic, difficulty) in [
          ('namaz', Difficulty.easy),
          ('namaz', Difficulty.hard),
          ('oruc', Difficulty.easy),
        ])
          for (var i = 0; i < 10; i++)
            QuestionCandidate(
              id: '$topic.${difficulty.name}.$i',
              topicId: topic,
              groupId: 'ilmihal',
              difficulty: difficulty,
            ),
      ];
      for (var seed = 0; seed < _seeds; seed++) {
        final picked = _sample(uneven, _criteria(count: 10), seed);
        expect(picked.map((c) => c.id).toSet(), hasLength(10));
        expect(_counts(picked, (c) => c.topicId), {
          'namaz': 5,
          'oruc': 5,
        }, reason: 'tohum $seed');
        final counts = _counts(picked, (c) => c.difficulty);
        expect([for (final d in Difficulty.concrete) counts[d]], [7, null, 3]);
      }
    });

    // Oracle genişletildi (aynı kural değişikliğinin sonucu, beklenti
    // gevşetilmedi): artık önce alt konu tavanı aşımı sıfırlanır (3 ve üstü
    // uygun alt konuda, karar 6), sonra grup dengesi, sonra alt konu dengesi.
    // Tavanın sayıdan ödün vermeden hiç sağlanamadığı bankalarda yalnız sayı
    // ve tekrarsızlık doğrulanır; o durumun kesin sonucu 'tavan sayıyı
    // düşürmez' testlerindedir.
    test(
      '$_seeds tohum: düzensiz bankada alt konu dağılımı en dengeli olan',
      () {
        var capBound = 0;
        for (var seed = 0; seed < _seeds; seed++) {
          final random = Random(seed);
          // İki grup × ikişer alt konu × üç zorluk hücresinde 0–2 aday.
          final supply = [
            for (var t = 0; t < 4; t++)
              [for (var d = 0; d < 3; d++) random.nextInt(3)],
          ];
          final uneven = [
            for (var t = 0; t < 4; t++)
              for (var d = 0; d < 3; d++)
                for (var i = 0; i < supply[t][d]; i++)
                  QuestionCandidate(
                    id: '$t.$d.$i',
                    topicId: 'g${t ~/ 2}.$t',
                    groupId: 'g${t ~/ 2}',
                    difficulty: Difficulty.concrete[d],
                  ),
          ];
          final count = 1 + random.nextInt(12);
          final picked = _sample(uneven, _criteria(count: count), seed);
          expect(picked, hasLength(min(count, uneven.length)), reason: '$seed');
          expect(picked.map((c) => c.id).toSet(), hasLength(picked.length));

          final difficulties = [
            for (final d in Difficulty.concrete)
              picked.where((c) => c.difficulty == d).length,
          ];
          final topics = [
            for (var t = 0; t < 4; t++)
              picked.where((c) => c.topicId == 'g${t ~/ 2}.$t').length,
          ];
          final eligible = [
            for (var t = 0; t < 4; t++) supply[t].fold(0, (a, b) => a + b),
          ].where((total) => total > 0).length;
          final cap = _cap(picked.length);
          final capped = eligible >= 3;
          final best = _bestTopicScore(
            supply,
            difficulties,
            cap: cap,
            capped: capped,
          );
          if (best.$1 > 0) {
            // Tavan arz yüzünden aşılmak zorunda.
            capBound++;
            continue;
          }
          expect(
            _score(topics, cap: cap, capped: capped),
            best,
            reason: 'tohum $seed, aday $supply',
          );
        }
        // Oracle bankaların büyük çoğunluğunda gerçekten çalışmış olmalı.
        expect(capBound, lessThan(_seeds ~/ 2));
      },
    );

    test('yeterli soru yoksa olan kadarı döner', () {
      final small = _bank(perCell: 1, groups: ['g1']);
      for (var seed = 0; seed < 50; seed++) {
        final mixed = _sample(small, _criteria(count: 50), seed);
        expect(mixed, hasLength(9));
        expect(mixed.map((c) => c.id).toSet(), hasLength(9));
        final hard = _sample(
          small,
          _criteria(count: 10, difficulty: Difficulty.hard),
          seed,
        );
        expect(hard, hasLength(3));
        expect(hard.map((c) => c.difficulty), everyElement(Difficulty.hard));
      }
    });

    test('boş havuz ve sıfır sayı boş sonuç verir', () {
      final sampler = QuestionSampler(random: Random(1));
      expect(sampler.sample(const [], _criteria(count: 10)), isEmpty);
      expect(sampler.sample(bank, _criteria(count: 0)), isEmpty);
      expect(
        sampler.sample(bank, _criteria(count: 10, topicIds: {'yok'})),
        isEmpty,
      );
      expect(() => _criteria(count: -1), throwsArgumentError);
    });

    test('yinelenen aday bir kez seçilir', () {
      const one = QuestionCandidate(
        id: 'x',
        topicId: 'g1.0',
        groupId: 'g1',
        difficulty: Difficulty.easy,
      );
      final picked = QuestionSampler().sample([
        one,
        one,
        one,
      ], _criteria(count: 10));
      expect(picked, ['x']);
    });

    test('$_seeds tohum: tur içinde tekrar yok, kolaydan zora sıralı', () {
      for (var seed = 0; seed < _seeds; seed++) {
        final n = 1 + seed % 50;
        final rounds = [
          for (var r = 0; r < seed % 6; r++)
            {
              for (final c in bank)
                if ((c.id.hashCode + r + seed) % 3 == 0) c.id,
            },
        ];
        final picked = _sample(
          bank,
          _criteria(count: n, recentRounds: rounds),
          seed,
        );
        _expectWellFormed(picked, n, 'tohum $seed, n=$n');
      }
    });

    test('aynı tohum aynı sıra, farklı tohum farklı seçim', () {
      List<String> run(int seed) =>
          QuestionSampler(random: Random(seed))
              .sample(bank, _criteria(count: 10));
      expect(run(7), run(7));
      expect(
        {for (var seed = 0; seed < 20; seed++) run(seed).join()}.length,
        20,
      );
    });

    test('aynı tohum geçmişle de aynı seçimi verir', () {
      final rounds = [
        _ids('g1.0.easy.', _range(0, 4)),
        _ids('g2.1.hard.', _range(0, 4)),
      ];
      List<String> run(int seed) =>
          QuestionSampler(random: Random(seed))
              .sample(bank, _criteria(count: 25, recentRounds: rounds));
      expect(run(11), run(11));
      expect(
        {for (var seed = 0; seed < 20; seed++) run(seed).join()}.length,
        20,
      );
    });
  });

  group('QuestionCriteria.forRound', () {
    test('alanlar: seviye, sayı, zorluk, konu kimlikleri, tur geçmişi', () {
      final criteria = QuestionCriteria.forRound(
        level: AgeLevel.filiz,
        topics: SelectedTopics(['ilmihal.namaz', 'ilmihal.oruc']),
        difficulty: Difficulty.hard,
        count: 15,
        recentRounds: [
          {'a', 'b'},
          {'c'},
        ],
      );
      expect(criteria.level, AgeLevel.filiz);
      expect(criteria.count, 15);
      expect(criteria.difficulty, Difficulty.hard);
      expect(criteria.topicIds, {'ilmihal.namaz', 'ilmihal.oruc'});
      expect(criteria.recentRounds, [
        {'a', 'b'},
        {'c'},
      ]);
    });

    test('Karışık konu boş kimlik kümesi, geçmiş verilmezse boş liste', () {
      final criteria = QuestionCriteria.forRound(
        level: AgeLevel.yetiskin,
        topics: TopicSelection.mixed,
        difficulty: Difficulty.mixed,
        count: 10,
      );
      expect(criteria.topicIds, isEmpty);
      expect(criteria.recentRounds, isEmpty);
    });

    test('50\'den fazla soru reddedilir (RoundConfig üst sınırı)', () {
      expect(QuestionCriteria.maxRoundCount, 50);
      QuestionCriteria make(int count) => QuestionCriteria.forRound(
        level: AgeLevel.genc,
        topics: TopicSelection.mixed,
        difficulty: Difficulty.mixed,
        count: count,
      );
      expect(make(50).count, 50);
      expect(() => make(51), throwsRangeError);
      expect(() => make(1000), throwsRangeError);
    });

    test('negatif sayı reddedilir', () {
      expect(
        () => QuestionCriteria.forRound(
          level: AgeLevel.genc,
          topics: TopicSelection.mixed,
          difficulty: Difficulty.mixed,
          count: -1,
        ),
        throwsArgumentError,
      );
    });

    test('girdi kopyalanır ve ölçüt değişmezdir', () {
      final round = {'a'};
      final rounds = [round];
      final criteria = QuestionCriteria.forRound(
        level: AgeLevel.genc,
        topics: TopicSelection.mixed,
        difficulty: Difficulty.mixed,
        count: 10,
        recentRounds: rounds,
      );
      round.add('b');
      rounds.add({'c'});
      expect(criteria.recentRounds, [
        {'a'},
      ]);
      expect(() => criteria.recentRounds.add({'x'}), throwsUnsupportedError);
      expect(
        () => criteria.recentRounds.first.add('x'),
        throwsUnsupportedError,
      );
      expect(() => criteria.topicIds.add('x'), throwsUnsupportedError);
    });

    test('eşitlik tur sırasını ve içeriğini de kapsar', () {
      QuestionCriteria with_(List<Set<String>> rounds) =>
          _criteria(count: 10, recentRounds: rounds);
      expect(
        with_([
          {'a'},
          {'b'},
        ]),
        with_([
          {'a'},
          {'b'},
        ]),
      );
      expect(
        with_([
          {'a'},
          {'b'},
        ]).hashCode,
        with_([
          {'a'},
          {'b'},
        ]).hashCode,
      );
      // 0. en yeni turdur: sıra anlamlıdır.
      expect(
        with_([
          {'a'},
          {'b'},
        ]),
        isNot(
          with_([
            {'b'},
            {'a'},
          ]),
        ),
      );
      expect(
        with_([
          {'a'},
        ]),
        isNot(with_([])),
      );
      expect(
        with_([
          {'a'},
        ]),
        isNot(
          with_([
            {'a', 'b'},
          ]),
        ),
      );
    });

    test('ölçüt ve aday değer sınıflarıdır', () {
      expect(
        _criteria(count: 10, recent: ['a']),
        _criteria(count: 10, recent: ['a']),
      );
      expect(_criteria(count: 10).hashCode, _criteria(count: 10).hashCode);
      expect(_criteria(count: 10), isNot(_criteria(count: 11)));
      expect(
        _criteria(count: 10),
        isNot(_criteria(count: 10, difficulty: Difficulty.easy)),
      );
      expect(
        _criteria(count: 10),
        isNot(_criteria(count: 10, topicIds: ['g1.0'])),
      );
      expect(
        () => _criteria(count: 1).topicIds.add('x'),
        throwsUnsupportedError,
      );
      expect(bank.first, _bank().first);
      expect(bank.first.hashCode, _bank().first.hashCode);
      expect(bank.first, isNot(bank.last));
    });
  });

  group('seçim akışının geri izleme sınırı', () {
    test('sınır aşılırsa sonsuz döngü yerine StateError', () {
      final bank = _bank(perCell: 2);
      final criteria = _criteria(count: 10);
      expect(
        () => QuestionSampler(
          random: Random(1),
          debugBacktrackLimit: 0,
        ).sample(bank, criteria),
        throwsStateError,
      );
    });

    test('hesaplanan sınır olağan seçimi kısıtlamaz (50 soru, çok tohum)', () {
      final bank = _bank();
      for (var seed = 0; seed < 50; seed++) {
        expect(_sample(bank, _criteria(count: 50), seed), hasLength(50));
      }
    });
  });
}
