/// Yarışma motoru: sınır ve kenar durumlar (K2 zaman, K3 ara verme ve devam,
/// karar 11 eksi puan, karar 13 donma).
///
/// Zaman yalnızca elle ilerletilen sahte monotonik saatle ilerler; gerçek
/// bekleme ve `DateTime.now` yoktur. Kural özeti (K2):
///
/// - cevap `0 ≤ t ≤ L` aralığında kabul edilir (`t == L` oyuncu lehine);
/// - `t > L` iken motor önce süre dolmasını işler, ardından dokunuşu reddeder;
/// - `tick` çağrı başına en çok bir zamanlı geçiş yapar.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/round_harness.dart';

const Duration _ms1 = Duration(milliseconds: 1);

Duration _ms(int ms) => Duration(milliseconds: ms);

AnswerResolved _resolved(List<RoundEvent> events) =>
    events.ofKind<AnswerResolved>().single;

QuestionOutcome _outcome(List<RoundEvent> events) => _resolved(events).outcome;

/// Cevap evresine gelmiş klasik mod, c = 60 turu.
RoundHarness _asking({
  AgePreset preset = AgePreset.elevenToTwelve,
  QuizMode mode = QuizMode.classic,
  bool penalty = false,
  int count = 10,
  List<Question>? questions,
}) {
  final h = RoundHarness(
    preset: preset,
    mode: mode,
    penalty: penalty,
    count: count,
    questions: questions,
  );
  h.enterAsking();
  expect(h.phase, RoundPhase.asking);
  return h;
}

void main() {
  group('cevap sınırları (klasik, L = 10 sn, c = 60)', () {
    test('cevap evresinin süre sınırı başlangıç + 10 sn', () {
      final h = _asking();
      expect(h.engine.nextDeadline, h.askStart + const Duration(seconds: 10));
    });

    for (final (ms, points) in [
      (0, 100), // t = 0: dokunuş tam açıldığı anda kabul
      (1, 100),
      (9999, 60), // L − 1
      (10000, 60), // L: oyuncu lehine kabul
    ]) {
      test('t = $ms ms: kabul, $points puan', () {
        final h = _asking();
        final events = h.correctAt(ms);
        final o = _outcome(events);
        expect(o.result, AnswerResult.correct);
        expect(o.answerMs, ms);
        expect(o.points, points);
        expect(h.phase, RoundPhase.feedback);
        expect(h.engine.summary.timeoutCount, 0);
      });
    }

    test('t = L + 1: önce süre dolması işlenir, dokunuş reddedilir', () {
      final h = _asking();
      final events = h.correctAt(10001);
      // Tek olay: süre doldu. Dokunuş doğru şıkka olsa da puan yok.
      expect(events, [isA<AnswerResolved>()]);
      final o = _outcome(events);
      expect(o.result, AnswerResult.timeout);
      expect(o.chosenIndex, isNull);
      expect(o.answerMs, isNull);
      expect(o.points, 0);
      expect(o.streakAfter, 0);
      final s = h.engine.summary;
      expect(s.correctCount, 0);
      expect(s.wrongCount, 0);
      expect(s.timeoutCount, 1);
      expect(s.rawScore, 0);
      expect(h.phase, RoundPhase.feedback);
    });

    test('t = L + 1, yanlış şık: yanlış değil süre doldu sayılır', () {
      final h = _asking(penalty: false);
      final o = _outcome(h.wrongAt(10001));
      expect(o.result, AnswerResult.timeout);
      expect(h.engine.summary.wrongCount, 0);
    });

    test('t >> L (tick hiç gelmedi): yine süre doldu + ret', () {
      final h = _asking();
      final events = h.correctAt(60000);
      expect(_outcome(events).result, AnswerResult.timeout);
      expect(h.engine.summary.correctCount, 0);
    });

    test('reddedilen dokunuştan sonra ikinci dokunuş da etkisiz', () {
      final h = _asking();
      h.correctAt(10001);
      expect(h.answer(h.correctChoice), isEmpty);
      expect(h.engine.outcomes, hasLength(1));
      expect(h.engine.summary.timeoutCount, 1);
    });

    test('tick tam L anında süre doldurmaz; o anda dokunuş kabul edilir', () {
      final h = _asking();
      h.clock.setTo(h.askStart + _ms(10000));
      expect(h.tick(), isEmpty);
      expect(h.phase, RoundPhase.asking);
      final events = h.answer(h.correctChoice);
      expect(_outcome(events).result, AnswerResult.correct);
      expect(_outcome(events).answerMs, 10000);
    });

    test('tick L + 1 ms: süre dolar; sonraki dokunuş reddedilir', () {
      final h = _asking();
      h.clock.setTo(h.askStart + _ms(10001));
      final events = h.tick();
      expect(events, [isA<AnswerResolved>()]);
      expect(_outcome(events).result, AnswerResult.timeout);
      expect(h.phase, RoundPhase.feedback);
      expect(h.answer(h.correctChoice), isEmpty);
      expect(h.engine.outcomes, hasLength(1));
    });

    test('süre dolması ceza almaz (eksi puan açıkken de)', () {
      final h = _asking(preset: AgePreset.thirteenAndUp, penalty: true);
      final o = _outcome(h.expire());
      expect(o.result, AnswerResult.timeout);
      expect(o.penalty, 0);
      expect(h.engine.summary.rawScore, 0);
      expect(h.engine.summary.penaltyPoints, 0);
    });
  });

  group('rahat mod (L = 20 sn)', () {
    test('süre sınırı 20 sn; 10–20 sn arası doğru c × 100 alır', () {
      final h = _asking(mode: QuizMode.relaxed);
      expect(h.engine.nextDeadline, h.askStart + const Duration(seconds: 20));
      final o = _outcome(h.correctAt(15000));
      expect(o.points, 60);
      expect(o.answerMs, 15000);
    });

    test('t = L (20000) kabul, L + 1 reddedilir', () {
      final accepted = _asking(mode: QuizMode.relaxed);
      expect(_outcome(accepted.correctAt(20000)).points, 60);
      final late = _asking(mode: QuizMode.relaxed);
      expect(_outcome(late.correctAt(20001)).result, AnswerResult.timeout);
    });

    test('hız ölçeği rahat modda da 10 sn: 5 sn → klasikle aynı puan', () {
      final relaxed = _asking(mode: QuizMode.relaxed);
      final classic = _asking();
      expect(
        _outcome(relaxed.correctAt(5000)).points,
        _outcome(classic.correctAt(5000)).points,
      );
    });

    test('10 yaş ve altı (c = 80), rahat modda 15 sn → 80', () {
      final h = RoundHarness(preset: AgePreset.upToTen, mode: QuizMode.relaxed);
      h.enterAsking();
      expect(_outcome(h.correctAt(15000)).points, 80);
    });
  });

  group('süresiz mod: süre sınırı yok', () {
    test('süre sınırı yok; tick saatlerce sonra bile süre doldurmaz', () {
      final h = _asking(mode: QuizMode.untimed);
      expect(h.engine.nextDeadline, isNull);
      h.clock.advance(const Duration(hours: 3));
      expect(h.tick(), isEmpty);
      expect(h.phase, RoundPhase.asking);
    });

    test('30 sn sonra doğru cevap 100 puan, hız ölçeği yok', () {
      final h = _asking(mode: QuizMode.untimed);
      final o = _outcome(h.correctAt(30000));
      expect(o.points, 100);
      expect(o.answerMs, 30000);
    });

    test('hızlı ve yavaş doğru aynı puanı alır (c = 80 da)', () {
      final h = RoundHarness(preset: AgePreset.upToTen, mode: QuizMode.untimed);
      h.enterAsking();
      expect(_outcome(h.correctAt(10)).points, 100);
      h.finishFeedback();
      h.enterAsking();
      expect(_outcome(h.correctAt(120000)).points, 100);
    });

    test('süresizde yanlış yine 0 puan ve seriyi sıfırlar', () {
      final h = _asking(mode: QuizMode.untimed);
      h.correctAt(500);
      h.finishFeedback();
      h.enterAsking();
      h.correctAt(500);
      h.finishFeedback();
      h.enterAsking();
      expect(h.engine.state.streak, 2);
      final o = _outcome(h.wrongAt(500));
      expect(o.points, 0);
      expect(h.engine.state.streak, 0);
    });
  });

  group('çift ve geçersiz dokunuş', () {
    test(
      'iki şıka art arda dokunuş: yalnız ilki geçerli (yanlış, sonra doğru)',
      () {
        final h = _asking();
        final first = h.wrongAt(1000);
        expect(_outcome(first).result, AnswerResult.wrong);
        expect(h.answer(h.correctChoice), isEmpty);
        expect(h.engine.outcomes, hasLength(1));
        final s = h.engine.summary;
        expect(s.wrongCount, 1);
        expect(s.correctCount, 0);
        expect(s.rawScore, 0);
      },
    );

    test('doğru sonra yanlış: puan ve seri bir kez işlenir', () {
      final h = _asking();
      _outcome(h.correctAt(1000));
      expect(h.answer(h.wrongChoice), isEmpty);
      expect(h.engine.summary.correctCount, 1);
      expect(h.engine.summary.wrongCount, 0);
      expect(h.engine.summary.rawScore, 100);
      expect(h.engine.state.streak, 1);
    });

    test('aynı şıka iki dokunuş: ikinci bonus ve puan vermez', () {
      final h = _asking();
      h.correctAt(1000);
      h.finishFeedback();
      h.enterAsking();
      h.correctAt(1000);
      expect(h.answer(h.correctChoice), isEmpty);
      expect(h.engine.summary.rawScore, 200);
      expect(h.engine.summary.streakBonus, 3);
    });

    final notAsking = <String, RoundHarness Function()>{
      'başlamadan önce': RoundHarness.new,
      'geri sayım': () => RoundHarness()..start(),
      'okuma evresi': () {
        final h = RoundHarness(preset: AgePreset.upToTen)..start();
        h.tickAtDeadline();
        h.tickAtDeadline();
        h.tickAtDeadline();
        return h;
      },
      'geri bildirim': () {
        final h = _asking();
        h.correctAt(500);
        return h;
      },
      'ara verme': () {
        final h = _asking();
        h.pause();
        return h;
      },
      'tur bitti': () {
        final h = RoundHarness(count: 10);
        h.playAll(List.filled(10, const Step.correct(500)));
        return h;
      },
    };
    for (final entry in notAsking.entries) {
      test('${entry.key}: dokunuş reddedilir, hiçbir şey değişmez', () {
        final h = entry.value();
        final phase = h.phase;
        final outcomes = h.engine.outcomes.length;
        final summary = h.engine.summary;
        expect(h.answer(0), isEmpty);
        expect(h.answer(1), isEmpty);
        expect(h.answer(h.questions.first.answerIndex), isEmpty);
        expect(h.phase, phase);
        expect(h.engine.outcomes.length, outcomes);
        expect(h.engine.summary, summary);
      });
    }
  });

  group('geç tick: çağrı başına en çok bir zamanlı geçiş', () {
    test('geri sayım: 60 sn gecikmiş tek tick yalnız bir adım ilerler', () {
      final h = RoundHarness();
      h.start();
      h.clock.advance(const Duration(seconds: 60));
      final events = h.tick();
      expect(events, hasLength(1));
      expect(events.single, isA<CountdownStep>());
      expect((events.single as CountdownStep).step, 2);
      expect(h.phase, RoundPhase.countdown);
    });

    test('okuma evresi: geç tick yalnız cevap evresini başlatır', () {
      final h = RoundHarness(preset: AgePreset.upToTen);
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.tickAtDeadline();
      expect(h.phase, RoundPhase.reading);
      h.clock.advance(const Duration(seconds: 100));
      final events = h.tick();
      expect(events, [isA<AskingStarted>()]);
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.outcomes, isEmpty);
    });

    test('cevap evresi: geç tick yalnız süre dolmasını işler', () {
      final h = _asking();
      h.clock.setTo(h.askStart + const Duration(seconds: 100));
      final events = h.tick();
      expect(events, hasLength(1));
      expect(_outcome(events).result, AnswerResult.timeout);
      expect(h.phase, RoundPhase.feedback);
      expect(h.engine.outcomes, hasLength(1));
    });

    test('geri bildirim: geç tick yalnız sonraki soruyu başlatır', () {
      final h = _asking();
      h.correctAt(500);
      h.clock.advance(const Duration(seconds: 100));
      final events = h.tick();
      expect(events, [isA<AskingStarted>()]);
      expect(h.engine.state.questionIndex, 1);
      // Sonraki soru yeni başladı: henüz süresi dolmuş sayılmaz.
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.outcomes, hasLength(1));
    });

    test('son sorunun geç geri bildirim tick\'i turu bitirir', () {
      final h = RoundHarness(count: 10);
      h.playAll(List.filled(9, const Step.correct(500)));
      h.enterAsking();
      h.correctAt(500);
      h.clock.advance(const Duration(seconds: 100));
      final events = h.tick();
      expect(events, [isA<RoundFinished>()]);
      expect(h.phase, RoundPhase.finished);
    });
  });

  group('eksi puan (karar 11 ve 12)', () {
    RoundHarness penaltyRound({int choices = 4, int count = 10}) =>
        RoundHarness(
          preset: AgePreset.thirteenAndUp,
          penalty: true,
          questions: testQuestions(count, choices: choices),
        );

    test('4 şık: yanlış −33, toplam 0 kalır', () {
      final h = penaltyRound();
      h.enterAsking();
      final o = _outcome(h.wrongAt(1000));
      expect(o.result, AnswerResult.wrong);
      expect(o.points, 0);
      expect(o.penalty, 33);
      final s = h.engine.summary;
      expect(s.rawScore, -33);
      expect(s.penaltyPoints, 33);
      expect(s.streakBonus, 0);
      expect(s.totalScore, 0);
      expect(s.stars, 0);
      expect(s.overflow, 0);
    });

    test('3 şık: yanlış −50', () {
      final h = penaltyRound(choices: 3);
      h.enterAsking();
      final o = _outcome(h.wrongAt(1000));
      expect(o.penalty, 50);
      expect(h.engine.summary.rawScore, -50);
      expect(h.engine.summary.penaltyPoints, 50);
    });

    test('2 şıklı soruda ceza yok (v2 düzeltmesi 2026-12-15)', () {
      final h = penaltyRound(choices: 2);
      h.enterAsking();
      final o = _outcome(h.wrongAt(1000));
      expect(o.result, AnswerResult.wrong);
      expect(o.penalty, 0);
      expect(h.engine.summary.rawScore, 0);
      expect(h.engine.summary.penaltyPoints, 0);
    });

    test('şık sayısı soruya göre: 4, 3 ve 2 şıklı sorular bir turda', () {
      final h = RoundHarness(
        preset: AgePreset.thirteenAndUp,
        penalty: true,
        count: 3,
        questions: [
          testQuestion(0),
          testQuestion(1, choices: 3),
          testQuestion(2, choices: 2),
        ],
      );
      h.playAll(const [Step.wrong(500), Step.wrong(500), Step.wrong(500)]);
      expect(h.engine.summary.penaltyPoints, 33 + 50 + 0);
      expect(h.engine.summary.rawScore, -(33 + 50));
    });

    test('doğru cevap ceza almaz; ceza ham puandan bir kez çıkar', () {
      final h = penaltyRound();
      h.playAll(const [Step.correct(500), Step.wrong(500)]);
      final s = h.engine.summary;
      expect(s.rawScore, 100 - 33);
      expect(s.penaltyPoints, 33);
      // Toplam = max(0, ham + bonus): ceza ikinci kez çıkarılmaz.
      expect(s.totalScore, 67);
    });

    test('ceza kapalıyken (13 yaş ve üstü) yanlış 0 puan', () {
      final h = RoundHarness(preset: AgePreset.thirteenAndUp);
      h.enterAsking();
      final o = _outcome(h.wrongAt(1000));
      expect(o.penalty, 0);
      expect(h.engine.summary.rawScore, 0);
    });

    test(
      '13 yaş altında ceza istense de uygulanmaz (RoundConfig zorla kapatır)',
      () {
        for (final preset in [AgePreset.upToTen, AgePreset.elevenToTwelve]) {
          final h = RoundHarness(preset: preset, penalty: true);
          expect(h.config.penalty, isFalse);
          h.enterAsking();
          final o = _outcome(h.wrongAt(1000));
          expect(o.penalty, 0, reason: preset.name);
          expect(h.engine.summary.rawScore, 0);
        }
      },
    );

    test('negatif ham puan saklanır, toplam 0 tutulur ve geri kazanılır', () {
      final h = penaltyRound();
      // 5 yanlış → −165, sonra iki doğru (10 sn'de 60 + 60, k = 1 ve 2).
      for (var i = 1; i <= 5; i++) {
        h.play(const Step.wrong(500));
        expect(h.engine.summary.rawScore, -33 * i);
        expect(h.engine.summary.totalScore, 0, reason: 'yanlış $i');
      }
      expect(h.engine.summary.penaltyPoints, 165);

      h.play(const Step.correct(10000));
      expect(h.engine.summary.rawScore, -105);
      expect(h.engine.summary.totalScore, 0);

      h.play(const Step.correct(10000));
      // Ham −45, bonus +3: toplam max(0, −42) = 0.
      var s = h.engine.summary;
      expect(s.rawScore, -45);
      expect(s.streakBonus, 3);
      expect(s.totalScore, 0);
      expect(s.penaltyPoints, 165);
      expect(s.stars, 0);
      expect(s.overflow, 0);

      // Toplam her adımda yeniden hesaplanır (0'a kırpılıp biriktirilmez):
      // ham −45 + 100 = 55, bonus 3 + 6 = 9 → 64 (106 değil).
      h.play(const Step.correct(500));
      s = h.engine.summary;
      expect(s.rawScore, 55);
      expect(s.streakBonus, 9);
      expect(s.totalScore, 64);
    });

    test('bitişte özet negatif ham puanı ve cezayı korur', () {
      final h = penaltyRound(count: 4);
      h.playAll(const [
        Step.wrong(500),
        Step.wrong(500),
        Step.correct(10000),
        Step.timeout(),
      ]);
      final s = h.engine.summary;
      expect(s.rawScore, -66 + 60);
      expect(s.rawScore, -6);
      expect(s.totalScore, 0);
      expect(s.penaltyPoints, 66);
      expect(s.correctCount, 1);
      expect(s.wrongCount, 2);
      expect(s.timeoutCount, 1);
    });
  });

  group('evre süre okuması (phaseTimer): arayüz bundan beslenir', () {
    test('cevap evresi: toplam L, kalan azalır; ara verince durur, devamda '
        'kalan süreden sürer', () {
      final h = _asking();
      final s = h.askStart;
      expect(h.engine.phaseTimer, (total: _ms(10000), remaining: _ms(10000)));
      h.clock.setTo(s + _ms(2500));
      expect(h.engine.phaseTimer!.remaining, _ms(7500));
      h.pause();
      h.clock.setTo(s + _ms(60000));
      expect(h.engine.phaseTimer, (total: _ms(10000), remaining: _ms(7500)));
      h.resume();
      expect(h.engine.phaseTimer!.remaining, _ms(7500));
      h.clock.setTo(s + _ms(61000));
      expect(h.engine.phaseTimer!.remaining, _ms(6500));
    });

    test(
      'okuma evresi: donma da durdurur; sesli okuma toplamı 20 sn yapar',
      () {
        final h = RoundHarness(
          preset: AgePreset.upToTen,
          questions: [sizedQuestion(0, 60), sizedQuestion(1, 60)],
        );
        h.start();
        while (h.phase == RoundPhase.countdown) {
          h.tickAtDeadline();
        }
        expect(h.phase, RoundPhase.reading);
        final start = h.clock.now;
        expect(h.engine.phaseTimer, (total: _ms(6000), remaining: _ms(6000)));
        h.clock.setTo(start + _ms(1500));
        h.freeze();
        h.clock.setTo(start + _ms(9000));
        expect(h.engine.phaseTimer!.remaining, _ms(4500));
        h.unfreeze();
        h.readAloudStarted();
        // Okuma 1,5 sn sürdü; sesli okuma bitişi okuma başından 20 sn sonraya
        // uzar.
        expect(h.engine.phaseTimer, (total: _ms(20000), remaining: _ms(18500)));
      },
    );

    test('süresiz cevap evresinde ve tur bitince null', () {
      final h = RoundHarness(mode: QuizMode.untimed, count: 1)..enterAsking();
      expect(h.engine.phaseTimer, isNull);
      h.correctAt(500);
      expect(h.engine.phaseTimer, isNotNull, reason: 'geri bildirim süreli');
      h.finishFeedback();
      expect(h.phase, RoundPhase.finished);
      expect(h.engine.phaseTimer, isNull);
    });
  });

  group('ara verme ve devam (K3): pause / resume', () {
    test('asking: pause işaretler, süre durur; devam kalan süreden sürer', () {
      final h = _asking();
      final s = h.askStart;
      h.clock.setTo(s + _ms(2000));
      expect(h.pause(), [isA<RoundPaused>()]);
      expect(h.phase, RoundPhase.paused);
      expect(h.engine.summary.wasPaused, isTrue);

      // Ara verilmişken ne kadar vakit geçerse geçsin hiçbir şey olmaz.
      h.clock.setTo(s + _ms(50000));
      expect(h.tick(), isEmpty);
      expect(h.answer(h.correctChoice), isEmpty);
      expect(h.engine.outcomes, isEmpty);
      expect(h.phase, RoundPhase.paused);

      // Devam: 2 sn harcanmıştı, 8 sn kaldı.
      expect(h.resume(), [isA<RoundResumed>()]);
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.nextDeadline, s + _ms(50000) + _ms(8000));

      // 1 sn sonra cevap: cevap süresi 2000 + 1000 = 3000 (ara dahil değil).
      h.clock.setTo(s + _ms(51000));
      final o = _outcome(h.answer(h.correctChoice));
      expect(o.answerMs, 3000);
      expect(o.points, 91);
    });

    test('devamdan sonra kalan süre dolunca L kuralı aynen işler', () {
      final h = _asking();
      final s = h.askStart;
      h.clock.setTo(s + _ms(2000));
      h.pause();
      h.clock.setTo(s + _ms(30000));
      h.resume();
      final deadline = h.engine.nextDeadline!;
      expect(deadline, s + _ms(38000));
      h.clock.setTo(deadline);
      expect(h.tick(), isEmpty, reason: 'tam L: kabul');
      h.clock.setTo(deadline + _ms1);
      final events = h.tick();
      expect(_outcome(events).result, AnswerResult.timeout);
    });

    test('devam otomatik değil: tick ve zaman ara vermeyi bitirmez', () {
      final h = _asking();
      h.pause();
      for (final seconds in [1, 10, 600, 86400]) {
        h.clock.advance(Duration(seconds: seconds));
        expect(h.tick(), isEmpty);
        expect(h.phase, RoundPhase.paused);
      }
    });

    test('pause iki kez: ikinci çağrı yok sayılır', () {
      final h = _asking();
      expect(h.pause(), [isA<RoundPaused>()]);
      h.clock.advanceMs(500);
      expect(h.pause(), isEmpty);
      expect(h.resume(), [isA<RoundResumed>()]);
      expect(h.resume(), isEmpty);
    });

    test('ara verilmemişken resume yok sayılır', () {
      final h = _asking();
      expect(h.resume(), isEmpty);
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.summary.wasPaused, isFalse);
    });

    test('Hazırım ve sesli okuma sinyali ara verme sırasında etkisizdir', () {
      final h = RoundHarness(preset: AgePreset.upToTen);
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.tickAtDeadline();
      expect(h.phase, RoundPhase.reading);
      h.pause();
      expect(h.ready(), isEmpty);
      expect(h.readAloudFinished(), isEmpty);
      expect(h.phase, RoundPhase.paused);
      h.resume();
      expect(h.phase, RoundPhase.reading);
    });

    test('geri sayımda ara verme: kalan süre korunur', () {
      final h = RoundHarness();
      h.start();
      h.clock.setTo(_ms(400));
      expect(h.pause(), [isA<RoundPaused>()]);
      h.clock.setTo(_ms(5000));
      expect(h.tick(), isEmpty);
      expect(h.resume(), [isA<RoundResumed>()]);
      expect(h.phase, RoundPhase.countdown);
      expect(h.engine.nextDeadline, _ms(5600));
      h.clock.setTo(_ms(5599));
      expect(h.tick(), isEmpty);
      h.clock.setTo(_ms(5600));
      expect(h.tick(), [isA<CountdownStep>().having((e) => e.step, 'step', 2)]);
    });

    test('okuma evresinde ara verme: okuma süresi kalan süreden sürer', () {
      final h = RoundHarness(
        preset: AgePreset.upToTen,
        questions: questionsWith(10, {0: sizedQuestion(0, 30)}),
      );
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.tickAtDeadline();
      final readingStart = h.clock.now;
      expect(h.engine.nextDeadline, readingStart + _ms(3000));
      h.clock.advanceMs(1000);
      h.pause();
      h.clock.advance(const Duration(minutes: 5));
      expect(h.tick(), isEmpty);
      h.resume();
      expect(h.phase, RoundPhase.reading);
      expect(h.engine.nextDeadline, h.clock.now + _ms(2000));
      // Okuma bitince cevap evresi başlar; okuma puana girmez.
      h.tickAtDeadline();
      expect(h.phase, RoundPhase.asking);
      expect(_outcome(h.correctAt(2000)).answerMs, 2000);
    });

    test('geri bildirimde ara verme: kalan geri bildirim süresi korunur', () {
      final h = _asking();
      h.correctAt(1000);
      final answeredAt = h.clock.now;
      expect(h.engine.nextDeadline, answeredAt + _ms(1300));
      h.clock.advanceMs(500);
      h.pause();
      h.clock.advance(const Duration(seconds: 10));
      expect(h.tick(), isEmpty);
      h.resume();
      expect(h.phase, RoundPhase.feedback);
      expect(h.engine.nextDeadline, h.clock.now + _ms(800));
      h.tickAtDeadline();
      expect(h.engine.state.questionIndex, 1);
    });

    test('ara verme işareti bitişteki özete de taşınır', () {
      final h = RoundHarness(count: 10);
      h.enterAsking();
      h.pause();
      h.clock.advanceMs(8000);
      h.resume();
      // Birinci soruyu devamdan sonra cevapla, sonra tur sonuna kadar oyna.
      h.answer(h.correctChoice);
      h.finishFeedback();
      h.playAll(List.filled(9, const Step.correct(500)));
      expect(h.phase, RoundPhase.finished);
      expect(h.engine.summary.wasPaused, isTrue);
      expect(h.engine.summary.correctCount, 10);
    });

    test('ara verilmeyen turda wasPaused false kalır', () {
      final h = RoundHarness(count: 10);
      h.playAll(List.filled(10, const Step.correct(500)));
      expect(h.engine.summary.wasPaused, isFalse);
    });

    test('başlamadan ve bittikten sonra pause etkisizdir', () {
      final h = RoundHarness(count: 10);
      expect(h.pause(), isEmpty);
      expect(h.phase, RoundPhase.notStarted);
      expect(h.engine.summary.wasPaused, isFalse);
      expect(h.resume(), isEmpty);
    });
  });

  group('donma (karar 13): freeze / unfreeze işaretsiz ve katmansız', () {
    test('inactive → resumed: süre durur, sessizce sürer, işaret yok', () {
      final h = _asking();
      final s = h.askStart;
      h.clock.setTo(s + _ms(2000));
      expect(h.freeze(), isEmpty);
      // Katman yok: evre değişmez, ara verme işareti yok.
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.summary.wasPaused, isFalse);

      // Donmuşken zaman geçse de süre dolmaz.
      h.clock.setTo(s + _ms(90000));
      expect(h.tick(), isEmpty);
      expect(h.phase, RoundPhase.asking);

      expect(h.unfreeze(), isEmpty);
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.summary.wasPaused, isFalse);
      // 2 sn harcanmıştı: 8 sn kaldı.
      expect(h.engine.nextDeadline, s + _ms(90000) + _ms(8000));

      // Donma süresi cevap süresine eklenmez: 2000 + 1000.
      h.clock.setTo(s + _ms(91000));
      final o = _outcome(h.answer(h.correctChoice));
      expect(o.answerMs, 3000);
      expect(o.points, 91);
    });

    test('donma bitmeden L kadar süre geçmiş olsa da süre dolmaz', () {
      final h = _asking();
      final s = h.askStart;
      h.clock.setTo(s + _ms(1000));
      h.freeze();
      h.clock.setTo(s + const Duration(hours: 2));
      expect(h.tick(), isEmpty);
      h.unfreeze();
      expect(h.tick(), isEmpty);
      expect(h.phase, RoundPhase.asking);
      expect(h.engine.outcomes, isEmpty);
    });

    test('birden çok donma: hepsi cevap süresinin dışında kalır', () {
      final h = _asking();
      final s = h.askStart;
      h.clock.setTo(s + _ms(1000));
      h.freeze();
      h.clock.setTo(s + _ms(4000)); // 3 sn donmuş
      h.unfreeze();
      h.clock.setTo(s + _ms(5000));
      h.freeze();
      h.clock.setTo(s + _ms(9000)); // 4 sn donmuş
      h.unfreeze();
      h.clock.setTo(s + _ms(10000));
      // Etkin süre: 10000 − 3000 − 4000 = 3000.
      final o = _outcome(h.answer(h.correctChoice));
      expect(o.answerMs, 3000);
    });

    test(
      'inactive → hidden → paused → resumed: tek ara verme, otomatik sürmez',
      () {
        final h = _asking();
        final s = h.askStart;
        h.clock.setTo(s + _ms(2000));
        expect(h.freeze(), isEmpty); // inactive
        h.clock.setTo(s + _ms(5000));
        expect(h.pause(), [isA<RoundPaused>()]); // hidden
        h.clock.setTo(s + _ms(9000));
        expect(h.pause(), isEmpty); // paused: ikinci ara verme yok
        expect(h.phase, RoundPhase.paused);
        expect(h.engine.summary.wasPaused, isTrue);

        // Uygulama öne gelince (resumed) donma kalkar ama tur kendiliğinden sürmez.
        h.clock.setTo(s + _ms(20000));
        expect(h.unfreeze(), isEmpty);
        expect(h.phase, RoundPhase.paused);
        expect(h.tick(), isEmpty);
        expect(h.answer(h.correctChoice), isEmpty);

        // "Devam Et": kalan süre 8 sn (donma anı 2000 esas; ara vermenin
        // başlangıcı 5000 değil).
        h.clock.setTo(s + _ms(60000));
        expect(h.resume(), [isA<RoundResumed>()]);
        expect(h.phase, RoundPhase.asking);
        expect(h.engine.nextDeadline, s + _ms(68000));
        h.clock.setTo(s + _ms(61000));
        expect(_outcome(h.answer(h.correctChoice)).answerMs, 3000);
      },
    );

    test('ara verilmişken freeze etkisizdir', () {
      final h = _asking();
      h.clock.setTo(h.askStart + _ms(1000));
      h.pause();
      h.clock.advanceMs(3000);
      expect(h.freeze(), isEmpty);
      expect(h.phase, RoundPhase.paused);
      h.clock.advanceMs(3000);
      h.resume();
      // 1 sn harcanmıştı: 9 sn kalır.
      expect(h.engine.nextDeadline, h.clock.now + _ms(9000));
    });

    test('donmamışken unfreeze yok sayılır', () {
      final h = _asking();
      final deadline = h.engine.nextDeadline;
      h.clock.advanceMs(2000);
      expect(h.unfreeze(), isEmpty);
      expect(h.engine.nextDeadline, deadline);
    });

    test('okuma evresinde donma: okuma süresi kalan süreden sürer', () {
      final h = RoundHarness(
        preset: AgePreset.upToTen,
        questions: questionsWith(10, {0: sizedQuestion(0, 30)}),
      );
      h.start();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.tickAtDeadline();
      h.clock.advanceMs(1000);
      h.freeze();
      h.clock.advance(const Duration(minutes: 2));
      expect(h.tick(), isEmpty);
      h.unfreeze();
      expect(h.phase, RoundPhase.reading);
      expect(h.engine.nextDeadline, h.clock.now + _ms(2000));
      expect(h.engine.summary.wasPaused, isFalse);
    });

    test('yalnız donma yaşayan tur "ara verildi" işaretlenmez', () {
      final h = RoundHarness(count: 10);
      h.enterAsking();
      h.clock.advanceMs(1000);
      h.freeze();
      h.clock.advance(const Duration(seconds: 30));
      h.unfreeze();
      h.clock.advanceMs(500);
      h.answer(h.correctChoice);
      h.finishFeedback();
      h.playAll(List.filled(9, const Step.correct(500)));
      expect(h.phase, RoundPhase.finished);
      expect(h.engine.summary.wasPaused, isFalse);
    });
  });

  group('zaman yalnız enjekte edilen saatle ölçülür', () {
    test('başlangıç anı sonucu değiştirmez (sıfırdan ya da 7 gün sonrası)', () {
      final a = RoundHarness();
      final b = RoundHarness(startAt: const Duration(days: 7));
      final steps = [
        const Step.correct(3000),
        const Step.correct(5500),
        const Step.wrong(4000),
        const Step.timeout(),
        const Step.correct(1000),
      ];
      a.playAll(steps);
      b.playAll(steps);
      expect(b.engine.summary.rawScore, a.engine.summary.rawScore);
      expect(b.engine.summary.streakBonus, a.engine.summary.streakBonus);
      expect(
        b.engine.outcomes.map((o) => o.answerMs).toList(),
        a.engine.outcomes.map((o) => o.answerMs).toList(),
      );
    });

    test('saat ilerlemezse hiçbir geçiş olmaz', () {
      final h = RoundHarness();
      h.start();
      for (var i = 0; i < 20; i++) {
        expect(h.tick(), isEmpty);
      }
      expect(h.phase, RoundPhase.countdown);
    });
  });

  group('tur boyutu ve kapasite', () {
    test('kapasite her zaman verilen soru sayısı × 100', () {
      for (final n in [1, 2, 3, 4, 5, 10, 15]) {
        final h = RoundHarness(count: n);
        expect(h.engine.summary.barCapacity, n * 100, reason: 'n=$n');
      }
    });

    test('n = 1: tek soru, tur geri bildirimden sonra biter', () {
      final h = RoundHarness(count: 1);
      h.enterAsking();
      h.correctAt(500);
      expect(h.phase, RoundPhase.feedback);
      expect(h.finishFeedback(), [isA<RoundFinished>()]);
      expect(h.phase, RoundPhase.finished);
    });

    test('n = 4: dört soru sorulur, beşinci yok', () {
      final h = RoundHarness(count: 4);
      final events = h.playAll(List.filled(4, const Step.correct(500)));
      expect(events.ofKind<AskingStarted>().map((e) => e.index), [0, 1, 2, 3]);
      expect(events.last, isA<RoundFinished>());
      expect(h.engine.outcomes, hasLength(4));
    });
  });
}
