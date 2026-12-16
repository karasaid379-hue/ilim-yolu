/// `FinishedRound.fromSummary`: motorun özetini kayda çevirir (A4 P4, K5,
/// karar 11, 15, 16).
///
/// Beklenen imza (uygulayıcı bunu sağlar):
///
/// ```dart
/// FinishedRound.fromSummary(
///   RoundSummary summary, RoundConfig config, ScoringPolicy policy, {
///   required int profileId, required String runId, required String packVersion,
///   required DateTime startedAt, required DateTime finishedAt,
///   required Iterable<RoundAnswerRecord> answers,
/// })
/// ```
///
/// Eşleme tek yerde yapılır: `timeoutCount → lateCount`, `longestStreak →
/// bestStreak`, `wasPaused → paused`, `config.timeMode → mode`,
/// `config.penalty → penaltyEnabled`; puanlama ayarı `policy`'den okunur
/// (`config.agePreset`'ten değil). `questionCount` oynanan soru sayısıdır
/// (cevap sayısı = bar kapasitesi / 100), `config.questionCount` değil: paket
/// daha az soru verdiyse kayıt gerçeği yazar.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/finished_round_support.dart';
import 'support/round_harness.dart';
import 'support/scoring_vectors.dart';

final _start = DateTime.utc(2026, 12, 15, 9);
final _end = DateTime.utc(2026, 12, 15, 9, 4, 30);

FinishedRound _from(
  RoundSummary summary,
  RoundConfig config,
  ScoringPolicy policy,
  List<QuestionOutcome> outcomes, {
  int profileId = 7,
  String runId = 'tur-1',
}) => FinishedRound.fromSummary(
  summary,
  config,
  policy,
  profileId: profileId,
  runId: runId,
  packVersion: '1.2.3',
  startedAt: _start,
  finishedAt: _end,
  answers: answersFromOutcomes(outcomes),
);

/// 10 soru: 3 doğru, 4 yanlış (3 şıkta 4. şık: ceza 33), 3 süre doldu.
/// Her sayı birbirinden farklı: yer değiştirme hatası yakalansın diye.
List<QuestionOutcome> _mixedOutcomes() => [
  outcome(0, AnswerResult.correct, points: 100, streakAfter: 1, ms: 800),
  outcome(
    1,
    AnswerResult.correct,
    points: 96,
    bonus: 3,
    streakAfter: 2,
    ms: 2000,
  ),
  outcome(
    2,
    AnswerResult.correct,
    points: 80,
    bonus: 6,
    streakAfter: 3,
    ms: 4000,
  ),
  outcome(3, AnswerResult.wrong, penalty: 33, ms: 3000),
  outcome(4, AnswerResult.wrong, penalty: 33, ms: 5000),
  outcome(5, AnswerResult.timeout),
  outcome(6, AnswerResult.timeout),
  outcome(7, AnswerResult.wrong, penalty: 33, ms: 7000),
  outcome(8, AnswerResult.wrong, penalty: 33, ms: 9000),
  outcome(9, AnswerResult.timeout),
];

RoundSummary _summaryOf(
  List<QuestionOutcome> outcomes, {
  bool paused = false,
}) => RoundSummary.fromOutcomes(
  outcomes,
  questionCount: outcomes.length,
  wasPaused: paused,
);

void main() {
  group('alan eşlemesi', () {
    final outcomes = _mixedOutcomes();
    final summary = _summaryOf(outcomes, paused: true);
    final config = configFor(
      preset: AgePreset.thirteenAndUp,
      penalty: true,
      mode: QuizMode.relaxed,
      source: RoundSource.review,
      difficulty: Difficulty.hard,
      topics: SelectedTopics(['iman.melekler', 'ilmihal.namaz']),
    );
    final policy = ScoringPolicy.forPreset(AgePreset.thirteenAndUp);

    test(
      'ön koşul: özet beklenen sayıları taşır (testin kendi doğrulaması)',
      () {
        expect(summary.rawScore, 144); // 276 − 132
        expect(summary.penaltyPoints, 132);
        expect(summary.streakBonus, 9);
        expect(summary.totalScore, 153);
        expect(summary.barCapacity, 1000);
        expect(summary.correctCount, 3);
        expect(summary.wrongCount, 4);
        expect(summary.timeoutCount, 3);
        expect(summary.longestStreak, 3);
        expect(summary.averageResponseMs, 4400);
        expect(summary.medianCorrectMs, 2000);
        expect(summary.wasPaused, isTrue);
      },
    );

    test('özet sayıları doğru alana gider (timeout→late, longest→best)', () {
      final round = _from(summary, config, policy, outcomes);

      expect(round.rawScore, 144);
      expect(round.streakBonus, 9);
      expect(round.totalScore, 153);
      expect(round.barCapacity, 1000);
      expect(round.penaltyPoints, 132);
      expect(round.correctCount, 3);
      expect(round.wrongCount, 4);
      expect(round.lateCount, 3);
      expect(round.bestStreak, 3);
      expect(round.averageResponseMs, 4400);
      expect(round.medianCorrectMs, 2000);
      expect(round.paused, isTrue);
    });

    test('tur ayarı ve kimlik alanları', () {
      final round = _from(
        summary,
        config,
        policy,
        outcomes,
        profileId: 42,
        runId: 'tur-xyz',
      );

      expect(round.runId, 'tur-xyz');
      expect(round.profileId, 42);
      expect(round.topicIds, {'iman.melekler', 'ilmihal.namaz'});
      expect(round.difficulty, Difficulty.hard);
      expect(round.mode, QuizMode.relaxed);
      expect(round.source, RoundSource.review);
      expect(round.penaltyEnabled, isTrue);
      expect(round.packVersion, '1.2.3');
      expect(round.startedAt, _start);
      expect(round.finishedAt, _end);
      expect(round.questionCount, 10);
    });

    test('puanlama ayarı politikadan: sürüm, c, adım, tavan (karar 15)', () {
      final round = _from(summary, config, policy, outcomes);

      expect(round.scoringVersion, ScoringPolicy.version);
      expect(round.scoringVersion, 2);
      expect(round.guaranteePercent, 60);
      expect(round.streakStep, 3);
      expect(round.streakCap, 5);
    });

    test('garanti payı politikadan okunur, config.agePreset\'ten değil', () {
      // Ön ayar 13+ (c=60) ama politika 75: kayıt politikayı yazar.
      final round = _from(
        summary,
        config,
        ScoringPolicy(guaranteePercent: 75),
        outcomes,
      );
      expect(round.guaranteePercent, 75);
    });

    test('her ön ayarın c değeri: 10 yaş ve altı 80, ötesi 60', () {
      for (final preset in AgePreset.values) {
        final round = _from(
          summary,
          configFor(preset: preset),
          ScoringPolicy.forPreset(preset),
          outcomes,
        );
        expect(
          round.guaranteePercent,
          preset == AgePreset.upToTen ? 80 : 60,
          reason: preset.name,
        );
        expect(round.scoringVersion, 2, reason: preset.name);
      }
    });

    test('eksi puan bayrağı config.penalty\'den; 13 yaş altında kapalı', () {
      for (final preset in AgePreset.values) {
        for (final requested in [true, false]) {
          final cfg = configFor(preset: preset, penalty: requested);
          final round = _from(
            summary,
            cfg,
            ScoringPolicy.forPreset(preset),
            outcomes,
          );
          // RoundConfig, 13 yaş altında isteği kapatır; kayıt onu yazar.
          expect(round.penaltyEnabled, cfg.penalty, reason: preset.name);
          expect(
            round.penaltyEnabled,
            requested && preset == AgePreset.thirteenAndUp,
            reason: preset.name,
          );
        }
      }
    });

    test('her süre kipi ve kaynak kayda geçer', () {
      for (final mode in QuizMode.values) {
        for (final source in RoundSource.values) {
          final round = _from(
            summary,
            configFor(mode: mode, source: source),
            policy,
            outcomes,
          );
          expect(round.mode, mode);
          expect(round.source, source);
        }
      }
    });

    test('karışık konu: topicIds boş küme; ayar profil kimliği taşımaz', () {
      final round = _from(summary, configFor(), policy, outcomes);
      expect(round.topicIds, isEmpty);
      // profileId RoundConfig'te yok; ayrı parametre ve her çağrıda serbest.
      expect(
        _from(summary, configFor(), policy, outcomes, profileId: 1).profileId,
        1,
      );
      expect(
        _from(summary, configFor(), policy, outcomes, profileId: 2).profileId,
        2,
      );
    });

    test('cevaplar olduğu gibi geçer; liste ve konu kümesi değiştirilemez', () {
      final round = _from(summary, config, policy, outcomes);

      expect(round.answers, answersFromOutcomes(outcomes));
      expect(round.answers, hasLength(10));
      expect(() => round.answers.clear(), throwsUnsupportedError);
      expect(() => round.topicIds.clear(), throwsUnsupportedError);
    });

    test('verilen cevap listesi sonradan değişirse kayıt etkilenmez', () {
      final answers = answersFromOutcomes(outcomes);
      final round = FinishedRound.fromSummary(
        summary,
        config,
        policy,
        profileId: 7,
        runId: 'tur-1',
        packVersion: '1.2.3',
        startedAt: _start,
        finishedAt: _end,
        answers: answers,
      );

      answers.removeLast();

      expect(round.answers, hasLength(10));
    });

    test('ara verilmemiş tur paused = false', () {
      final round = _from(_summaryOf(outcomes), config, policy, outcomes);
      expect(round.paused, isFalse);
    });
  });

  group('eksi puan ve boş değerler', () {
    final policy = ScoringPolicy.forPreset(AgePreset.thirteenAndUp);

    test('hepsi yanlış (eksi puan açık): ham negatif saklanır, toplam 0', () {
      final outcomes = [
        for (var i = 0; i < 10; i++)
          outcome(i, AnswerResult.wrong, penalty: 33, ms: 2000),
      ];
      final round = _from(
        _summaryOf(outcomes),
        configFor(penalty: true),
        policy,
        outcomes,
      );

      expect(round.rawScore, -330);
      expect(round.penaltyPoints, 330);
      expect(round.streakBonus, 0);
      expect(round.totalScore, 0);
      expect(round.penaltyEnabled, isTrue);
    });

    test('ham −20 + bonus 15: ham negatif kalır, toplam 0 (karar 11)', () {
      const summary = RoundSummary(
        rawScore: -20,
        streakBonus: 15,
        penaltyPoints: 120,
        totalScore: 0,
        barCapacity: 1000,
        questionCount: 10,
        overflow: 0,
        correctCount: 5,
        wrongCount: 5,
        timeoutCount: 0,
        longestStreak: 5,
        stars: 0,
        averageResponseMs: 1500,
        medianCorrectMs: 1400,
        wasPaused: false,
      );
      final round = _from(summary, configFor(penalty: true), policy, const []);

      expect(round.rawScore, -20);
      expect(round.streakBonus, 15);
      expect(round.penaltyPoints, 120);
      expect(round.totalScore, 0);
      expect(round.questionCount, 10);
    });

    test('soru sayısı özetten gelir, kapasiteden geri türetilmez', () {
      // Kapasite kuralı değişse de (ör. soru başına farklı kapasite) kayıt
      // oynanan soru sayısını yazar.
      const summary = RoundSummary(
        rawScore: 300,
        streakBonus: 0,
        penaltyPoints: 0,
        totalScore: 300,
        barCapacity: 1000,
        questionCount: 7,
        overflow: 0,
        correctCount: 3,
        wrongCount: 4,
        timeoutCount: 0,
        longestStreak: 1,
        stars: 1,
        averageResponseMs: 1500,
        medianCorrectMs: 1400,
        wasPaused: false,
      );
      final round = _from(summary, configFor(), policy, const []);
      expect(round.questionCount, 7);
      expect(round.barCapacity, 1000);
    });

    test('ceza ham puandan zaten düşülmüştür; toplamaya ikinci kez girmez', () {
      final outcomes = _mixedOutcomes();
      final round = _from(
        _summaryOf(outcomes),
        configFor(penalty: true),
        policy,
        outcomes,
      );

      // 276 doğru puanı − 132 ceza = 144; toplam = 144 + 9, ceza bir daha değil.
      expect(round.rawScore, 144);
      expect(round.totalScore, round.rawScore + round.streakBonus);
      expect(round.penaltyPoints, isNonNegative);
    });

    test('hepsi süre doldu: ortalama ve ortanca süre null', () {
      final outcomes = [
        for (var i = 0; i < 10; i++) outcome(i, AnswerResult.timeout),
      ];
      final round = _from(_summaryOf(outcomes), configFor(), policy, outcomes);

      expect(round.averageResponseMs, isNull);
      expect(round.medianCorrectMs, isNull);
      expect(round.lateCount, 10);
      expect(round.correctCount, 0);
      expect(round.rawScore, 0);
      expect(round.totalScore, 0);
      expect(round.penaltyPoints, 0);
    });

    test('hiç doğru yok ama yanlış var: ortanca null, ortalama dolu', () {
      final outcomes = [
        outcome(0, AnswerResult.wrong, ms: 3000),
        outcome(1, AnswerResult.wrong, ms: 5000),
        outcome(2, AnswerResult.timeout),
      ];
      final round = _from(
        _summaryOf(outcomes),
        configFor(questionCount: 3),
        policy,
        outcomes,
      );

      expect(round.medianCorrectMs, isNull);
      expect(round.averageResponseMs, 4000);
    });

    test('paket istenenden az soru verdi: soru sayısı oynanan sayıdır', () {
      // Ayar 10 soru diyor (availableCount 10) ama motor 7 soruyla oynadı;
      // kapasite 700. Kayıt gerçeği yazar.
      final outcomes = [
        for (var i = 0; i < 7; i++)
          outcome(
            i,
            AnswerResult.correct,
            points: 100,
            streakAfter: i + 1,
            ms: 500,
          ),
      ];
      final summary = _summaryOf(outcomes);
      final round = _from(summary, configFor(), policy, outcomes);

      expect(summary.barCapacity, 700);
      expect(round.barCapacity, 700);
      expect(round.questionCount, 7);
      expect(round.answers, hasLength(7));
    });
  });

  group('A, B, C örnekleri: motor → özet → kayıt (docs/03)', () {
    final examples = {
      for (final e in vectorList('examples')) e['name']! as String: e,
    };

    FinishedRound play(String name) {
      final example = examples[name]!;
      final preset = AgePreset.values.byName(example['preset']! as String);
      final h = RoundHarness(
        preset: preset,
        mode: QuizMode.values.byName(example['mode']! as String),
      );
      h.playAll(
        stepsFrom(
          (example['steps']! as List<Object?>).cast<Map<String, Object?>>(),
        ),
      );
      expect(h.phase, RoundPhase.finished);
      return _from(
        h.engine.summary,
        h.config,
        h.engine.policy,
        h.engine.outcomes,
      );
    }

    void expectExample(String name, int raw, int bonus, int total, int c) {
      final example = examples[name]!;
      final expected = example['expected']! as Map<String, Object?>;
      final round = play(name);

      expect(round.rawScore, raw);
      expect(round.streakBonus, bonus);
      expect(round.totalScore, total);
      expect(round.guaranteePercent, c);
      expect(round.scoringVersion, 2);
      expect(round.barCapacity, expected['barCapacity']);
      expect(round.correctCount, expected['correctCount']);
      expect(round.wrongCount, expected['wrongCount']);
      expect(round.lateCount, expected['timeoutCount']);
      expect(round.bestStreak, expected['longestStreak']);
      expect(round.penaltyPoints, expected['penaltyPoints']);
      expect(round.averageResponseMs, expected['averageResponseMs']);
      expect(round.medianCorrectMs, expected['medianCorrectMs']);
      expect(round.penaltyEnabled, isFalse);
      expect(round.paused, isFalse);
      expect(round.questionCount, 10);
    }

    test(
      'Örnek A (c=60): 694 + 21 = 715',
      () => expectExample('A', 694, 21, 715, 60),
    );

    test(
      'Örnek B (c=80): 747 + 21 = 768',
      () => expectExample('B', 747, 21, 768, 80),
    );

    test('Kusursuz tur C: 1.000 + 105 = 1.105; toplam kapasiteyi aşar', () {
      expectExample('C', 1000, 105, 1105, 60);
      expect(play('C').totalScore, greaterThan(play('C').barCapacity));
    });

    test('turda ara verildiyse kayıt paused = true; donma işaret koymaz', () {
      RoundHarness run({required bool pauseNotFreeze}) {
        final h = RoundHarness();
        h.enterAsking();
        if (pauseNotFreeze) {
          h.pause();
          h.resume();
        } else {
          h.freeze();
          h.unfreeze();
        }
        h.correctAt(500);
        h.finishFeedback();
        h.playAll(List.filled(9, const Step.correct(500)));
        return h;
      }

      for (final pause in [true, false]) {
        final h = run(pauseNotFreeze: pause);
        final round = _from(
          h.engine.summary,
          h.config,
          h.engine.policy,
          h.engine.outcomes,
        );
        expect(round.paused, pause, reason: pause ? 'pause' : 'freeze');
      }
    });
  });

  group('değer eşitliği', () {
    test('aynı alanlar aynı tur; yeni alanların her biri eşitliğe girer', () {
      expect(directRound(), directRound());
      expect(directRound().hashCode, directRound().hashCode);

      final variants = <String, FinishedRound>{
        'scoringVersion': directRound(scoringVersion: 3),
        'penaltyPoints': directRound(penaltyPoints: 67),
        'averageResponseMs': directRound(averageResponseMs: 4322),
        'averageResponseMs null': directRound(averageResponseMs: null),
        'guaranteePercent': directRound(guaranteePercent: 60),
        'guaranteePercent null': directRound(guaranteePercent: null),
        'penaltyEnabled': directRound(penaltyEnabled: false),
        'streakStep': directRound(streakStep: 4),
        'streakCap': directRound(streakCap: 6),
        // Eski alanlar da eşitlikte kalır.
        'lateCount': directRound(lateCount: 4),
        'bestStreak': directRound(bestStreak: 6),
        'mode': directRound(mode: QuizMode.classic),
        'rawScore': directRound(rawScore: -5, totalScore: 0, streakBonus: 4),
      };
      for (final entry in variants.entries) {
        expect(entry.value, isNot(directRound()), reason: entry.key);
      }
    });

    test('toString kişisel veri ve puan ayarı sızdırmaz', () {
      expect(directRound(runId: 'run-9').toString(), 'FinishedRound(run-9)');
    });
  });
}
