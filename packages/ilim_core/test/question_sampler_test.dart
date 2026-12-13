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

QuestionCriteria _criteria({
  required int count,
  Difficulty difficulty = Difficulty.mixed,
  Iterable<String> topicIds = const [],
  Iterable<String> recent = const [],
}) => QuestionCriteria(
  level: AgeLevel.genc,
  count: count,
  difficulty: difficulty,
  topicIds: topicIds,
  recentQuestionIds: recent,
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
/// önce grup, sonra alt konu kare toplamı.
(int, int) _score(List<int> topics) {
  final a = topics[0] + topics[1];
  final b = topics[2] + topics[3];
  return (a * a + b * b, topics.fold(0, (sum, n) => sum + n * n));
}

/// [difficulties] zorluk sayılarını koruyan bütün dağılımların en küçük
/// [_score] değeri. Kaba kuvvet.
(int, int) _bestTopicScore(List<List<int>> supply, List<int> difficulties) {
  (int, int)? best;
  void search(int d, List<int> topics) {
    if (d == difficulties.length) {
      final score = _score(topics);
      final current = best;
      if (current == null ||
          score.$1 < current.$1 ||
          score.$1 == current.$1 && score.$2 < current.$2) {
        best = score;
      }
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

void main() {
  final bank = _bank();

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
      expect(_spread(_counts(picked, (c) => c.groupId).values), 0);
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

  test('$_seeds tohum: düzensiz bankada alt konu dağılımı en dengeli olan', () {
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
      expect(
        _score(topics),
        _bestTopicScore(supply, difficulties),
        reason: 'tohum $seed, aday $supply',
      );
    }
  });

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

  test('yeni soru yetmezse eskilerle tamamlanır, yeniler hep seçilir', () {
    final small = _bank(perCell: 2, groups: ['g1', 'g2']);
    // 36 adayın 30'u son turlarda sorulmuş.
    final recent = small.skip(6).map((c) => c.id).toSet();
    final fresh = small.take(6).map((c) => c.id).toSet();
    for (var seed = 0; seed < 200; seed++) {
      final picked = _sample(small, _criteria(count: 12, recent: recent), seed);
      final ids = picked.map((c) => c.id).toSet();
      expect(ids, hasLength(12));
      expect(ids, containsAll(fresh));
      final order = picked.map((c) => c.difficulty.index).toList();
      expect(order, [...order]..sort());
    }
  });

  test('aynı tohum aynı sıra, farklı tohum farklı seçim', () {
    List<String> run(int seed) =>
        QuestionSampler(random: Random(seed))
            .sample(bank, _criteria(count: 10));
    expect(run(7), run(7));
    expect({for (var seed = 0; seed < 20; seed++) run(seed).join()}.length, 20);
  });

  test('ölçüt ve aday değer sınıflarıdır', () {
    expect(
      _criteria(count: 10, recent: ['a']),
      _criteria(count: 10, recent: ['a']),
    );
    expect(_criteria(count: 10).hashCode, _criteria(count: 10).hashCode);
    expect(_criteria(count: 10), isNot(_criteria(count: 11)));
    expect(() => _criteria(count: 1).topicIds.add('x'), throwsUnsupportedError);
    expect(bank.first, _bank().first);
    expect(bank.first.hashCode, _bank().first.hashCode);
    expect(bank.first, isNot(bank.last));
  });
}
