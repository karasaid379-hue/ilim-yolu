import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Cam (gece ve gündüz) yüzey çizen bileşenler. Her biri kenarını ve üst iç
/// ışığını [IyGlassFinish] ile çizmelidir.
Map<String, Widget> _glassComponents() => {
  for (final kind in IySurfaceKind.values)
    'IySurface.${kind.name}': IySurface(
      kind: kind,
      padding: const EdgeInsets.all(12),
      child: const Text('Yüzey'),
    ),
  'IyButton.primary': IyButton(label: 'Başlat', onPressed: () {}),
  'IyButton.secondary': IyButton(
    label: 'Yeniden oynat',
    variant: IyButtonVariant.secondary,
    onPressed: () {},
  ),
  'IyChip.selected': IyChip(label: 'Fıkıh', selected: true, onChanged: (_) {}),
  'IyChip': IyChip(label: 'Siyer', selected: false, onChanged: (_) {}),
  'IySegmented': IySegmented<int>(
    segments: const [
      IySegment(value: 0, label: 'Kolay'),
      IySegment(value: 1, label: 'Zor'),
    ],
    selected: 0,
    onChanged: (_) {},
  ),
  'IyStepper': IyStepper(value: 10, onChanged: (_) {}),
  'IyTextField': const IyTextField(label: 'Adın'),
  for (final state in IyAnswerState.values)
    'IyAnswerTile.${state.name}': IyAnswerTile(
      letter: 'A',
      label: '5',
      state: state,
      onPressed: () {},
    ),
  'IyAnswerTile.reading': IyAnswerTile(
    letter: 'B',
    label: '5',
    reading: true,
    onPressed: () {},
  ),
  for (final kind in IyFeedbackKind.values)
    'IyFeedbackPill.${kind.name}': Center(
      child: IyFeedbackPill(kind: kind, points: 97),
    ),
  'IyTimerBar': IyTimerBar(fraction: 0.6, secondsLeft: 6, announce: (_) {}),
  'IyCountdown': const Center(child: IyCountdown(running: false)),
  'IyStreakBadge': const Center(child: IyStreakBadge(streak: 4)),
  'IyBottomNav': IyBottomNav(
    current: IyNavDestination.home,
    onSelected: (_) {},
  ),
};

void main() {
  group('Cam kenar reçetesi tek yardımcıdan', () {
    for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
      final comp = IyComponents.forPalette(palette);
      _glassComponents().forEach((name, widget) {
        testWidgets('${palette.name} · $name', (tester) async {
          await pumpIy(
            tester,
            Center(child: widget),
            palette: palette,
            reduceMotion: true,
          );
          expect(tester.takeException(), isNull);
          final root = find.byWidget(widget);

          // Kenar ve ışık [IyGlassFinish] ile çizilir.
          final finishes = tester
              .widgetList<IyGlassFinish>(
                find.descendant(of: root, matching: find.byType(IyGlassFinish)),
              )
              .toList();
          expect(
            finishes,
            isNotEmpty,
            reason: '$name kenarı yardımcıdan değil',
          );

          // Kalınlık dört kenarda eşittir ve reçeteden gelir (tek istisna:
          // "doğruyu göster" şıkkının tuvaldeki 2 dp çerçevesi, o da eşit).
          for (final f in finishes) {
            final allowed = {
              IyDetail.glassRimWidth,
              if (name == 'IyAnswerTile.reveal') comp.answerReveal.borderWidth,
            };
            expect(allowed, contains(f.rim.width), reason: name);
          }

          // Cam yüzeyin içinde başka yoldan çizilen çerçeve ya da üst çizgi
          // yok: kutu çerçeveleri dört kenarda eşittir ve eski "üstte 1 dp
          // iç gölge" ışığı kullanılmaz.
          final decorations = tester
              .widgetList<DecoratedBox>(
                find.descendant(of: root, matching: find.byType(DecoratedBox)),
              )
              .map((d) => d.decoration)
              .whereType<BoxDecoration>();
          for (final d in decorations) {
            final border = d.border;
            if (border == null) continue;
            expect(
              border.isUniform,
              isTrue,
              reason: '$name: tek kenarlı çizgi',
            );
          }
          final insets = tester.widgetList<IyInsetShadow>(
            find.descendant(of: root, matching: find.byType(IyInsetShadow)),
          );
          for (final inset in insets) {
            for (final s in inset.shadows) {
              expect(
                s.offset == const Offset(0, 1) && s.blurRadius == 0,
                isFalse,
                reason: '$name: üst ışık IyGlassRim yerine iç gölgeyle',
              );
            }
          }
        });
      });
    }
  });

  group('IyGlassRimPainter', () {
    const border = Color(0xFFFF0000);
    const sheen = Color(0xFF00FF00);
    const fill = Color(0xFF000000);
    const size = Size(160, 60);
    const radius = 16.0;

    Future<Color Function(double, double)> paint(WidgetTester tester) async {
      await pumpIy(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox.fromSize(
            size: size,
            child: const IyGlassFinish(
              rim: IyGlassRim(border: border, sheen: sheen),
              radius: BorderRadius.all(Radius.circular(radius)),
              child: ColoredBox(color: fill),
            ),
          ),
        ),
        palette: IyPalette.camNight,
        size: const Size(200, 100),
      );
      final data = await captureScreen(tester);
      return (double x, double y) => pixel(tester, data, Offset(x, y));
    }

    testWidgets('çerçeve dört kenarda aynı renk ve kalınlıkta', (tester) async {
      final at = await paint(tester);
      final mid = Offset(size.width / 2, size.height / 2);
      // Kenar ortaları: üst, alt, sol, sağ (1 dp çerçevenin içi).
      for (final p in [
        Offset(mid.dx, 0.5),
        Offset(mid.dx, size.height - 0.5),
        Offset(0.5, mid.dy),
        Offset(size.width - 0.5, mid.dy),
      ]) {
        expect(at(p.dx, p.dy), border, reason: '$p');
      }
      // Çerçevenin hemen içi yanlarda ve altta dolgudur (kalınlık 1 dp).
      expect(at(1.5, mid.dy), fill);
      expect(at(size.width - 1.5, mid.dy), fill);
      expect(at(mid.dx, size.height - 1.5), fill);
    });

    testWidgets('ışık çerçevenin içinde, köşeyi izler, yanlarda söner', (
      tester,
    ) async {
      final at = await paint(tester);
      // Üst ortada ışık çerçevenin altındadır, çerçevenin rengini değiştirmez.
      expect(at(size.width / 2, 0.5), border);
      expect(at(size.width / 2, 1.5).g, greaterThan(0.1));
      // Köşe yayının ortasında da ışık vardır (çizgi köşede kesilmez).
      const k = radius * 0.29; // 45° noktası, çerçevenin hemen içi
      expect(at(k + 1.5, k + 1.5).g, greaterThan(0));
      // Yan kenarların ortasında ışık yoktur (aşağı doğru söner).
      expect(at(1.5, size.height / 2).g, 0);
      expect(at(size.width - 1.5, size.height / 2).g, 0);
    });
  });
}
