import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/catalog.dart';

void main() {
  final catalog = testCatalog();

  group('TopicSelection', () {
    test('Karışık: boş kimlik kümesi, bütün konular', () {
      const mixed = TopicSelection.mixed;
      expect(mixed, isA<MixedTopics>());
      expect(mixed, const MixedTopics());
      expect(mixed.hashCode, const MixedTopics().hashCode);
      expect(mixed.ids, isEmpty);
      expect(mixed.expandWith(catalog), isEmpty);
      expect(mixed.toString(), 'MixedTopics');
    });

    test('seçili kipte liste boş olamaz', () {
      expect(() => SelectedTopics(const []), throwsArgumentError);
      expect(() => SelectedTopics(const ['']), throwsArgumentError);
    });

    test('seçili konular kopyalanır, sırasız eşittir, değiştirilemez', () {
      final source = ['ilmihal.oruc', 'ilmihal.namaz'];
      final selected = SelectedTopics(source);
      source.add('risale');
      expect(selected.ids, {'ilmihal.namaz', 'ilmihal.oruc'});
      expect(selected, SelectedTopics(const ['ilmihal.namaz', 'ilmihal.oruc']));
      expect(
        selected.hashCode,
        SelectedTopics(const ['ilmihal.namaz', 'ilmihal.oruc']).hashCode,
      );
      expect(selected, isNot(const MixedTopics()));
      expect(const MixedTopics(), isNot(selected));
      expect(() => selected.ids.add('x'), throwsUnsupportedError);
      expect(
        selected.toString(),
        'SelectedTopics(ilmihal.namaz, ilmihal.oruc)',
      );
    });

    test('grup kimliği alt konularına açılır; bilinmeyen kimlik hata', () {
      expect(SelectedTopics(const ['kuran_hadis']).expandWith(catalog), {
        'kuran_hadis.kuran',
        'kuran_hadis.sureler',
        'kuran_hadis.hadis',
        'kuran_hadis.dualar',
      });
      expect(
        SelectedTopics(const ['ilmihal.namaz', 'risale']).expandWith(catalog),
        {
          'ilmihal.namaz',
          'risale.sozler',
          'risale.mektubat',
          'risale.lemalar',
          'risale.hayat',
        },
      );
      expect(
        () => SelectedTopics(const ['yok']).expandWith(catalog),
        throwsArgumentError,
      );
    });
  });

  group('konu ve zorlukta "karışık" iki ayrı alan (K7)', () {
    final combinations = [
      (TopicSelection.mixed, Difficulty.mixed),
      (TopicSelection.mixed, Difficulty.easy),
      (SelectedTopics(const ['ilmihal.namaz']), Difficulty.mixed),
      (SelectedTopics(const ['ilmihal.namaz']), Difficulty.hard),
    ];

    test('dört kombinasyon da ayarda geçerli ve birbirinden farklı', () {
      final settings = [
        for (final (topics, difficulty) in combinations)
          ProfileSettings(topics: topics, difficulty: difficulty),
      ];
      expect(settings.toSet(), hasLength(4));
      for (final (index, (topics, difficulty)) in combinations.indexed) {
        expect(settings[index].topics, topics);
        expect(settings[index].difficulty, difficulty);
      }
    });

    test('dört kombinasyon da niyette geçerli ve JSON\'da ayrı yazılır', () {
      final json = [
        for (final (topics, difficulty) in combinations)
          QuizIntent(
            kind: QuizIntentKind.createRound,
            topics: topics,
            difficulty: difficulty,
          ).toJson(),
      ];
      expect(
        json.map(
          (j) => {
            'topics': j[IntentJsonKeys.topics],
            'difficulty': j[IntentJsonKeys.difficulty],
          },
        ),
        [
          {'topics': 'mixed', 'difficulty': 'mixed'},
          {'topics': 'mixed', 'difficulty': 'easy'},
          {
            'topics': ['ilmihal.namaz'],
            'difficulty': 'mixed',
          },
          {
            'topics': ['ilmihal.namaz'],
            'difficulty': 'hard',
          },
        ],
      );
    });

    test('soru seçim ölçütünde konu Karışık boş küme, zorluk ayrı', () {
      for (final (topics, difficulty) in combinations) {
        final criteria = QuestionCriteria(
          level: AgeLevel.yetiskin,
          count: 10,
          difficulty: difficulty,
          topicIds: topics.expandWith(catalog),
        );
        expect(criteria.difficulty, difficulty);
        expect(criteria.topicIds.isEmpty, topics is MixedTopics);
      }
    });
  });
}
