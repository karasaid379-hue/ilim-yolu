import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assistant.dart';
import '../support/fakes.dart';
import '../support/harness.dart';

/// Küçük ekranlar (320 × 568, 360 × 640) ve metin ölçeği 2.0: taşma yok,
/// birincil eylem kaydırarak erişilir ve dokunulabilir, hedefler ≥ 44 dp.
void main() {
  const sizes = [Size(320, 568), Size(360, 640)];

  void expectMinTargets(WidgetTester tester) {
    // Düğmeler, segment seçenekleri ve anahtarın dokunma alanı IyPressable'dır.
    for (final element in find.byType(IyPressable).hitTestable().evaluate()) {
      final size = (element.renderObject! as RenderBox).size;
      expect(size.width, greaterThanOrEqualTo(44), reason: '$element');
      expect(size.height, greaterThanOrEqualTo(44), reason: '$element');
    }
    // Metin alanının girişi, anahtar ve segment grubu da en az 44 dp.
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
        expect(size.width, greaterThanOrEqualTo(44), reason: '$element');
        expect(size.height, greaterThanOrEqualTo(44), reason: '$element');
      }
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
