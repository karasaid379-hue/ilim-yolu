/// Yarışma denetleyicisi (A4 P6, G21).
///
/// Sahte monotonik saat ve elle `tick`: gerçek bekleme yoktur. Denetleyici
/// `RoundEngine`'i sürer; burada motorun puan hesabı yeniden sınanmaz (o
/// `ilim_core`'dadır), denetleyicinin motorla ses/titreşim, yaşam döngüsü,
/// kayıt ve yeniden başlatma bağlantıları sınanır.
///
/// Sözleşme (uygulayıcı için; ayrıntı raporda):
/// - `roundControllerProvider`: `NotifierProvider.autoDispose<RoundController,
///   RoundUiState>`; yük `pendingRoundProvider`'dan, profil
///   `activeProfileProvider`'dan okunur.
/// - `tick()` çağrı başına motoru bir kez sürer; ekranda tek `Ticker` çağırır.
/// - `barFilled` sesi yalnız `onBarFilled()` ile (puan barının "Doldu!" anı),
///   `barOverflowed` sesi motorun `BarOverflowed` olayında çalınır.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleState;

import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart';

Map<String, Object?> _example(String name) {
  // Tek kaynak: ilim_core'un puanlama vektörleri (docs/03 örnekleri).
  final file = File('../ilim_core/test/fixtures/scoring_v2_vectors.json');
  final vectors = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return (vectors['examples']! as List<Object?>)
      .cast<Map<String, Object?>>()
      .firstWhere((example) => example['name'] == name);
}

List<PlayStep> _steps(Map<String, Object?> example) => [
  for (final row
      in (example['steps']! as List<Object?>).cast<Map<String, Object?>>())
    switch (row['result']) {
      'correct' => PlayStep.correct(row['ms']! as int),
      'wrong' => PlayStep.wrong(row['ms']! as int),
      _ => const PlayStep.timeout(),
    },
];

List<Map<String, Object?>> _rows(Map<String, Object?> example) =>
    (example['steps']! as List<Object?>).cast<Map<String, Object?>>();

void main() {
  group('yükleme', () {
    test('sorular yüklenir, geri sayım başlar, kayıt yazılmaz', () async {
      final rig = RoundRig();
      await rig.open();

      final state = rig.state;
      expect(state.stage, RoundStage.running);
      expect(state.phase, RoundPhase.countdown);
      expect(state.countdownStep, 3);
      expect(state.questionCount, 10);
      expect(state.runId, 'run-1');
      expect(state.summary.totalScore, 0);
      expect(state.saveStatus, RoundSaveStatus.idle);
      expect(rig.audio.events, [SoundEvent.countdownTick]);
      expect(rig.fakeRounds.saveCalls, 0);

      // Kaynak: profilin son 5 turu sorulur, ölçüt ayardan kurulur.
      expect(rig.fakeRounds.recentCalls, [(kuklaProfileId, 5)]);
      final criteria = rig.fakeQuestions.pickCalls.single;
      expect(criteria.level, AgeLevel.genc);
      expect(criteria.count, 10);
      expect(criteria.difficulty, Difficulty.medium);
    });

    test('boş soru listesi: tur başlatılamadı, bekleyen iş yok', () async {
      final rig = RoundRig(questions: FakeQuestions());
      await rig.open();

      expect(rig.state.stage, RoundStage.failed);
      expect(rig.state.failure, RoundStartFailure.noQuestions);
      expect(rig.state.ticking, isFalse);
      // Saat ilerlese de, tick çağrılsa da hiçbir şey olmaz.
      rig
        ..pass(60000)
        ..controller.tick();
      expect(rig.state.stage, RoundStage.failed);
      expect(rig.audio.events, isEmpty);
      expect(rig.haptic.played, isEmpty);
      expect(rig.fakeRounds.saveCalls, 0);
      // Cevap, "Hazırım" ve yaşam döngüsü güvenli yok sayılır.
      rig.controller
        ..answer(0)
        ..ready()
        ..lifecycleChanged(AppLifecycleState.hidden)
        ..lifecycleChanged(AppLifecycleState.resumed);
      expect(rig.state.stage, RoundStage.failed);
      expect(rig.fakeRounds.saveCalls, 0);
    });

    test('tekrar kaynağı yanlışları verir; son turlara bakılmaz', () async {
      final rounds = mistakeRounds(3, profileId: kuklaProfileId);
      final rig = RoundRig(
        rounds: rounds,
        questions: FakeQuestions.fromList(kuklaQuestions(3)),
        config: kuklaConfig(source: RoundSource.review, count: 3),
      );
      await rig.open();

      expect(rig.state.stage, RoundStage.running);
      expect(rig.state.questionCount, 3);
      expect(rig.fakeRounds.recentCalls, isEmpty);
      for (var i = 0; i < 3; i++) {
        rig.play(const PlayStep.correct(1000));
      }
      await rig.settle();

      expect(rig.state.saveStatus, RoundSaveStatus.saved);
      final saved = rig.fakeRounds.saved.last;
      expect(saved.source, RoundSource.review);
      expect(
        {for (final a in saved.answers) a.questionId},
        {'kukla-0000', 'kukla-0001', 'kukla-0002'},
      );
      // Doğru cevaplananlar listeden çıkar; tekrar turu puana ve rozete
      // sayılmaz.
      expect(await rig.mistakes.unresolvedQuestionIds(kuklaProfileId), isEmpty);
      expect(RoundRules.countsTowardScore(saved), isFalse);
      expect(await rig.badges.byRunId(saved.runId), isEmpty);
    });

    test('soru okuma hatası (veritabanı) tur başlatılamadı olur', () async {
      final rig = RoundRig(questionRepository: ThrowingQuestions());
      await rig.open();

      expect(rig.state.stage, RoundStage.failed);
      expect(
        rig.state.failure,
        RoundStartFailure.error,
        reason: 'veri hatası "soru yok" diye gösterilmez',
      );
      expect(rig.fakeRounds.saveCalls, 0);
    });

    test('bekleyen tur ayarı yokken güvenli hata', () async {
      final rig = RoundRig();
      await rig.open(setPending: false);

      expect(rig.state.stage, RoundStage.failed);
      expect(rig.state.failure, RoundStartFailure.error);
      expect(rig.fakeQuestions.pickCalls, isEmpty);
    });
  });

  group('olay → ses ve titreşim eşlemesi', () {
    test('geri sayım: 3 ve 2 kısa tık, 1 parlak tık', () async {
      final rig = RoundRig();
      await rig.open();
      expect(rig.audio.events, [SoundEvent.countdownTick]);

      rig.pass(1000);
      expect(rig.state.countdownStep, 2);
      expect(rig.audio.events, [
        SoundEvent.countdownTick,
        SoundEvent.countdownTick,
      ]);

      rig.pass(1000);
      expect(rig.state.countdownStep, 1);
      expect(rig.audio.events, [
        SoundEvent.countdownTick,
        SoundEvent.countdownTick,
        SoundEvent.countdownLast,
      ]);

      // Cevap evresine geçiş ses çıkarmaz.
      rig.pass(1000);
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.soundCount(SoundEvent.countdownLast), 1);
      expect(rig.audio.events, hasLength(3));
    });

    test('doğru: çan + hafif titreşim; yanlış: bonk; süre doldu: nötr ton '
        '(yanlış ve süre dolunca titreşim yok)', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      rig.audio.clear();
      rig.haptic.clear();

      rig.correctAt(500);
      // Şık seçme tıkı denetleyiciden gelir; çalıp çalmayacağına ses servisi
      // "Düğme / şık seçme" ayarına (varsayılan kapalı) bakarak karar verir.
      expect(rig.audio.events, [SoundEvent.answerSelect, SoundEvent.correct]);
      expect(rig.haptic.played, [HapticKind.light]);
      expect(rig.state.result, AnswerResult.correct);
      rig
        ..landDrop()
        ..endFeedback()
        ..enterAsking();

      rig.audio.clear();
      rig.haptic.clear();
      rig.wrongAt(500);
      expect(rig.audio.events, [SoundEvent.answerSelect, SoundEvent.wrong]);
      expect(rig.haptic.played, isEmpty);
      expect(rig.state.result, AnswerResult.wrong);
      rig
        ..endFeedback()
        ..enterAsking();

      rig.audio.clear();
      rig.expire();
      expect(rig.audio.events, [SoundEvent.timeUp]);
      expect(rig.haptic.played, isEmpty);
      expect(rig.state.result, AnswerResult.timeout);
    });

    test('seri sesleri x2…x6 yükselir, sonrası x6 kalır; ses doğrunun '
        'üstüne gelir', () async {
      final rig = RoundRig();
      await rig.open();
      final expected = [
        [SoundEvent.correct],
        [SoundEvent.correct, SoundEvent.streakX2],
        [SoundEvent.correct, SoundEvent.streakX3],
        [SoundEvent.correct, SoundEvent.streakX4],
        [SoundEvent.correct, SoundEvent.streakX5],
        [SoundEvent.correct, SoundEvent.streakX6],
        [SoundEvent.correct, SoundEvent.streakX6],
        [SoundEvent.correct, SoundEvent.streakX6],
      ];
      for (var k = 1; k <= expected.length; k++) {
        rig
          ..enterAsking()
          ..audio.clear();
        rig.correctAt(500);
        // Yıldız ışıltısı aynı cevapta gelebilir; bu testin konusu değil.
        final heard = [
          for (final e in rig.audio.events)
            if (e != SoundEvent.starLit && e != SoundEvent.answerSelect) e,
        ];
        expect(heard, expected[k - 1], reason: 'seri $k');
        expect(rig.state.streak, k);
        rig
          ..landDrop()
          ..endFeedback();
      }
    });

    test('yanlış seriyi bozar: sonraki doğruda x2 yeniden başlar', () async {
      final rig = RoundRig();
      await rig.open();
      rig
        ..play(const PlayStep.correct(500))
        ..play(const PlayStep.correct(500))
        ..play(const PlayStep.wrong(500))
        ..enterAsking()
        ..audio.clear();
      rig.correctAt(500);
      expect(rig.audio.events.where((e) => e != SoundEvent.answerSelect), [
        SoundEvent.correct,
      ]);
      expect(rig.state.streak, 1);
    });

    test('bonus damlası: bara inene kadar sayıya girmez; inince "plink", '
        'ikinci çağrı etkisiz', () async {
      final rig = RoundRig();
      await rig.open();
      rig.play(const PlayStep.correct(500));
      rig
        ..enterAsking()
        ..audio.clear();
      rig.correctAt(500); // seri 2: bonus +3

      expect(rig.state.pendingDrop, 3);
      expect(rig.state.shownBonus, 0);
      expect(rig.state.summary.streakBonus, 3);
      expect(rig.soundCount(SoundEvent.bonusDropLanded), 0);

      rig.controller.onBonusDropLanded();
      expect(rig.state.pendingDrop, 0);
      expect(rig.state.shownBonus, 3);
      expect(rig.soundCount(SoundEvent.bonusDropLanded), 1);

      rig.controller.onBonusDropLanded();
      expect(rig.state.shownBonus, 3);
      expect(rig.soundCount(SoundEvent.bonusDropLanded), 1);
    });

    test('bonus olmayan cevapta damla yok', () async {
      final rig = RoundRig();
      await rig.open();
      rig
        ..enterAsking()
        ..correctAt(500);
      expect(rig.state.pendingDrop, 0);
      rig.controller.onBonusDropLanded();
      expect(rig.soundCount(SoundEvent.bonusDropLanded), 0);
    });

    test('yıldız ışıltısı puan barının bildirimine bağlıdır; yıldız başına bir '
        'kez (%30, %60, %80)', () async {
      final rig = RoundRig();
      await rig.open();
      // Toplam: 100, 203, 309 (★), 418, 530, 645 (★★), 760, 875 (★★★), 990,
      // 1105. Bar yanan yıldız sayısını bildirir (burada bar yok: elle).
      const lit = [0, 0, 1, 1, 1, 2, 2, 3, 3, 3];
      final cumulative = <int>[];
      for (var i = 0; i < exampleC.length; i++) {
        rig.play(exampleC[i]);
        expect(
          rig.soundCount(SoundEvent.starLit),
          i == 0 ? 0 : cumulative.last,
          reason: 'ses zamana göre değil bardan gelir',
        );
        rig.controller.onStarLit(lit[i]);
        // Aynı sayının yinelenmesi ve geri gitmesi ses çıkarmaz.
        rig.controller
          ..onStarLit(lit[i])
          ..onStarLit(lit[i] - 1);
        cumulative.add(rig.soundCount(SoundEvent.starLit));
      }
      expect(cumulative, [0, 0, 1, 1, 1, 2, 2, 3, 3, 3]);
    });

    test('yıldız ışıltısı: yeni turda sayaç sıfırlanır; tur dışında '
        'çalmaz', () async {
      final idle = RoundRig();
      await idle.open(setPending: false);
      expect(idle.state.stage, RoundStage.failed);
      idle.controller.onStarLit(1);
      expect(idle.soundCount(SoundEvent.starLit), 0, reason: 'tur yok');

      final rig = RoundRig();
      await rig.open();
      await rig.playAll(exampleC);
      rig.controller.onStarLit(3);
      expect(rig.soundCount(SoundEvent.starLit), 1);
      await rig.controller.playAgain();
      await rig.settle();
      rig.controller.onStarLit(1);
      expect(
        rig.soundCount(SoundEvent.starLit),
        2,
        reason: 'tekrar oyna: yıldızlar yeniden yanar',
      );
    });

    test('kusursuz tur: sesler ve titreşimler (bar doldu/taştı birer kez, '
        'tur sonu sesi en sonda)', () async {
      final rig = RoundRig();
      await rig.open();
      const lit = [0, 0, 1, 1, 1, 2, 2, 3, 3];
      for (var i = 0; i < 9; i++) {
        rig.play(exampleC[i]);
        // Puan barının bildirimi (ekranda IyScoreBar.onStarLit).
        rig.controller.onStarLit(lit[i]);
      }
      // Son cevaba kadar bar dolmadı ve taşmadı.
      expect(rig.soundCount(SoundEvent.barFilled), 0);
      expect(rig.soundCount(SoundEvent.barOverflowed), 0);

      rig
        ..enterAsking()
        ..correctAt(1000);
      // Bar "Doldu!" anı puan barından gelir; denetleyici o zamana kadar
      // çalmaz. İki kez bildirilse de tur içinde bir kez çalar.
      expect(rig.soundCount(SoundEvent.barFilled), 0);
      rig.landDrop();
      rig.controller
        ..onBarFilled()
        ..onBarFilled();
      rig.endFeedback();
      await rig.settle();

      expect(rig.state.stage, RoundStage.finished);
      expect(rig.state.summary.totalScore, 1105);
      expect(rig.soundCount(SoundEvent.barFilled), 1);
      expect(rig.soundCount(SoundEvent.barOverflowed), 1);
      expect(rig.soundCount(SoundEvent.starLit), 3);
      expect(rig.soundCount(SoundEvent.roundEnd), 1);
      expect(rig.audio.events.last, SoundEvent.roundEnd);
      expect(rig.soundCount(SoundEvent.correct), 10);
      expect(rig.soundCount(SoundEvent.countdownTick), 2);
      expect(rig.soundCount(SoundEvent.countdownLast), 1);
      // x2, x3, x4, x5 birer kez; x6 serinin 6.–10. cevapları (5 kez).
      expect(rig.soundCount(SoundEvent.streakX2), 1);
      expect(rig.soundCount(SoundEvent.streakX3), 1);
      expect(rig.soundCount(SoundEvent.streakX4), 1);
      expect(rig.soundCount(SoundEvent.streakX5), 1);
      expect(rig.soundCount(SoundEvent.streakX6), 5);
      expect(rig.soundCount(SoundEvent.bonusDropLanded), 9);

      // Her ses kendi titreşimini sırayla verir; yalnız doğru, x3, x6, bar
      // doldu/taştı ve tur sonu titreşir.
      expect(rig.haptic.played, [
        for (final e in rig.audio.events)
          if (e.haptic != HapticKind.none) e.haptic,
      ]);
      expect(
        rig.haptic.played.where((h) => h == HapticKind.medium),
        hasLength(3),
      );
    });

    test('tur sonundan sonra tick ve cevap ses çıkarmaz', () async {
      final rig = RoundRig();
      await rig.open();
      await rig.playAll(exampleC);
      final heard = rig.audio.events.length;

      rig
        ..pass(5000)
        ..controller.answer(0);
      expect(rig.audio.events, hasLength(heard));
      expect(rig.soundCount(SoundEvent.roundEnd), 1);
    });
  });

  group('cevap kabulü (K2)', () {
    test('geri sayımda ve okuma evresinde dokunuş yok sayılır', () async {
      final rig = RoundRig(age: 9);
      await rig.open();
      rig.controller.answer(0);
      expect(rig.state.summary.correctCount + rig.state.summary.wrongCount, 0);
      expect(rig.state.phase, RoundPhase.countdown);

      while (rig.state.phase == RoundPhase.countdown) {
        rig.pass(1000);
      }
      expect(rig.state.phase, RoundPhase.reading);
      rig.controller.answer(0);
      expect(rig.state.phase, RoundPhase.reading);
      expect(rig.state.outcome, isNull);
    });

    test('aynı soruda yalnız ilk cevap geçerli', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      final right = rig.correctChoice;
      final wrong = rig.wrongChoice;
      rig.answerAt(500, wrong);
      rig.controller
        ..answer(right)
        ..answer(wrong);

      expect(rig.state.summary.wrongCount, 1);
      expect(rig.state.summary.correctCount, 0);
      expect(rig.state.chosenIndex, wrong);
      expect(rig.soundCount(SoundEvent.wrong), 1);
      expect(rig.soundCount(SoundEvent.correct), 0);
    });

    test('t == L oyuncu lehine kabul edilir', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      rig.correctAt(10000);

      expect(rig.state.result, AnswerResult.correct);
      // c = 60, yavaş: en az puan c × 100 / 100.
      expect(rig.state.outcome!.points, 60);
    });

    test(
      'süre dolduktan sonra (tick yapılmadan) gelen dokunuş reddedilir',
      () async {
        final rig = RoundRig();
        await rig.open();
        rig.enterAsking();
        rig.audio.clear();
        rig.clock.now = rig.askStart + const Duration(milliseconds: 10001);
        rig.controller.answer(rig.correctChoice);

        expect(rig.state.result, AnswerResult.timeout);
        expect(rig.state.summary.correctCount, 0);
        expect(rig.state.summary.timeoutCount, 1);
        // Dokunuşun tıkı çalar (ayara göre), cevap süre doldu sayılır.
        expect(rig.audio.events, [SoundEvent.answerSelect, SoundEvent.timeUp]);
      },
    );

    test('süre sayacı: kalan oran ve saniye; süresizde süre yok', () async {
      final classic = RoundRig();
      await classic.open();
      classic.enterAsking();
      expect(classic.state.timed, isTrue);
      expect(classic.controller.timer.value.fraction, closeTo(1, 1e-9));
      expect(classic.controller.timer.value.secondsLeft, 10);
      classic.pass(4000);
      expect(classic.controller.timer.value.fraction, closeTo(0.6, 0.001));
      expect(classic.controller.timer.value.secondsLeft, 6);

      final relaxed = RoundRig(mode: QuizMode.relaxed);
      await relaxed.open();
      relaxed.enterAsking();
      relaxed.pass(5000);
      expect(relaxed.controller.timer.value.fraction, closeTo(0.75, 0.001));
      expect(relaxed.controller.timer.value.secondsLeft, 15);

      final untimed = RoundRig(mode: QuizMode.untimed);
      await untimed.open();
      untimed.enterAsking();
      expect(untimed.state.timed, isFalse);
      // Süresizde bekleme süreyi doldurmaz.
      untimed.pass(3600 * 1000);
      expect(untimed.state.phase, RoundPhase.asking);
      untimed.correctAt(3600 * 1000);
      expect(untimed.state.outcome!.points, 100);
    });
  });

  group('okuma evresi ve sesli okuma (karar 1, 8)', () {
    test('11+ yaşta sesli okuma yeteneği yokken okuma evresi yok', () async {
      final rig = RoundRig();
      await rig.open();
      expect(rig.state.readAloudAvailable, isFalse);
      while (rig.state.phase == RoundPhase.countdown) {
        rig.pass(1000);
      }
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.state.readingDuration, isNull);
    });

    test(
      'yetenek var ama okuma cihaz üstünde değilse hâlâ okuma evresi yok',
      () async {
        final rig = RoundRig(
          readAloud: FakeQuestionReadAloud(
            capabilities: ReadAloudCapabilities(
              available: true,
              onDevice: false,
              locales: const [readAloudLocaleTr],
            ),
          ),
        );
        await rig.open();
        expect(rig.state.readAloudAvailable, isFalse);
        while (rig.state.phase == RoundPhase.countdown) {
          rig.pass(1000);
        }
        expect(rig.state.phase, RoundPhase.asking);
      },
    );

    for (final mode in QuizMode.values) {
      test('≤10 yaşta ${mode.name} modunda da okuma evresi var '
          '(süre sorudan hesaplanır, "Hazırım" ile geçilir)', () async {
        final rig = RoundRig(age: 9, mode: mode);
        await rig.open();
        while (rig.state.phase == RoundPhase.countdown) {
          rig.pass(1000);
        }
        expect(rig.state.phase, RoundPhase.reading);
        expect(
          rig.state.readingDuration,
          const ReadingTimePolicy().durationFor(rig.question),
        );
        // Okuma sırasında cevap süresi işlemez.
        rig.pass(1000);
        expect(rig.state.phase, RoundPhase.reading);
        expect(rig.state.outcome, isNull);

        rig.controller.ready();
        expect(rig.state.phase, RoundPhase.asking);
        expect(rig.state.timed, mode != QuizMode.untimed);
      });
    }

    test(
      '1–3 yaş varsayılan ayarlarıyla (süresiz) okuma evresi görünür',
      () async {
        final rig = RoundRig(age: 2, mode: QuizMode.untimed);
        await rig.open();
        while (rig.state.phase == RoundPhase.countdown) {
          rig.pass(1000);
        }
        expect(rig.state.phase, RoundPhase.reading);
        expect(rig.state.timed, isFalse);
      },
    );

    test('okuma süresi dolunca kendiliğinden cevap evresi başlar', () async {
      final rig = RoundRig(age: 9);
      await rig.open();
      while (rig.state.phase == RoundPhase.countdown) {
        rig.pass(1000);
      }
      final duration = rig.state.readingDuration!;
      rig.pass(duration.inMilliseconds - 1);
      expect(rig.state.phase, RoundPhase.reading);
      rig.pass(1);
      expect(rig.state.phase, RoundPhase.asking);
      // Cevap süresi şimdi başladı.
      expect(rig.askStart, rig.clock.now);
    });

    test('okuma süresi kayda yazılır ve puanı etkilemez', () async {
      final rig = RoundRig(age: 9);
      await rig.open();
      while (rig.state.phase == RoundPhase.countdown) {
        rig.pass(1000);
      }
      rig
        ..pass(2000)
        ..controller.ready();
      rig.correctAt(500);
      expect(rig.state.outcome!.points, 100);
      rig
        ..landDrop()
        ..endFeedback();
      for (var i = 0; i < 9; i++) {
        rig.play(const PlayStep.correct(500));
      }
      await rig.settle();

      final answers = rig.fakeRounds.saved.single.answers;
      expect(answers.first.readingMs, 2000);
      expect(answers.skip(1).map((a) => a.readingMs), everyElement(0));
    });

    test('sesli okuma açıkken 11+ yaşta okuma evresi açılır; okuma '
        'bitince cevap evresi', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(
        readAloud: reader,
        sound: const SoundPrefs(readAloud: true),
      );
      await rig.open();
      expect(rig.state.readAloudAvailable, isTrue);
      while (rig.state.phase == RoundPhase.countdown) {
        rig.pass(1000);
      }
      await rig.settle();

      expect(rig.state.phase, RoundPhase.reading);
      expect(reader.speakCalls, hasLength(1));
      expect(reader.speakCalls.single.text, contains(rig.question.text));
      expect(reader.speakCalls.single.locale, readAloudLocaleTr);
      expect(
        reader.speakCalls.single.maxDuration,
        lessThanOrEqualTo(const Duration(seconds: 20)),
      );
      // Okuma sürerken formül süresi dolsa da cevap evresi açılmaz.
      rig.pass(10000);
      expect(rig.state.phase, RoundPhase.reading);

      reader.finish();
      await rig.settle();
      expect(rig.state.phase, RoundPhase.asking);
    });

    test('"Hazırım" sesli okumayı durdurur', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(
        readAloud: reader,
        sound: const SoundPrefs(readAloud: true),
      );
      await rig.open();
      while (rig.state.phase == RoundPhase.countdown) {
        rig.pass(1000);
      }
      await rig.settle();
      rig.controller.ready();
      await rig.settle();

      expect(rig.state.phase, RoundPhase.asking);
      expect(reader.stopCalls, greaterThanOrEqualTo(1));
      expect(reader.isSpeaking, isFalse);
    });

    test('sesli okuma 20 sn\'yi aşarsa ses durdurulur ve cevap evresi '
        'başlar', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(
        readAloud: reader,
        sound: const SoundPrefs(readAloud: true),
      );
      await rig.open();
      while (rig.state.phase == RoundPhase.countdown) {
        rig.pass(1000);
      }
      await rig.settle();

      rig.pass(19999);
      expect(rig.state.phase, RoundPhase.reading);
      rig.pass(1);
      await rig.settle();
      expect(rig.state.phase, RoundPhase.asking);
      expect(reader.stopCalls, greaterThanOrEqualTo(1));
    });
  });

  group('yaşam döngüsü (K3, karar 13)', () {
    test('inactive süreyi dondurur; geri dönünce sessizce sürer, ara '
        'verildi işareti yok', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      rig.pass(3000);

      rig.controller.lifecycleChanged(AppLifecycleState.inactive);
      expect(rig.state.frozen, isTrue);
      expect(rig.state.phase, RoundPhase.asking, reason: '"Devam Et" yok');
      // Donmuşken ne kadar beklenirse beklensin süre dolmaz.
      rig.pass(60000);
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.audio.events, isNot(contains(SoundEvent.timeUp)));
      // Donmuşken dokunuş kabul edilmez.
      rig.controller.answer(rig.correctChoice);
      expect(rig.state.outcome, isNull);

      rig.controller.lifecycleChanged(AppLifecycleState.resumed);
      expect(rig.state.frozen, isFalse);
      expect(rig.state.phase, RoundPhase.asking, reason: 'kendiliğinden sürer');
      rig.controller.tick();
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.controller.timer.value.secondsLeft, 7);

      // Donma süresi cevap süresine eklenmez: 3000 + 1000 = 4000 ms.
      rig.clock.now += const Duration(seconds: 1);
      rig.controller.answer(rig.correctChoice);
      expect(rig.state.outcome!.points, 87);
      rig
        ..landDrop()
        ..endFeedback();
      for (var i = 0; i < 9; i++) {
        rig.play(const PlayStep.correct(500));
      }
      await rig.settle();

      final saved = rig.fakeRounds.saved.single;
      expect(saved.paused, isFalse, reason: 'donma işaret koymaz');
      expect(saved.answers.first.answerMs, 4000);
    });

    test('hidden ve paused tam ara vermedir; geri dönüşte tur kendiliğinden '
        'sürmez, Devam Et kalan süreden sürdürür', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      rig.pass(2000);

      rig.controller
        ..lifecycleChanged(AppLifecycleState.inactive)
        ..lifecycleChanged(AppLifecycleState.hidden);
      expect(rig.state.phase, RoundPhase.paused);
      rig.controller.lifecycleChanged(AppLifecycleState.paused);
      rig.pass(60000);
      expect(rig.state.phase, RoundPhase.paused);
      expect(rig.audio.events, isNot(contains(SoundEvent.timeUp)));
      // Ara verilmişken dokunuş kabul edilmez.
      rig.controller.answer(rig.correctChoice);
      expect(rig.state.outcome, isNull);

      rig.controller
        ..lifecycleChanged(AppLifecycleState.hidden)
        ..lifecycleChanged(AppLifecycleState.inactive)
        ..lifecycleChanged(AppLifecycleState.resumed);
      rig.pass(60000);
      expect(
        rig.state.phase,
        RoundPhase.paused,
        reason: 'kendiliğinden sürmez; "Devam Et" beklenir',
      );
      expect(rig.state.frozen, isFalse);

      rig.controller
        ..resume()
        ..tick();
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.controller.timer.value.secondsLeft, 8);
      // 2000 + 1000 = 3000 ms.
      rig.clock.now += const Duration(seconds: 1);
      rig.controller.answer(rig.correctChoice);
      expect(rig.state.outcome!.points, 91);
      rig
        ..landDrop()
        ..endFeedback();
      for (var i = 0; i < 9; i++) {
        rig.play(const PlayStep.correct(500));
      }
      await rig.settle();

      final saved = rig.fakeRounds.saved.single;
      expect(saved.paused, isTrue);
      expect(saved.answers.first.answerMs, 3000);
    });

    test('inactive atlanıp doğrudan hidden gelirse de ara verilir', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      rig.controller.lifecycleChanged(AppLifecycleState.hidden);
      expect(rig.state.phase, RoundPhase.paused);
    });

    test(
      'geri sayımda ara verilebilir; Devam Et kalan süreden sürer',
      () async {
        final rig = RoundRig();
        await rig.open();
        rig.pass(500);
        rig.controller.lifecycleChanged(AppLifecycleState.hidden);
        rig.pass(30000);
        expect(rig.state.phase, RoundPhase.paused);
        rig.controller
          ..lifecycleChanged(AppLifecycleState.resumed)
          ..resume();
        rig.pass(499);
        expect(rig.state.phase, RoundPhase.countdown);
        expect(rig.state.countdownStep, 3);
        rig.pass(1);
        expect(rig.state.countdownStep, 2);
      },
    );

    test('çıkış onayı turu durdurur; Vazgeç ile kalan süreden sürer', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      rig.pass(3000);

      rig.controller.requestExit();
      expect(rig.state.exitConfirmOpen, isTrue);
      expect(rig.state.phase, RoundPhase.paused);
      rig.pass(60000);
      expect(rig.state.phase, RoundPhase.paused);
      expect(rig.audio.events, isNot(contains(SoundEvent.timeUp)));

      rig.controller
        ..cancelExit()
        ..tick();
      expect(rig.state.exitConfirmOpen, isFalse);
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.controller.timer.value.secondsLeft, 7);
      rig.pass(1000);
      expect(rig.state.phase, RoundPhase.asking);
    });

    test('Devam Et katmanından "Turu bırak": Vazgeç katmana döner', () async {
      final rig = RoundRig();
      await rig.open();
      rig.enterAsking();
      rig.controller.lifecycleChanged(AppLifecycleState.hidden);
      rig.controller
        ..lifecycleChanged(AppLifecycleState.resumed)
        ..requestExit();
      expect(rig.state.exitConfirmOpen, isTrue);
      expect(rig.state.phase, RoundPhase.paused);

      rig.controller.cancelExit();
      expect(rig.state.exitConfirmOpen, isFalse);
      expect(
        rig.state.phase,
        RoundPhase.paused,
        reason: 'ara vermeyi başlatan onay değildi; Devam Et beklenir',
      );
    });

    test('onaylı çıkış: kayıt yok, tur kapanır', () async {
      final rig = RoundRig();
      await rig.open();
      rig
        ..play(const PlayStep.correct(500))
        ..play(const PlayStep.correct(500))
        ..enterAsking();
      rig.controller
        ..requestExit()
        ..confirmExit();
      await rig.settle();

      expect(rig.state.stage, RoundStage.exited);
      expect(rig.fakeRounds.saveCalls, 0);
      expect(rig.fakeRounds.saved, isEmpty);
      expect(rig.soundCount(SoundEvent.roundEnd), 0);
    });

    test('yarıda kapanınca (ekran atılır) kayıt yazılmaz', () async {
      final rig = RoundRig();
      await rig.open();
      for (var i = 0; i < 5; i++) {
        rig.play(const PlayStep.correct(500));
      }
      rig
        ..enterAsking()
        ..correctAt(500);
      await rig.closeScreen();
      await rig.settle();

      expect(rig.fakeRounds.saveCalls, 0);
      expect(rig.fakeRounds.saved, isEmpty);
    });
  });

  group('kayıt (K5)', () {
    for (final name in ['A', 'B', 'C']) {
      test(
        'Örnek $name: motor + denetleyici + kayıt vektörle birebir',
        () async {
          final example = _example(name);
          final expected = example['expected']! as Map<String, Object?>;
          final rig = RoundRig(age: example['preset'] == 'upToTen' ? 9 : 12);
          await rig.open();
          await rig.playAll(_steps(example));

          expect(rig.state.stage, RoundStage.finished);
          expect(rig.state.phase, RoundPhase.finished);
          expect(rig.state.saveStatus, RoundSaveStatus.saved);
          final summary = rig.state.summary;
          expect(summary.rawScore, expected['rawScore'], reason: 'ham puan');
          expect(summary.streakBonus, expected['streakBonus']);
          expect(summary.totalScore, expected['totalScore']);
          expect(summary.barCapacity, expected['barCapacity']);
          expect(summary.overflow, expected['overflow']);
          expect(summary.stars, expected['stars']);

          final saved = rig.fakeRounds.saved.single;
          expect(saved.rawScore, expected['rawScore']);
          expect(saved.streakBonus, expected['streakBonus']);
          expect(saved.penaltyPoints, expected['penaltyPoints']);
          expect(saved.totalScore, expected['totalScore']);
          expect(saved.barCapacity, expected['barCapacity']);
          expect(saved.correctCount, expected['correctCount']);
          expect(saved.wrongCount, expected['wrongCount']);
          expect(saved.lateCount, expected['timeoutCount']);
          expect(saved.bestStreak, expected['longestStreak']);
          expect(saved.averageResponseMs, expected['averageResponseMs']);
          expect(saved.medianCorrectMs, expected['medianCorrectMs']);
          expect(saved.guaranteePercent, example['c']);
          expect(saved.scoringVersion, 2);
          expect(saved.streakStep, 3);
          expect(saved.streakCap, 5);
          expect(saved.paused, isFalse);

          // Cevap kayıtları sırayla, vektördeki puan ve bonusla.
          final rows = _rows(example);
          expect(saved.answers, hasLength(10));
          for (var i = 0; i < 10; i++) {
            final answer = saved.answers[i];
            final row = rows[i];
            expect(answer.index, i);
            expect(answer.questionId, rig.askedIds[i], reason: 'soru sırası');
            expect(answer.correct, row['result'] == 'correct', reason: '#$i');
            expect(answer.choice == null, row['result'] == 'timeout');
            expect(answer.points, row['points'], reason: 'puan #$i');
            expect(answer.bonus, row['bonus'], reason: 'bonus #$i');
            if (row['ms'] != null) expect(answer.answerMs, row['ms']);
          }
        },
      );
    }

    test('kayıt alanları: tur ayarı, profil ve paket ayrı gelir', () async {
      final rig = RoundRig();
      await rig.open();
      final startedAt = rig.wallNow;
      await rig.playAll(exampleC);

      final saved = rig.fakeRounds.saved.single;
      expect(saved.runId, 'run-1');
      expect(saved.profileId, kuklaProfileId);
      expect(saved.topicIds, isEmpty, reason: 'Karışık');
      expect(saved.difficulty, Difficulty.medium);
      expect(saved.questionCount, 10);
      expect(saved.penaltyEnabled, isFalse);
      expect(saved.mode, QuizMode.classic);
      expect(saved.source, RoundSource.standard);
      expect(saved.packVersion, testPackVersion);
      expect(saved.startedAt.isAfter(startedAt), isFalse);
      expect(saved.finishedAt.isBefore(saved.startedAt), isFalse);
      expect(saved.finishedAt.isAtSameMomentAs(rig.wallNow), isTrue);
      expect(saved.rawScore, 1000);
      expect(saved.streakBonus, 105);
      expect(saved.totalScore, 1105);
      expect(saved.bestStreak, 10);
      expect(rig.state.summary.overflow, 105);
    });

    test('eksi puan: ham puan negatif olabilir, ceza ayrıca yazılır', () async {
      final rig = RoundRig(age: 19, penalty: true);
      await rig.open();
      await rig.playAll([
        const PlayStep.wrong(500),
        const PlayStep.wrong(500),
        for (var i = 0; i < 8; i++) const PlayStep.correct(500),
      ]);

      final saved = rig.fakeRounds.saved.single;
      expect(saved.penaltyEnabled, isTrue);
      // 4 şıkta ceza 33: 2 × 33 = 66; 8 doğru × 100 = 800; ham 734.
      expect(saved.penaltyPoints, 66);
      expect(saved.rawScore, 734);
      // 8 doğrunun serisi: 0 + 3 + 6 + 9 + 12 + 15 + 15 + 15 = 75.
      expect(saved.streakBonus, 75);
      expect(saved.totalScore, 809);
      expect(saved.guaranteePercent, 60);
    });

    test('ham puan negatifken toplam 0 kalır (karar 9)', () async {
      final rig = RoundRig(age: 19, penalty: true);
      await rig.open();
      for (var i = 0; i < 6; i++) {
        rig.play(const PlayStep.wrong(500));
      }
      expect(rig.state.summary.rawScore, -198);
      expect(rig.state.summary.totalScore, 0);

      rig
        ..play(const PlayStep.correct(9999))
        ..play(const PlayStep.correct(9999));
      // Ham: −198 + 60 + 60 = −78; bonus 3; toplam 0.
      expect(rig.state.summary.rawScore, -78);
      expect(rig.state.summary.streakBonus, 3);
      expect(rig.state.summary.totalScore, 0);
      expect(rig.state.shownBonus, 3);
    });

    test('kayıt sürerken "kaydediliyor", bitince "kaydedildi"; ikinci '
        'deneme araya girmez', () async {
      final inner = FakeRounds();
      final gated = GatedRounds(inner)..gate = Completer<void>();
      final rig = RoundRig(rounds: inner, roundRepository: gated);
      await rig.open();
      await rig.playAll(exampleC);

      expect(rig.state.stage, RoundStage.finished);
      expect(rig.state.saveStatus, RoundSaveStatus.saving);
      expect(gated.calls, 1);
      await rig.controller.retrySave();
      expect(gated.calls, 1, reason: 'sürerken yeni deneme açılmaz');

      gated.gate!.complete();
      await rig.settle();
      expect(rig.state.saveStatus, RoundSaveStatus.saved);
      expect(inner.saved, hasLength(1));
    });

    test('kayıt hatası: "Tekrar dene" aynı kimlikle tek kayıt yazar, tur '
        'sonu sesi yinelenmez', () async {
      final rig = RoundRig(rounds: FakeRounds(failSaves: 1));
      await rig.open();
      final before = await rig.container.read(dailyProgressProvider.future);
      expect(before.roundsToday, 0);

      await rig.playAll(exampleC);
      expect(rig.state.stage, RoundStage.finished);
      expect(rig.state.saveStatus, RoundSaveStatus.error);
      expect(rig.fakeRounds.saved, isEmpty);
      expect(rig.fakeRounds.saveCalls, 1);
      // Kayıt yokken günlük ilerleme değişmez.
      expect(
        (await rig.container.read(dailyProgressProvider.future)).roundsToday,
        0,
      );

      await rig.controller.retrySave();
      await rig.settle();
      expect(rig.state.saveStatus, RoundSaveStatus.saved);
      expect(rig.fakeRounds.saveCalls, 2);
      expect(rig.fakeRounds.saved, hasLength(1));
      expect(rig.fakeRounds.saved.single.runId, 'run-1');
      expect(rig.issuedRunIds, ['run-1'], reason: 'yeni kimlik üretilmez');
      expect(rig.soundCount(SoundEvent.roundEnd), 1);

      // Başarıdan sonra "Tekrar dene" bir şey yazmaz.
      await rig.controller.retrySave();
      expect(rig.fakeRounds.saveCalls, 2);
    });

    test('art arda kayıt hataları: sonunda yine tek kayıt', () async {
      final rig = RoundRig(rounds: FakeRounds(failSaves: 2));
      await rig.open();
      await rig.playAll(exampleC);
      expect(rig.state.saveStatus, RoundSaveStatus.error);

      await rig.controller.retrySave();
      expect(rig.state.saveStatus, RoundSaveStatus.error);
      expect(rig.fakeRounds.saved, isEmpty);

      await rig.controller.retrySave();
      expect(rig.state.saveStatus, RoundSaveStatus.saved);
      expect(rig.fakeRounds.saved, hasLength(1));
      expect(rig.fakeRounds.saved.single.runId, 'run-1');
      expect(rig.issuedRunIds, hasLength(1));
    });

    test(
      'kayıt hatasında "Çık" onay ister; onaylanınca tur kaybolur',
      () async {
        final rig = RoundRig(rounds: FakeRounds(failSaves: 1));
        await rig.open();
        await rig.playAll(exampleC);
        expect(rig.state.saveStatus, RoundSaveStatus.error);

        rig.controller.requestExit();
        expect(rig.state.exitConfirmOpen, isTrue);
        rig.controller.cancelExit();
        expect(rig.state.exitConfirmOpen, isFalse);
        expect(rig.state.saveStatus, RoundSaveStatus.error);

        rig.controller
          ..requestExit()
          ..confirmExit();
        await rig.settle();
        expect(rig.state.stage, RoundStage.exited);
        expect(rig.fakeRounds.saved, isEmpty);
      },
    );

    test('başarılı kayıttan sonra günlük ilerleme yenilenir', () async {
      final rig = RoundRig();
      await rig.open();
      expect(
        (await rig.container.read(dailyProgressProvider.future)).roundsToday,
        0,
      );

      await rig.playAll(exampleC);
      expect(rig.state.saveStatus, RoundSaveStatus.saved);
      final after = await rig.container.read(dailyProgressProvider.future);
      expect(after.roundsToday, 1);
      expect(after.streakDays, 1);
    });

    test('kayıt sürerken ekran kapanırsa da günlük ilerleme yenilenir', () async {
      final inner = FakeRounds();
      final gated = GatedRounds(inner)..gate = Completer<void>();
      final rig = RoundRig(rounds: inner, roundRepository: gated);
      // Ana ekran ilerlemeyi dinliyor (sağlayıcı canlı kalır).
      final home = rig.container.listen(dailyProgressProvider, (_, _) {});
      addTearDown(home.close);
      await rig.open();
      expect(
        (await rig.container.read(dailyProgressProvider.future)).roundsToday,
        0,
      );
      await rig.playAll(exampleC);
      expect(rig.state.saveStatus, RoundSaveStatus.saving);

      // Kullanıcı "Sonucu gör"ü beklemeden ekrandan çıktı: denetleyici atılır.
      await rig.closeScreen();
      gated.gate!.complete();
      await rig.settle();

      expect(inner.saved, hasLength(1));
      final after = await rig.container.read(dailyProgressProvider.future);
      expect(after.roundsToday, 1, reason: 'ana ekran eski sayıyı göstermez');
    });
  });

  group('A5: konu kaydı, rozetler ve yenileme', () {
    Future<List<BadgeId>> badgeIds(RoundRig rig) async => [
      for (final badge in await rig.badges.earned(kuklaProfileId)) badge.id,
    ];

    test('cevap kaydına konu ve zorluk yazılır', () async {
      // Karışık ayarlı tur: kayda ayarın değil sorunun zorluğu yazılır.
      final rig = RoundRig(
        config: RoundConfig(
          topics: TopicSelection.mixed,
          difficulty: Difficulty.mixed,
          requestedCount: 10,
          availableCount: 10,
          timeMode: QuizMode.classic,
          penalty: false,
          level: AgeLevel.genc,
          agePreset: AgePreset.elevenToTwelve,
        ),
        questionList: [
          for (var i = 0; i < 10; i++)
            kuklaQuestion(i, difficulty: Difficulty.hard),
        ],
      );
      await rig.open();
      await rig.playAll(exampleC);

      final answers = rig.fakeRounds.saved.single.answers;
      expect({for (final a in answers) a.topicId}, {'ilmihal.namaz'});
      expect({for (final a in answers) a.difficulty}, {Difficulty.hard});
    });

    test('rozet kayıttan sonra bu turla verilir; ikinci turda ve sonuç '
        'yeniden açılınca tektir', () async {
      final rig = RoundRig();
      await rig.open();
      await rig.playAll(exampleC);

      const expected = [
        BadgeId.firstStep,
        BadgeId.streakMaster,
        BadgeId.streakChampion,
      ];
      expect(await badgeIds(rig), expected);
      expect({for (final b in rig.badges.all) b.runId}, {'run-1'});

      await rig.controller.retrySave();
      await rig.controller.playAgain();
      await rig.settle();
      await rig.playAll(exampleC);
      expect(rig.fakeRounds.saved, hasLength(2));
      expect(await badgeIds(rig), expected);

      for (var i = 0; i < 2; i++) {
        final result = await rig.container.read(
          roundResultProvider('run-1').future,
        );
        expect([for (final b in result!.newBadges) b.id], expected);
      }
      final second = await rig.container.read(
        roundResultProvider('run-2').future,
      );
      expect(second!.newBadges, isEmpty);
    });

    test('geri taramayla gelen rozet yeni sonuçta "yeni" görünmez', () async {
      final rig = RoundRig();
      await rig.badges.award([
        (
          profileId: kuklaProfileId,
          id: BadgeId.firstStep,
          detail: '',
          runId: 'eski-tur',
          earnedAt: DateTime.utc(2026),
        ),
      ]);
      await rig.open();
      await rig.playAll(exampleC);

      final result = await rig.container.read(
        roundResultProvider('run-1').future,
      );
      expect(
        [for (final b in result!.newBadges) b.id],
        [BadgeId.streakMaster, BadgeId.streakChampion],
      );
    });

    test('rozet hatası turun kaydını bozmaz', () async {
      final rig = RoundRig();
      rig.badges.failAwards = true;
      await rig.open();
      await rig.playAll(exampleC);

      expect(rig.state.saveStatus, RoundSaveStatus.saved);
      expect(rig.fakeRounds.saved, hasLength(1));
      expect(rig.badges.all, isEmpty);
      expect(rig.badges.complete, isFalse);
    });

    test('geri tarama beklerken tur rozet vermeden kaydedilir', () async {
      final rig = RoundRig();
      rig.badges.complete = false;
      await rig.open();
      await rig.playAll(exampleC);

      expect(rig.state.saveStatus, RoundSaveStatus.saved);
      expect(rig.badges.all, isEmpty);
    });

    test('kayıttan sonra puan, geçmiş, rozet ve sıralama yenilenir', () async {
      final rig = RoundRig();
      const filter = BoardFilter();
      final keep = [
        rig.container.listen(profileScoreProvider, (_, _) {}),
        rig.container.listen(roundHistoryProvider, (_, _) {}),
        rig.container.listen(badgeCollectionProvider, (_, _) {}),
        rig.container.listen(scoreBoardProvider(filter), (_, _) {}),
        rig.container.listen(fastestBoardProvider(filter), (_, _) {}),
      ];
      addTearDown(() {
        for (final sub in keep) {
          sub.close();
        }
      });
      expect((await rig.container.read(profileScoreProvider.future)).total, 0);
      expect(
        (await rig.container.read(roundHistoryProvider.future)).items,
        isEmpty,
      );
      expect(
        (await rig.container.read(scoreBoardProvider(filter).future)).rows,
        isEmpty,
      );
      await rig.container.read(badgeCollectionProvider.future);
      await rig.container.read(fastestBoardProvider(filter).future);

      await rig.open();
      await rig.playAll(exampleC);

      final total = rig.fakeRounds.saved.single.totalScore;
      expect(await rig.container.read(profileScoreProvider.future), (
        total: total,
        week: total,
      ));
      expect(
        (await rig.container.read(roundHistoryProvider.future)).items,
        hasLength(1),
      );
      final board = await rig.container.read(scoreBoardProvider(filter).future);
      expect(board.me!.entry.score, total);
      expect(
        (await rig.container.read(fastestBoardProvider(filter).future)).me,
        isNotNull,
      );
      expect(
        (await rig.container.read(badgeCollectionProvider.future))
            .where((b) => b.earned),
        hasLength(3),
      );
    });
  });

  group('tekrar oyna', () {
    test('yeni kimlik, aynı ayarla yeniden seçim; bekleyen ayar silinmez; '
        'tazelik için ilk tur son tur sayılır', () async {
      final rig = RoundRig();
      await rig.open();
      await rig.playAll(exampleC);
      final firstRound = {...rig.askedIds};
      expect(firstRound, hasLength(10));

      await rig.controller.playAgain();
      await rig.settle();

      expect(rig.state.stage, RoundStage.running);
      expect(rig.state.phase, RoundPhase.countdown);
      expect(rig.state.runId, 'run-2');
      expect(rig.state.summary.totalScore, 0);
      expect(rig.state.saveStatus, RoundSaveStatus.idle);
      expect(rig.state.questionCount, 10);
      expect(rig.container.read(pendingRoundProvider), rig.config);

      // Seçim yeniden yapıldı: aynı ölçüt, bir önceki tur "son tur".
      expect(rig.fakeQuestions.pickCalls, hasLength(2));
      final second = rig.fakeQuestions.pickCalls.last;
      final first = rig.fakeQuestions.pickCalls.first;
      expect(second.level, first.level);
      expect(second.difficulty, first.difficulty);
      expect(second.count, first.count);
      expect(second.topicIds, first.topicIds);
      expect(second.recentRounds, hasLength(1));
      expect(second.recentRounds.first, firstRound);
      expect(rig.fakeRounds.recentCalls, hasLength(2));

      // İkinci tur da ayrı kimlikle kaydedilir.
      await rig.playAll(exampleC);
      expect(rig.fakeRounds.saved.map((r) => r.runId), ['run-1', 'run-2']);
    });
  });
  group('A4 inceleme düzeltmeleri', () {
    test('ekran saati yalnız gerektiğinde çalışır (ticking)', () async {
      final rig = RoundRig();
      await rig.open();
      expect(rig.state.ticking, isTrue, reason: 'geri sayım');
      rig.enterAsking();
      expect(rig.state.ticking, isTrue, reason: 'süreli cevap');

      rig.controller.lifecycleChanged(AppLifecycleState.inactive);
      expect(rig.state.ticking, isFalse, reason: 'donmuş');
      rig.controller.lifecycleChanged(AppLifecycleState.resumed);
      expect(rig.state.ticking, isTrue);

      rig.controller.requestExit();
      expect(rig.state.ticking, isFalse, reason: 'çıkış onayı');
      rig.controller.cancelExit();
      expect(rig.state.ticking, isTrue);

      rig.controller.lifecycleChanged(AppLifecycleState.hidden);
      expect(rig.state.phase, RoundPhase.paused);
      expect(rig.state.ticking, isFalse, reason: 'ara verildi');
      rig.controller
        ..lifecycleChanged(AppLifecycleState.resumed)
        ..resume();
      expect(rig.state.ticking, isTrue, reason: 'Devam Et');

      for (var i = 0; i < 10; i++) {
        if (i > 0) rig.enterAsking();
        rig.correctAt(500);
        expect(rig.state.ticking, isTrue, reason: 'geri bildirim süresi');
        rig
          ..landDrop()
          ..endFeedback();
      }
      await rig.settle();
      expect(rig.state.stage, RoundStage.finished);
      expect(rig.state.ticking, isFalse, reason: 'tur bitti');
    });

    test('süresiz modda cevap beklerken saat durur; geri bildirimde '
        'çalışır', () async {
      final rig = RoundRig(mode: QuizMode.untimed);
      await rig.open();
      rig.enterAsking();
      expect(rig.state.ticking, isFalse);
      rig.correctAt(500);
      expect(rig.state.ticking, isTrue);
      rig
        ..landDrop()
        ..endFeedback();
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.state.ticking, isFalse);
    });

    test(
      'okuma hapının kalanı motordan gelir: ara, devam ve çıkış onayı',
      () async {
        final rig = RoundRig(age: 9);
        await rig.open();
        while (rig.state.phase == RoundPhase.countdown) {
          rig.pass(1000);
        }
        expect(rig.state.phase, RoundPhase.reading);
        final total = const ReadingTimePolicy()
            .durationFor(rig.question)
            .inMilliseconds;
        final remaining = rig.controller.readingRemaining;
        expect(remaining.value, 1.0);

        rig.pass(1000);
        expect(remaining.value, closeTo((total - 1000) / total, 1e-9));

        // Tam ara: kalan donar, devamda kaldığı yerden sürer.
        rig.controller.lifecycleChanged(AppLifecycleState.hidden);
        rig.pass(5000);
        expect(remaining.value, closeTo((total - 1000) / total, 1e-9));
        rig.controller
          ..lifecycleChanged(AppLifecycleState.resumed)
          ..resume();
        expect(rig.state.phase, RoundPhase.reading);
        expect(remaining.value, closeTo((total - 1000) / total, 1e-9));
        rig.pass(500);
        expect(remaining.value, closeTo((total - 1500) / total, 1e-9));

        // Çıkış onayı da durdurur.
        rig.controller.requestExit();
        rig.pass(3000);
        expect(remaining.value, closeTo((total - 1500) / total, 1e-9));
        rig.controller.cancelExit();
        rig.pass(500);
        expect(remaining.value, closeTo((total - 2000) / total, 1e-9));
      },
    );

    test('sesli okuma başlayınca hap 20 sn\'lik uzamayı gösterir', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(
        readAloud: reader,
        sound: const SoundPrefs(readAloud: true),
      );
      await rig.open();
      while (rig.state.phase == RoundPhase.countdown) {
        rig.pass(1000);
      }
      await rig.settle();
      expect(rig.state.phase, RoundPhase.reading);
      expect(rig.controller.readingRemaining.value, 1.0);
      rig.pass(5000);
      expect(rig.controller.readingRemaining.value, closeTo(15 / 20, 1e-9));
    });

    test('yeni sesli okuma süren okumayı önce durdurur', () async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = RoundRig(
        readAloud: reader,
        sound: const SoundPrefs(readAloud: true),
      );
      await rig.open();
      while (rig.state.phase == RoundPhase.countdown) {
        rig.pass(1000);
      }
      await rig.settle();
      expect(reader.speakCalls, hasLength(1));
      rig.controller.ready();
      rig.controller.answer(rig.correctChoice);
      expect(rig.state.phase, RoundPhase.feedback);
      final stopsBefore = reader.stopCalls;

      // Geri bildirimde soru yeniden okunur ve okuma sürerken sonraki
      // sorunun okuma evresi başlar.
      rig.controller.speakQuestion();
      expect(reader.speakCalls, hasLength(2));
      expect(reader.isSpeaking, isTrue);
      final first = rig.question;
      rig
        ..landDrop()
        ..endFeedback();
      await rig.settle();

      expect(rig.state.phase, RoundPhase.reading);
      expect(rig.question.id, isNot(first.id));
      expect(reader.stopCalls, stopsBefore + 1, reason: 'üst üste binmez');
      expect(reader.speakCalls, hasLength(3));
      expect(reader.speakCalls.last.text, contains(rig.question.text));
    });

    test(
      'tur sonuçları (Modern noktaları) motorun sonuçlarından gelir',
      () async {
        final rig = RoundRig();
        await rig.open();
        expect(rig.state.results, isEmpty);
        rig
          ..play(const PlayStep.correct(500))
          ..play(const PlayStep.wrong(500))
          ..play(const PlayStep.timeout());
        expect(rig.state.results, [
          AnswerResult.correct,
          AnswerResult.wrong,
          AnswerResult.timeout,
        ]);
      },
    );
  });
}
