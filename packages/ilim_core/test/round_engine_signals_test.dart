/// Yarışma motoru: sesli okuma sinyali, donma sırasında girdiler, sıfır
/// adımlı geri sayım, geçersiz girdiler ve değer eşitliği.
///
/// Akış ve sınır testlerinin sabitlemediği, plana dayalı davranışlar:
/// sesli okuma başlayınca okuma evresi en uzun okuma süresine (20 sn) uzar
/// (karar 1; sesli okuma 20 sn'yi aşarsa ses durdurulur).
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/round_harness.dart';
import 'support/scoring_vectors.dart';

Duration _ms(int ms) => Duration(milliseconds: ms);

/// Okuma evresine gelmiş, ilk sorusu 30 karakterlik (3 sn) tur.
RoundHarness _reading({AgePreset preset = AgePreset.upToTen, int chars = 30}) {
  final h = RoundHarness(
    preset: preset,
    readAloud: preset != AgePreset.upToTen,
    questions: questionsWith(10, {0: sizedQuestion(0, chars)}),
  );
  h.start();
  h.tickAtDeadline();
  h.tickAtDeadline();
  h.tickAtDeadline();
  expect(h.phase, RoundPhase.reading);
  return h;
}

void main() {
  group('sesli okuma başladı: okuma en çok 20 sn sürer', () {
    test('3 sn\'lik okuma sesli okumayla 20 sn\'ye uzar', () {
      final h = _reading();
      final readingStart = h.clock.now;
      expect(h.engine.nextDeadline, readingStart + _ms(3000));
      h.clock.advanceMs(200);
      expect(h.readAloudStarted(), isEmpty);
      expect(h.engine.nextDeadline, readingStart + _ms(20000));

      // Formül süresi dolsa da geçilmez.
      h.clock.setTo(readingStart + _ms(3000));
      expect(h.tick(), isEmpty);
      expect(h.phase, RoundPhase.reading);
      h.clock.setTo(readingStart + _ms(19999));
      expect(h.tick(), isEmpty);

      // 20 sn'de ses bitmemiş olsa da cevap evresi başlar.
      h.clock.setTo(readingStart + _ms(20000));
      expect(h.tick(), [isA<AskingStarted>()]);
      expect(h.askStart, readingStart + _ms(20000));
    });

    test('sesli okuma bitince 20 sn beklenmez', () {
      final h = _reading(preset: AgePreset.thirteenAndUp);
      h.readAloudStarted();
      h.clock.advanceMs(4500);
      expect(h.readAloudFinished(), [isA<AskingStarted>()]);
      expect(h.phase, RoundPhase.asking);
    });

    test('formül süresi zaten 20 sn ise sınır değişmez', () {
      final h = _reading(chars: 400);
      final deadline = h.engine.nextDeadline;
      h.clock.advanceMs(1000);
      h.readAloudStarted();
      expect(h.engine.nextDeadline, deadline);
    });

    test('ikinci sinyal sınırı ileri kaydırmaz', () {
      final h = _reading();
      final readingStart = h.clock.now;
      h.readAloudStarted();
      h.clock.advanceMs(5000);
      h.readAloudStarted();
      expect(h.engine.nextDeadline, readingStart + _ms(20000));
    });

    test('uzatılmış okuma ara verme sonrası kalan süreden sürer', () {
      final h = _reading();
      final readingStart = h.clock.now;
      h.readAloudStarted();
      h.clock.advanceMs(5000);
      h.pause();
      h.clock.advance(const Duration(minutes: 1));
      expect(h.readAloudStarted(), isEmpty);
      h.resume();
      expect(h.engine.nextDeadline, h.clock.now + _ms(15000));
      expect(
        h.engine.nextDeadline,
        isNot(readingStart + _ms(20000)),
        reason: 'ara süresi okuma süresine eklenmez',
      );
    });
  });

  group('askıdayken sınır ve girdiler', () {
    test('ara verilmişken ve donmuşken sonraki sınır yok', () {
      final paused = RoundHarness()..enterAsking();
      paused.pause();
      expect(paused.engine.nextDeadline, isNull);

      final frozen = RoundHarness()..enterAsking();
      frozen.freeze();
      expect(frozen.engine.isFrozen, isTrue);
      expect(frozen.engine.nextDeadline, isNull);
      frozen.unfreeze();
      expect(frozen.engine.isFrozen, isFalse);
      expect(frozen.engine.nextDeadline, isNotNull);
    });

    test('donmuşken dokunuş, Hazırım ve sesli okuma yok sayılır', () {
      final asking = RoundHarness()..enterAsking();
      asking.clock.advanceMs(1000);
      asking.freeze();
      expect(asking.answer(asking.correctChoice), isEmpty);
      expect(asking.engine.outcomes, isEmpty);
      expect(asking.phase, RoundPhase.asking);

      final reading = _reading();
      reading.freeze();
      expect(reading.ready(), isEmpty);
      expect(reading.readAloudStarted(), isEmpty);
      expect(reading.readAloudFinished(), isEmpty);
      expect(reading.phase, RoundPhase.reading);
      reading.unfreeze();
      expect(reading.ready(), [isA<AskingStarted>()]);
    });

    test('donma sürerken ara verme ve devam: donma kalkana dek süre durur', () {
      final h = RoundHarness()..enterAsking();
      final s = h.askStart;
      h.clock.setTo(s + _ms(2000));
      h.freeze();
      h.pause();
      h.clock.setTo(s + _ms(10000));
      expect(h.resume(), [isA<RoundResumed>()]);
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.isFrozen, isTrue);
      h.clock.setTo(s + _ms(40000));
      expect(h.tick(), isEmpty);
      h.unfreeze();
      expect(h.engine.nextDeadline, s + _ms(48000));
    });

    test('başlamadan önce ve tur bitince donma etkisiz', () {
      final h = RoundHarness(count: 1);
      expect(h.freeze(), isEmpty);
      expect(h.engine.isFrozen, isFalse);
      h.playAll(const [Step.correct(500)]);
      expect(h.freeze(), isEmpty);
      expect(h.engine.isFrozen, isFalse);
    });
  });

  group('kurulum ve geçersiz girdiler', () {
    test('geri sayım 0 adım: start doğrudan soruya geçer', () {
      final h = RoundHarness(timings: const RoundTimings(countdownSteps: 0));
      expect(h.start(), [isA<AskingStarted>()]);
      expect(h.phase, RoundPhase.asking);

      final reading = RoundHarness(
        preset: AgePreset.upToTen,
        timings: const RoundTimings(countdownSteps: 0),
      );
      expect(reading.start(), [isA<ReadingStarted>()]);
    });

    test('boş soru listesi kabul edilmez', () {
      expect(
        () => RoundEngine(
          config: testConfig(),
          questions: const [],
          policy: ScoringPolicy(guaranteePercent: 60),
          elapsed: () => Duration.zero,
        ),
        throwsArgumentError,
      );
    });

    test('şık sırası dışındaki dokunuş hata verir (programlama hatası)', () {
      final h = RoundHarness()..enterAsking();
      expect(() => h.answer(4), throwsRangeError);
      expect(() => h.answer(-1), throwsRangeError);
      expect(h.engine.outcomes, isEmpty);
    });

    test('süre geçmişse geçersiz şık da önce süre dolması olur', () {
      final h = RoundHarness()..enterAsking();
      h.clock.setTo(h.askStart + _ms(10001));
      final events = h.answer(99);
      expect(
        events.ofKind<AnswerResolved>().single.outcome.result,
        AnswerResult.timeout,
      );
    });

    test('motorun soru listesi değiştirilemez', () {
      final h = RoundHarness(count: 2);
      expect(() => h.engine.questions.clear(), throwsUnsupportedError);
      expect(() => h.engine.outcomes.clear(), throwsUnsupportedError);
    });

    test('hasReadingPhase: 10 yaş ve altı ya da sesli okuma', () {
      expect(
        RoundHarness(preset: AgePreset.upToTen).engine.hasReadingPhase,
        isTrue,
      );
      expect(RoundHarness().engine.hasReadingPhase, isFalse);
      expect(RoundHarness(readAloud: true).engine.hasReadingPhase, isTrue);
    });
  });

  group('ScoringPolicy kurulum sınırları', () {
    test('garanti payı 0–100 dışında hata', () {
      expect(() => ScoringPolicy(guaranteePercent: -1), throwsRangeError);
      expect(() => ScoringPolicy(guaranteePercent: 101), throwsRangeError);
      expect(ScoringPolicy(guaranteePercent: 0).guaranteePercent, 0);
      expect(ScoringPolicy(guaranteePercent: 100).guaranteePercent, 100);
    });

    test('değer eşitliği; metin garanti payını yazmaz (çocuk gizliliği)', () {
      expect(
        ScoringPolicy(guaranteePercent: 80),
        ScoringPolicy.forPreset(AgePreset.upToTen),
      );
      expect(
        ScoringPolicy(guaranteePercent: 80).hashCode,
        ScoringPolicy.forPreset(AgePreset.upToTen).hashCode,
      );
      expect(
        ScoringPolicy(guaranteePercent: 80),
        isNot(ScoringPolicy(guaranteePercent: 60)),
      );
      expect(
        ScoringPolicy(guaranteePercent: 80).toString(),
        isNot(contains('80')),
      );
      expect(ScoringPolicy.untimedRule, UntimedRule.flatBase);
    });

    test('kapasite soru sayısı × 100', () {
      expect(ScoringPolicy.capacityFor(10), 1000);
      expect(ScoringPolicy.capacityFor(1), 100);
    });

    test('1 ve daha az şıkta ceza yok; 5 şıkta formül sürer', () {
      final policy = ScoringPolicy(guaranteePercent: 60);
      expect(policy.penaltyFor(1), 0);
      expect(policy.penaltyFor(5), (200 + 4) ~/ 8);
    });
  });

  group('görünen bar katmanları (karar 11)', () {
    for (final row in vectorList('bar_layers')) {
      test('ham ${row['raw']} + bonus ${row['bonus']}', () {
        final g = ScoreBarGeometry(
          rawScore: row['raw']! as int,
          streakBonus: row['bonus']! as int,
          capacity: row['capacity']! as int,
        );
        expect(g.visibleRaw, row['visibleRaw']);
        expect(g.visibleBonus, row['visibleBonus']);
        expect(g.visibleRaw + g.visibleBonus, g.total);
      });
    }
  });

  group('değer eşitliği ve metinler', () {
    test('olaylar değerle karşılaştırılır', () {
      const outcome = QuestionOutcome(
        questionId: 'kukla-0000',
        result: AnswerResult.correct,
        chosenIndex: 0,
        answerMs: 500,
        points: 100,
        penalty: 0,
        bonus: 0,
        streakAfter: 1,
      );
      final summary = RoundSummary.fromOutcomes(const [
        outcome,
      ], questionCount: 1);
      final pairs = <(RoundEvent, RoundEvent, RoundEvent)>[
        (
          const CountdownStep(3),
          const CountdownStep(3),
          const CountdownStep(2),
        ),
        (
          ReadingStarted(0, _ms(3000)),
          ReadingStarted(0, _ms(3000)),
          ReadingStarted(1, _ms(3000)),
        ),
        (
          const AskingStarted(1),
          const AskingStarted(1),
          const AskingStarted(2),
        ),
        (
          const AnswerResolved(0, outcome),
          const AnswerResolved(0, outcome),
          const AnswerResolved(1, outcome),
        ),
        (const BonusDropped(3), const BonusDropped(3), const BonusDropped(6)),
        (const BarFilled(), const BarFilled(), const BarOverflowed()),
        (const BarOverflowed(), const BarOverflowed(), const BarFilled()),
        (
          RoundFinished(summary),
          RoundFinished(summary),
          RoundFinished(RoundSummary.fromOutcomes(const [], questionCount: 1)),
        ),
        (const RoundPaused(), const RoundPaused(), const RoundResumed()),
        (const RoundResumed(), const RoundResumed(), const RoundPaused()),
      ];
      for (final (a, b, c) in pairs) {
        expect(a, b);
        expect(a.hashCode, b.hashCode);
        expect(a, isNot(c));
        expect(a.toString(), isNotEmpty);
      }
    });

    test('durum, sonuç, özet, süreler ve okuma politikası değer sınıfıdır', () {
      const state = RoundState(
        phase: RoundPhase.asking,
        questionIndex: 2,
        streak: 1,
      );
      expect(
        state,
        const RoundState(phase: RoundPhase.asking, questionIndex: 2, streak: 1),
      );
      expect(state.hashCode, isA<int>());
      expect(state.toString(), contains('asking'));

      final h = RoundHarness(count: 2);
      h.playAll(const [Step.correct(500), Step.wrong(800)]);
      final again = RoundHarness(count: 2)
        ..playAll(const [Step.correct(500), Step.wrong(800)]);
      expect(h.engine.outcomes, again.engine.outcomes);
      expect(
        h.engine.outcomes.first.hashCode,
        again.engine.outcomes.first.hashCode,
      );
      expect(h.engine.outcomes.first.toString(), contains('correct'));
      expect(h.engine.summary, again.engine.summary);
      expect(h.engine.summary.hashCode, again.engine.summary.hashCode);
      expect(h.engine.summary.toString(), isNotEmpty);
      expect(h.engine.state, again.engine.state);

      expect(const RoundTimings(), const RoundTimings());
      expect(const RoundTimings().hashCode, const RoundTimings().hashCode);
      expect(
        const RoundTimings(),
        isNot(const RoundTimings(feedbackHold: Duration(seconds: 2))),
      );
      expect(const RoundTimings().toString(), contains('1300'));

      expect(const ReadingTimePolicy(), const ReadingTimePolicy());
      expect(
        const ReadingTimePolicy().hashCode,
        const ReadingTimePolicy().hashCode,
      );
      expect(
        const ReadingTimePolicy(),
        isNot(const ReadingTimePolicy(maxMs: 10000)),
      );
      expect(const ReadingTimePolicy().toString(), contains('20000'));
      expect(
        const ReadingTimePolicy().maxDuration,
        const Duration(seconds: 20),
      );
    });

    test('ara verilen turun özeti işareti metne yazar', () {
      final h = RoundHarness()..enterAsking();
      h.pause();
      expect(h.engine.summary.toString(), contains('ara verildi'));
    });
  });
}
