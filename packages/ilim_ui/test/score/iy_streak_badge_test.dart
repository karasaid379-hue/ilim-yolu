import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';
import 'score_test_helpers.dart';

class _Host extends StatefulWidget {
  const _Host(this.streak);

  final int streak;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late int streak = widget.streak;

  void set(int value) => setState(() => streak = value);

  @override
  Widget build(BuildContext context) =>
      Center(child: IyStreakBadge(streak: streak));
}

_HostState _host(WidgetTester tester) =>
    tester.state<_HostState>(find.byType(_Host));

void main() {
  test('seviye: 2 altı görünmez, x6 tavan', () {
    expect(IyStreakBadge.levelFor(0), 0);
    expect(IyStreakBadge.levelFor(1), 0);
    expect(IyStreakBadge.levelFor(2), 2);
    expect(IyStreakBadge.levelFor(6), 6);
    expect(IyStreakBadge.levelFor(10), 6);
  });

  test('süreler tokenlardan: büyüme 450 ms, sönme 250 ms', () {
    const m = IyMotion();
    expect(m.streakPop, const Duration(milliseconds: 450));
    expect(m.streakFade, const Duration(milliseconds: 250));
    expect(IyScoreTokens.streakBadges, ['x2', 'x3', 'x4', 'x5', 'x6']);
  });

  for (final palette in allPalettes) {
    group('IyStreakBadge · ${palette.name}', () {
      testWidgets('x2…x6 metni; 0 ve 1 boş; yüzde yok', (tester) async {
        for (final (streak, text) in [
          (2, 'x2'),
          (3, 'x3'),
          (4, 'x4'),
          (5, 'x5'),
          (6, 'x6'),
          (9, 'x6'),
        ]) {
          await pumpIy(
            tester,
            Center(child: IyStreakBadge(streak: streak)),
            palette: palette,
            reduceMotion: true,
          );
          expect(find.text(text), findsOneWidget);
          expectNoPercentOrMax(tester);
        }
        for (final streak in [0, 1]) {
          await pumpIy(
            tester,
            Center(child: IyStreakBadge(streak: streak)),
            palette: palette,
            reduceMotion: true,
          );
          expect(find.byType(Text), findsNothing);
          expect(tester.getSize(find.byType(IyStreakBadge)), Size.zero);
        }
      });

      testWidgets('ekran okuyucu "Seri 4" okur, canlı bölge', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          const Center(child: IyStreakBadge(streak: 4)),
          palette: palette,
          reduceMotion: true,
        );
        final data = semanticsOf(tester, find.bySemanticsLabel('Seri 4'));
        expect(data.label, 'Seri 4');
        expect(data.flagsCollection.isLiveRegion, isTrue);
        expect(find.bySemanticsLabel('x4'), findsNothing);
        handle.dispose();
      });

      testWidgets('artışta büyüme 450 ms; sonra x2–x5 döngüsü yalnız alev', (
        tester,
      ) async {
        await pumpIy(tester, const _Host(3), palette: palette);
        _host(tester).set(4);
        await tester.pump();
        expect(tester.hasRunningAnimations, isTrue);
        expect(tester.binding.transientCallbackCount, 1);
        await tester.pump(const Duration(milliseconds: 1600));
        final look = IyScoreLook.forPalette(palette).badge;
        // Oyun'da alev titrer (döngü); diğerlerinde efekt bitince saat durur.
        expect(tester.hasRunningAnimations, look.flame != null);
        expect(find.text('x4'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('seri bozulunca 250 ms içinde söner', (tester) async {
        await pumpIy(tester, const _Host(4), palette: palette);
        _host(tester).set(0);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('x4'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('x4'), findsNothing);
        expect(find.byType(Text), findsNothing);
        await tester.pump(const Duration(seconds: 1));
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('x6: hâle ve dönen ışınlar tek denetleyiciyle', (
        tester,
      ) async {
        await pumpIy(
          tester,
          const Center(child: IyStreakBadge(streak: 6)),
          palette: palette,
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.hasRunningAnimations, isTrue);
        expect(tester.binding.transientCallbackCount, 1);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('hareketi azalt: değişim anlık, x6 dahil döngü yok', (
        tester,
      ) async {
        await pumpIy(
          tester,
          const _Host(5),
          palette: palette,
          reduceMotion: true,
        );
        expect(tester.hasRunningAnimations, isFalse);
        _host(tester).set(6);
        await tester.pump();
        expect(find.text('x6'), findsOneWidget);
        expect(tester.hasRunningAnimations, isFalse);
        _host(tester).set(0);
        await tester.pump();
        expect(find.byType(Text), findsNothing);
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('pil dostu: x6 döngüsü durur', (tester) async {
        await pumpIy(
          tester,
          const Center(child: IyStreakBadge(streak: 6)),
          palette: palette,
          quality: VisualQuality.batterySaver,
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('1.6 metin ölçeğinde taşma yok', (tester) async {
        await pumpIy(
          tester,
          const Center(child: IyStreakBadge(streak: 6)),
          palette: palette,
          textScale: 1.6,
          reduceMotion: true,
        );
        expect(tester.takeException(), isNull);
      });

      for (final scale in [1.0, 2.0]) {
        for (final streak in [2, 6]) {
          testWidgets(
            'x$streak, metin ölçeği $scale: çizim hap kutusunun üstünde ve '
            'altında inkOverflow payını aşmaz',
            (tester) async {
              const bg = Color(0xFF000000);
              await pumpIy(
                tester,
                ColoredBox(
                  color: bg,
                  child: Center(child: IyStreakBadge(streak: streak)),
                ),
                palette: palette,
                textScale: scale,
                reduceMotion: true,
              );
              final box = tester.getRect(find.byType(IyStreakBadge));
              final ink = IyStreakBadge.inkOverflow(
                tester.element(find.byType(IyStreakBadge)),
              );
              final data = await captureScreen(tester);
              final width = tester.view.physicalSize.width.round();
              final height = tester.view.physicalSize.height.round();
              // Görünür mürekkep: siyah zeminden ayırt edilebilen piksel.
              var top = double.infinity;
              var bottom = -double.infinity;
              for (var y = 0; y < height; y++) {
                for (var x = 0; x < width; x++) {
                  final i = (y * width + x) * 4;
                  final m = [
                    data.getUint8(i),
                    data.getUint8(i + 1),
                    data.getUint8(i + 2),
                  ].reduce((a, b) => a > b ? a : b);
                  if (m <= 8) continue;
                  if (y < top) top = y.toDouble();
                  if (y + 1 > bottom) bottom = y + 1.0;
                }
              }
              expect(top, greaterThanOrEqualTo(box.top - ink.top - 1));
              expect(bottom, lessThanOrEqualTo(box.bottom + ink.bottom + 1));
              // Pay en büyük seviyenin (x6) çizimine göredir ve gereğinden çok
              // büyük değildir (gerçek taşmanın 2 katından az).
              if (streak == IyStreakBadge.maxLevel) {
                expect(
                  ink.bottom,
                  lessThan(2 * (bottom - box.bottom) + 4),
                  reason: 'alt pay ${ink.bottom}, taşma ${bottom - box.bottom}',
                );
              }
            },
          );
        }
      }
    });
  }

  goldenMatrix(
    'iy_streak_badge/levels',
    (context) => IyScene(
      gap: 34,
      children: [
        for (final streak in [2, 3, 4, 5, 6])
          Center(child: IyStreakBadge(streak: streak)),
      ],
    ),
    size: const Size(390, 420),
  );
}
