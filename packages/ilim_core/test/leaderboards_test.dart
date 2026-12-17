import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/stats_support.dart';

/// Çarşamba, 2026-03-11.
final _now = DateTime.utc(2026, 3, 11, 12);

List<ScoreEntry> _scores(
  List<FinishedRound> rounds, [
  BoardFilter filter = const BoardFilter(),
]) => ScoreBoard.rank(rounds, filter: filter, now: _now, groupOf: groupOf);

List<FastestEntry> _fastest(
  List<FinishedRound> rounds, [
  BoardFilter filter = const BoardFilter(),
]) => FastestBoard.rank(rounds, filter: filter, now: _now, groupOf: groupOf);

/// İlmihal grubunda [filtered] doğrusu [ms] süren 10 soruluk tur; kalan
/// doğrular İman grubunda.
FinishedRound _speed(
  String runId, {
  required int profileId,
  required int filtered,
  required int ms,
  DateTime? finishedAt,
}) => statsRound(
  runId,
  profileId: profileId,
  finishedAt: finishedAt,
  items: [
    for (var i = 0; i < 10; i++)
      answer(
        i,
        ms: i < filtered ? ms : 1000,
        topic: i < filtered ? 'ilmihal.namaz' : 'iman.melekler',
      ),
  ],
);

void main() {
  const ilmihal = BoardFilter(groupIds: {'ilmihal'});

  group('ScoreBoard', () {
    test('profil başına toplam; eşit puan aynı sıra', () {
      final entries = _scores([
        statsRound('a', profileId: 3, items: answers(2)),
        statsRound('b', profileId: 2, items: answers(1)),
        statsRound('c', profileId: 2, items: answers(1)),
        statsRound('d', profileId: 1, items: answers(1)),
      ]);
      expect(entries, const [
        ScoreEntry(profileId: 2, score: 180, rank: 1),
        ScoreEntry(profileId: 3, score: 180, rank: 1),
        ScoreEntry(profileId: 1, score: 90, rank: 3),
      ]);
      expect(entries.first.hashCode, entries.first.hashCode);
      expect(entries.first.toString(), 'ScoreEntry(1. profil 2: 180)');
    });

    test('tekrar ve süresiz tur sıralamaya ve genel puana girmez', () {
      final rounds = [
        statsRound('a', items: answers(2)),
        statsRound('b', source: RoundSource.review),
        statsRound('c', mode: QuizMode.untimed),
        statsRound('d', mode: QuizMode.relaxed, items: answers(1)),
        statsRound('e', profileId: 2, mode: QuizMode.untimed),
      ];
      expect(_scores(rounds), const [
        ScoreEntry(profileId: 1, score: 270, rank: 1),
      ]);
      expect(profileScore(rounds, profileId: 1), 270);
      expect(profileScore(rounds, profileId: 2), 0);
    });

    test('haftalık pencere Pazartesi 00:00 İstanbul', () {
      final rounds = [
        statsRound(
          'eski',
          finishedAt: DateTime.utc(2026, 3, 8, 20, 59, 59),
          items: answers(3),
        ),
        statsRound(
          'yeni',
          finishedAt: DateTime.utc(2026, 3, 8, 21),
          items: answers(1),
        ),
      ];
      expect(
        _scores(rounds, const BoardFilter(period: BoardPeriod.week)),
        const [ScoreEntry(profileId: 1, score: 90, rank: 1)],
      );
      expect(_scores(rounds).single.score, 360);
    });

    test('karışık konu turunda puan gruplara cevap bazında dağılır', () {
      final round = statsRound(
        'a',
        items: [
          answer(0, points: 91, bonus: 0),
          answer(1, topic: 'iman.melekler', points: 80, bonus: 3),
          answer(2, topic: 'siyer.mekke', points: 96, bonus: 6),
          // Eski cevap: konusu yok; konu filtresine girmez.
          answer(3, topic: null, points: 50),
        ],
      );
      int score(String group) =>
          _scores([round], BoardFilter(groupIds: {group})).single.score;
      expect(score('ilmihal'), 91);
      expect(score('iman'), 83);
      expect(score('siyer'), 102);
      // Çoklu seçim: seçili grupların payları toplanır; boş küme = Tümü.
      int multi(Set<String> groups) =>
          _scores([round], BoardFilter(groupIds: groups)).single.score;
      expect(multi({'ilmihal', 'iman'}), 91 + 83);
      expect(multi({'iman', 'siyer', 'risale'}), 83 + 102);
      expect(multi({'ilmihal'}), score('ilmihal'));
      expect(multi(const {}), round.totalScore);
      expect(_scores([round]).single.score, round.totalScore);
      expect(
        _scores([round], const BoardFilter(groupIds: {'risale'})),
        isEmpty,
      );
    });

    test('zorluk soru bazında; Karışık yalnız Karışık ayarlı turlar', () {
      final rounds = [
        statsRound(
          'karisik',
          items: [
            answer(0, points: 90),
            answer(1, difficulty: Difficulty.hard, points: 70),
          ],
        ),
        statsRound(
          'kolay',
          profileId: 2,
          difficulty: Difficulty.easy,
          items: [answer(0, points: 60)],
        ),
      ];
      expect(
        _scores(rounds, const BoardFilter(difficulty: DifficultyFilter.easy)),
        const [
          ScoreEntry(profileId: 1, score: 90, rank: 1),
          ScoreEntry(profileId: 2, score: 60, rank: 2),
        ],
      );
      expect(
        _scores(rounds, const BoardFilter(difficulty: DifficultyFilter.hard)),
        const [ScoreEntry(profileId: 1, score: 70, rank: 1)],
      );
      expect(
        _scores(rounds, const BoardFilter(difficulty: DifficultyFilter.medium)),
        isEmpty,
      );
      expect(
        _scores(rounds, const BoardFilter(difficulty: DifficultyFilter.mixed)),
        const [ScoreEntry(profileId: 1, score: 160, rank: 1)],
      );
    });

    test('filtre toplamı eksiye düşen turu sıfır sayar', () {
      final round = statsRound(
        'a',
        items: [
          answer(0, correct: false, points: -33),
          answer(1, topic: 'iman.melekler', points: 90),
        ],
      );
      expect(_scores([round], ilmihal).single.score, 0);
      expect(_scores([round]).single.score, 57);
    });

    test('filtre eşitliği ve metni', () {
      expect(ilmihal, const BoardFilter(groupIds: {'ilmihal'}));
      expect(
        ilmihal.hashCode,
        const BoardFilter(groupIds: {'ilmihal'}).hashCode,
      );
      expect(ilmihal.toString(), 'BoardFilter(allTime, ilmihal, all)');
      expect(
        const BoardFilter(groupIds: {'iman', 'ilmihal'}),
        const BoardFilter(groupIds: {'ilmihal', 'iman'}),
      );
      expect(
        const BoardFilter(groupIds: {'iman', 'ilmihal'}).hashCode,
        const BoardFilter(groupIds: {'ilmihal', 'iman'}).hashCode,
      );
      expect(
        const BoardFilter(groupIds: {'iman', 'ilmihal'}).toString(),
        'BoardFilter(allTime, ilmihal+iman, all)',
      );
      expect(const BoardFilter().filtersAnswers, isFalse);
      expect(
        const BoardFilter(difficulty: DifficultyFilter.mixed).filtersAnswers,
        isFalse,
      );
    });
  });

  group('FastestBoard', () {
    test('çoklu konu: seçili grupların doğruları birlikte ortancalanır', () {
      final round = _speed('a', profileId: 1, filtered: 5, ms: 4000);
      final both = _fastest([
        round,
      ], const BoardFilter(groupIds: {'ilmihal', 'iman'}));
      expect(both.single.correctCount, 10);
      expect(_fastest([round], ilmihal).single.correctCount, 5);
      expect(_fastest([round]).single.correctCount, 10);
    });

    test('İlmihal filtresi: A 5/4 sn, B 4/3 sn, C 5/3 sn → C, A, B', () {
      final entries = _fastest([
        _speed('A', profileId: 1, filtered: 5, ms: 4000),
        _speed('B', profileId: 2, filtered: 4, ms: 3000),
        _speed('C', profileId: 3, filtered: 5, ms: 3000),
      ], ilmihal);
      expect(entries.map((e) => e.runId), ['C', 'A', 'B']);
      expect(entries.map((e) => e.rank), [1, 2, 3]);
      expect(entries.map((e) => e.correctCount), [5, 5, 4]);
      expect(entries.map((e) => e.medianMs), [3000, 4000, 3000]);
    });

    test('eşit doğru ve ortanca: eski bitiş, sonra runId', () {
      final early = DateTime.utc(2026, 3, 1);
      final entries = _fastest([
        _speed('z', profileId: 1, filtered: 10, ms: 2000, finishedAt: early),
        _speed('b', profileId: 2, filtered: 10, ms: 2000, finishedAt: _now),
        _speed('a', profileId: 3, filtered: 10, ms: 2000, finishedAt: _now),
      ]);
      expect(entries.map((e) => e.runId), ['z', 'a', 'b']);
    });

    test('filtreye uyan 2 den az doğru: o filtrede tablo dışı', () {
      final one = _speed('a', profileId: 1, filtered: 1, ms: 2000);
      final two = _speed('b', profileId: 2, filtered: 2, ms: 2000);
      expect(_fastest([one, two], ilmihal).map((e) => e.runId), ['b']);
      expect(_fastest([one, two]), hasLength(2));
    });

    test('profil başına en iyi tur aynı karşılaştırıcıyla', () {
      final entries = _fastest([
        _speed('hizli-az', profileId: 1, filtered: 4, ms: 1500),
        _speed('yavas-cok', profileId: 1, filtered: 5, ms: 5000),
      ], ilmihal);
      expect(entries.single.runId, 'yavas-cok');
    });

    test('süresiz, tekrar, ara verilmiş ve 7 doğrulu tur girmez', () {
      expect(
        _fastest([
          statsRound('a', mode: QuizMode.untimed),
          statsRound('b', source: RoundSource.review),
          statsRound('c', paused: true),
          statsRound('d', items: answers(7, wrong: 3)),
        ]),
        isEmpty,
      );
    });

    test('ortanca yalnız doğru cevaplardan; satır eşitliği', () {
      final round = statsRound(
        'a',
        items: [
          for (var i = 0; i < 10; i++)
            answer(i, correct: i < 8, ms: i < 8 ? 2000 + i * 100 : 9000),
        ],
      );
      final entry = _fastest([round]).single;
      expect(entry.correctCount, 8);
      expect(entry.medianMs, 2350);
      expect(entry, _fastest([round]).single);
      expect(entry.hashCode, _fastest([round]).single.hashCode);
      expect(entry.toString(), contains('8 doğru, 2350 ms'));
    });

    test('haftalık pencere ve Karışık zorluk filtresi', () {
      final old = statsRound('eski', finishedAt: DateTime.utc(2026, 3, 1));
      final easy = statsRound(
        'kolay',
        profileId: 2,
        difficulty: Difficulty.easy,
      );
      expect(
        _fastest([
          old,
          easy,
        ], const BoardFilter(period: BoardPeriod.week)).map((e) => e.runId),
        ['kolay'],
      );
      expect(
        _fastest(
          [old, easy],
          const BoardFilter(difficulty: DifficultyFilter.mixed),
        ).map((e) => e.runId),
        ['eski'],
      );
    });
  });
}
