/// Yarışma ekranı: "Sesleri kapat", okuma düğmeleri, "Sonraki soru", odak ve
/// duyurular (A6 Parça 5a).
///
/// Ekranda sürekli bir `Ticker` çalıştığı için `pumpAndSettle` yerine açık
/// `pump` döngüleri kullanılır ([ScreenRig.elapse]).
library;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/round_support.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('tr'));

/// Etiketli düğmenin ekran okuyucu düğümü.
Finder _labeled(String label) => find.bySemanticsLabel(label);

Future<ScreenRig> _openRound(
  WidgetTester tester, {
  required IyPalette palette,
  bool highContrast = false,
  bool screenReader = false,
  bool muted = false,
  QuestionReadAloud? reader,
}) async {
  final rig = await ScreenRig.open(
    tester,
    palette: palette,
    age: 9,
    readAloud: reader,
    screenReader: screenReader,
    highContrast: highContrast,
    sound: SoundPrefs(muted: muted),
  );
  while (rig.state.phase == RoundPhase.countdown) {
    await rig.elapse(100);
  }
  await rig.elapse(100);
  return rig;
}

Future<ScreenRig> _openReading(
  WidgetTester tester, {
  IyPalette palette = IyPalette.camNight,
  QuestionReadAloud? reader,
  bool screenReader = false,
  int count = 10,
}) async {
  final rig = await ScreenRig.open(
    tester,
    palette: palette,
    age: 9,
    readAloud: reader,
    screenReader: screenReader,
    count: count,
  );
  while (rig.state.phase == RoundPhase.countdown) {
    await rig.elapse(100);
  }
  await rig.elapse(100);
  return rig;
}

void main() {
  group('Sesleri kapat', () {
    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: düğme etiketli, hedefi tema kadar; '
          'dokununca sesler kapanır ve etiket "Sesleri aç" olur', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final rig = await ScreenRig.open(tester, palette: palette);
        await rig.toAsking();

        expect(_labeled(_l10n.roundSoundMute), findsOneWidget);
        expect(_labeled(_l10n.roundSoundUnmute), findsNothing);
        final iy = IyTheme.of(tester.element(find.byKey(roundSoundToggleKey)));
        final size = tester.getSize(find.byKey(roundSoundToggleKey));
        expect(size.width, greaterThanOrEqualTo(iy.spacing.minTarget));
        expect(size.height, greaterThanOrEqualTo(iy.spacing.minTarget));
        expect(
          tester.getSize(find.byKey(roundExitKey)),
          size,
          reason: 'çıkış düğmesiyle aynı boyut',
        );

        await tester.tap(find.byKey(roundSoundToggleKey));
        await tester.pump();
        await tester.pump();
        expect(
          rig.audio.prefs!.muted,
          isTrue,
          reason: 'ses servisine uygulandı',
        );
        expect(_labeled(_l10n.roundSoundUnmute), findsOneWidget);
        expect(_labeled(_l10n.roundSoundMute), findsNothing);
        final profiles = rig.app.profiles;
        expect((await profiles.byId(kuklaProfileId))!.sound.muted, isTrue);

        await tester.tap(find.byKey(roundSoundToggleKey));
        await tester.pump();
        await tester.pump();
        expect(rig.audio.prefs!.muted, isFalse);
        expect(_labeled(_l10n.roundSoundMute), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('alt tercihler silinmez: geri açılınca aynen geçerli', (
      tester,
    ) async {
      const custom = SoundPrefs(
        sfxTap: true,
        sfxVolume: 40,
        background: BackgroundSound.softTone,
        readAloud: true,
        haptics: false,
      );
      final rig = await ScreenRig.open(tester, sound: custom);
      await rig.toAsking();
      expect(rig.audio.prefs, custom);

      await tester.tap(find.byKey(roundSoundToggleKey));
      await tester.pump();
      await tester.pump();
      expect(rig.audio.prefs, custom.copyWith(muted: true));
      await tester.tap(find.byKey(roundSoundToggleKey));
      await tester.pump();
      await tester.pump();
      expect(rig.audio.prefs, custom);
    });

    testWidgets('düğme tur sürerken zamanı ya da cevabı etkilemez', (
      tester,
    ) async {
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      await tester.tap(find.byKey(roundSoundToggleKey));
      await tester.pump();
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.state.chosenIndex, isNull);
    });
  });

  group('okuma düğmeleri', () {
    testWidgets('okuyucu yoksa düğme görünmez', (tester) async {
      await _openReading(tester);
      expect(find.byKey(roundReadAloudKey), findsNothing);
    });

    // A6 karar 2: sesli okuma düğmesi okuma hapının ("Hazırım" ile aynı
    // satır) yanındadır; ≤ 10 yaş + sesli okuma + Oyun + 390 × 844 + ×1.0'da
    // dört şık kaydırmadan sığar (A4 kararı).
    testWidgets('Oyun, yaş 9, sesli okuma var, ×1.0: düğme hap ve "Hazırım" '
        'ile aynı satırda; okuma ve cevap evresinde dört şık kaydırmadan '
        'sığar', (tester) async {
      final reader = FakeQuestionReadAloud();
      final rig = await _openReading(
        tester,
        palette: IyPalette.oyun,
        reader: reader,
      );
      expect(rig.state.phase, RoundPhase.reading);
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
        expect(
          Scrollable.of(tester.element(tiles.first)).position.pixels,
          0,
          reason: phase,
        );
      }

      check('okuma');
      final aside = tester.getRect(find.byKey(roundReadAloudKey));
      final ready = tester.getRect(find.bySemanticsLabel('Hazırım'));
      expect((aside.center.dy - ready.center.dy).abs(), lessThan(6));
      expect(aside.left, greaterThanOrEqualTo(ready.right));
      expect(aside.width, greaterThanOrEqualTo(48));
      rig.controller.ready();
      await tester.pump();
      await tester.pump();
      expect(rig.state.phase, RoundPhase.asking);
      expect(find.byKey(roundReadAloudKey), findsOneWidget);
      check('cevap');
    });

    for (final palette in IyPalette.values) {
      testWidgets('${palette.name} ×1.6: okuma düğmesi taşmadan, kesilmeden '
          'görünür ve dokunulur', (tester) async {
        final reader = FakeQuestionReadAloud();
        final rig = await ScreenRig.open(
          tester,
          palette: palette,
          age: 9,
          readAloud: reader,
          textScale: 1.6,
        );
        while (rig.state.phase == RoundPhase.countdown) {
          await rig.elapse(100);
        }
        await rig.elapse(100);
        await tester.ensureVisible(find.byKey(roundReadAloudKey));
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(roundReadAloudKey));
        await tester.pump();
        expect(reader.speakCalls, hasLength(1));
      });
    }

    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: "Soruyu sesli oku" → "Okumayı durdur" → '
          '"Tekrar dinle" → yeniden okur', (tester) async {
        final handle = tester.ensureSemantics();
        final reader = FakeQuestionReadAloud(holdSpeaking: true);
        await _openReading(tester, palette: palette, reader: reader);

        expect(_labeled(_l10n.questionReadAloud), findsOneWidget);
        final iy = IyTheme.of(tester.element(find.byKey(roundReadAloudKey)));
        expect(
          tester.getSize(find.byKey(roundReadAloudKey)).height,
          greaterThanOrEqualTo(iy.spacing.minTarget),
        );

        await tester.tap(find.byKey(roundReadAloudKey));
        await tester.pump();
        expect(reader.speakCalls, hasLength(1));
        expect(_labeled(_l10n.roundReadAloudStop), findsOneWidget);

        await tester.tap(find.byKey(roundReadAloudKey));
        await tester.pump();
        expect(reader.isSpeaking, isFalse);
        expect(_labeled(_l10n.roundReadAloudReplay), findsOneWidget);

        await tester.tap(find.byKey(roundReadAloudKey));
        await tester.pump();
        expect(reader.speakCalls, hasLength(2));
        expect(_labeled(_l10n.roundReadAloudStop), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('cevap evresinde de dinlenir ve süre durmaz', (tester) async {
      final reader = FakeQuestionReadAloud(holdSpeaking: true);
      final rig = await _openReading(tester, reader: reader);
      await tester.tap(byLabel('Hazırım'));
      await tester.pump();
      expect(rig.state.phase, RoundPhase.asking);

      await tester.tap(find.byKey(roundReadAloudKey));
      await tester.pump();
      expect(reader.speakCalls, hasLength(1));
      await rig.elapse(4000);
      expect(rig.state.phase, RoundPhase.asking);
      expect(rig.controller.timer.value.secondsLeft, 6);
    });

    testWidgets('ekran okuyucu açıkken de düğme var', (tester) async {
      await _openReading(
        tester,
        reader: FakeQuestionReadAloud(),
        screenReader: true,
      );
      expect(find.byKey(roundReadAloudKey), findsOneWidget);
    });
  });

  group('ekran okuyucu: Sonraki soru, odak ve duyurular', () {
    testWidgets('okuma evresinde süre barı çizilmez ve süre işlemez; '
        '"Hazırım" cevap süresini başlatır', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = await _openReading(tester, screenReader: true);
      expect(rig.state.screenReader, isTrue);
      expect(rig.state.phase, RoundPhase.reading);
      expect(
        tester
            .widget<Visibility>(
              find.ancestor(
                of: find.byType(IyTimerBar, skipOffstage: false),
                matching: find.byType(Visibility),
              ),
            )
            .visible,
        isFalse,
      );
      expect(
        semanticsStrings(tester)
            .where((s) => s.contains(_l10n.timerRemainingLabel)),
        isEmpty,
      );
      await rig.elapse(120000, step: 10000);
      expect(rig.state.phase, RoundPhase.reading, reason: 'süresiz');

      await tester.tap(byLabel('Hazırım'));
      await tester.pump();
      expect(rig.state.phase, RoundPhase.asking);
      expect(find.byType(IyTimerBar), findsOneWidget);
      handle.dispose();
    });

    testWidgets('"Sonraki soru" yalnız geri bildirimde görünür; dokununca '
        'ilerler; çift dokunuşta tek soru', (tester) async {
      final rig = await _openReading(tester, screenReader: true);
      expect(find.byKey(roundNextKey), findsNothing);
      await tester.tap(byLabel('Hazırım'));
      await tester.pump();
      expect(find.byKey(roundNextKey), findsNothing);

      await rig.correctAt(500);
      await rig.elapse(1500);
      expect(
        rig.state.phase,
        RoundPhase.feedback,
        reason: 'kendiliğinden geçmez',
      );
      expect(find.byKey(roundNextKey), findsOneWidget);
      expect(find.text(_l10n.roundNextQuestion), findsOneWidget);

      // Hızlı çift dokunuş: ikinci dokunuş etkisizdir.
      await tester.tap(find.byKey(roundNextKey));
      await tester.tap(find.byKey(roundNextKey), warnIfMissed: false);
      await tester.pump();
      await tester.pump();
      expect(rig.state.questionIndex, 1);
      expect(rig.state.phase, RoundPhase.reading);
      expect(rig.state.results, hasLength(1));
      expect(find.byKey(roundNextKey), findsNothing);
    });

    testWidgets('son soruda düğme "Turu bitir" olur ve turu bitirir', (
      tester,
    ) async {
      final rig = await _openReading(tester, screenReader: true, count: 2);
      for (var i = 0; i < 2; i++) {
        await tester.tap(byLabel('Hazırım'));
        await tester.pump();
        await rig.correctAt(500);
        await rig.elapse(300);
        expect(
          find.text(i == 1 ? _l10n.roundFinishRound : _l10n.roundNextQuestion),
          findsOneWidget,
        );
        await tester.tap(find.byKey(roundNextKey));
        await tester.pump();
        await tester.pump();
      }
      expect(rig.state.stage, RoundStage.finished);
    });

    testWidgets('yeni soruda erişilebilirlik odağı soru kartına taşınır', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final rig = await _openReading(tester, screenReader: true);
      Focus focus() => tester.widget<Focus>(find.byKey(roundQuestionFocusKey));
      await tester.pump();
      expect(focus().focusNode!.hasFocus, isTrue, reason: 'ilk soru');
      final first = focus().focusNode;

      await tester.tap(byLabel('Hazırım'));
      await tester.pump();
      await rig.correctAt(500);
      await rig.elapse(300);
      // Odak başka yere gitmiş olsa da yeni soruda yeniden gelir.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.tap(find.byKey(roundNextKey));
      await tester.pump();
      await tester.pump();
      expect(rig.state.questionIndex, 1);
      expect(focus().focusNode, isNot(same(first)));
      expect(focus().focusNode!.hasFocus, isTrue, reason: 'ikinci soru');
      handle.dispose();
    });

    testWidgets('ekran okuyucu kapalıyken odak düğümü ve "Sonraki soru" yok', (
      tester,
    ) async {
      final rig = await _openReading(tester);
      expect(find.byKey(roundQuestionFocusKey), findsNothing);
      await tester.tap(byLabel('Hazırım'));
      await tester.pump();
      await rig.correctAt(500);
      expect(find.byKey(roundNextKey), findsNothing);
    });

    testWidgets('sonuç duyurulur; geri bildirim hapı canlı bölge değildir '
        '(çift okuma yok)', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = await _openReading(tester, screenReader: true);
      await tester.tap(byLabel('Hazırım'));
      await tester.pump();
      final correct = rig.question.choices[rig.correctChoice];
      await rig.wrongAt(500);

      expect(rig.announcements, ['Yanlış. Doğru cevap: $correct']);
      expect(
        tester.widget<IyFeedbackPill>(find.byType(IyFeedbackPill)).liveRegion,
        isFalse,
      );
      // Hap ağacında canlı bölge olarak duyurulan bir düğüm yok; sayaç var.
      final live = <String>[];
      void visit(SemanticsNode node) {
        final data = node.getSemanticsData();
        if (data.flagsCollection.isLiveRegion) live.add(data.label);
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(tester.getSemantics(find.byType(RoundScreen)));
      expect(
        live.where((l) => l.contains(_l10n.feedbackWrong)),
        isEmpty,
        reason: 'hap iki kez okunmaz',
      );
      handle.dispose();
    });
  });

  // Dokunma hedefi 48 dp'dir (kullanıcı kararı: Android kılavuzu; proje
  // ilkesi "en az 44" ile uyumlu, tuvalde 44-46 dp'den bilinçli sapma).
  group('erişilebilirlik kılavuzları (soru ekranı)', () {
    for (final palette in IyPalette.values) {
      for (final highContrast in const [false, true]) {
        final name =
            '${palette.name}${highContrast ? ' · yüksek kontrast' : ''}';
        testWidgets('$name: okuma evresi (okuma düğmesiyle)', (tester) async {
          final handle = tester.ensureSemantics();
          await _openRound(
            tester,
            palette: palette,
            highContrast: highContrast,
            reader: FakeQuestionReadAloud(),
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });

        testWidgets('$name: ekran okuyucu, geri bildirim ve "Sonraki soru"', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          final rig = await _openRound(
            tester,
            palette: palette,
            highContrast: highContrast,
            screenReader: true,
            muted: true,
          );
          await tester.tap(byLabel('Hazırım'));
          await tester.pump();
          await rig.wrongAt(500);
          await rig.elapse(300);
          expect(find.byKey(roundNextKey), findsOneWidget);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });
}
