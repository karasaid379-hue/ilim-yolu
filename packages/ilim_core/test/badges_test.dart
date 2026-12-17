import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/stats_support.dart';

DateTime _at(int day, [int hour = 12]) => DateTime.utc(2026, 3, day, hour);

DatedRound _dated(FinishedRound round, [DateTime? local]) =>
    DatedRound(round: round, localDay: LocalDay.of(local ?? round.finishedAt));

Map<BadgeKey, BadgeAward> _earn(
  Iterable<FinishedRound> rounds, {
  int profileId = 1,
}) => BadgeRules.firstEarned(
  rounds.map(_dated),
  profileId: profileId,
  groupOf: groupOf,
);

const BadgeKey _firstStep = (BadgeId.firstStep, '');
const BadgeKey _master = (BadgeId.streakMaster, '');
const BadgeKey _champion = (BadgeId.streakChampion, '');
const BadgeKey _week = (BadgeId.sevenDays, '');
const BadgeKey _reader = (BadgeId.patientReader, '');
const BadgeKey _ilmihal = (BadgeId.topicMaster, 'ilmihal');

/// [group] grubunda, her biri 10 sorulu beş tur: toplam 50 farklı soru,
/// [correct] doğru.
List<FinishedRound> _fifty(
  int correct, {
  String group = 'ilmihal',
  int profileId = 1,
}) => [
  for (var r = 0; r < 5; r++)
    statsRound(
      '$group-$profileId-$r',
      profileId: profileId,
      finishedAt: _at(1, r),
      items: [
        for (var i = 0; i < 10; i++)
          answer(
            i,
            id: '$group-${r * 10 + i}',
            correct: r * 10 + i < correct,
            topic: '$group.konu',
          ),
      ],
    ),
];

void main() {
  test('kodlar kalıcıdır', () {
    expect(BadgeId.values.map((b) => b.code), [
      'first_step',
      'streak_master',
      'streak_champion',
      'seven_days',
      'topic_master',
      'patient_reader',
    ]);
    expect(BadgeId.fromCode('seven_days'), BadgeId.sevenDays);
    expect(BadgeId.fromCode('yok'), isNull);
  });

  test('İlk Adım ilk olağan turla; tekrar turu sayılmaz', () {
    final earned = _earn([
      statsRound('t', source: RoundSource.review, finishedAt: _at(1)),
      statsRound('a', mode: QuizMode.untimed, finishedAt: _at(2)),
      statsRound('b', finishedAt: _at(3)),
    ]);
    expect(earned[_firstStep], (runId: 'a', at: _at(2)));
  });

  test('seri sınırları: 4/5 ve 9/10', () {
    bool has(BadgeKey key, int streak) =>
        _earn([statsRound('a', bestStreak: streak)]).containsKey(key);
    expect(has(_master, 4), isFalse);
    expect(has(_master, 5), isTrue);
    expect(has(_champion, 9), isFalse);
    expect(has(_champion, 10), isTrue);
    expect(
      _earn([statsRound('a', source: RoundSource.review, bestStreak: 10)]),
      isNot(contains(_master)),
    );
  });

  test('12 art arda doğru: sayaç 12 de kalmaz, Seri Şampiyonu', () {
    final replay = RoundScorer.replay(
      [
        for (var i = 0; i < 12; i++)
          AnswerInput(
            questionId: 'kukla-$i',
            choiceCount: 4,
            correctIndex: 0,
            chosenIndex: 0,
            answerMs: 2000,
          ),
      ],
      ScoringPolicy(guaranteePercent: 60),
      mode: QuizMode.classic,
      penalty: false,
    );
    expect(replay.summary.longestStreak, 12);
    expect(
      _earn([statsRound('a', bestStreak: replay.summary.longestStreak)]),
      contains(_champion),
    );
  });

  test('Sabırlı Okuyucu: 9 tur yetmez, 10. tur kazandırır', () {
    List<FinishedRound> untimed(int count, {int questions = 10}) => [
      for (var i = 0; i < count; i++)
        statsRound(
          'u$i',
          mode: QuizMode.untimed,
          finishedAt: _at(1, i),
          items: answers(questions),
        ),
    ];
    expect(_earn(untimed(9)), isNot(contains(_reader)));
    expect(_earn(untimed(10))[_reader], (runId: 'u9', at: _at(1, 9)));
    expect(_earn(untimed(10, questions: 9)), isNot(contains(_reader)));
  });

  group('7 Gün Serisi', () {
    FinishedRound day(int d, [String suffix = '', int hour = 12]) =>
        statsRound('g$d$suffix', finishedAt: _at(d, hour));

    test('6 gün + boşluk + 1 gün kazanmaz', () {
      final rounds = [for (var d = 1; d <= 6; d++) day(d), day(8)];
      expect(_earn(rounds), isNot(contains(_week)));
    });

    test('7 ardışık gün kazanır', () {
      final rounds = [for (var d = 1; d <= 7; d++) day(d)];
      expect(_earn(rounds)[_week], (runId: 'g7', at: _at(7)));
    });

    test('aynı gün iki tur tek gün', () {
      final rounds = [for (var d = 1; d <= 6; d++) day(d), day(6, 'b', 20)];
      expect(_earn(rounds), isNot(contains(_week)));
    });

    test('tekrar turları da gün sayılır', () {
      final rounds = [
        for (var d = 1; d <= 6; d++) day(d),
        statsRound('t', source: RoundSource.review, finishedAt: _at(7)),
      ];
      expect(_earn(rounds)[_week]!.runId, 't');
    });

    test('gece yarısı sınırı kayıttaki yerel güne göredir', () {
      Map<BadgeKey, BadgeAward> earn(DateTime sixth, DateTime seventh) =>
          BadgeRules.firstEarned(
            [
              for (var d = 1; d <= 5; d++) _dated(day(d)),
              _dated(day(6), sixth),
              _dated(day(7), seventh),
            ],
            profileId: 1,
            groupOf: groupOf,
          );
      final late = DateTime(2026, 3, 6, 23, 59, 59);
      expect(earn(late, DateTime(2026, 3, 7)), contains(_week));
      expect(
        earn(DateTime(2026, 3, 6), DateTime(2026, 3, 6, 23, 59, 59)),
        isNot(contains(_week)),
      );
    });
  });

  group('Konu Ustası', () {
    test('50 farklı soru ve %80 kazanır; 39 doğru kazanmaz', () {
      final earned = _earn(_fifty(40));
      expect(earned[_ilmihal], (runId: 'ilmihal-1-4', at: _at(1, 4)));
      expect(_earn(_fifty(39)), isNot(contains(_ilmihal)));
    });

    test('49 farklı soru yetmez', () {
      final rounds = _fifty(50).take(4).toList()
        ..add(
          statsRound(
            'son',
            finishedAt: _at(1, 4),
            items: answers(9, prefix: 'ek'),
          ),
        );
      expect(_earn(rounds), isNot(contains(_ilmihal)));
    });

    test('aynı soru 5 ya da 20 kez çözülünce bir kez sayılır', () {
      for (final times in [5, 20]) {
        final rounds = [
          for (var r = 0; r < times; r++)
            statsRound('r$r', finishedAt: _at(1, r), items: answers(10)),
        ];
        expect(_earn(rounds), isNot(contains(_ilmihal)), reason: '$times');
      }
      // 49 farklı soru + aynı sorunun tekrarları.
      final rounds = [
        ..._fifty(50).take(4),
        statsRound(
          'dokuz',
          finishedAt: _at(1, 4),
          items: answers(9, prefix: 'ek'),
        ),
        for (var r = 0; r < 5; r++)
          statsRound(
            'tekrar$r',
            finishedAt: _at(2, r),
            items: [answer(0, id: 'ilmihal-0')],
          ),
      ];
      expect(_earn(rounds), isNot(contains(_ilmihal)));
    });

    test('ilk cevap sayılır: sonradan doğru yanıtlamak değiştirmez', () {
      final rounds = [
        ..._fifty(39),
        for (final (r, round) in _fifty(50).indexed)
          statsRound('ikinci$r', finishedAt: _at(2, r), items: round.answers),
      ];
      expect(_earn(rounds), isNot(contains(_ilmihal)));
    });

    test('tekrar turlarının cevapları sayılmaz', () {
      final rounds = [
        for (final round in _fifty(50))
          statsRound(
            round.runId,
            source: RoundSource.review,
            finishedAt: round.finishedAt,
            items: round.answers,
          ),
      ];
      expect(_earn(rounds), isNot(contains(_ilmihal)));
    });

    test('üç grup ayrı ayrı kazanılır', () {
      final earned = _earn([
        ..._fifty(45),
        ..._fifty(45, group: 'iman'),
        ..._fifty(45, group: 'siyer'),
      ]);
      expect(
        earned.keys.where((k) => k.$1 == BadgeId.topicMaster).map((k) => k.$2),
        unorderedEquals(['ilmihal', 'iman', 'siyer']),
      );
    });
  });

  test('iki profilin verisi karışmaz', () {
    final rounds = [
      // Her profil 30 soru: birleşseydi 60 olurdu.
      ..._fifty(50).take(3),
      ..._fifty(50, profileId: 2).take(3),
      for (var d = 1; d <= 4; d++) statsRound('p1-$d', finishedAt: _at(d)),
      for (var d = 5; d <= 7; d++)
        statsRound('p2-$d', profileId: 2, finishedAt: _at(d)),
    ];
    for (final profile in [1, 2]) {
      final earned = _earn(rounds, profileId: profile);
      expect(earned, isNot(contains(_ilmihal)));
      expect(earned, isNot(contains(_week)));
    }
  });

  test('kazandıran tur girdi sırasından bağımsız; eşit anda runId', () {
    final rounds = [
      statsRound('b', finishedAt: _at(1), bestStreak: 5),
      statsRound('a', finishedAt: _at(1), bestStreak: 5),
      statsRound('c', finishedAt: _at(2), bestStreak: 5),
    ];
    expect(_earn(rounds)[_master]!.runId, 'a');
    expect(_earn(rounds.reversed)[_master]!.runId, 'a');
  });
}
