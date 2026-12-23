/// Yarışma ekranı (A4 P6, G25 davranış testleri).
///
/// Ekranda sürekli bir `Ticker` çalıştığı için `pumpAndSettle` yerine açık
/// `pump` döngüleri kullanılır ([ScreenRig.elapse]: saat ve çerçeve birlikte
/// ilerler). Zaman gerçekten beklenmez.
///
/// Sözleşme: `RoundScreen`, `roundExitKey`,
/// `roundExitConfirmKey`, `roundExitCancelKey`, `roundBackHomeKey` ilim_features
/// kütüphanesinden dışa açılır; şıklar `IyAnswerTile`, soru `IyQuestionCard`,
/// puan `IyScoreBar` (+ `IyStreakBadge` rozet yuvasında), süre `IyTimerBar`,
/// geri bildirim `IyFeedbackPill`, tam ekran katmanlar `IyRoundOverlay` ile
/// çizilir.
library;

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/round_support.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('tr'));

/// Oyun temasında büyük harfle yazılan metin.
String _themed(IyPalette palette, String text) =>
    palette == IyPalette.oyun ? trUpper(text) : text;

String _correctPill(IyPalette palette, int points) => switch (palette) {
  IyPalette.oyun => trUpper(_l10n.feedbackCorrectWithPoints(points)),
  IyPalette.modern => _l10n.feedbackCorrectWithPointsModern(points),
  _ => _l10n.feedbackCorrectWithPoints(points),
};

Finder _inBar(String text) =>
    find.descendant(of: find.byType(IyScoreBar), matching: find.text(text));

IyScoreBar _bar(WidgetTester tester) =>
    tester.widget<IyScoreBar>(find.byType(IyScoreBar));

IyScoreBarState _barState(WidgetTester tester) =>
    tester.state<IyScoreBarState>(find.byType(IyScoreBar));

IyTimerBar _timer(WidgetTester tester) =>
    tester.widget<IyTimerBar>(find.byType(IyTimerBar));

IyRoundOverlay _overlay(WidgetTester tester) =>
    tester.widget<IyRoundOverlay>(find.byType(IyRoundOverlay));

/// Sorgusu hata atan yanlış deposu (tekrar turunda veri hatası).
Override _brokenMistakes() => reviewPlannerProvider.overrideWithValue(
  ReviewPlanner(
    FakeQuestions(),
    FakeMistakes(FakeRounds())..error = 'kukla veritabanı hatası',
    const SystemClock(),
  ),
);

void main() {
  group('başlangıç', () {
    testWidgets('geri sayım 3, 2, 1; sonra soru ve şıklar açılır', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester);
      expect(find.byType(RoundScreen), findsOneWidget);
      expect(rig.location, roundPath);

      Finder digit(String n) =>
          find.descendant(of: find.byType(IyCountdown), matching: find.text(n));
      expect(digit('3'), findsOneWidget);
      expect(find.byType(IyAnswerTile), findsNothing, reason: 'soru henüz yok');

      await rig.elapse(1000);
      expect(digit('2'), findsOneWidget);
      await rig.elapse(1000);
      expect(digit('1'), findsOneWidget);
      await rig.elapse(700);

      expect(find.byType(IyCountdown), findsNothing);
      expect(find.text(rig.question.text), findsOneWidget);
      expect(find.byType(IyAnswerTile), findsNWidgets(4));
      expect(rig.audio.events, [
        SoundEvent.countdownTick,
        SoundEvent.countdownTick,
        SoundEvent.countdownLast,
      ]);
    });

    testWidgets('soru kartı, sayaç, süre barı ve şıklar', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();

      final card = tester.widget<IyQuestionCard>(find.byType(IyQuestionCard));
      expect(card.text, rig.question.text);
      expect(card.topic, 'Namaz');
      expect(card.difficulty, 'Orta');
      expect(card.onReadAloud, isNull, reason: 'sesli okuma yeteneği yok');
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && RegExp(r'^Soru 1 ?/ ?10$').hasMatch(w.data ?? ''),
        ),
        findsOneWidget,
      );

      expect(_timer(tester).fraction, closeTo(1, 1e-9));
      expect(_timer(tester).secondsLeft, 10);
      expect(find.text('10 sn'), findsOneWidget);
      expect([for (final t in rig.tiles) t.letter], ['A', 'B', 'C', 'D']);
      expect([for (final t in rig.tiles) t.label], rig.question.choices);
      expect(rig.tileStates, everyElement(IyAnswerState.idle));
      expect(rig.tiles.map((t) => t.reading), everyElement(isFalse));
      expect(_inBar('0'), findsOneWidget, reason: 'puan 0');
    });

    testWidgets('süre barı ilerler: 4 sn sonra %60, 6 sn', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      await rig.elapse(4000);

      expect(_timer(tester).fraction, closeTo(0.6, 0.011));
      expect(_timer(tester).secondsLeft, 6);
      expect(find.text('6 sn'), findsOneWidget);
    });

    testWidgets('Soru sayacı ilerler', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.play(const PlayStep.correct(500));
      await rig.toAsking();
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && RegExp(r'^Soru 2 ?/ ?10$').hasMatch(w.data ?? ''),
        ),
        findsOneWidget,
      );
    });

    testWidgets('soru sırasında Cam zemini yarı hızda akar', (tester) async {
      final rig = await ScreenRig.open(tester, reduceMotion: false);
      await rig.toAsking();
      expect(tester.widget<CamZemin>(find.byType(CamZemin)).speed, 0.5);
    });
  });

  group('"/" ve "%" kuralı (docs/03: en yüksek puan ve yüzde yok)', () {
    testWidgets('soru, geri bildirim ve tur sonu: yazıda ve anlamsal ağaçta', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final rig = await ScreenRig.open(tester);
      final capacity = 1000;

      void check() {
        expectNoCapacityOrPercent(visibleTexts(tester), capacity: capacity);
        expectNoCapacityOrPercent(semanticsStrings(tester), capacity: capacity);
      }

      check();
      await rig.toAsking();
      check();
      await rig.correctAt(500);
      check();
      await rig.endFeedback();
      check();
      await rig.play(const PlayStep.correct(500));
      await rig.play(const PlayStep.wrong(500));
      check();
      handle.dispose();
    });

    testWidgets('kusursuz tur: taşma ve tur sonu katmanında da yok', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final rig = await ScreenRig.open(tester);
      await rig.playAll(exampleC);

      expect(find.byType(IyRoundOverlay), findsOneWidget);
      expectNoCapacityOrPercent(visibleTexts(tester), capacity: 1000);
      expectNoCapacityOrPercent(semanticsStrings(tester), capacity: 1000);
      handle.dispose();
    });
  });

  group('cevap ve geri bildirim', () {
    for (final palette in IyPalette.values) {
      group(palette.name, () {
        testWidgets('doğru: şık yeşil, "Doğru! +100", parlama ve +100', (
          tester,
        ) async {
          final rig = await ScreenRig.open(tester, palette: palette);
          await rig.toAsking();
          final right = rig.correctChoice;
          await rig.correctAt(500);

          final expected = [
            for (var i = 0; i < 4; i++)
              i == right ? IyAnswerState.correct : IyAnswerState.dim,
          ];
          expect(rig.tileStates, expected);
          expect(find.text(_correctPill(palette, 100)), findsOneWidget);
          expect(
            tester.widget<IyFeedbackPill>(find.byType(IyFeedbackPill)).kind,
            IyFeedbackKind.correct,
          );
          if (palette != IyPalette.oyun) {
            // Oyun'da tuvalde tam ekran parlama yoktur.
            expect(
              tester.widget<IyScreenFlash>(find.byType(IyScreenFlash)).kind,
              IyFeedbackKind.correct,
            );
          }
          expect(
            tester.widget<IyPointsRise>(find.byType(IyPointsRise)).points,
            100,
          );
          expect(find.text('+100'), findsOneWidget);
          expect(rig.audio.events.last, SoundEvent.correct);

          // Şıklar kilitlenir: ikinci dokunuş etkisiz.
          await rig.tapTile((right + 1) % 4);
          expect(rig.state.summary.wrongCount, 0);

          // Geri bildirim bitince hepsi temizlenir.
          await rig.endFeedback();
          expect(find.byType(IyScreenFlash), findsNothing);
          expect(find.byType(IyPointsRise), findsNothing);
          expect(find.byType(IyFeedbackPill), findsNothing);
          // Sıradaki soru (sıra tohumlu örnekleyiciden gelir: 2. soru).
          expect(rig.state.questionIndex, 1);
          expect(find.text(rig.question.text), findsOneWidget);
        });

        testWidgets('yanlış: seçilen kırmızı, doğru şık gösterilir, '
            'diğerleri sönük; puan yükselmesi yok', (tester) async {
          final rig = await ScreenRig.open(tester, palette: palette);
          await rig.toAsking();
          final right = rig.correctChoice;
          final wrong = rig.wrongChoice;
          await rig.wrongAt(500);

          final expected = [
            for (var i = 0; i < 4; i++)
              if (i == wrong)
                IyAnswerState.wrong
              else if (i == right)
                IyAnswerState.reveal
              else
                IyAnswerState.dim,
          ];
          expect(rig.tileStates, expected);
          expect(find.text(_themed(palette, 'Yanlış')), findsOneWidget);
          expect(
            tester.widget<IyFeedbackPill>(find.byType(IyFeedbackPill)).kind,
            IyFeedbackKind.wrong,
          );
          if (palette != IyPalette.oyun) {
            expect(
              tester.widget<IyScreenFlash>(find.byType(IyScreenFlash)).kind,
              IyFeedbackKind.wrong,
            );
          }
          expect(find.byType(IyPointsRise), findsNothing);
          expect(rig.audio.events.last, SoundEvent.wrong);
        });

        testWidgets('süre doldu: doğru şık gösterilir, puan ve ceza yok', (
          tester,
        ) async {
          final rig = await ScreenRig.open(tester, palette: palette);
          await rig.toAsking();
          final right = rig.correctChoice;
          await rig.expire();

          final expected = [
            for (var i = 0; i < 4; i++)
              i == right ? IyAnswerState.reveal : IyAnswerState.dim,
          ];
          expect(rig.tileStates, expected);
          expect(find.text(_themed(palette, 'Süre doldu')), findsOneWidget);
          expect(
            tester.widget<IyFeedbackPill>(find.byType(IyFeedbackPill)).kind,
            IyFeedbackKind.late,
          );
          expect(find.byType(IyPointsRise), findsNothing);
          expect(rig.state.summary.timeoutCount, 1);
          expect(rig.state.summary.rawScore, 0);
          expect(rig.audio.events.last, SoundEvent.timeUp);
        });
      });
    }

    testWidgets('aynı anda iki şıka dokunma: yalnız ilki sayılır', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      final first = tester.getCenter(find.byType(IyAnswerTile).at(0));
      final second = tester.getCenter(find.byType(IyAnswerTile).at(1));
      final a = await tester.startGesture(first, pointer: 1);
      final b = await tester.startGesture(second, pointer: 2);
      await a.up();
      await b.up();
      await tester.pump();

      expect(rig.state.chosenIndex, 0);
      expect(rig.state.summary.correctCount + rig.state.summary.wrongCount, 1);
      expect(
        rig.audio.events.where(
          (e) => e == SoundEvent.correct || e == SoundEvent.wrong,
        ),
        hasLength(1),
      );
    });

    testWidgets('süre dolduktan sonra gelen dokunuş kabul edilmez', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      final right = rig.correctChoice;
      await rig.elapse(9900);
      expect(rig.state.phase, RoundPhase.asking);
      // Çerçeve çizilmeden süre aşılır ve dokunulur.
      rig.clock.now += const Duration(milliseconds: 200);
      await tester.tap(find.byType(IyAnswerTile).at(right));
      await tester.pump();

      expect(rig.state.result, AnswerResult.timeout);
      expect(rig.state.summary.correctCount, 0);
      expect(find.text(_correctPill(IyPalette.camNight, 100)), findsNothing);
      expect(find.text('Süre doldu'), findsOneWidget);
    });

    testWidgets('cevap evresinden önce (geri sayım) şıklara dokunulamaz', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester);
      expect(find.byType(IyAnswerTile), findsNothing);
      await rig.elapse(500);
      expect(rig.state.summary.correctCount + rig.state.summary.wrongCount, 0);
    });
  });

  group('seri, bonus damlası ve puan barı', () {
    testWidgets('seri rozeti x2…x6, x6\'da kalır; yanlış seriyi söndürür', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final rig = await ScreenRig.open(tester);
      final anyBadgeText = find.textContaining(RegExp(r'^x\d+$'));
      // Rozet, doğru cevaptan sonra geri bildirim süresince de görünür:
      // her adımda cevaptan hemen sonra ve geri bildirim bittiğinde bakılır.
      for (var k = 1; k <= 7; k++) {
        await rig.toAsking();
        await rig.correctAt(500);
        if (k < 2) {
          expect(anyBadgeText, findsNothing, reason: 'seri 1: rozet yok');
        } else {
          final level = k > 6 ? 6 : k;
          expect(find.text('x$level'), findsOneWidget, reason: 'seri $k');
          expect(
            semanticsStrings(tester),
            contains(_l10n.streakBadgeLabel(level)),
            reason: 'seri $k',
          );
        }
        await rig.endFeedback();
      }
      expect(find.text('x6'), findsOneWidget, reason: 'seri 7: x6\'da kalır');
      expect(find.text('x7'), findsNothing);

      await rig.toAsking();
      await rig.wrongAt(500);
      await rig.endFeedback();
      expect(anyBadgeText, findsNothing, reason: 'yanlış seriyi bitirir');
      handle.dispose();
    });

    testWidgets('rozet efekti: seri artınca bara bonus damlası iner '
        '(damla, sayıyı toplamla artırır)', (tester) async {
      final rig = await ScreenRig.open(tester, reduceMotion: false);
      await rig.toAsking();
      // Soru 1: 3 sn'de doğru = 91 puan (Örnek A).
      await rig.correctAt(3000);
      expect(_bar(tester).rawScore, 91);
      expect(_inBar('91'), findsOneWidget);
      expect(_bar(tester).pendingDrop ?? 0, 0, reason: 'seri 1: bonus yok');
      await rig.endFeedback();

      // Soru 2: 5,5 sn'de doğru = 80 puan + seri 2 bonusu 3.
      await rig.toAsking();
      await rig.correctAt(5500);
      expect(find.text('+80'), findsOneWidget, reason: 'yalnız ham artış');
      expect(_bar(tester).rawScore, 171);
      expect(_bar(tester).pendingDrop, 3, reason: 'damla yolda');
      expect(_bar(tester).streakBonus, 0, reason: 'henüz bara girmedi');
      expect(_inBar('171'), findsOneWidget, reason: 'sayı = toplam');
      expect(rig.audio.events, isNot(contains(SoundEvent.bonusDropLanded)));

      await rig.elapse(300);
      expect(_bar(tester).pendingDrop, 3, reason: 'hâlâ düşüyor');
      expect(_inBar('171'), findsOneWidget);

      // Damla bara değer (≈ 700 ms): sayı toplamla artar.
      var waited = 300;
      while ((_bar(tester).pendingDrop ?? 0) > 0 && waited < 1250) {
        await rig.elapse(50, step: 50);
        waited += 50;
      }
      expect(_bar(tester).pendingDrop ?? 0, 0, reason: 'damla bara indi');
      expect(_bar(tester).streakBonus, 3);
      expect(_inBar('174'), findsOneWidget, reason: 'sayı toplamla arttı');
      expect(
        rig.audio.events.where((e) => e == SoundEvent.bonusDropLanded),
        hasLength(1),
      );
      expect(waited, greaterThan(300));
    });

    testWidgets('karar 9: ham −78 + bonus 3 → ekranda 0 (negatif görünmez)', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester, penalty: true);
      for (var i = 0; i < 6; i++) {
        await rig.play(const PlayStep.wrong(500));
      }
      expect(_inBar('0'), findsOneWidget);
      await rig.play(const PlayStep.correct(9999));
      expect(rig.state.summary.rawScore, -138);
      expect(_inBar('0'), findsOneWidget);
      await rig.toAsking();
      await rig.correctAt(9999);
      await rig.elapse(100);

      expect(rig.state.summary.rawScore, -78);
      expect(rig.state.summary.streakBonus, 3);
      expect(rig.state.summary.totalScore, 0);
      expect(_inBar('0'), findsOneWidget, reason: 'sayı totalScore');
      expect(find.textContaining('78'), findsNothing);
      expect(find.textContaining('−'), findsNothing);
      expect(find.textContaining('-'), findsNothing);
      // "+60" yalnız ham artışı gösterir.
      expect(find.text('+60'), findsOneWidget);
    });

    testWidgets('yıldızlar toplam %30, %60, %80\'e varınca yanar', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester);
      final lit = <List<bool>>[];
      for (final step in exampleC) {
        await rig.play(step);
        if (rig.state.stage == RoundStage.running) {
          lit.add(_barState(tester).litMarkers);
        }
      }
      // Toplam: 100, 203, 309, 418, 530, 645, 760, 875, 990 (9. sorudan sonra).
      expect(lit.map((l) => l.where((x) => x).length), [
        0,
        0,
        1,
        1,
        1,
        2,
        2,
        3,
        3,
      ]);
      expect(
        rig.audio.events.where((e) => e == SoundEvent.starLit),
        hasLength(3),
      );
    });

    testWidgets('bar dolunca "Doldu!" anı (ses ve titreşim bir kez), '
        'taşınca "Taştı!"; sayı 1.105', (tester) async {
      final rig = await ScreenRig.open(tester);
      for (final step in exampleC.take(9)) {
        await rig.play(step);
      }
      expect(rig.audio.events.where((e) => e == SoundEvent.barFilled), isEmpty);
      expect(find.text('Taştı!'), findsNothing);

      await rig.toAsking();
      await rig.correctAt(1000);
      await rig.elapse(700);

      expect(_inBar('1.105'), findsOneWidget);
      expect(find.text('Taştı!'), findsOneWidget);
      expect(_barState(tester).litMarkers, [true, true, true]);
      expect(_barState(tester).displayedOverflow, greaterThan(0));
      expect(
        rig.audio.events.where((e) => e == SoundEvent.barFilled),
        hasLength(1),
      );
      expect(
        rig.audio.events.where((e) => e == SoundEvent.barOverflowed),
        hasLength(1),
      );
      expect(
        rig.haptic.played.where((h) => h == HapticKind.medium),
        hasLength(2),
        reason: 'bar doldu ve taştı (tur sonu daha gelmedi)',
      );
    });

    testWidgets('hareketli kipte "Doldu!" ışık süpürmesi çalışır', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester, reduceMotion: false);
      for (final step in exampleC.take(9)) {
        await rig.play(step);
      }
      await rig.toAsking();
      await rig.correctAt(1000);

      var swept = false;
      for (var i = 0; i < 40 && !swept; i++) {
        await rig.elapse(50, step: 50);
        swept = _barState(tester).sweepActive;
      }
      expect(swept, isTrue, reason: 'bar dolunca süpürme başlar');
      expect(
        rig.audio.events.where((e) => e == SoundEvent.barFilled),
        hasLength(1),
      );
    });
  });

  group('okuma evresi', () {
    testWidgets('≤10 yaşta: soru okunur, şıklar kilitli; Hazırım ile cevap '
        'evresi', (tester) async {
      final rig = await ScreenRig.open(tester, palette: IyPalette.oyun);
      while (rig.state.phase == RoundPhase.countdown) {
        await rig.elapse(100);
      }
      expect(rig.state.phase, RoundPhase.reading);
      final pill = tester.widget<IyReadingPill>(find.byType(IyReadingPill));
      expect(
        pill.remaining,
        same(rig.controller.readingRemaining),
        reason: 'hap kalan süreyi denetleyiciden (motordan) alır',
      );
      expect(rig.controller.readingRemaining.value, 1.0);
      expect(find.text(rig.question.text), findsOneWidget);
      expect(rig.tiles.map((t) => t.reading), everyElement(isTrue));
      // Süre barı okumada dolu durur (yerleşim zıplamasın); cevap saati
      // çalışmaz.
      expect(_timer(tester).fraction, 1.0);
      expect(_timer(tester).secondsLeft, 10);
      await rig.elapse(1000);
      expect(_timer(tester).fraction, 1.0, reason: 'cevap saati çalışmaz');
      expect(rig.controller.readingRemaining.value, lessThan(1.0));

      // Okuma sırasında şıka dokunmak cevap sayılmaz.
      await tester.tap(find.byType(IyAnswerTile).first);
      await tester.pump();
      expect(rig.state.outcome, isNull);
      expect(rig.state.phase, RoundPhase.reading);

      await tester.tap(byLabel('Hazırım'));
      await tester.pump();
      expect(rig.state.phase, RoundPhase.asking);
      expect(find.byType(IyReadingPill), findsNothing);
      expect(rig.tiles.map((t) => t.reading), everyElement(isFalse));
      expect(_timer(tester).secondsLeft, 10);
    });

    testWidgets('okuma süresi dolunca kendiliğinden cevap evresi', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester, palette: IyPalette.oyun);
      while (rig.state.phase == RoundPhase.countdown) {
        await rig.elapse(100);
      }
      final duration = const ReadingTimePolicy().durationFor(rig.question);
      await rig.elapse(duration.inMilliseconds - 100);
      expect(rig.state.phase, RoundPhase.reading);
      await rig.elapse(100);
      expect(rig.state.phase, RoundPhase.asking);
    });

    testWidgets('11+ yaşta sesli okuma yokken okuma evresi görünmez', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester);
      await rig.elapse(3000);
      expect(rig.state.phase, RoundPhase.asking);
      expect(find.byType(IyReadingPill), findsNothing);
    });

    testWidgets('sesli okuma yeteneği varsa soru kartında "Soruyu sesli oku" '
        've 11+ yaşta okuma evresi açılır', (tester) async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = await ScreenRig.open(
        tester,
        age: 12,
        readAloud: reader,
        sound: const SoundPrefs(readAloud: true),
      );
      while (rig.state.phase == RoundPhase.countdown) {
        await rig.elapse(100);
      }
      expect(rig.state.phase, RoundPhase.reading);
      expect(find.byType(IyReadingPill), findsOneWidget);
      expect(find.byKey(roundReadAloudKey), findsOneWidget);
      expect(reader.speakCalls, hasLength(1));
      reader.finish();
      await tester.pump();
      await tester.pump();
      expect(rig.state.phase, RoundPhase.asking);
    });

    testWidgets('süresiz mod: ≤10 yaşta okuma evresi var, süre barı ve '
        'saniye hiç yok', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = await ScreenRig.open(
        tester,
        palette: IyPalette.oyun,
        mode: QuizMode.untimed,
      );
      while (rig.state.phase == RoundPhase.countdown) {
        await rig.elapse(100);
      }
      expect(find.byType(IyReadingPill), findsOneWidget);
      expect(find.byType(IyTimerBar), findsNothing);
      await tester.tap(byLabel('Hazırım'));
      await tester.pump();

      expect(rig.state.phase, RoundPhase.asking);
      expect(find.byType(IyTimerBar), findsNothing);
      expect(find.textContaining(' sn'), findsNothing);
      expect(
        semanticsStrings(tester).where((s) => s.contains('saniye')),
        isEmpty,
      );
      // Beklemek süreyi doldurmaz.
      await rig.elapse(60000, step: 1000);
      expect(rig.state.phase, RoundPhase.asking);
      expect(find.text(_themed(IyPalette.oyun, 'Süre doldu')), findsNothing);
      await rig.tapTile(rig.correctChoice);
      expect(
        rig.state.outcome!.points,
        100,
        reason: 'süresizde hız ölçeği yok',
      );
      handle.dispose();
    });

    testWidgets('süresiz mod, 11+ yaş: soru sırasında süre barı yok', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester, mode: QuizMode.untimed);
      await rig.toAsking();
      expect(find.byType(IyTimerBar), findsNothing);
      expect(find.textContaining(' sn'), findsNothing);
    });
  });

  group('ara verme ve çıkış', () {
    testWidgets('inactive: katman yok, soru görünür, süre durur ve '
        'sessizce sürer', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      await rig.elapse(3000);

      rig.lifecycle(AppLifecycleState.inactive);
      await tester.pump();
      expect(byLabel(_l10n.roundResume), findsNothing);
      expect(find.byType(IyRoundOverlay), findsNothing);
      expect(find.text(rig.question.text), findsOneWidget);

      // Donmuşken ne kadar beklenirse beklensin süre dolmaz.
      rig.clock.now += const Duration(seconds: 40);
      await tester.pump();
      expect(rig.state.phase, RoundPhase.asking);
      expect(find.text('Süre doldu'), findsNothing);

      rig.lifecycle(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(byLabel(_l10n.roundResume), findsNothing);
      expect(_timer(tester).secondsLeft, 7);
      await rig.elapse(1000);
      await rig.tapTile(rig.correctChoice);
      expect(rig.state.outcome!.points, 87, reason: '3 sn + 1 sn = 4 sn');
    });

    testWidgets('arka plana alıp dönünce: "Devam Et" katmanı, soru ve '
        'şıklar çizilmez, tur kendiliğinden sürmez', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      final question = rig.question;
      await rig.elapse(3000);

      await rig.backgroundAndReturn();

      expect(find.byType(IyRoundOverlay), findsOneWidget);
      expect(byLabel(_l10n.roundPausedTitle), findsOneWidget);
      expect(byLabel(_l10n.roundResume), findsOneWidget);
      expect(byLabel(_l10n.roundQuit), findsOneWidget);
      // Soru metni ve şıklar yok (ağaçta bile değil).
      expect(find.text(question.text, skipOffstage: false), findsNothing);
      expect(find.byType(IyAnswerTile, skipOffstage: false), findsNothing);
      expect(find.byType(IyQuestionCard, skipOffstage: false), findsNothing);
      final heard = semanticsStrings(tester).join('\n');
      expect(heard, isNot(contains(question.text)));
      for (final choice in question.choices) {
        expect(heard, isNot(contains(choice)));
      }

      // Zaman geçse de tur kendiliğinden sürmez.
      await rig.elapse(30000, step: 1000);
      expect(rig.state.phase, RoundPhase.paused);
      expect(byLabel(_l10n.roundResume), findsOneWidget);

      await tester.tap(byLabel(_l10n.roundResume));
      await tester.pump();
      await tester.pump();
      expect(find.byType(IyRoundOverlay), findsNothing);
      expect(find.text(question.text), findsOneWidget);
      expect(_timer(tester).secondsLeft, 7, reason: 'kalan süreden sürer');
      await rig.elapse(1000);
      await rig.tapTile(rig.correctChoice);
      expect(rig.state.outcome!.points, 87);
      handle.dispose();
    });

    testWidgets('"Turu bırak": onay ister; Vazgeç katmana döner; onaylanınca '
        'ana sayfa, kayıt yok, bekleyen ayar silinir', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      final question = rig.question;
      await rig.backgroundAndReturn();

      await tester.tap(byLabel(_l10n.roundQuit));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(roundExitConfirmKey), findsOneWidget);
      expect(byLabel(_l10n.roundExitConfirmTitle), findsOneWidget);
      expect(find.text(question.text, skipOffstage: false), findsNothing);

      await tester.tap(find.byKey(roundExitCancelKey));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(roundExitConfirmKey), findsNothing);
      expect(byLabel(_l10n.roundResume), findsOneWidget);
      expect(rig.state.phase, RoundPhase.paused);

      await tester.tap(byLabel(_l10n.roundQuit));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(roundExitConfirmKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(rig.location, homePath);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(rig.container.read(pendingRoundProvider), isNull);
      expect(rig.rounds.saveCalls, 0);
      expect(rig.rounds.saved, isEmpty);
    });

    testWidgets('çıkış düğmesi: onay açılınca tur durur, soru gizlenir; '
        'Vazgeç kalan süreden sürdürür', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      final question = rig.question;
      await rig.elapse(3000);

      await tester.tap(find.byKey(roundExitKey));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(roundExitConfirmKey), findsOneWidget);
      expect(find.text(question.text, skipOffstage: false), findsNothing);
      expect(find.byType(IyAnswerTile, skipOffstage: false), findsNothing);

      await rig.elapse(30000, step: 1000);
      expect(rig.state.phase, RoundPhase.paused);

      await tester.tap(find.byKey(roundExitCancelKey));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(roundExitConfirmKey), findsNothing);
      expect(find.text(question.text), findsOneWidget);
      expect(rig.state.phase, RoundPhase.asking);
      expect(_timer(tester).secondsLeft, 7);
      expect(rig.location, roundPath);
    });

    testWidgets('sistem geri düğmesi çıkış onayını açar; ekran kapanmaz', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      await rig.systemBack();

      expect(rig.location, roundPath);
      expect(find.byKey(roundExitConfirmKey), findsOneWidget);
      expect(rig.state.phase, RoundPhase.paused);
    });

    testWidgets('onaylı çıkış: bekleyen ayar silinir, kayıt yok', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester);
      await rig.play(const PlayStep.correct(500));
      await rig.toAsking();
      await tester.tap(find.byKey(roundExitKey));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(roundExitConfirmKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(rig.location, homePath);
      expect(rig.container.read(pendingRoundProvider), isNull);
      expect(rig.rounds.saveCalls, 0);
    });
  });

  group('tur sonu ve kayıt', () {
    testWidgets('tur sonu: doğru/yanlış/boş, toplam ve yıldız; Sonucu gör '
        'kayıt başarılıysa etkin ve /sonuc/<runId>\'a gider', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.playAll(exampleAB);

      expect(rig.state.stage, RoundStage.finished);
      expect(rig.state.saveStatus, RoundSaveStatus.saved);
      final overlay = _overlay(tester);
      expect(overlay.correct, 8);
      expect(overlay.wrong, 1);
      expect(overlay.empty, 1);
      expect(overlay.score, 715);
      expect(overlay.stars, 2);
      expect(overlay.saved, isTrue);
      expect(find.text(_l10n.roundEndCounts(8, 1, 1)), findsOneWidget);
      expect(rig.audio.events.last, SoundEvent.roundEnd);
      expect(rig.rounds.saved.single.totalScore, 715);

      await tester.tap(byLabel(_l10n.roundViewResult));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        rig.app.router.routerDelegate.currentConfiguration.uri.toString(),
        sonucLocation('run-1', justFinished: true),
      );
      expect(rig.container.read(pendingRoundProvider), isNull);
    });

    testWidgets('kayıt sürerken "Sonucu gör" etkin değil; bitince açılır', (
      tester,
    ) async {
      final inner = FakeRounds();
      final gated = GatedRounds(inner)..gate = Completer<void>();
      final rig = await ScreenRig.open(
        tester,
        rounds: inner,
        roundRepository: gated,
      );
      await rig.playAll(exampleC);

      expect(rig.state.saveStatus, RoundSaveStatus.saving);
      expect(_overlay(tester).saved, isFalse);
      await tester.tap(byLabel(_l10n.roundViewResult));
      await tester.pump();
      expect(rig.location, roundPath, reason: 'kayıt bitmeden gidilmez');

      gated.gate!.complete();
      await tester.pump();
      await tester.pump();
      expect(_overlay(tester).saved, isTrue);
      await tester.tap(byLabel(_l10n.roundViewResult));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        rig.app.router.routerDelegate.currentConfiguration.uri.toString(),
        sonucLocation('run-1', justFinished: true),
      );
    });

    testWidgets('kayıt hatası: "Tekrar dene" aynı kimlikle tek kayıt yazar, '
        '"Sonucu gör" ancak sonra çıkar', (tester) async {
      final rig = await ScreenRig.open(
        tester,
        rounds: FakeRounds(failSaves: 1),
      );
      await rig.playAll(exampleC);

      expect(rig.state.saveStatus, RoundSaveStatus.error);
      expect(byLabel(_l10n.roundSaveErrorTitle), findsOneWidget);
      expect(byLabel(_l10n.roundRetry), findsOneWidget);
      expect(byLabel(_l10n.roundExit), findsOneWidget);
      expect(byLabel(_l10n.roundViewResult), findsNothing);
      expect(rig.rounds.saved, isEmpty);

      await tester.tap(byLabel(_l10n.roundRetry));
      await tester.pump();
      await tester.pump();

      expect(rig.rounds.saved, hasLength(1));
      expect(rig.rounds.saved.single.runId, 'run-1');
      expect(rig.runIds, ['run-1']);
      expect(byLabel(_l10n.roundSaveErrorTitle), findsNothing);
      expect(_overlay(tester).saved, isTrue);
      expect(byLabel(_l10n.roundViewResult), findsOneWidget);
    });

    testWidgets('kayıt hatasında "Çık" onay ister; onaylanınca tur kaybolur', (
      tester,
    ) async {
      final rig = await ScreenRig.open(
        tester,
        rounds: FakeRounds(failSaves: 1),
      );
      await rig.playAll(exampleC);

      await tester.tap(byLabel(_l10n.roundExit));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(roundExitConfirmKey), findsOneWidget);
      expect(rig.location, roundPath);

      await tester.tap(find.byKey(roundExitCancelKey));
      await tester.pump();
      await tester.pump();
      expect(byLabel(_l10n.roundSaveErrorTitle), findsOneWidget);

      await tester.tap(byLabel(_l10n.roundExit));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(roundExitConfirmKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(rig.location, homePath);
      expect(rig.container.read(pendingRoundProvider), isNull);
      expect(rig.rounds.saved, isEmpty);
    });

    testWidgets('Tekrar oyna: yeni kimlik, aynı ayarla yeni tur; bekleyen '
        'ayar silinmez, ekran değişmez', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.playAll(exampleC);
      expect(rig.state.saveStatus, RoundSaveStatus.saved);

      await tester.tap(byLabel(_l10n.roundPlayAgain));
      await tester.pump();
      await tester.pump();

      expect(rig.location, roundPath);
      expect(rig.container.read(pendingRoundProvider), rig.config);
      expect(rig.runIds, ['run-1', 'run-2']);
      expect(rig.state.stage, RoundStage.running);
      expect(rig.state.runId, 'run-2');
      expect(find.byType(IyRoundOverlay), findsNothing);
      expect(
        find.descendant(of: find.byType(IyCountdown), matching: find.text('3')),
        findsOneWidget,
      );
      expect(rig.questions.pickCalls, hasLength(2));
      // Geri sayımda puan barı çizilmez (yerinde tur bilgisi); yeni turun
      // barı ilk soruda sıfırdan başlar.
      expect(find.byType(IyScoreBar), findsNothing);
      expect(find.byType(IyRoundInfo), findsOneWidget);
      await rig.toAsking();
      expect(_inBar('0'), findsOneWidget);
    });
  });

  group('başlatılamadı', () {
    testWidgets('boş soru listesi: açıklama ve ana sayfaya dön; zamanlayıcı '
        'yok', (tester) async {
      final rig = await ScreenRig.open(tester, questions: FakeQuestions());
      await tester.pumpAndSettle();

      expect(rig.state.stage, RoundStage.failed);
      expect(byLabel(_l10n.roundStartFailedTitle), findsOneWidget);
      expect(find.text(_l10n.roundStartFailedBody), findsOneWidget);
      expect(find.text(_l10n.roundStartErrorBody), findsNothing);
      expect(find.byType(IyAnswerTile), findsNothing);
      expect(find.byType(IyCountdown), findsNothing);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.binding.transientCallbackCount, 0);
      expect(rig.rounds.saveCalls, 0);

      await tester.tap(find.byKey(roundBackHomeKey));
      await tester.pumpAndSettle();
      expect(rig.location, homePath);
      expect(rig.container.read(pendingRoundProvider), isNull);
    });

    testWidgets('veri hatası (yanlış deposu): güvenli hata ekranı', (
      tester,
    ) async {
      final rig = await ScreenRig.open(
        tester,
        config: kuklaConfig(age: 19, source: RoundSource.review),
        overrides: [_brokenMistakes()],
      );
      await tester.pumpAndSettle();

      expect(rig.state.stage, RoundStage.failed);
      expect(byLabel(_l10n.roundStartFailedTitle), findsOneWidget);
      // Veri/kaynak hatası "soru bulunamadı" diye gösterilmez.
      expect(find.text(_l10n.roundStartErrorBody), findsOneWidget);
      expect(find.text(_l10n.roundStartFailedBody), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Modern: başlatılamadı metinleri "siz" ile', (tester) async {
      await ScreenRig.open(
        tester,
        palette: IyPalette.modern,
        questions: FakeQuestions(),
      );
      await tester.pumpAndSettle();
      expect(find.text(_l10n.roundStartFailedBodyModern), findsOneWidget);
      expect(find.text(_l10n.roundStartFailedBody), findsNothing);
    });

    testWidgets('Modern: veri hatası metni "siz" ile', (tester) async {
      await ScreenRig.open(
        tester,
        palette: IyPalette.modern,
        config: kuklaConfig(age: 40, source: RoundSource.review),
        overrides: [_brokenMistakes()],
      );
      await tester.pumpAndSettle();
      expect(find.text(_l10n.roundStartErrorBodyModern), findsOneWidget);
    });
  });

  group('içerik kuralları', () {
    testWidgets('hadis künyesi tur sırasında gösterilmez (A5 açıklama '
        'ekranında gelir)', (tester) async {
      final handle = tester.ensureSemantics();
      const hadith = HadithRef(
        collection: 'Kukla Derleme',
        number: '1',
        numbering: 'kukla',
        grade: HadithGrade.sahih,
        grader: 'Kukla Kişi',
        translationSource: 'Kukla Tercüme',
      );
      final rig = await ScreenRig.open(
        tester,
        questionList: [
          for (var i = 0; i < 10; i++) kuklaQuestion(i, hadith: hadith),
        ],
      );

      Future<void> check() async {
        for (final text in [
          ...visibleTexts(tester),
          ...semanticsStrings(tester),
        ]) {
          expect(text, isNot(contains('Kukla Derleme')));
          expect(text, isNot(contains('Kukla Kişi')));
          expect(text, isNot(contains('Kukla Tercüme')));
        }
      }

      await rig.toAsking();
      await check();
      await rig.correctAt(500);
      await check();
      await rig.endFeedback();
      await check();
      handle.dispose();
    });

    testWidgets('kaynak ve açıklama tur sırasında gösterilmez', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      await rig.wrongAt(500);
      expect(find.textContaining('Kukla açıklama'), findsNothing);
    });
  });

  group('hareketi azalt', () {
    testWidgets('açıkken bonus damlası anında iner, bar saati çalışmaz, '
        'değerler anında', (tester) async {
      final rig = await ScreenRig.open(tester);
      await rig.play(const PlayStep.correct(3000));
      await rig.toAsking();
      await rig.correctAt(5500);
      await tester.pump();
      await tester.pump();

      expect(_bar(tester).pendingDrop ?? 0, 0, reason: 'damla anında indi');
      expect(_bar(tester).streakBonus, 3);
      expect(_inBar('174'), findsOneWidget);
      expect(_barState(tester).clockRunning, isFalse);
      expect(_barState(tester).displayedFill, closeTo(0.174, 1e-9));
      // Etiket yerinde durur; kaybolma/yükselme animasyonu yok.
      await rig.elapse(1000);
      expect(find.text('+80'), findsOneWidget);
    });

    testWidgets('kapalıyken bar dolgusu geçişle ilerler', (tester) async {
      final rig = await ScreenRig.open(tester, reduceMotion: false);
      await rig.toAsking();
      await rig.correctAt(500);
      await rig.elapse(50, step: 50);

      expect(_barState(tester).clockRunning, isTrue);
      expect(_barState(tester).displayedFill, lessThan(0.1));
      await rig.elapse(900);
      expect(_barState(tester).displayedFill, closeTo(0.1, 1e-9));
    });
  });

  group('büyük metin ve küçük ekran', () {
    final longText = List.filled(12, 'Kukla uzun soru metni').join(' ');
    final longChoices = [
      for (var i = 0; i < 4; i++)
        List.filled(5, 'Kukla uzun şık metni $i').join(' '),
    ];
    final longQuestions = [
      for (var i = 0; i < 10; i++)
        kuklaQuestion(i, text: longText, choiceTexts: longChoices),
    ];

    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: ×1.6 ölçekte en uzun soru taşmaz, '
          'bütün şıklara ulaşılır', (tester) async {
        final rig = await ScreenRig.open(
          tester,
          palette: palette,
          textScale: 1.6,
          questionList: longQuestions,
        );
        await rig.toAsking();
        expect(tester.takeException(), isNull);

        await rig.tapTile(3);
        expect(rig.state.chosenIndex, 3, reason: 'son şık erişilebilir');
        expect(tester.takeException(), isNull);
        await rig.endFeedback();
        expect(tester.takeException(), isNull);

        await rig.toAsking();
        await rig.backgroundAndReturn();
        expect(find.byType(IyRoundOverlay), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('360×640 ekranda ×1.6: aşağı kaydırılmış sorudan sonra yeni '
        'soru en baştan açılır', (tester) async {
      final rig = await ScreenRig.open(
        tester,
        size: const Size(360, 640),
        textScale: 1.6,
      );
      await rig.toAsking();
      ScrollPosition position() => tester
          .state<ScrollableState>(
            find
                .ancestor(
                  of: find.byType(IyQuestionCard),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      expect(position().maxScrollExtent, greaterThan(0));
      position().jumpTo(position().maxScrollExtent);
      await tester.pump();
      expect(position().pixels, greaterThan(0));

      await rig.play(const PlayStep.correct(500));
      await rig.toAsking();
      expect(position().pixels, 0);
    });

    testWidgets('360×640 ekranda ×1.6: soru kaydırılabilir, şıklara '
        'ulaşılır', (tester) async {
      final rig = await ScreenRig.open(
        tester,
        textScale: 1.6,
        size: const Size(360, 640),
        questionList: longQuestions,
      );
      await rig.toAsking();
      expect(tester.takeException(), isNull);
      await rig.tapTile(3);
      expect(rig.state.chosenIndex, 3);
      expect(tester.takeException(), isNull);
    });
  });

  group('erişilebilirlik', () {
    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: dokunma hedefleri en az 48 dp, etiketli '
          've kontrastlı', (tester) async {
        final handle = tester.ensureSemantics();
        final rig = await ScreenRig.open(tester, palette: palette);
        await rig.toAsking();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('şık etiketi, süre ve puan ekran okuyucuda metin olarak '
        'okunur', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      final labels = semanticsStrings(tester);

      expect(
        labels.any((s) => s.contains(rig.question.choices[0])),
        isTrue,
        reason: 'şık metni okunur',
      );
      expect(labels.any((s) => s.contains(_l10n.scoreLabel)), isTrue);
      expect(labels.any((s) => s.contains(_l10n.timerRemainingLabel)), isTrue);
      handle.dispose();
    });
  });
  group('A4 inceleme düzeltmeleri', () {
    // D1: okumadan cevaba geçerken soru kartı ve şıklar yerinden oynamaz.
    // Sesli okuma AÇIKKEN de: Cam'da (390 dp) okumada "Hazırım + düğme" ikinci
    // satıra sarılır; yer tutucu hap da aynı düğme boşluğunu taşımalıdır.
    for (final palette in IyPalette.values) {
      for (final scale in const [1.0, 1.6]) {
        for (final readAloud in const [false, true]) {
          testWidgets('${palette.name} ×$scale sesli okuma '
              '${readAloud ? 'açık' : 'kapalı'}: okuma → cevap geçişinde '
              'soru kartı ve ilk şık aynı yerde', (tester) async {
            final rig = await ScreenRig.open(
              tester,
              palette: palette,
              age: 9,
              textScale: scale,
              readAloud: readAloud ? FakeQuestionReadAloud() : null,
            );
            while (rig.state.phase == RoundPhase.countdown) {
              await rig.elapse(100);
            }
            await tester.pump();
            expect(rig.state.phase, RoundPhase.reading);
            expect(
              find.byKey(roundReadAloudKey),
              readAloud ? findsOneWidget : findsNothing,
            );
            final card = tester.getTopLeft(find.byType(IyQuestionCard));
            final tile = tester.getTopLeft(find.byType(IyAnswerTile).first);
            expect(find.byType(IyTimerBar), findsOneWidget);

            rig.controller.ready();
            await tester.pump();
            await tester.pump();
            expect(rig.state.phase, RoundPhase.asking);
            expect(tester.getTopLeft(find.byType(IyQuestionCard)).dy, card.dy);
            expect(
              tester.getTopLeft(find.byType(IyAnswerTile).first).dy,
              tile.dy,
              reason: 'şıklar zıplamaz (asking)',
            );

            // Geri bildirim evresi de aynı yuvayı kullanır (seçilen şık
            // doğruda hafifçe büyür; karşılaştırma seçilmeyen şıkladır).
            final other = rig.correctChoice == 3 ? 2 : 3;
            final otherTile = tester.getTopLeft(
              find.byType(IyAnswerTile).at(other),
            );
            rig.controller.answer(rig.correctChoice);
            await tester.pump();
            await tester.pump();
            expect(rig.state.phase, RoundPhase.feedback);
            // Oyun'da geri bildirim hapı yuvadan 1 dp yüksektir (A4'ten kalan,
            // bu düzeltmenin kapsamı dışında; rapora yazıldı); öteki
            // temalarda yerleşim aynıdır.
            expect(
              tester.getTopLeft(find.byType(IyAnswerTile).at(other)).dy,
              closeTo(otherTile.dy, palette == IyPalette.oyun ? 1.0 : 0.0),
              reason: 'şıklar zıplamaz (feedback)',
            );
          });
        }
      }
    }

    // Tasarım incelemesi oyun-2: 390 × 844, ×1.0'da dört şık okuma ve cevap
    // evresinde kaydırmadan tam görünür (tuval Oyun-Soru); puan kartı D
    // şıkkını örtmez.
    for (final palette in IyPalette.values) {
      for (final age in const [9, 30]) {
        testWidgets('${palette.name} yaş $age ×1.0: dört şık kaydırmadan tam '
            'görünür, puan kartının üstünde kalır', (tester) async {
          final rig = await ScreenRig.open(tester, palette: palette, age: age);
          while (rig.state.phase == RoundPhase.countdown) {
            await rig.elapse(100);
          }
          await tester.pump();
          void check(String phase) {
            final tiles = find.byType(IyAnswerTile);
            expect(tiles, findsNWidgets(4));
            final viewport = tester.getRect(
              find
                  .ancestor(of: tiles.first, matching: find.byType(Scrollable))
                  .first,
            );
            for (var i = 0; i < 4; i++) {
              final r = tester.getRect(tiles.at(i));
              expect(
                r.top >= viewport.top && r.bottom <= viewport.bottom,
                isTrue,
                reason: '$phase şık $i: $r / $viewport',
              );
            }
            final position = Scrollable.of(tester.element(tiles.first))
                .position;
            expect(position.pixels, 0, reason: phase);
          }

          if (rig.state.phase == RoundPhase.reading) {
            check('okuma');
            rig.controller.ready();
            await tester.pump();
            await tester.pump();
          }
          expect(rig.state.phase, RoundPhase.asking);
          check('cevap');
        });
      }
    }

    testWidgets('okuma hapının dolgusu motorun kalan oranıdır (ara → devam)', (
      tester,
    ) async {
      final rig = await ScreenRig.open(
        tester,
        palette: IyPalette.oyun,
        reduceMotion: false,
      );
      while (rig.state.phase == RoundPhase.countdown) {
        await rig.elapse(100);
      }
      expect(rig.state.phase, RoundPhase.reading);
      final total = const ReadingTimePolicy()
          .durationFor(rig.question)
          .inMilliseconds;
      await rig.elapse(1000);

      await rig.backgroundAndReturn();
      expect(rig.state.phase, RoundPhase.paused);
      await rig.elapse(4000);
      await tester.tap(byLabel(_l10n.roundResume));
      await tester.pump();
      await tester.pump();
      expect(rig.state.phase, RoundPhase.reading);
      await rig.elapse(500);

      final expected = (total - 1500) / total;
      expect(
        rig.controller.readingRemaining.value,
        closeTo(expected, 1e-9),
        reason: 'ara süresi okuma süresinden yenmez',
      );
      final track = tester.getSize(find.byKey(IyReadingPill.trackKey));
      final fill = tester.getSize(find.byKey(IyReadingPill.fillKey));
      expect(fill.width / track.width, closeTo(expected, 0.01));
    });

    testWidgets('saat yalnız gerektiğinde çalışır: süresiz cevap beklerken '
        'kare istenmez', (tester) async {
      final rig = await ScreenRig.open(tester, mode: QuizMode.untimed);
      await rig.toAsking();
      expect(rig.state.ticking, isFalse);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.binding.transientCallbackCount, 0);

      await rig.tapTile(rig.correctChoice);
      expect(rig.state.ticking, isTrue);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });

    testWidgets('geri sayım süreleri denetleyicinin ayarından gelir', (
      tester,
    ) async {
      const timings = RoundTimings(
        countdownSteps: 2,
        countdownStep: Duration(milliseconds: 600),
      );
      final rig = await ScreenRig.open(
        tester,
        overrides: [roundTimingsProvider.overrideWithValue(timings)],
      );
      final countdown = tester.widget<IyCountdown>(find.byType(IyCountdown));
      expect(countdown.from, 2);
      expect(countdown.stepDuration, const Duration(milliseconds: 600));
      expect(rig.state.timings, timings);
    });

    testWidgets('soru sayacı canlı bölgedir', (tester) async {
      final handle = tester.ensureSemantics();
      await (await ScreenRig.open(tester)).toAsking();
      expect(
        tester.getSemantics(find.text(_l10n.roundQuestionCounter(1, 10))),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('tur sonu katmanı: yol adı, başlık, odak yalnız katmanda; '
        'kayıt sürerken "Kaydediliyor…" ipucu', (tester) async {
      final handle = tester.ensureSemantics();
      final inner = FakeRounds();
      final gated = GatedRounds(inner)..gate = Completer<void>();
      final rig = await ScreenRig.open(
        tester,
        rounds: inner,
        roundRepository: gated,
      );
      await rig.playAll(exampleC);
      expect(rig.state.saveStatus, RoundSaveStatus.saving);

      expect(
        tester.getSemantics(
          find
              .descendant(
                of: find.byType(IyRoundOverlay),
                matching: find.byWidgetPredicate(
                  (w) => w is Semantics && (w.properties.scopesRoute ?? false),
                ),
              )
              .first,
        ),
        isSemantics(
          scopesRoute: true,
          namesRoute: true,
          label: _l10n.roundEndTitle,
        ),
      );
      expect(
        tester.getSemantics(find.text(_l10n.roundEndTitle)),
        isSemantics(isHeader: true, isLiveRegion: true),
      );
      expect(semanticsStrings(tester), contains(_l10n.roundSavingHint));
      expect(_overlay(tester).saving, isTrue);

      // Katmanın altındaki çıkış düğmesi odak alamaz.
      final exit = find.descendant(
        of: find.byKey(roundExitKey),
        matching: find.byType(Focus),
      );
      expect(exit, findsWidgets);
      late Element child;
      tester.element(exit.first).visitChildren((e) => child = e);
      expect(Focus.of(child).canRequestFocus, isFalse);

      gated.gate!.complete();
      await tester.pump();
      await tester.pump();
      expect(_overlay(tester).saved, isTrue);
      expect(semanticsStrings(tester), isNot(contains(_l10n.roundSavingHint)));
      handle.dispose();
    });

    testWidgets('Modern: soru sonuçları şeridi; sonuçlar ve ekran okuyucu '
        'etiketi', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = await ScreenRig.open(tester, palette: IyPalette.modern);
      // Geri sayımda puan bölümü yoktur (yerinde tur bilgisi); şerit ilk
      // soruyla gelir.
      expect(find.byType(IyResultDots), findsNothing);
      await rig.toAsking();
      expect(find.byType(IyResultDots), findsOneWidget);
      await rig.play(const PlayStep.correct(500));
      await rig.play(const PlayStep.wrong(500));
      await rig.play(const PlayStep.timeout());
      await rig.toAsking();

      final dots = tester.widget<IyResultDots>(find.byType(IyResultDots));
      expect(dots.dots, [
        IyResultDot.correct,
        IyResultDot.wrong,
        IyResultDot.empty,
        IyResultDot.current,
        for (var i = 4; i < 10; i++) IyResultDot.upcoming,
      ]);
      expect(dots.semanticLabel, _l10n.roundResultDotsLabel(1, 1, 1));
      expect(
        semanticsStrings(tester),
        contains(_l10n.roundResultDotsLabel(1, 1, 1)),
      );
      handle.dispose();
    });

    for (final palette in [
      IyPalette.oyun,
      IyPalette.camNight,
      IyPalette.camDay,
    ]) {
      testWidgets('${palette.name}: soru sonuçları şeridi yok (yalnız '
          'Modern)', (tester) async {
        await ScreenRig.open(tester, palette: palette);
        expect(find.byType(IyResultDots), findsNothing);
      });
    }
  });

  // Kullanıcı geri bildirimi (2026-12-16): geri sayımda puan barı yok,
  // yerinde turun ayarına göre bilgi alanı; soru sırasında ipucu metni yok;
  // Modern'de soru bölümü ortalı.
  group('geri sayım bilgi alanı', () {
    Finder scoreCard() => find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_ScoreCard',
      description: '_ScoreCard',
    );

    List<String> infoLines(WidgetTester tester) => [
      for (final line
          in tester.widget<IyRoundInfo>(find.byType(IyRoundInfo)).lines)
        line.text,
    ];

    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: geri sayımda puan barı yok, bilgi alanı '
          'var; soru evrelerinde puan barı var, bilgi alanı yok', (
        tester,
      ) async {
        final rig = await ScreenRig.open(tester, palette: palette, age: 9);
        expect(rig.state.phase, RoundPhase.countdown);
        expect(find.byType(IyScoreBar), findsNothing);
        expect(find.byType(IyStreakBadge), findsNothing);
        expect(find.byType(IyRoundInfo), findsOneWidget);
        // Bilgi alanı puan kartının durduğu yerde: en altta.
        final info = tester.getRect(find.byType(IyRoundInfo));
        expect(
          info.top,
          greaterThan(tester.getRect(find.byType(IyCountdown)).bottom),
        );

        while (rig.state.phase == RoundPhase.countdown) {
          await rig.elapse(100);
        }
        expect(rig.state.phase, RoundPhase.reading);
        expect(find.byType(IyScoreBar), findsOneWidget, reason: 'okuma');
        expect(find.byType(IyRoundInfo), findsNothing, reason: 'okuma');
        expect(
          tester.getRect(scoreCard()).bottom,
          closeTo(info.bottom, 0.5),
          reason: 'bilgi alanı ile puan kartı aynı alt çizgide',
        );

        await rig.toAsking();
        expect(find.byType(IyScoreBar), findsOneWidget, reason: 'cevap');
        expect(find.byType(IyRoundInfo), findsNothing, reason: 'cevap');

        await rig.correctAt(500);
        await rig.elapse(100);
        expect(rig.state.phase, RoundPhase.feedback);
        expect(
          find.byType(IyScoreBar),
          findsOneWidget,
          reason: 'geri bildirim',
        );
        expect(find.byType(IyRoundInfo), findsNothing);
      });

      testWidgets('${palette.name}: tur sonunda puan barı yerinde', (
        tester,
      ) async {
        final rig = await ScreenRig.open(tester, palette: palette);
        await rig.playAll(exampleAB);
        expect(rig.state.stage, RoundStage.finished);
        expect(find.byType(IyScoreBar), findsOneWidget);
        expect(find.byType(IyRoundInfo), findsNothing);
      });

      testWidgets('${palette.name}: cevap evresinde ipucu metni yok', (
        tester,
      ) async {
        final rig = await ScreenRig.open(tester, palette: palette);
        await rig.toAsking();
        await rig.elapse(1000);
        for (final text in [
          'Hızlı cevap daha çok puan getirir',
          'Hızlı ol, daha çok yıldız topla!',
        ]) {
          expect(byLabel(text), findsNothing);
        }
        expect(find.textContaining('Hızlı'), findsNothing);
        expect(find.textContaining('puan getirir'), findsNothing);
        expect(find.byType(IyRoundInfo), findsNothing);
      });

      final oyun = palette == IyPalette.oyun;
      final modern = palette == IyPalette.modern;
      String classic(int s) => oyun
          ? _l10n.roundInfoClassicOyun(s)
          : modern
          ? _l10n.roundInfoClassicModern(s)
          : _l10n.roundInfoClassic(s);
      String relaxed(int s) => oyun
          ? _l10n.roundInfoRelaxedOyun(s)
          : modern
          ? _l10n.roundInfoRelaxedModern(s)
          : _l10n.roundInfoRelaxed(s);
      String untimed(int p) =>
          oyun ? _l10n.roundInfoUntimedOyun(p) : _l10n.roundInfoUntimed(p);
      final reading = oyun
          ? _l10n.roundInfoReadingOyun
          : modern
          ? _l10n.roundInfoReadingModern
          : _l10n.roundInfoReading;
      final streak = oyun ? _l10n.roundInfoStreakOyun : _l10n.roundInfoStreak;
      final penalty = _l10n.roundInfoPenalty;

      final cases =
          <
            ({
              String name,
              QuizMode mode,
              int age,
              bool penalty,
              bool readAloud,
              List<String> lines,
            })
          >[
            (
              name: 'klasik, 10 yaş altı (okuma), eksi puan yok',
              mode: QuizMode.classic,
              age: 9,
              penalty: false,
              readAloud: false,
              lines: [classic(10), reading, streak],
            ),
            (
              name: 'rahat, 12 yaş, okuma kapalı',
              mode: QuizMode.relaxed,
              age: 12,
              penalty: false,
              readAloud: false,
              lines: [relaxed(20), streak],
            ),
            (
              name: 'süresiz, 19 yaş, eksi puan açık, okuma kapalı',
              mode: QuizMode.untimed,
              age: 19,
              penalty: true,
              readAloud: false,
              lines: [untimed(100), penalty],
            ),
            (
              name: 'klasik, 19 yaş, sesli okuma (okuma) ve eksi puan',
              mode: QuizMode.classic,
              age: 19,
              penalty: true,
              readAloud: true,
              lines: [classic(10), reading, penalty],
            ),
            (
              name: 'süresiz, 10 yaş altı (okuma)',
              mode: QuizMode.untimed,
              age: 9,
              penalty: false,
              readAloud: false,
              lines: [untimed(100), reading, streak],
            ),
            (
              name: 'eksi puan istense de 12 yaşta kapalı: seri satırı',
              mode: QuizMode.classic,
              age: 12,
              penalty: true,
              readAloud: false,
              lines: [classic(10), streak],
            ),
          ];
      for (final c in cases) {
        testWidgets('${palette.name}: ${c.name}', (tester) async {
          final handle = tester.ensureSemantics();
          final rig = await ScreenRig.open(
            tester,
            palette: palette,
            age: c.age,
            mode: c.mode,
            penalty: c.penalty,
            readAloud: c.readAloud ? FakeQuestionReadAloud() : null,
            sound: SoundPrefs(readAloud: c.readAloud),
          );
          expect(rig.state.phase, RoundPhase.countdown);
          expect(rig.state.hasReadingPhase, c.lines.contains(reading));
          expect(infoLines(tester), c.lines);
          for (final line in c.lines) {
            expect(find.text(line), findsOneWidget, reason: line);
          }
          // Ekran okuyucu tek blok okur.
          expect(semanticsStrings(tester), contains(c.lines.join('\n')));
          handle.dispose();
        });
      }
    }

    testWidgets('süre metni motorun cevap süresinden gelir', (tester) async {
      for (final mode in [QuizMode.classic, QuizMode.relaxed]) {
        await ScreenRig.open(tester, palette: IyPalette.camNight, mode: mode);
        expect(
          infoLines(tester).first,
          contains('${mode.answerSeconds} saniye'),
        );
      }
    });

    for (final palette in IyPalette.values) {
      for (final scale in const [1.0, 1.6]) {
        testWidgets('${palette.name} ×$scale: 3 satırlı bilgi alanı taşmaz '
            '(390 × 844 ve 360 × 640)', (tester) async {
          for (final size in const [Size(390, 844), Size(360, 640)]) {
            final rig = await ScreenRig.open(
              tester,
              palette: palette,
              age: 19,
              penalty: true,
              readAloud: FakeQuestionReadAloud(),
              sound: const SoundPrefs(readAloud: true),
              textScale: scale,
              size: size,
            );
            expect(rig.state.phase, RoundPhase.countdown);
            expect(tester.takeException(), isNull, reason: '$size');
            final info = tester.getRect(find.byType(IyRoundInfo));
            expect(
              info.bottom,
              lessThanOrEqualTo(size.height),
              reason: '$size',
            );
            expect(infoLines(tester), hasLength(3));
          }
        });
      }
    }
  });

  group('Modern soru bölümü ortalı', () {
    void expectCentered(WidgetTester tester, Rect rect, String what) {
      final card = tester.getRect(find.byType(IyQuestionCard));
      expect(
        rect.center.dx,
        closeTo(card.center.dx, 1),
        reason: '$what: $rect / kart $card',
      );
      expect(rect.center.dx, closeTo(195, 1), reason: '$what: ekran ortası');
    }

    for (final scale in const [1.0, 1.6]) {
      testWidgets('×$scale: etiket ve soru metni ortalı; Oyun ve Cam sola '
          'yaslı kalır', (tester) async {
        final rig = await ScreenRig.open(
          tester,
          palette: IyPalette.modern,
          textScale: scale,
        );
        await rig.toAsking();
        expectCentered(
          tester,
          paintedTextRect(tester, find.text(rig.question.text)),
          'soru',
        );
        final tag = find.descendant(
          of: find.byType(IyQuestionCard),
          matching: find.textContaining('NAMAZ'),
        );
        expect(tag, findsOneWidget);
        expectCentered(tester, paintedTextRect(tester, tag), 'etiket');
      });

      testWidgets('×$scale: okuma hapı ortalı ve şıklarla aynı genişlikte; '
          'geri bildirim ortalı', (tester) async {
        final rig = await ScreenRig.open(
          tester,
          palette: IyPalette.modern,
          age: 9,
          textScale: scale,
        );
        while (rig.state.phase == RoundPhase.countdown) {
          await rig.elapse(100);
        }
        expect(rig.state.phase, RoundPhase.reading);
        final pill = tester.getRect(find.byType(IyReadingPill));
        final tile = tester.getRect(find.byType(IyAnswerTile).first);
        expectCentered(tester, pill, 'okuma hapı');
        expect(pill.width, closeTo(tile.width, 1), reason: 'şıklarla aynı');

        await rig.toAsking();
        await rig.correctAt(500);
        await rig.elapse(100);
        expect(rig.state.phase, RoundPhase.feedback);
        expectCentered(
          tester,
          tester.getRect(find.byType(IyFeedbackPill)),
          'geri bildirim',
        );
      });
    }

    for (final palette in const [
      IyPalette.oyun,
      IyPalette.camNight,
      IyPalette.camDay,
    ]) {
      testWidgets('${palette.name}: soru metni sola yaslı (tuval)', (
        tester,
      ) async {
        final rig = await ScreenRig.open(tester, palette: palette);
        await rig.toAsking();
        final finder = find.text(rig.question.text);
        expect(
          paintedTextRect(tester, finder).left,
          closeTo(tester.getRect(finder).left, 1),
        );
      });
    }
  });
}
