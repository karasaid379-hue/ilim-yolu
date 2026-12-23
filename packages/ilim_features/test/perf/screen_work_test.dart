import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../support/all_screens.dart';
import '../support/fakes.dart';
import '../support/frame_probe.dart';
import '../support/harness.dart';
import '../support/round_support.dart';
import '../support/stats_cases.dart';

/// Gerileme kapısı: kaydırma, kalite kademelerinin ekran dışı katmanları ve
/// uzun listeler. Sayılar makineden bağımsızdır; süreye bakılmaz.
void main() {
  /// Ağaçtaki en uzun dikey kaydırıcı; [min] dp'den kısaysa `null`.
  ScrollableState? longest(WidgetTester tester, {double min = 100}) {
    ScrollableState? best;
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      final p = state.position;
      if (p.axis != Axis.vertical ||
          !p.hasContentDimensions ||
          p.maxScrollExtent < (best?.position.maxScrollExtent ?? min)) {
        continue;
      }
      best = state;
    }
    return best;
  }

  group('kaydırırken sayfa yeniden boyanmaz', () {
    // Katman ve tur içi kaydırma kısa ve seyrektir; sınırsızdır (rapor).
    const skipped = {'tur_soru', 'rehber', 'avatar_olusturucu'};
    for (final palette in [
      IyPalette.oyun,
      IyPalette.camNight,
      IyPalette.modern,
    ]) {
      testWidgets(palette.name, (tester) async {
        var measured = 0;
        for (final screen in allScreens) {
          if (skipped.contains(screen.name)) continue;
          await screen.pump(tester, (
            palette: palette,
            size: const Size(390, 600),
            textScale: 1,
            name: 'Kukla',
          ));
          await tester.pump(const Duration(seconds: 1));
          final scroll = longest(tester);
          if (scroll != null) {
            final box = scroll.context.findRenderObject()! as RenderBox;
            final gesture = await tester.startGesture(
              box.localToGlobal(box.size.center(Offset.zero)),
            );
            await gesture.moveBy(const Offset(0, -30));
            await tester.pump();
            final work = await measureFrames(5, () async {
              await gesture.moveBy(const Offset(0, -10));
              await tester.pump(const Duration(milliseconds: 16));
            });
            await gesture.up();
            measured++;
            expect(
              work.paintsPerFrame,
              // Tembel listede yeni görünen kart bir kez boyanır.
              lessThanOrEqualTo(screen.name == 'inceleme' ? 30 : 15),
              reason: '${screen.name}\n$work',
            );
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        }
        expect(measured, greaterThan(8));
      });
    }
  });

  group('kalite kademesinin ekran dışı katmanları', () {
    for (final quality in VisualQuality.values) {
      final real = quality == VisualQuality.high;

      testWidgets('ana, ayarlar, profil · ${quality.name}', (tester) async {
        for (final path in [homePath, settingsPath, profilePath]) {
          await pumpApp(
            tester,
            profile: sampleProfile(age: ageForPalette(IyPalette.camNight)),
            reduceMotion: false,
            settleFirst: false,
            initialLocation: path,
            deviceSettings: FakeDeviceSettings()
              ..preference = VisualQualityPreference.of(quality),
          );
          await tester.pump(const Duration(seconds: 1));
          final layers = offscreenLayers(tester);
          expect(
            layers.blurs,
            real ? inInclusiveRange(1, 12) : 0,
            reason: path,
          );
          expect(layers.opacities, lessThanOrEqualTo(3), reason: path);
          expect(layers.masks, 0, reason: path);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        }
      });

      testWidgets('tur · ${quality.name}', (tester) async {
        final rig = await ScreenRig.open(
          tester,
          palette: IyPalette.camNight,
          reduceMotion: false,
          overrides: [visualQualityProvider.overrideWithValue(quality)],
        );
        await rig.toAsking();
        await rig.elapse(1000);
        void check(String reason) {
          final layers = offscreenLayers(tester);
          expect(
            layers.blurs,
            real ? inInclusiveRange(1, 12) : 0,
            reason: reason,
          );
          expect(layers.opacities, lessThanOrEqualTo(3), reason: reason);
          expect(layers.masks, 0, reason: reason);
        }

        check('cevap');
        await rig.correctAt(2000);
        for (var i = 1; i <= 8; i++) {
          await rig.elapse(100, step: 16);
          check('geri bildirim ${i * 100} ms');
        }
      });
    }
  });

  group('uzun listeler', () {
    final questions = [for (var i = 0; i < 50; i++) kuklaQuestion(i)];

    testWidgets('inceleme: 50 yanlışın yalnız görünenleri kurulur', (
      tester,
    ) async {
      for (final palette in [
        IyPalette.oyun,
        IyPalette.camNight,
        IyPalette.modern,
      ]) {
        await pumpApp(
          tester,
          palette: palette,
          profile: sampleProfile(age: ageForPalette(palette)),
          rounds: FakeRounds()
            ..seed([
              kuklaRound(
                'uzun',
                answers: [
                  for (var i = 0; i < 50; i++)
                    statsAnswer(i, points: 0, correct: false),
                ],
              ),
            ]),
          questions: FakeQuestions.fromList(questions),
          initialLocation: reviewLocation('uzun'),
        );
        final cards = find.byType(IyReviewCard, skipOffstage: false);
        expect(
          cards.evaluate().length,
          inInclusiveRange(1, 10),
          reason: palette.name,
        );

        // Son soruya kaydırarak ulaşılır.
        final position = longest(tester)!.position;
        for (var i = 0; i < 100; i++) {
          if (position.pixels >= position.maxScrollExtent) break;
          position.jumpTo(position.maxScrollExtent);
          await tester.pump();
        }
        expect(find.text(questions.last.text), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('geçmiş: "Daha fazla" yalnız yeni satırları kurar', (
      tester,
    ) async {
      await pumpApp(
        tester,
        profile: sampleProfile(age: ageForPalette(IyPalette.camNight)),
        rounds: FakeRounds()
          ..seed([
            for (var i = 0; i < 150; i++)
              kuklaRound(
                'r$i',
                finishedAt: testNow.subtract(Duration(hours: i * 7)),
                answers: [for (var a = 0; a < 10; a++) kuklaAnswer(a)],
              ),
          ]),
        initialLocation: historyPath,
      );
      for (final shown in [60, 90, 120]) {
        final more = find.byKey(historyMoreKey);
        await tester.ensureVisible(more);
        await settle(tester);
        final work = await measureFrames(1, () async {
          await tester.tap(more);
          await settle(tester);
        });
        expect(find.byType(IyHistoryRow), findsNWidgets(shown));
        // 30 yeni satır ve paylaşılan günün en çok dört eski satırı.
        expect(
          work.builds['IyHistoryRow'],
          inInclusiveRange(30, 34),
          reason: '$shown satır',
        );
      }
    });
  });
}
