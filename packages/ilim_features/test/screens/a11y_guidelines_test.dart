/// Erişilebilirlik matrisi (A6 Parça 6b): ekran × palet (Oyun, Cam gece, Cam
/// gündüz, Modern) × {normal, yüksek kontrast} için dört yönerge:
/// `textContrastGuideline`, `androidTapTargetGuideline` (48 dp),
/// `iOSTapTargetGuideline` ve `labeledTapTargetGuideline`.
///
/// Her hücre tek yerde sınanır; aynı kombinasyon başka dosyada tekrarlanmaz:
///
/// | Ekran | Normal | Yüksek kontrast |
/// |---|---|---|
/// | Ana ekran, Profil, Görünüm, Ses, Yarışma ayarları, Profil düzenleme/oluşturma (ekran okuyucu varyantları dahil) | `tap_target_guidelines_test.dart` | aynı dosya |
/// | Soru: okuma evresi (okuma düğmesiyle) | `round_sound_screen_test.dart` | aynı dosya |
/// | Soru: ekran okuyucu, geri bildirim ve "Sonraki soru" | `round_sound_screen_test.dart` | aynı dosya |
/// | Soru: cevap evresi | `round_screen_test.dart` | burada |
/// | Soru: okuma evresi, ekran okuyucu | burada | burada |
/// | Soru: cevap evresi, ekran okuyucu | burada | burada |
/// | Soru: geri bildirim (doğru, yanlış) | burada | burada |
/// | Sonuç, yanlış inceleme, geçmiş, sıralama (puan, hız), rozetler | `stats_golden_test.dart` | burada |
///
/// Yönerge örneklemede yanıldığında (ince metin, gradyan zemin) önce yönerge,
/// geçmezse gerçek metin rengi/zemin ölçümü yapılır, eşik aynıdır
/// (`support/text_contrast.dart`). Golden gerektirmez.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../support/round_support.dart';
import '../support/stats_cases.dart';
import '../support/text_contrast.dart';

void main() {
  String tag(IyPalette palette, bool highContrast) =>
      '${palette.name}${highContrast ? ' · yüksek kontrast' : ''}';

  group('A5 ekranları · yüksek kontrast', () {
    for (final item in statsCases) {
      for (final palette in IyPalette.values) {
        testWidgets('${item.name} · ${tag(palette, true)}', (tester) async {
          final semantics = tester.ensureSemantics();
          await pumpStatsCase(tester, item, palette, highContrast: true);
          expect(tester.takeException(), isNull);
          await expectStatsGuidelines(tester, item, palette);
          semantics.dispose();
        });
      }
    }
  });

  group('soru ekranı evreleri', () {
    Future<ScreenRig> open(
      WidgetTester tester,
      IyPalette palette, {
      required bool highContrast,
      bool screenReader = false,
      QuestionReadAloud? reader,
    }) => ScreenRig.open(
      tester,
      palette: palette,
      highContrast: highContrast,
      screenReader: screenReader,
      readAloud: reader,
    );

    Future<void> toReading(ScreenRig rig) async {
      var guard = 0;
      while (rig.state.phase == RoundPhase.countdown && guard++ < 100) {
        await rig.elapse(100);
      }
      await rig.elapse(100);
    }

    for (final palette in IyPalette.values) {
      for (final highContrast in const [false, true]) {
        final name = tag(palette, highContrast);

        testWidgets('$name: okuma evresi, ekran okuyucu açık (her yaşta '
            'süresiz, "Hazırım" ve okuma düğmesi)', (tester) async {
          final handle = tester.ensureSemantics();
          final rig = await open(
            tester,
            palette,
            highContrast: highContrast,
            screenReader: true,
            reader: FakeQuestionReadAloud(),
          );
          await toReading(rig);
          expect(rig.state.phase, RoundPhase.reading);
          await expectAccessibilityGuidelines(tester);
          handle.dispose();
        });

        testWidgets('$name: cevap evresi, ekran okuyucu açık', (tester) async {
          final handle = tester.ensureSemantics();
          final rig = await open(
            tester,
            palette,
            highContrast: highContrast,
            screenReader: true,
          );
          await rig.toAsking();
          await expectAccessibilityGuidelines(tester);
          handle.dispose();
        });

        if (highContrast) {
          // Normal modda round_screen_test.dart kapsar.
          testWidgets('$name: cevap evresi', (tester) async {
            final handle = tester.ensureSemantics();
            final rig = await open(tester, palette, highContrast: true);
            await rig.toAsking();
            await expectAccessibilityGuidelines(tester);
            handle.dispose();
          });
        }

        for (final correct in const [true, false]) {
          testWidgets(
            '$name: geri bildirim (${correct ? 'doğru' : 'yanlış'})',
            (tester) async {
              final handle = tester.ensureSemantics();
              final rig = await open(
                tester,
                palette,
                highContrast: highContrast,
              );
              await rig.toAsking();
              if (correct) {
                await rig.correctAt(500);
              } else {
                await rig.wrongAt(500);
              }
              await rig.elapse(300);
              expect(rig.state.phase, RoundPhase.feedback);
              await expectAccessibilityGuidelines(tester);
              handle.dispose();
            },
          );
        }
      }
    }
  });
}
