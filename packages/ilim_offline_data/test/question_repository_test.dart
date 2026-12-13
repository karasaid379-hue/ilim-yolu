import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'support.dart';

Future<DriftQuestionRepository> _balanced([int seed = 1]) async =>
    DriftQuestionRepository(
      await openPack(balancedCatalog(), balancedQuestions()),
      sampler: QuestionSampler(random: Random(seed)),
    );

QuestionCriteria _criteria({
  AgeLevel level = AgeLevel.filiz,
  int count = 12,
  Difficulty difficulty = Difficulty.mixed,
  Iterable<String> topicIds = const [],
  Iterable<String> recent = const [],
}) => QuestionCriteria(
  level: level,
  count: count,
  difficulty: difficulty,
  topicIds: topicIds,
  recentQuestionIds: recent,
);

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
      final all = _ids(await repository.pick(_criteria(count: 54)));
      final picked = await repository.pick(_criteria(recent: all));

      expect(_ids(picked), hasLength(12));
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
