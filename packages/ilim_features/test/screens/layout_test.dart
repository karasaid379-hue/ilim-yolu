import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assistant.dart';
import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart';
import '../support/stats_cases.dart';

/// Küçük ekranlar (320 × 568, 360 × 640) ve metin ölçeği 2.0: taşma yok,
/// birincil eylem kaydırarak erişilir ve dokunulabilir, hedefler ≥ 48 dp.
void main() {
  const sizes = [Size(320, 568), Size(360, 640)];

  void expectMinTargets(WidgetTester tester) {
    // Düğmeler, segment seçenekleri ve anahtarın dokunma alanı IyPressable'dır.
    for (final element in find.byType(IyPressable).hitTestable().evaluate()) {
      final size = (element.renderObject! as RenderBox).size;
      expect(size.width, greaterThanOrEqualTo(48), reason: '$element');
      expect(size.height, greaterThanOrEqualTo(48), reason: '$element');
    }
    // Metin alanının girişi, anahtar ve segment grubu da en az 48 dp.
    for (final finder in [
      find.descendant(
        of: find.byType(IyTextField),
        matching: find.byType(TextField),
      ),
      find.byType(IySwitch),
      find.byWidgetPredicate((w) => w is IySegmented),
    ]) {
      for (final element in finder.hitTestable().evaluate()) {
        final size = (element.renderObject! as RenderBox).size;
        expect(size.width, greaterThanOrEqualTo(48), reason: '$element');
        expect(size.height, greaterThanOrEqualTo(48), reason: '$element');
      }
    }
  }

  /// Sayfanın dikey kaydırıcısını sonuna kadar gezer: her dilimde taşma ve
  /// 48 dp denetlenir; sonunda kaydırıcı son konumdadır (içerik kesilmez).
  Future<void> scrollThrough(WidgetTester tester) async {
    final scrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    if (scrollable.evaluate().isEmpty) return;
    final position = tester.state<ScrollableState>(scrollable.first).position;
    for (var i = 0; i < 60; i++) {
      final before = position.pixels;
      await tester.drag(scrollable.first, const Offset(0, -240));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: 'kaydırma $i');
      expectMinTargets(tester);
      if (position.pixels == before) break;
    }
    expect(
      position.pixels,
      closeTo(position.maxScrollExtent, 0.5),
      reason: 'sayfanın sonuna ulaşıldı',
    );
  }

  /// Şık ekrandan uzunsa ([ScreenRig.tapTile] bütün şıkkın görünmesini
  /// bekler) görünür kısmının ortasına dokunur.
  Future<void> tapVisiblePart(WidgetTester tester, int index) async {
    final tile = find.byType(IyAnswerTile).at(index);
    await tester.ensureVisible(tile);
    await tester.pump();
    final viewport = tester.getRect(
      find.ancestor(of: tile, matching: find.byType(Scrollable)).first,
    );
    final visible = tester.getRect(tile).intersect(viewport);
    expect(visible.isEmpty, isFalse, reason: 'şık $index görünür');
    await tester.tapAt(visible.center);
    await tester.pump();
  }

  // Uzun soru ve şık metinleri, A5 ekranları ve Ses/Görünüm dışındaki ekranlar
  // ölçek 2.0'da: taşma yok, bütün içerik kaydırılarak görülür, hedefler 48 dp.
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
    for (final size in sizes) {
      final tag =
          '${palette.name} ${size.width.toInt()}×${size.height.toInt()} ×2.0';

      for (final item in statsCases) {
        testWidgets('${item.name} · $tag', (tester) async {
          await pumpStatsCase(tester, item, palette, size: size, textScale: 2);
          expect(tester.takeException(), isNull);
          expectMinTargets(tester);
          await scrollThrough(tester);
        });
      }

      testWidgets('soru · okuma evresi (okuma düğmesi, "Hazırım") · $tag', (
        tester,
      ) async {
        final rig = await ScreenRig.open(
          tester,
          palette: palette,
          age: 9,
          size: size,
          textScale: 2,
          questionList: longQuestions,
          readAloud: FakeQuestionReadAloud(),
        );
        while (rig.state.phase == RoundPhase.countdown) {
          await rig.elapse(100);
        }
        await rig.elapse(100);
        expect(rig.state.phase, RoundPhase.reading);
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await scrollThrough(tester);
        // "Hazırım" kaydırılarak erişilir ve cevap evresine geçirir.
        await tester.ensureVisible(byLabel('Hazırım'));
        await tester.pump();
        await tester.tap(byLabel('Hazırım'));
        await tester.pump();
        expect(rig.state.phase, RoundPhase.asking);
        expect(tester.takeException(), isNull);
      });

      testWidgets('soru · cevap ve geri bildirim · $tag', (tester) async {
        final rig = await ScreenRig.open(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
          questionList: longQuestions,
        );
        await rig.toAsking();
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await scrollThrough(tester);
        // Son şık erişilebilir ve seçilir; geri bildirim de sığar.
        await tapVisiblePart(tester, 3);
        expect(rig.state.chosenIndex, 3, reason: 'son şık erişilebilir');
        await rig.elapse(300);
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await scrollThrough(tester);
      });

      testWidgets('soru · ekran okuyucu: "Sonraki soru" erişilir · $tag', (
        tester,
      ) async {
        final rig = await ScreenRig.open(
          tester,
          palette: palette,
          age: 9,
          size: size,
          textScale: 2,
          questionList: longQuestions,
          screenReader: true,
        );
        while (rig.state.phase == RoundPhase.countdown) {
          await rig.elapse(100);
        }
        await rig.elapse(100);
        await tester.ensureVisible(byLabel('Hazırım'));
        await tester.pump();
        await tester.tap(byLabel('Hazırım'));
        await tester.pump();
        await tapVisiblePart(tester, 3);
        await rig.elapse(300);
        expect(rig.state.phase, RoundPhase.feedback);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byKey(roundNextKey));
        await tester.pump();
        expectMinTargets(tester);
        await tester.tap(find.byKey(roundNextKey));
        await tester.pump();
        await tester.pump();
        expect(rig.state.questionIndex, 1, reason: 'bir soru ilerledi');
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final palette in IyPalette.values) {
    for (final size in sizes) {
      final tag =
          '${palette.name} ${size.width.toInt()}×${size.height.toInt()}';

      testWidgets('profil oluşturma · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
        await tester.ensureVisible(find.byKey(profileAgeFieldKey));
        await tester.enterText(find.byKey(profileAgeFieldKey), '12');
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(tester);
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await tester.tap(find.byKey(profileStartKey));
        await settle(tester);
        expect(app.location, homePath);
      });

      testWidgets('ana ekran · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
          profile: sampleProfile(age: ageForPalette(palette)),
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await tester.scrollUntilVisible(
          find.byKey(homeStartKey),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(homeStartKey));
        await settle(tester);
        expect(app.location, roundPath);
      });

      testWidgets('yarışma ayarları · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
          profile: sampleProfile(age: ageForPalette(palette)),
          initialLocation: settingsPath,
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        // Bütün içerik kaydırılarak görülebilir.
        await tester.scrollUntilVisible(
          find.byKey(settingsRememberKey),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(settingsSaveKey));
        await settle(tester);
        expect(app.location, homePath);
      });
      testWidgets('profil sekmesi · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
          profile: sampleProfile(age: ageForPalette(palette)),
          initialLocation: profilePath,
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await tester.scrollUntilVisible(
          find.byKey(profileAppearanceKey),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(profileAppearanceKey));
        await settle(tester);
        expect(app.location, appearancePath);
      });

      testWidgets('profil düzenleme · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
          profile: sampleProfile(age: ageForPalette(palette)),
          initialLocation: profileEditLocation(1),
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await tester.scrollUntilVisible(
          find.byKey(profileDeleteKey),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(profileEditSaveKey));
        await settle(tester);
        expect(app.location, isNot(profileEditLocation(1)));
      });

      testWidgets('ebeveyn kapısı · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
          profile: sampleProfile(age: ageForPalette(palette)),
          initialLocation: profilePath,
          overrides: gateOverrides(),
        );
        await tester.scrollUntilVisible(
          find.byKey(profileAddKey),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(profileAddKey));
        await settle(tester);
        expect(tester.takeException(), isNull);
        final answer = app.container
            .read(parentGateLogicProvider)
            .question!
            .answer;
        await tester.enterText(find.byKey(parentGateAnswerKey), '$answer');
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(tester);
        // Onayla, kutunun içinde kaydırılarak erişilir.
        await tester.scrollUntilVisible(
          find.byKey(parentGateConfirmKey),
          100,
          scrollable: find
              .descendant(
                of: find.byType(ParentGateDialog),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await tester.tap(find.byKey(parentGateConfirmKey));
        await settle(tester);
        expect(app.location, profileCreatePath);
      });

      testWidgets('görünüm · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
          profile: sampleProfile(age: ageForPalette(palette)),
          initialLocation: appearancePath,
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        final last = find.byKey(
          appearanceQualityKey(VisualQualityPreference.batterySaver),
        );
        await tester.scrollUntilVisible(
          last,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(last);
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(
          app.deviceSettings.preference,
          VisualQualityPreference.batterySaver,
        );
      });
      for (final screenReader in const [false, true]) {
        testWidgets('ses${screenReader ? ' · ekran okuyucu' : ''} · $tag', (
          tester,
        ) async {
          final app = await pumpApp(
            tester,
            palette: palette,
            size: size,
            textScale: 2,
            profile: sampleProfile(age: ageForPalette(palette)),
            initialLocation: soundPath,
            accessibleNavigation: screenReader,
          );
          expect(tester.takeException(), isNull);
          expectMinTargets(tester);
          // Bütün içerik kaydırılarak görülebilir; son satır titreşimdir.
          final last = find.descendant(
            of: find.byKey(soundHapticsKey),
            matching: find.byType(IySwitch),
          );
          await tester.scrollUntilVisible(
            last,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          expect(tester.takeException(), isNull);
          expectMinTargets(tester);
          await tester.tap(last);
          await settle(tester);
          expect(tester.takeException(), isNull);
          expect(app.container.read(soundPrefsProvider).haptics, isFalse);
          // Ses düzeyi kaydırıcıları da ×2.0'da sığar.
          for (final key in [soundSfxVolumeKey, soundBackgroundVolumeKey]) {
            await tester.scrollUntilVisible(
              find.byKey(key),
              -100,
              scrollable: find.byType(Scrollable).first,
            );
            expect(
              tester.getSize(find.byKey(key)).height,
              greaterThanOrEqualTo(48),
              reason: '$key',
            );
          }
        });
      }

      testWidgets('görünüm · yüksek kontrast anahtarı · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
          profile: sampleProfile(age: ageForPalette(palette)),
          initialLocation: appearancePath,
        );
        final contrast = find.descendant(
          of: find.byKey(appearanceHighContrastKey),
          matching: find.byType(IySwitch),
        );
        await tester.scrollUntilVisible(
          contrast,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await tester.tap(contrast);
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(
          app.container.read(appearancePrefsProvider).highContrast,
          isTrue,
        );
        expectMinTargets(tester);
      });

      testWidgets('yarışma ayarları · ekran okuyucu bilgisi · $tag', (
        tester,
      ) async {
        await pumpApp(
          tester,
          palette: palette,
          size: size,
          textScale: 2,
          profile: sampleProfile(age: ageForPalette(palette)),
          initialLocation: settingsPath,
          accessibleNavigation: true,
        );
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.byKey(settingsScreenReaderNoteKey),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await tester.scrollUntilVisible(
          find.byKey(settingsSaveKey),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
      });

      // Görünüm > Yazı boyutu %200 (cihaz ×1.0): etkin ölçek 2.0.
      const largest = AppearancePrefs(textScale: 2);
      Profile largestProfile() =>
          sampleProfile(age: ageForPalette(palette))
              .copyWith(appearance: largest);

      testWidgets('En büyük · ana ekran · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          profile: largestProfile(),
        );
        expect(
          MediaQuery.textScalerOf(tester.element(find.byType(HomeScreen)))
              .scale(1),
          2.0,
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await tester.scrollUntilVisible(
          find.byKey(homeStartKey),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(homeStartKey));
        await settle(tester);
        expect(app.location, roundPath);
      });

      testWidgets('En büyük · yarışma ayarları · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          profile: largestProfile(),
          initialLocation: settingsPath,
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        await tester.scrollUntilVisible(
          find.byKey(settingsRememberKey),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(settingsSaveKey));
        await settle(tester);
        expect(app.location, homePath);
      });

      testWidgets('En büyük · Rehber hazır · $tag', (tester) async {
        final app = await openAssistant(
          tester,
          palette: palette,
          age: ageForPalette(palette),
          size: size,
          appearance: largest,
        );
        expect(tester.takeException(), isNull);
        await say(tester, 'Bana namazdan 20 soru sor.');
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(tester);
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        final panel = find
            .descendant(
              of: find.byType(IyAssistantSheet),
              matching: find.byType(Scrollable),
            )
            .first;
        final start = find.byWidgetPredicate(
          (w) => w is Text && (w.data == 'Başla' || w.data == 'BAŞLA'),
        );
        await tester.scrollUntilVisible(start, 100, scrollable: panel);
        await tester.ensureVisible(start);
        await tester.pump();
        await tester.tap(start);
        await settle(tester);
        expect(app.location, roundPath);
      });

      testWidgets('En büyük · görünüm anahtarları · $tag', (tester) async {
        final app = await pumpApp(
          tester,
          palette: palette,
          size: size,
          profile: largestProfile(),
          initialLocation: appearancePath,
        );
        expect(tester.takeException(), isNull);
        expectMinTargets(tester);
        // ×2.0'da segmentler tek sıraya sığmaz: alt alta dizilir.
        for (final (key, first, last) in [
          (
            appearanceThemeSegmentsKey,
            appearanceThemeKey(ThemeChoice.auto),
            appearanceThemeKey(ThemeChoice.modern),
          ),
          (
            appearanceQualitySegmentsKey,
            appearanceQualityKey(VisualQualityPreference.auto),
            appearanceQualityKey(VisualQualityPreference.batterySaver),
          ),
          if (palette.isCam)
            (
              appearanceCamSegmentsKey,
              appearanceCamKey(CamAppearance.system),
              appearanceCamKey(CamAppearance.day),
            ),
        ]) {
          expect(
            find.descendant(of: find.byKey(key), matching: find.byType(Wrap)),
            findsOneWidget,
            reason: '$key',
          );
          expect(
            tester.getTopLeft(find.byKey(last)).dy,
            greaterThan(tester.getTopLeft(find.byKey(first)).dy),
            reason: '$key',
          );
        }
        final transparency = find.descendant(
          of: find.byKey(appearanceReduceTransparencyKey),
          matching: find.byType(IySwitch),
        );
        await tester.scrollUntilVisible(
          transparency,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(transparency);
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(
          app.container.read(appearancePrefsProvider).reduceTransparency,
          isTrue,
        );
      });

      for (final (state, command, questions, overrides) in assistantStates()) {
        testWidgets('Rehber · $state · $tag', (tester) async {
          final app = await openAssistant(
            tester,
            palette: palette,
            age: ageForPalette(palette),
            size: size,
            textScale: 2,
            questions: questions,
            overrides: overrides,
          );
          expect(tester.takeException(), isNull);
          if (command != null) await say(tester, command);
          FocusManager.instance.primaryFocus?.unfocus();
          await settle(tester);
          expect(tester.takeException(), isNull);
          expectMinTargets(tester);
          final panel = find
              .descendant(
                of: find.byType(IyAssistantSheet),
                matching: find.byType(Scrollable),
              )
              .first;
          // Kapsam notu kart kaydırılarak görülür; fetva reddinde kartın
          // kendi metni kapsamı anlattığı için not tekrarlanmaz.
          await tester.scrollUntilVisible(
            state == 'fetva reddi'
                ? find.textContaining(RegExp('fetva verme[mz]'))
                : find.byKey(assistantScopeNoteKey),
            100,
            scrollable: panel,
          );
          expect(tester.takeException(), isNull);
          final start = find.byWidgetPredicate(
            (w) =>
                w is Text &&
                (w.data == 'Başla' ||
                    w.data == 'BAŞLA' ||
                    (w.data?.endsWith('soruyla başla') ?? false) ||
                    (w.data?.endsWith('SORUYLA BAŞLA') ?? false)),
          );
          if (state == 'hazır' || state == 'az soru') {
            await tester.scrollUntilVisible(start, -100, scrollable: panel);
            await tester.ensureVisible(start);
            await tester.pump();
            await tester.tap(start);
            await settle(tester);
            expect(app.location, roundPath);
          } else if (state == 'tekrar kartı') {
            // Tur açılınca ekranın Ticker'ı döner; burada yalnız onay
            // düğmesine ulaşılabildiği sınanır.
            await tester.scrollUntilVisible(start, -100, scrollable: panel);
            expect(start, findsOneWidget);
          } else {
            expect(start, findsNothing);
          }
        });
      }
    }
  }
}
