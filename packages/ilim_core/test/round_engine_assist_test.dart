/// Yarışma motoru: `advance()`, ekran okuyucu yardımı ([RoundAssist]) ve
/// 10 yaş ve altında elle sesli okuma (A6, ADR 0017 "Ek (A6)").
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/round_harness.dart';
import 'support/scoring_vectors.dart';

Duration _ms(int ms) => Duration(milliseconds: ms);

/// Okuma evresine gelmiş tur (ilk soru 30 karakter: formül süresi 3 sn).
RoundHarness _reading({
  AgePreset preset = AgePreset.upToTen,
  QuizMode mode = QuizMode.classic,
  bool readAloud = false,
  bool screenReader = false,
  int count = 10,
}) {
  final h = RoundHarness(
    preset: preset,
    mode: mode,
    readAloud: readAloud,
    screenReader: screenReader,
    count: count,
    questions: questionsWith(count, {0: sizedQuestion(0, 30)}),
  );
  h.start();
  h.tickAtDeadline();
  h.tickAtDeadline();
  h.tickAtDeadline();
  expect(h.phase, RoundPhase.reading);
  return h;
}

/// Cevap evresine gelmiş tur.
RoundHarness _asking({
  AgePreset preset = AgePreset.elevenToTwelve,
  QuizMode mode = QuizMode.classic,
  bool screenReader = false,
  int count = 10,
}) {
  final h = RoundHarness(
    preset: preset,
    mode: mode,
    screenReader: screenReader,
    count: count,
  );
  h.enterAsking();
  expect(h.phase, RoundPhase.asking);
  return h;
}

/// Geri bildirim evresine gelmiş tur (ilk soru doğru cevaplandı).
RoundHarness _feedback({bool screenReader = false, int count = 10}) {
  final h = _asking(screenReader: screenReader, count: count);
  h.correctAt(1000);
  expect(h.phase, RoundPhase.feedback);
  return h;
}

void main() {
  group('advance(): yalnız geri bildirimden ilerler', () {
    test('okuma evresinde soru atlanmaz', () {
      final h = _reading();
      expect(h.advance(), isEmpty);
      expect(h.phase, RoundPhase.reading);
      expect(h.engine.state.questionIndex, 0);
      expect(h.engine.outcomes, isEmpty);
      // Okuma kendi süresiyle yine biter.
      expect(h.tickAtDeadline(), [isA<AskingStarted>()]);
    });

    test('cevap evresinde soru atlanmaz ve puan saati bozulmaz', () {
      final h = _asking();
      final start = h.askStart;
      h.clock.advanceMs(500);
      expect(h.advance(), isEmpty);
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.state.questionIndex, 0);
      expect(h.engine.outcomes, isEmpty);
      expect(h.askStart, start);
      final events = h.correctAt(1000);
      expect(events.ofKind<AnswerResolved>().single.outcome.answerMs, 1000);
    });

    test('başlamadan önce, geri sayımda ve tur bitince yok sayılır', () {
      final h = RoundHarness(count: 10);
      expect(h.advance(), isEmpty);
      expect(h.phase, RoundPhase.notStarted);
      h.start();
      expect(h.advance(), isEmpty);
      expect(h.phase, RoundPhase.countdown);

      final done = RoundHarness(count: 10);
      for (var i = 0; i < 10; i++) {
        done.play(const Step.correct(1000));
      }
      expect(done.phase, RoundPhase.finished);
      expect(done.advance(), isEmpty);
      expect(done.phase, RoundPhase.finished);
    });

    test('geri bildirimde sonraki soruya geçer', () {
      final h = _feedback();
      final events = h.advance();
      expect(events, [isA<AskingStarted>()]);
      expect(h.engine.state.questionIndex, 1);
      expect(h.phase, RoundPhase.asking);
      expect(h.askStart, h.clock.now);
    });

    test('son sorudan sonra turu bitirir', () {
      final h = RoundHarness(count: 10);
      for (var i = 0; i < 9; i++) {
        h.play(const Step.correct(1000));
      }
      h.enterAsking();
      h.correctAt(1000);
      expect(h.phase, RoundPhase.feedback);
      final events = h.advance();
      expect(events, [isA<RoundFinished>()]);
      expect(h.phase, RoundPhase.finished);
    });

    test('art arda iki advance() yalnız bir soru ilerletir', () {
      final h = _feedback();
      expect(h.advance(), isNotEmpty);
      expect(h.advance(), isEmpty);
      expect(h.engine.state.questionIndex, 1);
      expect(h.phase, RoundPhase.asking);
      // Üçüncü deneme de aynı: yeni sorunun cevap evresi bozulmaz.
      expect(h.advance(), isEmpty);
      expect(h.engine.outcomes, hasLength(1));
    });

    test('okuma evresi olan turda da çift dokunuş tek soru ilerletir', () {
      final h = _reading();
      h.ready();
      h.correctAt(500);
      expect(h.advance(), [
        isA<ReadingStarted>().having((e) => e.index, 'index', 1),
      ]);
      expect(h.advance(), isEmpty);
      expect(h.engine.state.questionIndex, 1);
      expect(h.phase, RoundPhase.reading);
    });

    test('ara verilmişken ve donmuşken yok sayılır', () {
      final paused = _feedback()..pause();
      expect(paused.advance(), isEmpty);
      expect(paused.phase, RoundPhase.paused);
      expect(paused.engine.state.questionIndex, 0);

      final frozen = _feedback()..freeze();
      expect(frozen.advance(), isEmpty);
      expect(frozen.engine.state.questionIndex, 0);
      frozen.unfreeze();
      expect(frozen.advance(), isNotEmpty);
      expect(frozen.engine.state.questionIndex, 1);
    });

    test('advance() sonrası eski geri bildirim süresi soruyu atlatmaz', () {
      final h = _feedback();
      final oldDeadline = h.engine.nextDeadline!;
      h.advance();
      h.clock.setTo(oldDeadline + _ms(1));
      // Cevap evresi 10 sn: eski 1,3 sn sınırı artık geçerli değil.
      expect(h.tick(), isEmpty);
      expect(h.engine.state.questionIndex, 1);
      expect(h.phase, RoundPhase.asking);
    });
  });

  group('ekran okuyucu yardımı', () {
    test('RoundAssist değer eşitliği', () {
      expect(RoundAssist.none, const RoundAssist());
      expect(RoundAssist.none.screenReader, isFalse);
      expect(
        const RoundAssist(screenReader: true),
        const RoundAssist(screenReader: true),
      );
      expect(const RoundAssist(screenReader: true), isNot(RoundAssist.none));
      expect(
        const RoundAssist(screenReader: true).hashCode,
        const RoundAssist(screenReader: true).hashCode,
      );
      expect(
        const RoundAssist(screenReader: true).toString(),
        contains('true'),
      );
    });

    for (final preset in AgePreset.values) {
      test(
        '${preset.name}: okuma evresi açılır, sesli okuma kapalıyken de',
        () {
          final h = _reading(preset: preset, screenReader: true);
          expect(h.engine.hasReadingPhase, isTrue);
          expect(h.engine.assist.screenReader, isTrue);
        },
      );
    }

    test(
      'ekran okuyucu kapalıyken 11+ yaşta okuma evresi yok (yaş kuralı)',
      () {
        final h = RoundHarness(preset: AgePreset.elevenToTwelve);
        expect(h.engine.hasReadingPhase, isFalse);
        expect(h.engine.assist, RoundAssist.none);
      },
    );

    for (final mode in QuizMode.values) {
      test('${mode.name}: okuma evresi süresizdir (nextDeadline null)', () {
        final h = _reading(
          preset: AgePreset.thirteenAndUp,
          mode: mode,
          screenReader: true,
        );
        expect(h.engine.nextDeadline, isNull);
        expect(h.engine.phaseTimer, isNull);
        // Formül süresi çok geçse de (saat dakikalarca ilerler) evre sürer.
        h.clock.advance(const Duration(minutes: 10));
        expect(h.tick(), isEmpty);
        expect(h.phase, RoundPhase.reading);
        expect(h.engine.nextDeadline, isNull);
      });
    }

    test('olaydaki okuma süresi formül süresidir (bilgi)', () {
      final h = RoundHarness(
        preset: AgePreset.thirteenAndUp,
        screenReader: true,
        questions: questionsWith(10, {0: sizedQuestion(0, 60)}),
      );
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      final events = h.tickAtDeadline();
      expect(events.ofKind<ReadingStarted>().single.duration, _ms(6000));
      expect(h.engine.nextDeadline, isNull);
    });

    test('Hazırım cevap süresini başlatır; mod değişmez', () {
      final classic = _reading(
        preset: AgePreset.thirteenAndUp,
        screenReader: true,
      );
      classic.clock.advance(const Duration(minutes: 2));
      expect(classic.ready(), [isA<AskingStarted>()]);
      expect(classic.askStart, classic.clock.now);
      // Klasik mod: cevap süresi hâlâ 10 sn.
      expect(classic.engine.nextDeadline, classic.clock.now + _ms(10000));
      expect(classic.engine.config.timeMode, QuizMode.classic);

      final relaxed = _reading(
        preset: AgePreset.thirteenAndUp,
        mode: QuizMode.relaxed,
        screenReader: true,
      );
      relaxed.ready();
      expect(relaxed.engine.nextDeadline, relaxed.clock.now + _ms(20000));

      final untimed = _reading(
        preset: AgePreset.thirteenAndUp,
        mode: QuizMode.untimed,
        screenReader: true,
      );
      untimed.ready();
      expect(untimed.engine.nextDeadline, isNull);
    });

    test(
      'okuma uzunluğu puana girmez: Hazırım\'dan sonra puan saati sıfırdan',
      () {
        final h = _reading(preset: AgePreset.thirteenAndUp, screenReader: true);
        h.clock.advance(const Duration(minutes: 3));
        h.ready();
        final events = h.correctAt(2000);
        final outcome = events.ofKind<AnswerResolved>().single.outcome;
        expect(outcome.answerMs, 2000);
        // c=60, 2 sn: 96 (okuma süresi hesaba girmez).
        expect(outcome.points, 96);
      },
    );

    test('sesli okumanın bitişi cevap evresini kendiliğinden başlatmaz', () {
      final h = _reading(preset: AgePreset.upToTen, screenReader: true);
      expect(h.readAloudStarted(), isEmpty);
      expect(h.engine.nextDeadline, isNull);
      h.clock.advanceMs(8000);
      expect(h.readAloudFinished(), isEmpty);
      expect(h.phase, RoundPhase.reading);
      expect(h.ready(), [isA<AskingStarted>()]);
    });

    test('geri bildirim kendiliğinden geçmez; advance() ilerletir', () {
      final h = _feedback(screenReader: true);
      expect(h.engine.nextDeadline, isNull);
      expect(h.engine.phaseTimer, isNull);
      h.clock.advance(const Duration(minutes: 5));
      expect(h.tick(), isEmpty);
      expect(h.phase, RoundPhase.feedback);
      expect(h.engine.state.questionIndex, 0);
      // Sonraki soru: ekran okuyucuda okuma evresi her yaşta açık.
      expect(h.advance(), [
        isA<ReadingStarted>().having((e) => e.index, 'index', 1),
      ]);
      expect(h.engine.state.questionIndex, 1);
      expect(h.engine.nextDeadline, isNull);
    });

    test('süre dolması da (cevapsız) geri bildirimi süresiz tutar', () {
      final h = _asking(preset: AgePreset.thirteenAndUp, screenReader: true);
      // Okuma evresi vardı: _asking Hazırım ile geçti.
      final events = h.expire();
      expect(events.ofKind<AnswerResolved>(), hasLength(1));
      expect(h.phase, RoundPhase.feedback);
      expect(h.engine.nextDeadline, isNull);
      h.clock.advance(const Duration(minutes: 1));
      expect(h.tick(), isEmpty);
      expect(h.advance(), isNotEmpty);
    });

    test('ara verme ve donma süresiz evrelerde de çalışır', () {
      final h = _reading(preset: AgePreset.thirteenAndUp, screenReader: true);
      expect(h.pause(), [isA<RoundPaused>()]);
      h.clock.advance(const Duration(minutes: 1));
      expect(h.resume(), [isA<RoundResumed>()]);
      expect(h.phase, RoundPhase.reading);
      expect(h.engine.nextDeadline, isNull);
      h.freeze();
      h.clock.advance(const Duration(minutes: 1));
      h.unfreeze();
      expect(h.phase, RoundPhase.reading);
      h.ready();
      h.correctAt(500);
      h.pause();
      h.resume();
      expect(h.phase, RoundPhase.feedback);
      expect(h.engine.nextDeadline, isNull);
      expect(h.advance(), isNotEmpty);
    });

    test('tam tur advance() ile biter; özet yardımsız turla aynıdır', () {
      const steps = [
        Step.correct(1000),
        Step.correct(2000),
        Step.wrong(3000),
        Step.timeout(),
        Step.correct(500),
        Step.correct(700),
        Step.correct(900),
        Step.wrong(100),
        Step.correct(4000),
        Step.correct(1500),
      ];
      final assisted = RoundHarness(
        preset: AgePreset.thirteenAndUp,
        screenReader: true,
      );
      final plain = RoundHarness(preset: AgePreset.thirteenAndUp);
      assisted.playAll(steps);
      plain.playAll(steps);
      expect(assisted.phase, RoundPhase.finished);
      expect(plain.phase, RoundPhase.finished);
      final a = assisted.engine.summary;
      final p = plain.engine.summary;
      expect(a.rawScore, p.rawScore);
      expect(a.streakBonus, p.streakBonus);
      expect(a.totalScore, p.totalScore);
      expect(a.correctCount, p.correctCount);
      expect(a.timeoutCount, p.timeoutCount);
      expect(a.longestStreak, p.longestStreak);
    });
  });

  group('10 yaş ve altı, otomatik sesli okuma kapalı: elle okuma', () {
    test('okuma evresi yaş kuralıyla açılır (readAloudEnabled false)', () {
      final h = _reading(preset: AgePreset.upToTen);
      expect(h.engine.readAloudEnabled, isFalse);
      expect(h.engine.hasReadingPhase, isTrue);
      expect(h.engine.nextDeadline, h.clock.now + _ms(3000));
    });

    test('elle okuma başlayınca evre 20 sn\'ye uzar, bitince cevap evresi', () {
      final h = _reading(preset: AgePreset.upToTen);
      final readingStart = h.clock.now;
      h.clock.advanceMs(200);
      expect(h.readAloudStarted(), isEmpty);
      expect(h.engine.nextDeadline, readingStart + _ms(20000));
      h.clock.advanceMs(6000);
      expect(h.readAloudFinished(), [
        isA<AskingStarted>().having((e) => e.index, 'index', 0),
      ]);
      expect(h.phase, RoundPhase.asking);
      expect(h.askStart, h.clock.now);
    });

    test('Hazırım okumayı beklemeden cevap evresine geçirir', () {
      final h = _reading(preset: AgePreset.upToTen);
      h.readAloudStarted();
      h.clock.advanceMs(1000);
      expect(h.ready(), [isA<AskingStarted>()]);
      expect(h.phase, RoundPhase.asking);
      final start = h.askStart;
      // Süren okumanın sonradan gelen bitişi cevap saatini sıfırlamaz.
      h.clock.advanceMs(1500);
      expect(h.readAloudFinished(), isEmpty);
      expect(h.askStart, start);
      final outcome = h.correctAt(2500).ofKind<AnswerResolved>().single.outcome;
      expect(outcome.answerMs, 2500);
    });

    test('okuma hatası: bitiş gelmez, Hazırım ile devam edilir', () {
      final h = _reading(preset: AgePreset.upToTen);
      h.readAloudStarted();
      // Okuyucu hata verdi: readAloudFinished hiç gelmedi.
      h.clock.advanceMs(500);
      expect(h.phase, RoundPhase.reading);
      expect(h.ready(), [isA<AskingStarted>()]);
      expect(h.phase, RoundPhase.asking);
    });

    test('okuma hiç bitmezse 20 sn\'de cevap evresi başlar', () {
      final h = _reading(preset: AgePreset.upToTen);
      final readingStart = h.clock.now;
      h.readAloudStarted();
      h.clock.setTo(readingStart + _ms(19999));
      expect(h.tick(), isEmpty);
      h.clock.setTo(readingStart + _ms(20000));
      expect(h.tick(), [isA<AskingStarted>()]);
    });
  });

  group('puanlama vektörleri ve ekran okuyucu', () {
    for (final example in vectorList('examples')) {
      final name = example['name']! as String;
      test('Örnek $name: ekran okuyucu açıkken vektörle aynı puan', () {
        final preset = AgePreset.values.byName(example['preset']! as String);
        final rows = (example['steps']! as List<Object?>)
            .cast<Map<String, Object?>>();
        final h = RoundHarness(
          preset: preset,
          mode: QuizMode.values.byName(example['mode']! as String),
          screenReader: true,
        );
        for (final (i, step) in stepsFrom(rows).indexed) {
          final events = h.play(step);
          final o = events.ofKind<AnswerResolved>().single.outcome;
          expect(o.points, rows[i]['points'], reason: '$name adım ${i + 1}');
          expect(o.bonus, rows[i]['bonus'], reason: '$name adım ${i + 1}');
          expect(o.streakAfter, rows[i]['streak']);
        }
        expect(h.phase, RoundPhase.finished);
        final expected = example['expected']! as Map<String, Object?>;
        final summary = h.engine.summary;
        expect(summary.rawScore, expected['rawScore']);
        expect(summary.streakBonus, expected['streakBonus']);
        expect(summary.totalScore, expected['totalScore']);
        expect(summary.correctCount, expected['correctCount']);
        expect(summary.wrongCount, expected['wrongCount']);
        expect(summary.timeoutCount, expected['timeoutCount']);
        expect(summary.longestStreak, expected['longestStreak']);
        expect(summary.averageResponseMs, expected['averageResponseMs']);
        expect(summary.medianCorrectMs, expected['medianCorrectMs']);
      });
    }
  });
}
