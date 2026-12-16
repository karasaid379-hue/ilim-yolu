import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/round_expectations.dart';
import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Doğru cevapta "+91" yükselmesi (tuvaldeki `rise`): Cam ve Oyun 1,1 sn,
/// Modern 1 sn (`IyMotion.pointsRise`, `IyMotion.pointsRiseModern`).
///
/// - Cam: translateY +6 → −30 dp, opaklık 0 → 1 (%25) → 0.
/// - Oyun: +6 → −40 dp, ölçek .8 → 1.15 (%25) → 1.
/// - Modern: +4 → −24 dp, opaklık 0 → 1 (%25) → 0.
///
/// Etiket "Doğru! +91" hapıyla aynı bilgiyi verir; ekran okuyucuya ikinci kez
/// okunmaz. Hareketi azalt: yükselme yoktur, etiket anında görünür ve
/// çağıran kaldırana kadar durur. Pil dostu: tek seferlik hareket olduğundan
/// değişmez (yalnızca döngüler durur).
const _size = Size(390, 844);

Duration _total(IyPalette palette) => palette == IyPalette.modern
    ? const Duration(milliseconds: 1000)
    : const Duration(milliseconds: 1100);

Widget _scene(Color base, {int? points}) => ColoredBox(
  color: base,
  child: Center(
    child: points == null ? const SizedBox() : IyPointsRise(points: points),
  ),
);

Future<ByteData> _baseline(WidgetTester tester, IyPalette palette) async {
  await pumpIy(
    tester,
    _scene(IyColors.forPalette(palette).bgMid),
    palette: palette,
    size: _size,
  );
  await tester.pump();
  return captureScreen(tester);
}

Future<void> _rise(
  WidgetTester tester,
  IyPalette palette, {
  int points = 91,
  bool reduceMotion = false,
  bool disableAnimations = false,
  VisualQuality quality = VisualQuality.balanced,
  double textScale = 1,
}) async {
  await pumpIy(
    tester,
    _scene(IyColors.forPalette(palette).bgMid, points: points),
    palette: palette,
    size: _size,
    reduceMotion: reduceMotion,
    disableAnimations: disableAnimations,
    quality: quality,
    textScale: textScale,
  );
  await tester.pump(); // ilk kare: geçen süre 0
}

void main() {
  test('süre tokenları: Cam ve Oyun 1100 ms, Modern 1000 ms', () {
    const m = IyMotion();
    expect(m.pointsRise, const Duration(milliseconds: 1100));
    expect(m.pointsRiseModern, const Duration(milliseconds: 1000));
  });

  for (final palette in allPalettes) {
    final total = _total(palette);
    final quarter = Duration(milliseconds: total.inMilliseconds ~/ 4);

    group('IyPointsRise · ${palette.name}', () {
      testWidgets('etiket "+puan" biçimindedir (ARB)', (tester) async {
        await _rise(tester, palette);
        expect(find.text('+91'), findsOneWidget);
        await _rise(tester, palette, points: 5);
        expect(find.text('+5'), findsOneWidget);
        await _rise(tester, palette, points: 100);
        expect(find.text('+100'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('ekran okuyucuya girmez: bilgi geri bildirim hapında', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _rise(tester, palette);
        await tester.pump(quarter);
        expect(find.bySemanticsLabel(RegExp('91')), findsNothing);
        expect(semanticsLabels(tester).where((l) => l.contains('91')), isEmpty);
        handle.dispose();
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('görünürlük: 0 ms\'de yok, %25\'te görünür, sonda yok', (
        tester,
      ) async {
        final base = await _baseline(tester, palette);
        await _rise(tester, palette);
        expect(
          pixelDiff(base, await captureScreen(tester), 390).count,
          0,
          reason: '0 ms',
        );
        await tester.pump(quarter);
        final peak = pixelDiff(base, await captureScreen(tester), 390);
        expect(peak.count, greaterThan(30), reason: '%25: görünür');
        await tester.pump(total - quarter + const Duration(milliseconds: 20));
        expect(
          pixelDiff(base, await captureScreen(tester), 390).count,
          0,
          reason: 'sonda',
        );
      });

      testWidgets('yukarı yükselir: %25\'ten %70\'e etiket en az 8 dp çıkar', (
        tester,
      ) async {
        final base = await _baseline(tester, palette);
        await _rise(tester, palette);
        await tester.pump(quarter);
        final early = pixelDiff(base, await captureScreen(tester), 390).bounds!;
        await tester.pump(
          Duration(milliseconds: (total.inMilliseconds * 0.45).round()),
        );
        final later = pixelDiff(base, await captureScreen(tester), 390).bounds!;
        expect(
          early.center.dy - later.center.dy,
          greaterThanOrEqualTo(8),
          reason:
              'etiket yukarı çıkmalı (y: ${early.center.dy} → ${later.center.dy})',
        );
        // Yatayda yerinde kalır.
        expect((early.center.dx - later.center.dx).abs(), lessThan(4));
      });

      testWidgets('süre tokendan: ${total.inMilliseconds} ms\'de biter', (
        tester,
      ) async {
        await _rise(tester, palette);
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pump(total - const Duration(milliseconds: 60));
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('hareketi azalt: etiket anında görünür, hareket ve '
          'animasyon yok, sürekli durur', (tester) async {
        final base = await _baseline(tester, palette);
        await _rise(tester, palette, reduceMotion: true);
        expect(tester.hasRunningAnimations, isFalse);
        final first = pixelDiff(base, await captureScreen(tester), 390);
        expect(first.count, greaterThan(30), reason: 'anında görünür');
        await tester.pump(const Duration(seconds: 3));
        final later = pixelDiff(base, await captureScreen(tester), 390);
        expect(later.bounds, first.bounds, reason: 'yerinde durur');
        expect(later.count, first.count);
        expect(tester.hasRunningAnimations, isFalse);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('platform "animasyonları kapat": hareketi azaltla aynı', (
        tester,
      ) async {
        final base = await _baseline(tester, palette);
        await _rise(tester, palette, disableAnimations: true);
        expect(tester.hasRunningAnimations, isFalse);
        expect(
          pixelDiff(base, await captureScreen(tester), 390).count,
          greaterThan(30),
        );
      });

      testWidgets('Pil dostu: tek seferlik hareket sürer, ardından durur', (
        tester,
      ) async {
        await _rise(tester, palette, quality: VisualQuality.batterySaver);
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pump(total + const Duration(milliseconds: 60));
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('metin ölçeği 1.6 taşmaz', (tester) async {
        await _rise(tester, palette, textScale: 1.6);
        await tester.pump(quarter);
        expect(tester.takeException(), isNull);
        expect(find.text('+91'), findsOneWidget);
      });

      testWidgets('kaldırılınca bekleyen zamanlayıcı kalmaz', (tester) async {
        await _rise(tester, palette);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      });
    });
  }

  Widget goldenScene(BuildContext context) => const Stack(
    fit: StackFit.expand,
    children: [
      IyScene(
        children: [
          SizedBox(height: 120),
          ScoreCard(
            child: IyScoreBar(rawScore: 450, streakBonus: 0, capacity: 1000),
          ),
        ],
      ),
      Positioned(left: 120, top: 170, child: IyPointsRise(points: 91)),
    ],
  );

  // Yükselmenin %25'i (en görünür an).
  goldenMatrix(
    'iy_points_rise/peak',
    goldenScene,
    reduceMotion: false,
    beforeCapture: (tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 275));
    },
    size: const Size(390, 400),
  );

  // Hareketi azalt: etiket anında ve yerinde.
  goldenMatrix(
    'iy_points_rise/reduced',
    goldenScene,
    size: const Size(390, 400),
  );
}
