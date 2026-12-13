import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'support.dart';

Question _question(String id, String topicId, String text) => Question(
  id: id,
  topicId: topicId,
  levels: const [AgeLevel.filiz],
  difficulty: Difficulty.easy,
  text: text,
  choices: const ['Kukla A', 'Kukla B'],
  answerIndex: 0,
  explanation: 'Kukla açıklama.',
  status: QuestionStatus.approved,
  version: 1,
);

/// Grup ve konu adları soru metinlerinde geçmez.
final TopicCatalog _catalog = TopicCatalog(
  groups: const [TopicGroup(id: 'kukla', name: 'Şelâle Öbeği', order: 0)],
  topics: const [
    Topic(
      id: 'kukla.ilk',
      groupId: 'kukla',
      name: 'Işık Bölümü',
      order: 0,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'kukla.iki',
      groupId: 'kukla',
      name: 'Gül Bahçesi',
      order: 1,
      minLevel: AgeLevel.fidan,
    ),
  ],
);

void main() {
  late DriftQuestionRepository repository;

  setUp(() async {
    repository = DriftQuestionRepository(
      await openPack(_catalog, [
        _question('kukla-0001', 'kukla.ilk', 'İĞDE ağacı çiçek açar mı?'),
        _question('kukla-0002', 'kukla.iki', "Ilık süt Ali'nin mi?"),
      ]),
    );
  });

  Future<List<String>> search(String input, {int limit = 20}) async => [
    for (final question in await repository.search(input, limit: limit))
      question.id,
  ]..sort();

  test('soru metninde Türkçe harf duyarsız arar', () async {
    for (final input in ['iğde', 'İĞDE', 'igde', 'ağacı', 'agaci', 'çiç']) {
      expect(await search(input), ['kukla-0001'], reason: input);
    }
    for (final input in ['ılık', 'ILIK', 'ilik', 'sut', 'alinin']) {
      expect(await search(input), ['kukla-0002'], reason: input);
    }
  });

  test('konu adı ve grup adı da aranır', () async {
    expect(await search('ışık'), ['kukla-0001']);
    expect(await search('gul bahcesi'), ['kukla-0002']);
    expect(await search('selale'), ['kukla-0001', 'kukla-0002']);
    expect(await search('ŞELALE ÖBEĞİ'), ['kukla-0001', 'kukla-0002']);
  });

  test('FTS işleçleri sözcük sayılır, hata atmaz', () async {
    // İşleç veya tırnak sorguyu bozmaz; "OR" aranan sıradan bir sözcüktür.
    for (final input in ['igde OR ilik', 'igde NOT', 'NOT', '*', ':', '  ']) {
      expect(await search(input), isEmpty, reason: input);
    }
    expect(await search('"igde*" :'), ['kukla-0001']);
  });

  test('sonuç sayısı sınırlanır', () async {
    expect(await search('selale', limit: 1), hasLength(1));
    expect(await search('selale', limit: 0), isEmpty);
    await expectLater(search('selale', limit: -1), throwsRangeError);
  });
}
