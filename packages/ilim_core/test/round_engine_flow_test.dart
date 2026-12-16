/// Yarışma motoru: akış (geri sayım, okuma evresi, doğru, yanlış, süre
/// doldu, seri, son soru, A/B/C yeniden oynatma, özet, bar olayları).
///
/// Zaman yalnızca elle ilerletilen sahte monotonik saatle ölçülür; gerçek
/// bekleme ve `DateTime.now` yoktur. Puan beklentileri
/// `docs/03-puanlama-ve-siralama.md` ve `scoring_v2_vectors.json` ile birebirdir.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/round_harness.dart';
import 'support/scoring_vectors.dart';

AnswerResolved _resolved(List<RoundEvent> events) =>
    events.ofKind<AnswerResolved>().single;

QuestionOutcome _outcome(List<RoundEvent> events) => _resolved(events).outcome;

void main() {
  group('RoundTimings', () {
    test('varsayılanlar: geri sayım 3 × 1000 ms, geri bildirim 1300 ms', () {
      const timings = RoundTimings();
      expect(timings.countdownSteps, 3);
      expect(timings.countdownStep, const Duration(milliseconds: 1000));
      expect(timings.feedbackHold, const Duration(milliseconds: 1300));
    });

    test('ayarlanabilir', () {
      const timings = RoundTimings(
        countdownSteps: 2,
        countdownStep: Duration(milliseconds: 500),
        feedbackHold: Duration(milliseconds: 200),
      );
      expect(timings.countdownSteps, 2);
      expect(timings.countdownStep, const Duration(milliseconds: 500));
      expect(timings.feedbackHold, const Duration(milliseconds: 200));
    });
  });

  group('başlangıç ve geri sayım', () {
    test('başlamadan önce: evre notStarted, süre yok, özet sıfır', () {
      final h = RoundHarness();
      expect(h.phase, RoundPhase.notStarted);
      expect(h.engine.nextDeadline, isNull);
      expect(h.engine.outcomes, isEmpty);
      final s = h.engine.summary;
      expect(s.rawScore, 0);
      expect(s.streakBonus, 0);
      expect(s.totalScore, 0);
      expect(s.barCapacity, 1000);
      expect(s.correctCount + s.wrongCount + s.timeoutCount, 0);
      expect(s.wasPaused, isFalse);
    });

    test('start: geri sayım 3 ile başlar, ilk sınır 1 sn sonra', () {
      final h = RoundHarness(startAt: const Duration(seconds: 5));
      final events = h.start();
      expect(events, [isA<CountdownStep>().having((e) => e.step, 'step', 3)]);
      expect(h.phase, RoundPhase.countdown);
      expect(h.engine.nextDeadline, const Duration(seconds: 6));
    });

    test('3 → 2 → 1 → ilk soru; her adım tam 1000 ms', () {
      final h = RoundHarness();
      h.start();

      // Sınırdan 1 ms önce hiçbir şey olmaz.
      h.clock.setTo(const Duration(milliseconds: 999));
      expect(h.tick(), isEmpty);
      expect(h.phase, RoundPhase.countdown);

      h.clock.setTo(const Duration(milliseconds: 1000));
      expect(h.tick(), [isA<CountdownStep>().having((e) => e.step, 'step', 2)]);
      expect(h.engine.nextDeadline, const Duration(milliseconds: 2000));

      h.clock.setTo(const Duration(milliseconds: 2000));
      expect(h.tick(), [isA<CountdownStep>().having((e) => e.step, 'step', 1)]);
      expect(h.engine.nextDeadline, const Duration(milliseconds: 3000));

      h.clock.setTo(const Duration(milliseconds: 2999));
      expect(h.tick(), isEmpty);

      h.clock.setTo(const Duration(milliseconds: 3000));
      expect(h.tick(), [
        isA<AskingStarted>().having((e) => e.index, 'index', 0),
      ]);
      expect(h.phase, RoundPhase.asking);
      // 11 yaş ve üstü, sesli okuma kapalı: okuma evresi yok.
      expect(h.engine.nextDeadline, const Duration(milliseconds: 13000));
      expect(h.askStart, const Duration(milliseconds: 3000));
    });

    test('özel süreler: 2 adım × 500 ms, geri bildirim 200 ms', () {
      final h = RoundHarness(
        timings: const RoundTimings(
          countdownSteps: 2,
          countdownStep: Duration(milliseconds: 500),
          feedbackHold: Duration(milliseconds: 200),
        ),
      );
      expect(h.start(), [
        isA<CountdownStep>().having((e) => e.step, 'step', 2),
      ]);
      expect(h.engine.nextDeadline, const Duration(milliseconds: 500));
      h.tickAtDeadline();
      expect(h.engine.nextDeadline, const Duration(milliseconds: 1000));
      h.tickAtDeadline();
      expect(h.phase, RoundPhase.asking);
      h.correctAt(100);
      expect(
        h.engine.nextDeadline,
        h.clock.now + const Duration(milliseconds: 200),
      );
    });

    test('ikinci start() turu yeniden başlatmaz', () {
      final h = RoundHarness();
      h.start();
      h.clock.setTo(const Duration(milliseconds: 1500));
      expect(h.start(), isEmpty);
      expect(h.phase, RoundPhase.countdown);
      expect(h.engine.nextDeadline, const Duration(milliseconds: 1000));
    });

    test('geri sayım sırasında puan saati çalışmaz', () {
      final h = RoundHarness();
      h.enterAsking();
      // Cevap evresinin başı = geri sayımın bittiği an (3 sn); cevap süresi
      // oradan ölçülür.
      final events = h.correctAt(0);
      expect(_outcome(events).answerMs, 0);
      expect(_outcome(events).points, 100);
    });
  });

  group('okuma evresi: kimde açılır (karar 1 ve 8)', () {
    for (final mode in QuizMode.values) {
      test('10 yaş ve altı, ${mode.name} modda her zaman açılır', () {
        final h = RoundHarness(preset: AgePreset.upToTen, mode: mode);
        h.start();
        h.tickAtDeadline();
        h.tickAtDeadline();
        final events = h.tickAtDeadline();
        expect(events, [
          isA<ReadingStarted>().having((e) => e.index, 'index', 0),
        ]);
        expect(h.phase, RoundPhase.reading);
      });
    }

    test(
      'süresizde de okuma süresi formülle hesaplanır, Hazırım ile geçilir',
      () {
        final h = RoundHarness(
          preset: AgePreset.upToTen,
          mode: QuizMode.untimed,
          questions: questionsWith(10, {0: sizedQuestion(0, 60)}),
        );
        h.start();
        h.tickAtDeadline();
        h.tickAtDeadline();
        final events = h.tickAtDeadline();
        expect(
          events.ofKind<ReadingStarted>().single.duration,
          const Duration(seconds: 6),
        );
        expect(h.engine.nextDeadline, h.clock.now + const Duration(seconds: 6));
        h.clock.advanceMs(1000);
        expect(h.ready(), [isA<AskingStarted>()]);
        expect(h.phase, RoundPhase.asking);
        // Süresiz: cevap süresi sınırı yok.
        expect(h.engine.nextDeadline, isNull);
      },
    );

    test('1–3 yaş varsayılan ayarlarıyla (süresiz) okuma evresi görünür', () {
      final rules = AgeRules.forAge(2);
      expect(rules.band, AgeBand.guided);
      expect(rules.defaultTimeMode, QuizMode.untimed);
      final config = RoundConfig(
        topics: TopicSelection.mixed,
        difficulty: Difficulty.mixed,
        requestedCount: 10,
        availableCount: 10,
        timeMode: rules.defaultTimeMode,
        penalty: false,
        level: rules.contentLevel,
        agePreset: rules.preset,
      );
      final h = RoundHarness(config: config);
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      final events = h.tickAtDeadline();
      expect(events, [isA<ReadingStarted>()]);
      expect(h.phase, RoundPhase.reading);
      // Okuma sonrası süresiz cevap: 25 sn bile 100 puan.
      h.ready();
      final answered = h.correctAt(25000);
      expect(_outcome(answered).points, 100);
      expect(_outcome(answered).answerMs, 25000);
    });

    for (final preset in [AgePreset.elevenToTwelve, AgePreset.thirteenAndUp]) {
      test('${preset.name}: sesli okuma kapalıyken okuma evresi yok', () {
        final h = RoundHarness(preset: preset);
        h.start();
        h.tickAtDeadline();
        h.tickAtDeadline();
        final events = h.tickAtDeadline();
        expect(events, [isA<AskingStarted>()]);
        expect(events.ofKind<ReadingStarted>(), isEmpty);
        expect(h.phase, RoundPhase.asking);
      });

      test('${preset.name}: sesli okuma açıkken okuma evresi açılır', () {
        final h = RoundHarness(preset: preset, readAloud: true);
        h.start();
        h.tickAtDeadline();
        h.tickAtDeadline();
        final events = h.tickAtDeadline();
        expect(events, [isA<ReadingStarted>()]);
        expect(h.phase, RoundPhase.reading);
      });
    }

    test('okuma süresi tur başına soruya göre: 30 → 3 sn, 120 → 12 sn, 400 → 20 sn', () {
      final h = RoundHarness(
        preset: AgePreset.upToTen,
        questions: [
          sizedQuestion(0, 30),
          sizedQuestion(1, 120),
          sizedQuestion(2, 400),
          ...List.generate(7, (i) => testQuestion(3 + i)),
        ],
      );
      final first = h.enterAsking(useReady: false);
      expect(
        first.ofKind<ReadingStarted>().single.duration,
        const Duration(seconds: 3),
      );
      h.correctAt(500);
      final second = h.finishFeedback();
      expect(
        second.ofKind<ReadingStarted>().single,
        isA<ReadingStarted>()
            .having((e) => e.index, 'index', 1)
            .having((e) => e.duration, 'duration', const Duration(seconds: 12)),
      );
      expect(h.engine.nextDeadline, h.clock.now + const Duration(seconds: 12));
      h.tickAtDeadline();
      h.correctAt(500);
      final third = h.finishFeedback();
      expect(
        third.ofKind<ReadingStarted>().single.duration,
        const Duration(seconds: 20),
      );
    });
  });

  group('okuma evresi: akış ve puana etkisi', () {
    RoundHarness upToTen({QuizMode mode = QuizMode.classic}) => RoundHarness(
      preset: AgePreset.upToTen,
      mode: mode,
      questions: questionsWith(10, {0: sizedQuestion(0, 30)}),
    );

    test('okuma süresi dolunca cevap evresi başlar', () {
      final h = upToTen();
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.tickAtDeadline();
      expect(h.engine.nextDeadline, h.clock.now + const Duration(seconds: 3));
      h.clock.advanceMs(2999);
      expect(h.tick(), isEmpty);
      expect(h.phase, RoundPhase.reading);
      h.clock.advanceMs(1);
      expect(h.tick(), [isA<AskingStarted>()]);
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.nextDeadline, h.clock.now + const Duration(seconds: 10));
    });

    test('"Hazırım": erken geçiş; cevap süresi hazır olunan andan sayılır', () {
      final h = upToTen();
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.clock.advanceMs(1000);
      expect(h.ready(), [
        isA<AskingStarted>().having((e) => e.index, 'index', 0),
      ]);
      expect(h.askStart, h.clock.now);
      // Hazır olunduktan 3 sn sonra doğru: c=80 → 96 (okuma sayılmadı).
      final events = h.correctAt(3000);
      expect(_outcome(events).answerMs, 3000);
      expect(_outcome(events).points, 96);
    });

    test('okuma süresi puanı etkilemez: 3 sn okuma + 2 sn cevap → 98', () {
      final h = upToTen();
      h.enterAsking(useReady: false);
      final events = h.correctAt(2000);
      expect(_outcome(events).answerMs, 2000);
      expect(_outcome(events).points, 98);
    });

    test('okuma evresi cevap süresini tüketmez: okuma + 10 sn cevap kabul', () {
      final h = upToTen();
      h.enterAsking(useReady: false);
      final events = h.correctAt(10000);
      expect(_outcome(events).result, AnswerResult.correct);
      expect(_outcome(events).points, 80);
    });

    test('okuma evresinde dokunuş reddedilir', () {
      final h = upToTen();
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.tickAtDeadline();
      expect(h.phase, RoundPhase.reading);
      expect(h.answer(0), isEmpty);
      expect(h.engine.outcomes, isEmpty);
      expect(h.phase, RoundPhase.reading);
    });

    test('Hazırım okuma dışında yok sayılır ve cevap saatini sıfırlamaz', () {
      final h = upToTen();
      // Geri sayımda.
      h.start();
      expect(h.ready(), isEmpty);
      expect(h.phase, RoundPhase.countdown);
      // Cevap evresinde: başlangıç anı değişmez.
      final firstReadingEvents = h.enterAsking();
      expect(firstReadingEvents.ofKind<AskingStarted>(), hasLength(1));
      final start = h.askStart;
      h.clock.advanceMs(1000);
      expect(h.ready(), isEmpty);
      expect(h.askStart, start);
      final events = h.answer(h.correctChoice);
      expect(_outcome(events).answerMs, 1000);
      // Geri bildirimde de yok sayılır.
      expect(h.ready(), isEmpty);
      expect(h.phase, RoundPhase.feedback);
    });

    test('sesli okuma: bitince cevap evresine geçilir (11+ yaş, açık)', () {
      final h = RoundHarness(preset: AgePreset.elevenToTwelve, readAloud: true);
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.tickAtDeadline();
      expect(h.phase, RoundPhase.reading);
      expect(h.readAloudStarted().ofKind<AskingStarted>(), isEmpty);
      expect(h.phase, RoundPhase.reading);
      h.clock.advanceMs(1500);
      expect(h.readAloudFinished(), [
        isA<AskingStarted>().having((e) => e.index, 'index', 0),
      ]);
      expect(h.phase, RoundPhase.asking);
      expect(h.askStart, h.clock.now);
      // c=60: 2 sn → 96.
      final events = h.correctAt(2000);
      expect(_outcome(events).points, 96);
    });

    test('sesli okuma hiç başlamazsa okuma süresi dolunca yine geçilir', () {
      final h = RoundHarness(preset: AgePreset.thirteenAndUp, readAloud: true);
      h.enterAsking(useReady: false);
      expect(h.phase, RoundPhase.asking);
    });

    test('sesli okuma bitti sinyali okuma dışında yok sayılır', () {
      final h = RoundHarness(preset: AgePreset.elevenToTwelve);
      h.enterAsking();
      final start = h.askStart;
      h.clock.advanceMs(1000);
      expect(h.readAloudFinished(), isEmpty);
      expect(h.askStart, start);
      expect(h.readAloudStarted().ofKind<ReadingStarted>(), isEmpty);
      h.clock.advanceMs(2000);
      // Saat yeniden başlamadı: cevap süresi 3000.
      expect(_outcome(h.correctAt(3000)).answerMs, 3000);
      expect(h.readAloudFinished(), isEmpty);
      expect(h.phase, RoundPhase.feedback);
    });

    test('ikinci sorunun okuma evresi geri bildirimden sonra başlar', () {
      final h = upToTen();
      h.enterAsking();
      h.correctAt(500);
      expect(h.phase, RoundPhase.feedback);
      final events = h.finishFeedback();
      expect(events, [
        isA<ReadingStarted>().having((e) => e.index, 'index', 1),
      ]);
      expect(h.phase, RoundPhase.reading);
    });
  });

  group('doğru, yanlış, süre doldu', () {
    test('doğru: puan, ham puan, seri, evre ve geri bildirim süresi', () {
      final h = RoundHarness();
      h.enterAsking();
      final events = h.correctAt(3000);
      expect(events, [isA<AnswerResolved>()]);
      final o = _outcome(events);
      expect(o.result, AnswerResult.correct);
      expect(o.questionId, h.questions[0].id);
      expect(o.chosenIndex, 0);
      expect(o.answerMs, 3000);
      expect(o.points, 91);
      expect(o.penalty, 0);
      expect(o.bonus, 0);
      expect(o.streakAfter, 1);
      expect(_resolved(events).index, 0);
      expect(h.engine.summary.rawScore, 91);
      expect(h.engine.summary.totalScore, 91);
      expect(h.engine.state.streak, 1);
      expect(h.phase, RoundPhase.feedback);
      expect(
        h.engine.nextDeadline,
        h.clock.now + const Duration(milliseconds: 1300),
      );
      expect(h.engine.outcomes, hasLength(1));
      expect(h.engine.outcomes.single.questionId, o.questionId);
    });

    test('doğru şık answerIndex ile belirlenir (her konumda)', () {
      final h = RoundHarness(
        questions: [
          for (var i = 0; i < 10; i++) testQuestion(i, answerIndex: i % 4),
        ],
      );
      for (var i = 0; i < 10; i++) {
        h.enterAsking();
        final answerIndex = i % 4;
        final tapped = i.isEven ? answerIndex : (answerIndex + 1) % 4;
        final outcome = _outcome(h.answerAt(1000, tapped));
        expect(
          outcome.result,
          i.isEven ? AnswerResult.correct : AnswerResult.wrong,
          reason: 'soru $i',
        );
        expect(outcome.chosenIndex, tapped);
        h.finishFeedback();
      }
      expect(h.engine.summary.correctCount, 5);
      expect(h.engine.summary.wrongCount, 5);
    });

    test('yanlış: 0 puan (cezasız), seri sıfırlanır, seçilen şık kayıtlı', () {
      final h = RoundHarness();
      h.enterAsking();
      h.correctAt(1000);
      h.finishFeedback();
      h.enterAsking();
      expect(h.engine.state.streak, 1);
      final events = h.answerAt(2000, 2);
      final o = _outcome(events);
      expect(o.result, AnswerResult.wrong);
      expect(o.chosenIndex, 2);
      expect(o.answerMs, 2000);
      expect(o.points, 0);
      expect(o.penalty, 0);
      expect(o.bonus, 0);
      expect(o.streakAfter, 0);
      expect(h.engine.state.streak, 0);
      expect(events.ofKind<BonusDropped>(), isEmpty);
      expect(h.engine.summary.rawScore, 100);
      expect(h.engine.summary.wrongCount, 1);
    });

    test('süre doldu: 0 puan, cevap yok, seri sıfırlanır', () {
      final h = RoundHarness();
      h.enterAsking();
      h.correctAt(1000);
      h.finishFeedback();
      h.enterAsking();
      final events = h.expire();
      final o = _outcome(events);
      expect(o.result, AnswerResult.timeout);
      expect(o.chosenIndex, isNull);
      expect(o.answerMs, isNull);
      expect(o.points, 0);
      expect(o.penalty, 0);
      expect(o.bonus, 0);
      expect(o.streakAfter, 0);
      expect(h.engine.state.streak, 0);
      expect(h.phase, RoundPhase.feedback);
      expect(h.engine.summary.timeoutCount, 1);
      expect(h.engine.summary.correctCount, 1);
    });

    test('geri bildirim bitmeden sonraki soruya geçilmez', () {
      final h = RoundHarness();
      h.enterAsking();
      h.correctAt(1000);
      final deadline = h.engine.nextDeadline!;
      h.clock.setTo(deadline - const Duration(milliseconds: 1));
      expect(h.tick(), isEmpty);
      expect(h.phase, RoundPhase.feedback);
      h.clock.setTo(deadline);
      expect(h.tick(), [
        isA<AskingStarted>().having((e) => e.index, 'index', 1),
      ]);
      expect(h.engine.state.questionIndex, 1);
      expect(h.phase, RoundPhase.asking);
    });

    test('sorular verilen sırayla sorulur, tekrar yok', () {
      final h = RoundHarness();
      final seen = <String>[];
      for (var i = 0; i < 10; i++) {
        h.enterAsking();
        expect(h.engine.state.questionIndex, i);
        seen.add(h.currentQuestion.id);
        h.correctAt(1000);
        h.finishFeedback();
      }
      expect(seen, [for (final q in h.questions) q.id]);
      expect(seen.toSet(), hasLength(10));
    });

    test('son soru: geri bildirimden sonra tur biter, özet olayda', () {
      final h = RoundHarness(count: 10);
      for (var i = 0; i < 9; i++) {
        h.play(const Step.correct(1000));
      }
      h.enterAsking();
      expect(h.engine.state.questionIndex, 9);
      h.correctAt(1000);
      expect(h.phase, RoundPhase.feedback);
      expect(h.engine.summary.correctCount, 10);
      final events = h.finishFeedback();
      expect(events, [isA<RoundFinished>()]);
      expect(h.phase, RoundPhase.finished);
      expect(h.engine.nextDeadline, isNull);
      final summary = (events.single as RoundFinished).summary;
      expect(summary.totalScore, 1105);
      expect(summary, h.engine.summary);
      expect(h.engine.outcomes, hasLength(10));
    });

    test('tur bitince tick, cevap, ara verme ve donma etkisizdir', () {
      final h = RoundHarness(count: 10);
      h.playAll(List.filled(10, const Step.correct(1000)));
      expect(h.phase, RoundPhase.finished);
      final before = h.engine.summary;
      h.clock.advance(const Duration(hours: 1));
      expect(h.tick(), isEmpty);
      expect(h.answer(0), isEmpty);
      expect(h.pause(), isEmpty);
      expect(h.resume(), isEmpty);
      expect(h.freeze(), isEmpty);
      expect(h.unfreeze(), isEmpty);
      expect(h.ready(), isEmpty);
      expect(h.phase, RoundPhase.finished);
      expect(h.engine.summary, before);
      expect(h.engine.summary.wasPaused, isFalse);
    });

    test('bankada istenenden az soru: kapasite gerçek soru sayısından', () {
      final config = RoundConfig(
        topics: TopicSelection.mixed,
        difficulty: Difficulty.mixed,
        requestedCount: 10,
        availableCount: 40, // paket değişti: pick yalnız 4 soru döndürdü.
        timeMode: QuizMode.classic,
        penalty: false,
        level: AgeLevel.genc,
        agePreset: AgePreset.elevenToTwelve,
      );
      final h = RoundHarness(config: config, questions: testQuestions(4));
      h.playAll(List.filled(4, const Step.correct(500)));
      expect(h.phase, RoundPhase.finished);
      expect(h.engine.summary.barCapacity, 400);
      expect(h.engine.outcomes, hasLength(4));
    });
  });

  group('seri ve bonus (karar 3: her yaşta 3 × min(k − 1, 5))', () {
    for (final preset in AgePreset.values) {
      test(
        '${preset.name}: 8 doğru → bonus 0,3,6,9,12,15,15,15 · x6 tavan',
        () {
          final h = RoundHarness(preset: preset);
          final outcomes = <QuestionOutcome>[];
          final drops = <int>[];
          for (var i = 0; i < 8; i++) {
            final events = h.play(const Step.correct(500));
            outcomes.add(events.ofKind<AnswerResolved>().single.outcome);
            drops.addAll(events.ofKind<BonusDropped>().map((e) => e.amount));
          }
          expect(
            [for (final o in outcomes) o.bonus],
            [0, 3, 6, 9, 12, 15, 15, 15],
          );
          expect(
            [for (final o in outcomes) o.streakAfter],
            [1, 2, 3, 4, 5, 6, 7, 8],
          );
          expect(
            [for (final o in outcomes) StreakRules.badgeLevel(o.streakAfter)],
            [0, 2, 3, 4, 5, 6, 6, 6],
          );
          // Damla yalnız bonus > 0 iken düşer.
          expect(drops, [3, 6, 9, 12, 15, 15, 15]);
          expect(h.engine.state.streak, 8);
          expect(h.engine.summary.streakBonus, 75);
          expect(h.engine.summary.longestStreak, 8);
        },
      );
    }

    test('7. ve 8. doğruda bonus +15, rozet x6 kalır', () {
      for (final preset in AgePreset.values) {
        final h = RoundHarness(preset: preset);
        List<RoundEvent> last = const [];
        for (var i = 0; i < 8; i++) {
          last = h.play(const Step.correct(500));
          if (i >= 6) {
            final o = _outcome(last);
            expect(o.bonus, 15, reason: '${preset.name} k=${i + 1}');
            expect(StreakRules.badgeLevel(o.streakAfter), 6);
          }
        }
      }
    });

    test('yanlış seriyi sıfırlar; sonraki doğru k = 1 → bonus 0', () {
      final h = RoundHarness();
      for (var i = 0; i < 3; i++) {
        h.play(const Step.correct(500));
      }
      expect(h.engine.state.streak, 3);
      h.play(const Step.wrong(500));
      expect(h.engine.state.streak, 0);
      final events = h.play(const Step.correct(500));
      expect(_outcome(events).bonus, 0);
      expect(_outcome(events).streakAfter, 1);
      expect(events.ofKind<BonusDropped>(), isEmpty);
      expect(h.engine.summary.longestStreak, 3);
    });

    test('ceza açıkken yanlış seriyi sıfırlar ve cezayı düşer (4 şık: 33)', () {
      final h = RoundHarness(preset: AgePreset.thirteenAndUp, penalty: true);
      for (var i = 0; i < 3; i++) {
        h.play(const Step.correct(500));
      }
      final wrong = _outcome(h.play(const Step.wrong(500)));
      expect(wrong.penalty, 33);
      expect(h.engine.state.streak, 0);
      final next = _outcome(h.play(const Step.correct(500)));
      expect(next.bonus, 0);
      expect(next.streakAfter, 1);
      expect(h.engine.summary.penaltyPoints, 33);
    });

    test('süre dolması seriyi sıfırlar', () {
      final h = RoundHarness();
      for (var i = 0; i < 4; i++) {
        h.play(const Step.correct(500));
      }
      h.play(const Step.timeout());
      expect(h.engine.state.streak, 0);
      expect(_outcome(h.play(const Step.correct(500))).bonus, 0);
    });

    test('seri bonusu hızdan bağımsız: yavaş doğru da bonus alır', () {
      final h = RoundHarness();
      h.play(const Step.correct(9000));
      final events = h.play(const Step.correct(9500));
      expect(_outcome(events).bonus, 3);
    });
  });

  group('A, B, C örnekleri motor üzerinden (docs/03)', () {
    final examples = {
      for (final e in vectorList('examples')) e['name']! as String: e,
    };

    RoundHarness replay(String name, {bool useReady = true}) {
      final example = examples[name]!;
      final preset = AgePreset.values.byName(example['preset']! as String);
      final steps = stepsFrom(
        (example['steps']! as List<Object?>).cast<Map<String, Object?>>(),
      );
      final expected = example['expected']! as Map<String, Object?>;
      final h = RoundHarness(
        preset: preset,
        mode: QuizMode.values.byName(example['mode']! as String),
      );
      expect(ScoringPolicy.forPreset(preset).guaranteePercent, example['c']);

      final rows = (example['steps']! as List<Object?>)
          .cast<Map<String, Object?>>();
      for (final (i, step) in steps.indexed) {
        final events = h.play(step, useReady: useReady);
        final o = events.ofKind<AnswerResolved>().single.outcome;
        expect(o.points, rows[i]['points'], reason: '$name adım ${i + 1} puan');
        expect(o.bonus, rows[i]['bonus'], reason: '$name adım ${i + 1} bonus');
        expect(
          o.streakAfter,
          rows[i]['streak'],
          reason: '$name adım ${i + 1} seri',
        );
      }
      expect(h.phase, RoundPhase.finished);
      final s = h.engine.summary;
      expect(s.rawScore, expected['rawScore']);
      expect(s.streakBonus, expected['streakBonus']);
      expect(s.penaltyPoints, expected['penaltyPoints']);
      expect(s.totalScore, expected['totalScore']);
      expect(s.barCapacity, expected['barCapacity']);
      expect(s.overflow, expected['overflow']);
      expect(s.correctCount, expected['correctCount']);
      expect(s.wrongCount, expected['wrongCount']);
      expect(s.timeoutCount, expected['timeoutCount']);
      expect(s.longestStreak, expected['longestStreak']);
      expect(s.averageResponseMs, expected['averageResponseMs']);
      expect(s.medianCorrectMs, expected['medianCorrectMs']);
      expect(s.stars, expected['stars']);
      return h;
    }

    test(
      'Örnek A (c=60): ham 694 + seri 21 = 715; 8 doğru, 1 yanlış, 1 boş',
      () {
        final s = replay('A').engine.summary;
        expect(s.rawScore, 694);
        expect(s.streakBonus, 21);
        expect(s.totalScore, 715);
        expect(s.correctCount, 8);
        expect(s.wrongCount, 1);
        expect(s.timeoutCount, 1);
        expect(s.longestStreak, 3);
        expect(s.stars, 2);
        expect(s.overflow, 0);
      },
    );

    test('Örnek B (c=80, 10 yaş ve altı), "Hazırım" ile: 747 + 21 = 768', () {
      replay('B');
    });

    test('Örnek B, okuma süresi sonuna kadar beklenerek: aynı puan', () {
      replay('B', useReady: false);
    });

    test('Örnek C: 10 × ≤ 1 sn doğru → 1.000 + 105 = 1.105, taşma', () {
      replay('C');
    });

    test('Örnek B: 10 yaş ve altı her soruda okuma evresi açar', () {
      final example = examples['B']!;
      final steps = stepsFrom(
        (example['steps']! as List<Object?>).cast<Map<String, Object?>>(),
      );
      final h = RoundHarness(preset: AgePreset.upToTen);
      final events = h.playAll(steps);
      expect(events.ofKind<ReadingStarted>(), hasLength(10));
      expect(events.ofKind<AskingStarted>(), hasLength(10));
    });

    test('A ve B aynı dizi: B (c=80) daha çok ham puan, seri bonusu aynı', () {
      final a = RoundHarness();
      final b = RoundHarness(preset: AgePreset.upToTen);
      final steps = stepsFrom(
        (examples['A']!['steps']! as List<Object?>)
            .cast<Map<String, Object?>>(),
      );
      a.playAll(steps);
      b.playAll(steps);
      expect(b.engine.summary.rawScore, greaterThan(a.engine.summary.rawScore));
      expect(b.engine.summary.streakBonus, a.engine.summary.streakBonus);
    });
  });

  group('RoundSummary alanları', () {
    test('doğru + yanlış + süre doldu: sayılar, ortalama ve ortanca', () {
      // Soru 1: doğru 1000 ms · 2: yanlış 3000 ms · 3: süre doldu ·
      // 4: doğru 2000 ms.
      final h = RoundHarness(count: 4);
      h.playAll(const [
        Step.correct(1000),
        Step.wrong(3000),
        Step.timeout(),
        Step.correct(2000),
      ]);
      final s = h.engine.summary;
      expect(s.correctCount, 2);
      expect(s.wrongCount, 1);
      expect(s.timeoutCount, 1);
      // Ortalama: doğru + yanlış, süre dolanlar hariç → (1000+3000+2000)/3.
      expect(s.averageResponseMs, 2000);
      // Ortanca yalnız doğrulardan: (1000 + 2000) / 2.
      expect(s.medianCorrectMs, 1500);
      expect(s.longestStreak, 1);
      expect(s.barCapacity, 400);
    });

    test('ortanca tek sayıda doğruda ortadaki değerdir', () {
      final h = RoundHarness(count: 4);
      h.playAll(const [
        Step.correct(9000),
        Step.correct(1000),
        Step.wrong(500),
        Step.correct(2000),
      ]);
      expect(h.engine.summary.medianCorrectMs, 2000);
    });

    test('hiç cevap yok (hepsi süre doldu): ortalama ve ortanca null', () {
      final h = RoundHarness(count: 4);
      h.playAll(List.filled(4, const Step.timeout()));
      final s = h.engine.summary;
      expect(s.timeoutCount, 4);
      expect(s.correctCount, 0);
      expect(s.averageResponseMs, isNull);
      expect(s.medianCorrectMs, isNull);
      expect(s.totalScore, 0);
      expect(s.stars, 0);
      expect(s.longestStreak, 0);
    });

    test('doğru yok, yanlış var: ortalama var, ortanca null', () {
      final h = RoundHarness(count: 4);
      h.playAll(const [
        Step.wrong(1000),
        Step.wrong(3000),
        Step.timeout(),
        Step.timeout(),
      ]);
      final s = h.engine.summary;
      expect(s.averageResponseMs, 2000);
      expect(s.medianCorrectMs, isNull);
    });

    test('en uzun seri araya giren yanlışlardan sonra da korunur', () {
      final h = RoundHarness(count: 10);
      h.playAll(const [
        Step.correct(500),
        Step.correct(500),
        Step.correct(500),
        Step.correct(500),
        Step.wrong(500),
        Step.correct(500),
        Step.correct(500),
        Step.timeout(),
        Step.correct(500),
        Step.correct(500),
      ]);
      expect(h.engine.summary.longestStreak, 4);
    });

    test(
      'yıldızlar %30 / %60 / %80 eşiklerinde (ScoreBarGeometry ile aynı)',
      () {
        // 10 soru, c=60: n hızlı doğru (≤ 1 sn) ardışık, kalanı süre doldu.
        // Toplamlar: 2 → 203, 3 → 309, 5 → 530, 6 → 645, 7 → 760, 8 → 875.
        for (final (correct, total, stars) in [
          (2, 203, 0),
          (3, 309, 1),
          (5, 530, 1),
          (6, 645, 2),
          (7, 760, 2),
          (8, 875, 3),
        ]) {
          final h = RoundHarness();
          h.playAll([
            for (var i = 0; i < 10; i++)
              i < correct ? const Step.correct(500) : const Step.timeout(),
          ]);
          final s = h.engine.summary;
          expect(s.totalScore, total, reason: '$correct doğru');
          expect(s.stars, stars, reason: '$correct doğru');
          expect(
            s.stars,
            ScoreBarGeometry(
              rawScore: s.rawScore,
              streakBonus: s.streakBonus,
              capacity: s.barCapacity,
            ).stars,
          );
        }
      },
    );

    test('tur sürerken özet canlıdır ve toplam ham + bonustur', () {
      final h = RoundHarness();
      h.play(const Step.correct(500));
      h.play(const Step.correct(500));
      final s = h.engine.summary;
      expect(s.rawScore, 200);
      expect(s.streakBonus, 3);
      expect(s.totalScore, 203);
      expect(s.correctCount, 2);
    });
  });

  group('bar doldu ve taştı olayları (tur başına bir kez)', () {
    test('Örnek C: son cevapta doldu + taştı, sırayla, bir kez', () {
      final h = RoundHarness();
      final all = <RoundEvent>[];
      List<RoundEvent> last = const [];
      for (var i = 0; i < 10; i++) {
        last = h.play(const Step.correct(500));
        all.addAll(last);
      }
      expect(all.ofKind<BarFilled>(), hasLength(1));
      expect(all.ofKind<BarOverflowed>(), hasLength(1));
      // Dokuzuncu cevaba kadar 990 < 1000: ikisi de yok.
      final lastAnswer = last
          .where((e) => e is! AskingStarted && e is! RoundFinished)
          .toList();
      expect(lastAnswer, [
        isA<AnswerResolved>(),
        isA<BonusDropped>().having((e) => e.amount, 'amount', 15),
        isA<BarFilled>(),
        isA<BarOverflowed>(),
      ]);
    });

    test('olaylar yalnız eşiği geçen cevapta gelir', () {
      final h = RoundHarness();
      for (var i = 0; i < 9; i++) {
        final events = h.play(const Step.correct(500));
        expect(events.ofKind<BarFilled>(), isEmpty, reason: 'soru ${i + 1}');
        expect(
          events.ofKind<BarOverflowed>(),
          isEmpty,
          reason: 'soru ${i + 1}',
        );
      }
      expect(h.engine.summary.totalScore, 990);
    });

    test('tam kapasite (300/300): yalnız "doldu", taşma olayı yok', () {
      // n = 3, c = 60: 100 + 103 + (91 + 6) = 300.
      final h = RoundHarness(count: 3);
      final all = h.playAll(const [
        Step.correct(1000),
        Step.correct(1000),
        Step.correct(3000),
      ]);
      expect(h.engine.summary.totalScore, 300);
      expect(h.engine.summary.barCapacity, 300);
      expect(h.engine.summary.overflow, 0);
      expect(all.ofKind<BarFilled>(), hasLength(1));
      expect(all.ofKind<BarOverflowed>(), isEmpty);
      expect(h.engine.summary.stars, 3);
    });

    test('doldu bir cevapta, taştı sonraki cevapta; ikisi de bir kez', () {
      // n = 15 (kapasite 1500). İlk 14 cevap toplam tam 1500 yapar
      // (1335 ham + 165 bonus); 15. cevap taşırır.
      final h = RoundHarness(count: 15);
      const times = [
        1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, //
        1500, 3000, 5000, 5000, 5000,
      ];
      final first14 = <RoundEvent>[];
      for (final ms in times) {
        first14.addAll(h.play(Step.correct(ms)));
      }
      expect(h.engine.summary.totalScore, 1500);
      expect(first14.ofKind<BarFilled>(), hasLength(1));
      expect(first14.ofKind<BarOverflowed>(), isEmpty);

      final last = h.play(const Step.correct(1000));
      expect(last.ofKind<BarFilled>(), isEmpty, reason: 'yeniden dolmaz');
      expect(last.ofKind<BarOverflowed>(), hasLength(1));
      expect(h.engine.summary.totalScore, 1615);
      expect(h.engine.summary.overflow, 115);
    });

    test('taştıktan sonra yeni puanlar yeni olay üretmez', () {
      // n = 15: 14. cevapta 1565'e (> 1500) çıkar; 15. cevap yeni olay vermez.
      final h = RoundHarness(count: 15);
      final all = h.playAll(List.filled(15, const Step.correct(500)));
      expect(all.ofKind<BarFilled>(), hasLength(1));
      expect(all.ofKind<BarOverflowed>(), hasLength(1));
      expect(h.engine.summary.totalScore, 115 * 15 - 45);
      expect(h.engine.summary.overflow, 115 * 15 - 45 - 1500);
    });

    test('dolmayan turda hiç bar olayı yok (Örnek A)', () {
      final example = vectorList('examples')
          .firstWhere((e) => e['name'] == 'A');
      final h = RoundHarness();
      final all = h.playAll(
        stepsFrom(
          (example['steps']! as List<Object?>).cast<Map<String, Object?>>(),
        ),
      );
      expect(all.ofKind<BarFilled>(), isEmpty);
      expect(all.ofKind<BarOverflowed>(), isEmpty);
    });
  });

  group('küçük turlar', () {
    test('n = 1, doğru: 100/100, yıldız 3, bonus yok, "doldu"', () {
      final h = RoundHarness(count: 1);
      final all = h.playAll(const [Step.correct(500)]);
      final s = h.engine.summary;
      expect(s.barCapacity, 100);
      expect(s.rawScore, 100);
      expect(s.streakBonus, 0);
      expect(s.totalScore, 100);
      expect(s.overflow, 0);
      expect(s.stars, 3);
      expect(all.ofKind<BonusDropped>(), isEmpty);
      expect(all.ofKind<BarFilled>(), hasLength(1));
      expect(all.ofKind<BarOverflowed>(), isEmpty);
      expect(all.last, isA<RoundFinished>());
      expect(h.phase, RoundPhase.finished);
    });

    test('n = 1, yanlış: 0 puan, 0 yıldız, tur biter', () {
      final h = RoundHarness(count: 1);
      final all = h.playAll(const [Step.wrong(500)]);
      final s = h.engine.summary;
      expect(s.totalScore, 0);
      expect(s.stars, 0);
      expect(s.wrongCount, 1);
      expect(all.ofKind<BarFilled>(), isEmpty);
      expect(all.last, isA<RoundFinished>());
    });

    test('n = 1: bonusu olmadığı için en çok 100 (maxTotal(1))', () {
      expect(ScoringPolicy(guaranteePercent: 60).maxTotal(1), 100);
    });

    test('n = 4, hepsi hızlı doğru: 400 + 18 = 418, taşma 18', () {
      final h = RoundHarness(count: 4);
      final all = h.playAll(List.filled(4, const Step.correct(500)));
      final s = h.engine.summary;
      expect(s.barCapacity, 400);
      expect(s.rawScore, 400);
      expect(s.streakBonus, 18);
      expect(s.totalScore, 418);
      expect(s.overflow, 18);
      expect(s.stars, 3);
      expect(s.longestStreak, 4);
      expect(s.totalScore, ScoringPolicy(guaranteePercent: 60).maxTotal(4));
      expect(all.ofKind<BarFilled>(), hasLength(1));
      expect(all.ofKind<BarOverflowed>(), hasLength(1));
      // 115n − 45 küçük n'de yanlıştır (415 değil 418).
      expect(s.totalScore, isNot(115 * 4 - 45));
    });

    test('n = 4 karışık: doğru, yanlış, doğru, doğru', () {
      final h = RoundHarness(count: 4);
      h.playAll(const [
        Step.correct(1000), // 100
        Step.wrong(1000), // 0
        Step.correct(1000), // 100, k=1
        Step.correct(3000), // 91 + 3
      ]);
      final s = h.engine.summary;
      expect(s.rawScore, 291);
      expect(s.streakBonus, 3);
      expect(s.totalScore, 294);
      expect(s.stars, 2); // 294 / 400 = %73,5
    });

    test('n = 2 ve n = 3 en yüksek toplam', () {
      final two = RoundHarness(count: 2)
        ..playAll(List.filled(2, const Step.correct(500)));
      expect(two.engine.summary.totalScore, 203);
      final three = RoundHarness(count: 3)
        ..playAll(List.filled(3, const Step.correct(500)));
      expect(three.engine.summary.totalScore, 309);
      final five = RoundHarness(count: 5)
        ..playAll(List.filled(5, const Step.correct(500)));
      expect(five.engine.summary.totalScore, 530);
    });
  });
}
