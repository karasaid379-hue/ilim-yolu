import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'support.dart';

Future<DriftQuestionRepository> _balanced([int seed = 1]) async =>
    _withSeed(await openPack(balancedCatalog(), balancedQuestions()), seed);

/// Aynı paketi farklı tohumlarla kullanmak için (paket tek kez açılır).
DriftQuestionRepository _withSeed(ContentDatabase database, int seed) =>
    DriftQuestionRepository(
      database,
      sampler: QuestionSampler(random: Random(seed)),
    );

/// [recent] en yeni tek tur, [recentRounds] ondan sonra gelenler (0. en yeni).
QuestionCriteria _criteria({
  AgeLevel level = AgeLevel.filiz,
  int count = 12,
  Difficulty difficulty = Difficulty.mixed,
  Iterable<String> topicIds = const [],
  Iterable<String> recent = const [],
  List<Set<String>> recentRounds = const [],
}) => QuestionCriteria.forRound(
  level: level,
  count: count,
  difficulty: difficulty,
  topics: topicIds.isEmpty ? TopicSelection.mixed : SelectedTopics(topicIds),
  recentRounds: [if (recent.isNotEmpty) recent.toSet(), ...recentRounds],
);

/// Bankanın tamamı (54 soru). Bir tur en çok 50 soru ister
/// (`QuestionCriteria.forRound` 50'yi aşan sayıyı reddeder); bütün bankayı
/// görmek için temel kurucu kullanılır, ölçüt aynıdır (Karışık, geçmişsiz).
QuestionCriteria _whole() => QuestionCriteria(level: AgeLevel.filiz, count: 54);

Set<String> _ids(List<Question> questions) => {for (final q in questions) q.id};

Map<String, int> _perGroup(List<Question> questions) {
  final result = <String, int>{};
  for (final question in questions) {
    result.update(
      question.topicId.split('.').first,
      (n) => n + 1,
      ifAbsent: () => 1,
    );
  }
  return result;
}

void main() {
  group('pick', () {
    test('Karışık: gruplar dengeli, zorluk 4/4/4 ve kolaydan zora', () async {
      final repository = await _balanced();
      for (var round = 0; round < 20; round++) {
        final picked = await repository.pick(_criteria());

        expect(_ids(picked), hasLength(12));
        expect(_perGroup(picked), {'bir': 4, 'iki': 4, 'uc': 4});
        expect(
          [for (final question in picked) question.difficulty],
          [
            for (final difficulty in Difficulty.concrete)
              ...List.filled(4, difficulty),
          ],
        );
      }
    });

    test('yalnızca seçili konulardan ve zorluktan gelir', () async {
      final repository = await _balanced();
      final picked = await repository.pick(
        _criteria(
          topicIds: const ['bir.a', 'uc.b'],
          difficulty: Difficulty.hard,
          count: 50,
        ),
      );

      expect(picked, hasLength(6));
      expect(_ids(picked), hasLength(6));
      expect({for (final q in picked) q.topicId}, {'bir.a', 'uc.b'});
      expect({for (final q in picked) q.difficulty}, {Difficulty.hard});
    });

    test('seviyeye uymayan soru gelmez', () async {
      final repository = await _balanced();
      final picked = await repository.pick(
        _criteria(level: AgeLevel.fidan, count: 50),
      );

      expect(picked, hasLength(18));
      expect(picked.every((q) => q.levels.contains(AgeLevel.fidan)), isTrue);
    });

    test('son turlarda sorulanlar yeni soru varken seçilmez', () async {
      final repository = await _balanced();
      final first = await repository.pick(_criteria());
      final second = await repository.pick(_criteria(recent: _ids(first)));

      expect(second, hasLength(12));
      expect(_ids(second).intersection(_ids(first)), isEmpty);
    });

    test('yeni soru yetmezse eskilerle tamamlar, tekrar etmez', () async {
      final repository = await _balanced();
      final all = _ids(await repository.pick(_whole()));
      final picked = await repository.pick(_criteria(recent: all));

      expect(_ids(picked), hasLength(12));
    });

    test('pick(...).length == min(n, count(...)) her ölçütte (S0)', () async {
      // Gerçek paket üzerinde seviye × zorluk × konu × sayı × geçmiş ızgarası.
      // `pick` ile `count` aynı süzgeci kullanmazsa A3'teki "kaç soru var"
      // sayısı ile turda gelen soru sayısı ayrışır.
      final repository = await _balanced(3);
      final everything = _ids(await repository.pick(_whole()));
      expect(everything, hasLength(54));
      final fiveRounds = [
        for (var r = 0; r < 5; r++)
          {
            for (final (index, id) in everything.toList().indexed)
              if (index % 5 == r) id,
          },
      ];
      final histories = <String, List<Set<String>>>{
        'geçmiş yok': const [],
        'hepsi tek turda': [everything],
        'beş tura bölünmüş': fiveRounds,
      };
      const topicChoices = <List<String>>[
        [],
        ['bir.a'],
        ['bir.a', 'uc.b'],
        ['iki.a', 'iki.b', 'uc.a'],
        ['yok.konu'],
      ];
      for (final level in AgeLevel.values) {
        for (final difficulty in Difficulty.values) {
          for (final topics in topicChoices) {
            for (final n in [1, 4, 12, 50]) {
              for (final MapEntry(key: name, value: rounds)
                  in histories.entries) {
                final criteria = _criteria(
                  level: level,
                  count: n,
                  difficulty: difficulty,
                  topicIds: topics,
                  recentRounds: rounds,
                );
                final picked = await repository.pick(criteria);
                final available = await repository.count(criteria);
                final reason = '$level $difficulty $topics n=$n $name';
                expect(picked, hasLength(min(n, available)), reason: reason);
                expect(_ids(picked), hasLength(picked.length), reason: reason);
                for (final question in picked) {
                  expect(question.levels, contains(level), reason: reason);
                  if (difficulty != Difficulty.mixed) {
                    expect(question.difficulty, difficulty, reason: reason);
                  }
                  if (topics.isNotEmpty) {
                    expect(topics, contains(question.topicId), reason: reason);
                  }
                }
              }
            }
          }
        }
      }
    });

    test('Karışık n=10: gruplar 3/3/4, hiçbir alt konu 4 sorudan fazla '
        'değil; kolaydan zora', () async {
      final database = await openPack(balancedCatalog(), balancedQuestions());
      for (var seed = 0; seed < 25; seed++) {
        final picked = await _withSeed(
          database,
          seed,
        ).pick(_criteria(count: 10));

        expect(_ids(picked), hasLength(10));
        expect(_perGroup(picked).values.toList()..sort(), [3, 3, 4]);
        final perTopic = <String, int>{};
        for (final question in picked) {
          perTopic.update(question.topicId, (n) => n + 1, ifAbsent: () => 1);
        }
        expect(perTopic.values, everyElement(lessThanOrEqualTo(4)));
        final order = [for (final q in picked) q.difficulty.index];
        expect(order, [...order]..sort());
        expect(
          [
            for (final difficulty in Difficulty.concrete)
              picked.where((q) => q.difficulty == difficulty).length,
          ],
          [4, 3, 3],
        );
      }
    });

    test('tur geçmişi: en eski turun soruları önce serbest kalır', () async {
      final database = await openPack(balancedCatalog(), balancedQuestions());
      final repository = _withSeed(database, 1);
      // filiz için 54 soru, her zorlukta 18. Her zorlukta 6'sı en yeni turda,
      // 6'sı ondan önceki turda, 6'sı hiç sorulmamış (zorluk kotası
      // tazelikten önce geldiği için basamaklar zorluklara eşit dağıtılır).
      // Kimlik sonundaki numara 0, 1, 2 (`bir.a-easy-1`): basamak onu izler.
      final newest = <String>{};
      final older = <String>{};
      final fresh = <String>{};
      for (final difficulty in Difficulty.concrete) {
        for (final topic in balancedTopicIds) {
          newest.add('$topic-${difficulty.name}-0');
          older.add('$topic-${difficulty.name}-1');
          fresh.add('$topic-${difficulty.name}-2');
        }
      }
      expect(_ids(await repository.pick(_whole())), {
        ...newest,
        ...older,
        ...fresh,
      });

      // 30 soru (10/10/10): hiç sorulmamış 18 + ondan önceki turdan 12; en yeni
      // turdan hiçbiri.
      for (var seed = 0; seed < 10; seed++) {
        final picked = await _withSeed(
          database,
          seed,
        ).pick(_criteria(count: 30, recentRounds: [newest, older]));

        expect(_ids(picked), hasLength(30));
        expect(_ids(picked).intersection(fresh), fresh);
        expect(_ids(picked).intersection(older), hasLength(12));
        expect(_ids(picked).intersection(newest), isEmpty);
      }
    });

    test('eşleşme yoksa veya sayı 0 ise boş döner', () async {
      final repository = await _balanced();
      expect(await repository.pick(_criteria(count: 0)), isEmpty);
      expect(
        await repository.pick(_criteria(topicIds: const ['yok.konu'])),
        isEmpty,
      );
    });
  });

  test('count süzgeci uygular; sayı ve son turları dikkate almaz', () async {
    final repository = await _balanced();

    expect(await repository.count(_criteria(count: 1)), 54);
    expect(await repository.count(_criteria(level: AgeLevel.fidan)), 18);
    expect(await repository.count(_criteria(level: AgeLevel.yetiskin)), 36);
    expect(
      await repository.count(
        _criteria(
          topicIds: const ['bir.a', 'iki.a'],
          difficulty: Difficulty.easy,
          recent: const ['bir.a-easy-0'],
        ),
      ),
      6,
    );
  });

  test('byIds bütün alanları ve verilen sırayı korur', () async {
    final repository = DriftQuestionRepository(
      await openPack(dummyCatalog(), [fullQuestion(), plainQuestion()]),
    );

    expect(await repository.byIds(['ornek-0001', 'yok', 'kukla-0001']), [
      plainQuestion(),
      fullQuestion(),
    ]);
    expect(await repository.byIds(const []), isEmpty);
  });
}
