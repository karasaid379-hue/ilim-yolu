import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

// Bütün metinler kukladır; dinî bilgi içermez.

const _groupA = TopicGroup(id: 'a', name: 'Grup A', order: 0, icon: 'x');
const _groupB = TopicGroup(id: 'b', name: 'Grup B', order: 1);

Topic _topic(String id, int order, {AgeLevel minLevel = AgeLevel.fidan}) =>
    Topic(
      id: id,
      groupId: id.split('.').first,
      name: 'Konu $id',
      order: order,
      minLevel: minLevel,
    );

TopicCatalog _catalog() => TopicCatalog(
  groups: [_groupB, _groupA],
  topics: [
    _topic('b.bir', 2, minLevel: AgeLevel.genc),
    _topic('a.iki', 1, minLevel: AgeLevel.filiz),
    _topic('a.bir', 0),
  ],
  aliases: {
    'a': ['grup'],
    'a.bir': ['ilk', 'birinci'],
  },
);

Question _question({
  Difficulty difficulty = Difficulty.easy,
  List<String> choices = const ['Kukla A', 'Kukla B'],
  int answerIndex = 0,
  List<AgeLevel> levels = const [AgeLevel.filiz],
  String id = 'kukla-0001',
}) => Question(
  id: id,
  topicId: 'a.bir',
  levels: levels,
  difficulty: difficulty,
  text: 'Kukla soru metni?',
  choices: choices,
  answerIndex: answerIndex,
  explanation: 'Kukla açıklama.',
  sources: const [SourceRef(title: 'Kukla Eser', locator: 's. 1')],
  tags: const ['kukla'],
  status: QuestionStatus.draft,
  version: 1,
);

ContentPackManifest _current({bool trial = false}) => ContentPackManifest(
  packVersion: '1.0.0',
  schemaVersion: contentSchemaVersion,
  questionCount: 2,
  sha256: 'a' * 64,
  createdAt: DateTime.utc(2026),
  dev: false,
  trial: trial,
  topicCounts: const {'ilmihal.namaz': 2},
  difficultyCounts: const {'kolay': 2},
  approvedQuestionIds: const ['namaz-9001', 'namaz-9002'],
  contentHash: 'b' * 64,
  sources: const [PackSourceCredit(title: 'Kukla Eser', license: 'Kukla')],
);

ContentPackManifest _manifest({bool dev = false}) => ContentPackManifest(
  packVersion: '1.0.0',
  schemaVersion: contentSchemaVersion,
  questionCount: 2,
  sha256: 'a' * 64,
  createdAt: DateTime.utc(2026, 12, 13, 10, 30),
  dev: dev,
);

void main() {
  group('seviye, zorluk, durum', () {
    test('yaştan seviye', () {
      expect(AgeLevel.fromAge(3), AgeLevel.fidan);
      expect(AgeLevel.fromAge(6), AgeLevel.fidan);
      expect(AgeLevel.fromAge(7), AgeLevel.filiz);
      expect(AgeLevel.fromAge(10), AgeLevel.filiz);
      expect(AgeLevel.fromAge(11), AgeLevel.genc);
      expect(AgeLevel.fromAge(14), AgeLevel.genc);
      expect(AgeLevel.fromAge(15), AgeLevel.yetiskin);
      expect(AgeLevel.values.map((l) => l.name), [
        'fidan',
        'filiz',
        'genc',
        'yetiskin',
      ]);
    });

    test('içerik kimlikleri', () {
      expect(Difficulty.fromContentId('kolay'), Difficulty.easy);
      expect(Difficulty.fromContentId('orta'), Difficulty.medium);
      expect(Difficulty.fromContentId('zor'), Difficulty.hard);
      expect(Difficulty.fromContentId('karisik'), isNull);
      expect(Difficulty.concrete, isNot(contains(Difficulty.mixed)));
      expect(
        QuestionStatus.fromContentId('geri_cekildi'),
        QuestionStatus.withdrawn,
      );
      expect(QuestionStatus.fromContentId('yok'), isNull);
      expect(HadithGrade.values.map((g) => g.name), [
        'sahih',
        'hasen',
        'zayif',
        'mevzu',
      ]);
    });
  });

  group('TopicCatalog', () {
    test('sıralar ve eşzamanlı sorgular yapar', () {
      final catalog = _catalog();
      expect(catalog.groups.map((g) => g.id), ['a', 'b']);
      expect(catalog.topics.map((t) => t.id), ['a.bir', 'a.iki', 'b.bir']);
      expect(catalog.groupById('a'), _groupA);
      expect(catalog.groupById('yok'), isNull);
      expect(catalog.topicById('a.bir'), _topic('a.bir', 0));
      expect(catalog.topicById('a'), isNull);
      expect(catalog.topicsInGroup('a').map((t) => t.id), ['a.bir', 'a.iki']);
      expect(catalog.aliasesOf('a.bir'), ['ilk', 'birinci']);
      expect(catalog.aliasesOf('b'), isEmpty);
    });

    test('min_level süzgeci', () {
      final catalog = _catalog();
      expect(catalog.topicsFor(AgeLevel.fidan).map((t) => t.id), ['a.bir']);
      expect(catalog.topicsFor(AgeLevel.filiz).map((t) => t.id), [
        'a.bir',
        'a.iki',
      ]);
      expect(catalog.topicsFor(AgeLevel.yetiskin), hasLength(3));
      expect(
        _topic(
          'a.iki',
          0,
          minLevel: AgeLevel.filiz,
        ).isAvailableFor(AgeLevel.fidan),
        isFalse,
      );
    });

    test('grup açılımı', () {
      final catalog = _catalog();
      expect(catalog.expand(['a']), {'a.bir', 'a.iki'});
      expect(catalog.expand(['a', 'a.bir', 'b.bir']), {
        'a.bir',
        'a.iki',
        'b.bir',
      });
      expect(catalog.expand(const []), isEmpty);
      expect(() => catalog.expand(['yok']), throwsArgumentError);
    });

    test('listeler değiştirilemez', () {
      final catalog = _catalog();
      expect(() => catalog.groups.add(_groupA), throwsUnsupportedError);
      expect(() => catalog.topics.clear(), throwsUnsupportedError);
      expect(() => catalog.aliases['b'] = [], throwsUnsupportedError);
      expect(() => catalog.aliasesOf('a.bir').add('x'), throwsUnsupportedError);
      expect(() => catalog.expand(['a']).add('x'), throwsUnsupportedError);
    });

    test('verilen listeler kopyalanır', () {
      final groups = [_groupA];
      final catalog = TopicCatalog(groups: groups, topics: []);
      groups.add(_groupB);
      expect(catalog.groups, [_groupA]);
    });

    test('tutarsız ağaç reddedilir', () {
      expect(
        () => TopicCatalog(groups: [_groupA, _groupA], topics: []),
        throwsArgumentError,
      );
      expect(
        () => TopicCatalog(
          groups: [_groupA],
          topics: [_topic('a.bir', 0), _topic('a.bir', 1)],
        ),
        throwsArgumentError,
      );
      expect(
        () => TopicCatalog(groups: [_groupA], topics: [_topic('b.bir', 0)]),
        throwsArgumentError,
      );
    });

    test('değer eşitliği', () {
      expect(_catalog(), _catalog());
      expect(_catalog().hashCode, _catalog().hashCode);
      expect(_catalog(), isNot(TopicCatalog(groups: [], topics: [])));
      expect(_groupA.hashCode, isNot(_groupB.hashCode));
      expect(_groupA, isNot(_groupB));
      expect(_topic('a.bir', 0).hashCode, _topic('a.bir', 0).hashCode);
      expect(_groupA.toString(), 'TopicGroup(a)');
      expect(_topic('a.bir', 0).toString(), 'Topic(a.bir)');
    });
  });

  group('Question', () {
    test('değer eşitliği ve değişmezlik', () {
      final choices = ['Kukla A', 'Kukla B'];
      final question = _question(choices: choices);
      choices.add('Kukla C');
      expect(question.choices, hasLength(2));
      expect(question, _question());
      expect(question.hashCode, _question().hashCode);
      expect(question, isNot(_question(id: 'kukla-0002')));
      expect(question.toString(), 'Question(kukla-0001)');
      expect(() => question.choices.add('x'), throwsUnsupportedError);
      expect(() => question.levels.add(AgeLevel.genc), throwsUnsupportedError);
      expect(() => question.sources.clear(), throwsUnsupportedError);
      expect(() => question.tags.clear(), throwsUnsupportedError);
    });

    test('karışık zorluk ArgumentError verir', () {
      expect(
        () => _question(difficulty: Difficulty.mixed),
        throwsArgumentError,
      );
    });

    test('şık sayısı, doğru sırası ve seviye denetlenir', () {
      expect(() => _question(choices: ['A']), throwsArgumentError);
      expect(
        () => _question(choices: ['A', 'B', 'C', 'D', 'E']),
        throwsArgumentError,
      );
      expect(() => _question(answerIndex: 2), throwsArgumentError);
      expect(() => _question(answerIndex: -1), throwsArgumentError);
      expect(() => _question(levels: []), throwsArgumentError);
    });

    test('kaynak, hadis ve ayet künyeleri değer sınıfıdır', () {
      HadithRef hadith(String number) => HadithRef(
        collection: 'Kukla Derleme',
        number: number,
        numbering: 'kukla',
        grade: HadithGrade.sahih,
        grader: 'Kukla Kişi',
        translationSource: 'Kukla Tercüme',
      );
      AyahRef ayah(String number) => AyahRef(
        surah: 'Kukla',
        ayah: number,
        translationSource: 'Kukla Meal',
      );
      SourceRef source(int year) => SourceRef(title: 'Kukla Eser', year: year);

      expect(hadith('1'), hadith('1'));
      expect(hadith('1').hashCode, hadith('1').hashCode);
      expect(hadith('1'), isNot(hadith('2')));
      expect(ayah('1'), ayah('1'));
      expect(ayah('1').hashCode, ayah('1').hashCode);
      expect(ayah('1'), isNot(ayah('2')));
      expect(source(1), source(1));
      expect(source(1).hashCode, source(1).hashCode);
      expect(source(1), isNot(source(2)));
      expect(hadith('1').toString(), contains('Kukla Derleme'));
      expect(ayah('1').toString(), contains('Kukla'));
      expect(source(1).toString(), contains('Kukla Eser'));
    });
  });

  group('ContentPackManifest', () {
    test('JSON gidiş-dönüş', () {
      final manifest = _manifest(dev: true);
      final read = ContentPackManifest.fromJson(manifest.toJson());
      expect(read, manifest);
      expect(read.hashCode, manifest.hashCode);
      expect(read.createdAt.isUtc, isTrue);
      expect(manifest, isNot(_manifest()));
      expect(manifest.toJson().keys, [
        'packVersion',
        'schemaVersion',
        'questionCount',
        'sha256',
        'createdAt',
        'dev',
      ]);
    });

    test('katı okuma', () {
      void expectBad(Map<String, Object?> changes, {String? remove}) {
        final json = {..._manifest().toJson(), ...changes};
        if (remove != null) json.remove(remove);
        expect(
          () => ContentPackManifest.fromJson(json),
          throwsFormatException,
          reason: '$changes $remove',
        );
      }

      for (final key in _manifest().toJson().keys) {
        expectBad({}, remove: key);
        expectBad({key: null});
      }
      expectBad({'fazla': 1});
      expectBad({'dev': 'false'});
      expectBad({'questionCount': '2'});
      expectBad({'questionCount': -1});
      expectBad({'schemaVersion': 0});
      expectBad({'packVersion': ''});
      expectBad({'sha256': 'abc'});
      expectBad({'sha256': 'A' * 64});
      expectBad({'createdAt': 'dün'});
    });

    test('yeni biçim gidiş-dönüş', () {
      final manifest = _current();
      final json = manifest.toJson();
      final read = ContentPackManifest.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, Object?>,
      );
      expect(read, manifest);
      expect(read.hashCode, manifest.hashCode);
      expect(json['manifestVersion'], manifestFormatVersion);
      expect(read.sources.single.toString(), isNotEmpty);
      expect(read.sources.single.hashCode, manifest.sources.single.hashCode);
      expect(read, isNot(_current(trial: true)));
    });

    test('eski biçim yeni alanlar boş okunur', () {
      final read = ContentPackManifest.fromJson(_manifest().toJson());
      expect(read.contentHash, isNull);
      expect(read.trial, isFalse);
      expect(read.contentLocale, defaultContentLocale);
      expect(read.approvedQuestionIds, isEmpty);
      expect(read.topicCounts, isEmpty);
      expect(read.sources, isEmpty);
    });

    test('yeni biçim katı okunur', () {
      final base = _current().toJson();
      void expectBad(Map<String, Object?> json, Object reason) => expect(
        () => ContentPackManifest.fromJson(json),
        throwsFormatException,
        reason: '$reason',
      );

      for (final key in base.keys) {
        // manifestVersion yoksa eski biçim okunur ve fazla alan reddedilir.
        expectBad({...base}..remove(key), key);
        expectBad({...base, key: null}, key);
      }
      for (final changes in <Map<String, Object?>>[
        {'fazla': 1},
        {'manifestVersion': 3},
        {'contentLocale': ''},
        {'contentHash': 'abc'},
        {
          'topicCounts': {'x': -1},
        },
        {
          'difficultyCounts': {'kolay': '1'},
        },
        {
          'approvedQuestionIds': [1],
        },
        {
          'approvedQuestionIds': ['a', 'a'],
        },
        {
          'approvedQuestionIds': ['a', 'b', 'a'],
        },
        {
          'sources': ['x'],
        },
        {
          'sources': [<String, Object?>{}],
        },
        {
          'sources': [
            {'title': 'x', 'fazla': 1},
          ],
        },
        {
          'sources': [
            {'title': 'x', 'license': ''},
          ],
        },
      ]) {
        expectBad({...base, ...changes}, changes);
      }
    });

    test('işaretler yalnız yükseltilir', () {
      final raised = _current().flagged(dev: true, trial: true);
      expect((raised.dev, raised.trial), (true, true));
      final kept = raised.flagged();
      expect((kept.dev, kept.trial), (true, true));
      expect(kept, raised);
      // Eski biçim deneme işareti taşıyamaz.
      expect(_manifest().flagged(trial: true).trial, isFalse);
    });

    test('paket durumu', () {
      final ready = ContentPackState.ready(_manifest());
      const unavailable = ContentPackState.unavailable(
        ContentPackProblem.devPackRejected,
      );
      expect(ready, ContentPackState.ready(_manifest()));
      expect(ready.hashCode, ContentPackState.ready(_manifest()).hashCode);
      expect(
        unavailable,
        const ContentPackState.unavailable(ContentPackProblem.devPackRejected),
      );
      expect(unavailable.hashCode, ContentPackProblem.devPackRejected.hashCode);
      expect(ready, isNot(unavailable));
      expect(switch (ready) {
        ContentPackReady(:final manifest) => manifest.questionCount,
        ContentPackUnavailable() => -1,
      }, 2);
    });
  });
}
