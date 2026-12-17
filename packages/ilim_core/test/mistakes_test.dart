import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/stats_support.dart';

DateTime _at(int day) => DateTime.utc(2026, 3, day, 12);

/// Verilen (kimlik, doğru) cevaplarıyla tur.
FinishedRound _turn(
  String runId,
  int day,
  List<(String, bool)> items, {
  RoundSource source = RoundSource.standard,
  int profileId = 1,
  String? topic = 'ilmihal.namaz',
}) => statsRound(
  runId,
  profileId: profileId,
  source: source,
  finishedAt: _at(day),
  items: [
    for (final (i, (id, correct)) in items.indexed)
      answer(i, id: id, correct: correct, topic: topic),
  ],
);

List<String> _unresolved(List<FinishedRound> rounds) =>
    MistakeRules.unresolved(rounds, profileId: 1);

Question _question(String id) => Question(
  id: id,
  topicId: 'ilmihal.namaz',
  levels: AgeLevel.values,
  difficulty: Difficulty.easy,
  text: 'Kukla soru $id',
  choices: const ['Kukla A', 'Kukla B'],
  answerIndex: 0,
  explanation: 'Kukla açıklama.',
  status: QuestionStatus.approved,
  version: 1,
);

void main() {
  group('çözülmemiş yanlışlar', () {
    test('en yeniden eskiye; sonradan doğru yanıtlanan çıkar', () {
      final first = _turn('a', 1, [('x', false), ('y', false), ('z', true)]);
      expect(_unresolved([first]), ['y', 'x']);
      expect(
        _unresolved([
          first,
          _turn('b', 2, [('x', true)]),
        ]),
        ['y'],
      );
    });

    test('tekrar turunda doğru çıkar, yeniden yanlış kalır', () {
      final first = _turn('a', 1, [('x', false), ('y', false)]);
      final review = _turn('b', 2, [
        ('x', true),
        ('y', false),
      ], source: RoundSource.review);
      expect(_unresolved([review, first]), ['y']);
    });

    test('hiç yanlış yoksa boş', () {
      expect(
        _unresolved([
          _turn('a', 1, [('x', true)]),
        ]),
        isEmpty,
      );
      expect(_unresolved([]), isEmpty);
    });

    test('profiller karışmaz', () {
      expect(
        _unresolved([
          _turn('a', 1, [('x', false)]),
          _turn('b', 2, [('x', true), ('y', false)], profileId: 2),
        ]),
        ['x'],
      );
    });

    test('aynı anda biten turlarda sıra runId, sonra idx', () {
      expect(
        _unresolved([
          _turn('b', 1, [('x', true)]),
          _turn('a', 1, [('x', false)]),
        ]),
        isEmpty,
      );
      expect(
        _unresolved([
          _turn('a', 1, [('x', true), ('x', false)]),
        ]),
        ['x'],
      );
    });
  });

  group('zayıf konular', () {
    List<String> weak(List<FinishedRound> rounds) =>
        MistakeRules.weakTopics(rounds, profileId: 1, now: _at(31));

    List<(String, bool)> items(int correct, int wrong) => [
      for (var i = 0; i < correct + wrong; i++) ('q$i', i < correct),
    ];

    test('%70 in altı zayıf; tam %70 değil', () {
      expect(weak([_turn('a', 20, items(7, 3))]), isEmpty);
      expect(weak([_turn('a', 20, items(6, 4))]), ['ilmihal.namaz']);
    });

    test('30 günden eski turlar sayılmaz', () {
      final round = _turn('a', 1, items(0, 5));
      expect(weak([round]), ['ilmihal.namaz']);
      expect(
        MistakeRules.weakTopics(
          [round],
          profileId: 1,
          now: DateTime.utc(2026, 4, 1),
        ),
        isEmpty,
      );
    });

    test('tekrar turları dışarıda, aynı sorunun tekrarı tek sayılır', () {
      final rounds = [
        _turn('a', 10, items(10, 0)),
        _turn('t', 11, items(0, 10), source: RoundSource.review),
        _turn('b', 12, items(0, 10)),
      ];
      expect(weak(rounds), isEmpty);
      expect(MistakeRules.topicStats(rounds, profileId: 1), {
        'ilmihal.namaz': const TopicStat(answered: 10, correct: 10),
      });
    });

    test('penceredeki ilk cevap; konusu olmayan sayılmaz', () {
      final rounds = [
        _turn('eski', 1, [('q', true)]),
        _turn('yeni', 20, [('q', false)]),
        _turn('konusuz', 21, [('k', false)], topic: null),
      ];
      expect(MistakeRules.topicStats(rounds, profileId: 1, since: _at(10)), {
        'ilmihal.namaz': const TopicStat(answered: 1, correct: 0),
      });
    });

    test('TopicStat değeri', () {
      const stat = TopicStat(answered: 2, correct: 1);
      expect(stat, TopicStat.empty.add(correct: true).add(correct: false));
      expect(stat.hashCode, const TopicStat(answered: 2, correct: 1).hashCode);
      expect(stat.toString(), 'TopicStat(1/2)');
      expect(MistakeRules.isWeak(TopicStat.empty), isFalse);
    });
  });

  group('ReviewPlan', () {
    List<Question> questions(String prefix, int count) => [
      for (var i = 0; i < count; i++) _question('$prefix$i'),
    ];

    test('3 yanlış + 7 dolgu: 10 farklı soru, dolguda yanlış yok', () {
      final wrong = questions('y', 3);
      final plan = ReviewPlan.build(
        mistakes: wrong,
        fill: [...wrong, ...questions('d', 10), _question('d0')],
        count: 10,
      );
      expect(plan.questions.map((q) => q.id), [
        'y0',
        'y1',
        'y2',
        for (var i = 0; i < 7; i++) 'd$i',
      ]);
      expect(plan.mistakeCount, 3);
      expect(plan.fillCount, 7);
      expect(plan.isInsufficient, isFalse);
      expect(plan.isEmpty, isFalse);
    });

    test('2 yanlış + 3 zayıf: 5 soru ve yetersiz; yapay dolgu yok', () {
      final plan = ReviewPlan.build(
        mistakes: questions('y', 2),
        fill: questions('d', 3),
        count: 10,
      );
      expect(plan.questions, hasLength(5));
      expect(plan.requested, 10);
      expect(plan.isInsufficient, isTrue);
    });

    test('hiç yanlış yoksa boş: dolgu eklenmez', () {
      final plan = ReviewPlan.build(
        mistakes: const [],
        fill: questions('d', 10),
        count: 10,
      );
      expect(plan.isEmpty, isTrue);
      expect(plan.isInsufficient, isFalse);
    });

    test('istenenden çok yanlış: ilk count tanesi', () {
      final plan = ReviewPlan.build(
        mistakes: questions('y', 15),
        fill: questions('d', 5),
        count: 10,
      );
      expect(plan.mistakeCount, 10);
      expect(plan.fillCount, 0);
    });
  });
}
