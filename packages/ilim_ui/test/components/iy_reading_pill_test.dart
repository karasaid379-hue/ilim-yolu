import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/round_expectations.dart';
import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Okuma evresi hapı (A4 karar 1 ve 8): "Önce soruyu oku", boşalan çubuk ve
/// "Hazırım" düğmesi.
///
/// Tuvalde yalnızca Oyun'da vardır (`drain`: çubuk genişliği %100 → %0);
/// Cam ve Modern görünümü Oyun'dan türetilir (ADR 0017). Hap kendi saatini
/// tutmaz: çubuk motorun kalan süre oranını ([IyReadingPill.remaining])
/// gösterir; ara verme, donma ve sesli okuma uzatması böylece motorla aynı
/// kalır. Süre dolunca `onReady` çağrılmaz (cevap evresine geçişi motor
/// yapar). Hareketi azalt: tuvaldeki gibi çubuk ilerlemez (dolu durur).
const _size = Size(390, 300);

final ValueNotifier<double> _full = ValueNotifier(1);

Widget _pill({ValueListenable<double>? remaining, VoidCallback? onReady}) =>
    Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: IyReadingPill(
          remaining: remaining ?? _full,
          onReady: onReady ?? () {},
        ),
      ),
    );

/// Testin kalan süre oranı (motorun yerine).
ValueNotifier<double> _remaining([double value = 1]) {
  final notifier = ValueNotifier<double>(value);
  addTearDown(notifier.dispose);
  return notifier;
}

/// Çubuğun doluluk oranı (0–1).
double _fraction(WidgetTester tester) {
  final track = tester.getSize(find.byKey(IyReadingPill.trackKey)).width;
  final fill = tester.getSize(find.byKey(IyReadingPill.fillKey)).width;
  expect(track, greaterThan(0));
  return fill / track;
}

void main() {
  test('okuma süresi tokenları: en az 3 sn, en çok 20 sn', () {
    const m = IyMotion();
    expect(m.readingMin, const Duration(seconds: 3));
    expect(m.readingMax, const Duration(seconds: 20));
  });

  for (final palette in allPalettes) {
    group('IyReadingPill · ${palette.name}', () {
      testWidgets('"Önce soruyu oku" ve "Hazırım" görünür (ARB)', (
        tester,
      ) async {
        await pumpIy(tester, _pill(), palette: palette, size: _size);
        expect(findTextCI('Önce soruyu oku'), findsOneWidget);
        expect(findTextCI('Hazırım'), findsOneWidget);
        expect(pressableLabelled('Hazırım'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets(
        '"Hazırım" düğmesi en az 48 × 48 dp (metin ölçeği 1.0 ve 1.6)',
        (tester) async {
          for (final scale in [1.0, 1.6]) {
            await pumpIy(
              tester,
              _pill(),
              palette: palette,
              size: _size,
              textScale: scale,
            );
            final size = tester.getSize(pressableLabelled('Hazırım'));
            expect(size.width, greaterThanOrEqualTo(48), reason: '×$scale');
            expect(size.height, greaterThanOrEqualTo(48), reason: '×$scale');
            expect(tester.takeException(), isNull, reason: '×$scale');
          }
          await tester.pumpWidget(const SizedBox());
        },
      );

      testWidgets('sesli okuma düğmesi (aside) "Hazırım"ın yanında, aynı '
          'satırda; 48 × 48 dp; ×1.6\'da sarılır ve taşmaz', (tester) async {
        for (final scale in [1.0, 1.6]) {
          await pumpIy(
            tester,
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: IyReadingPill(
                  remaining: _full,
                  onReady: () {},
                  aside: IyReadAloudButton(
                    key: const ValueKey('oku'),
                    label: 'Soruyu sesli oku',
                    onPressed: () {},
                  ),
                ),
              ),
            ),
            palette: palette,
            size: _size,
            textScale: scale,
          );
          final aside = tester.getRect(find.byKey(const ValueKey('oku')));
          final ready = tester.getRect(pressableLabelled('Hazırım'));
          expect(aside.width, greaterThanOrEqualTo(48), reason: '×$scale');
          expect(aside.height, greaterThanOrEqualTo(48), reason: '×$scale');
          if (scale == 1.0) {
            expect(
              (aside.center.dy - ready.center.dy).abs(),
              lessThan(6),
              reason: 'aynı satır',
            );
            expect(aside.left, greaterThanOrEqualTo(ready.right));
          }
          expect(aside.right, lessThanOrEqualTo(390 - 20 + 0.5));
          expect(tester.takeException(), isNull, reason: '×$scale');
        }
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('×1.0: hap ve "Hazırım" tek satırda, turun yuvasına '
          '(Oyun 54 dp) sığar; şıkları aşağı itmez', (tester) async {
        await pumpIy(tester, _pill(), palette: palette, size: _size);
        final group = tester.getRect(find.byType(IyReadingPill));
        expect(
          group.height,
          lessThanOrEqualTo(IyDetail.roundSlotHeightOyun),
          reason: '${group.height}',
        );
        final title = tester.getRect(findTextCI('Önce soruyu oku'));
        final button = tester.getRect(pressableLabelled('Hazırım'));
        expect(button.left, greaterThan(title.right));
        expect(button.overlaps(title), isFalse);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('dokununca onReady bir kez çağrılır', (tester) async {
        var ready = 0;
        await pumpIy(
          tester,
          _pill(onReady: () => ready++),
          palette: palette,
          size: _size,
        );
        await tester.tap(pressableLabelled('Hazırım'));
        await tester.pump();
        expect(ready, 1);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('kalan oran 0 olunca onReady çağrılmaz: geçişi motor '
          'yapar', (tester) async {
        var ready = 0;
        final remaining = _remaining();
        await pumpIy(
          tester,
          _pill(remaining: remaining, onReady: () => ready++),
          palette: palette,
          size: _size,
        );
        remaining.value = 0;
        await tester.pump();
        await tester.pump(const Duration(seconds: 6));
        expect(ready, 0);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('çubuk motorun kalan oranını birebir gösterir; kendi '
          'saati yoktur', (tester) async {
        final remaining = _remaining();
        await pumpIy(
          tester,
          _pill(remaining: remaining),
          palette: palette,
          size: _size,
        );
        await tester.pump();
        expect(_fraction(tester), closeTo(1, 0.01));
        // Zaman geçse de oran değişmeden çubuk kıpırdamaz (ara verme).
        await tester.pump(const Duration(seconds: 5));
        expect(_fraction(tester), closeTo(1, 0.01));
        for (final value in [0.75, 0.5, 0.97, 0.25, 0.0]) {
          remaining.value = value;
          await tester.pump();
          expect(_fraction(tester), closeTo(value, 0.01), reason: '$value');
        }
      });

      testWidgets('0–1 dışı oran kırpılır', (tester) async {
        final remaining = _remaining(1.4);
        await pumpIy(
          tester,
          _pill(remaining: remaining),
          palette: palette,
          size: _size,
        );
        await tester.pump();
        expect(_fraction(tester), closeTo(1, 0.01));
        remaining.value = -0.2;
        await tester.pump();
        expect(_fraction(tester), closeTo(0, 0.01));
      });

      testWidgets('hareketi azalt: çubuk animasyonu yok (tuvaldeki gibi dolu '
          'durur), düğme çalışır', (tester) async {
        var ready = 0;
        final remaining = _remaining();
        await pumpIy(
          tester,
          _pill(remaining: remaining, onReady: () => ready++),
          palette: palette,
          size: _size,
          reduceMotion: true,
        );
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
        expect(_fraction(tester), closeTo(1, 0.01));
        remaining.value = 0.4;
        await tester.pump(const Duration(seconds: 5));
        expect(_fraction(tester), closeTo(1, 0.01));
        await tester.tap(pressableLabelled('Hazırım'));
        expect(ready, 1);
      });

      testWidgets('platform "animasyonları kapat": animasyon çalışmaz', (
        tester,
      ) async {
        await pumpIy(
          tester,
          _pill(),
          palette: palette,
          size: _size,
          disableAnimations: true,
        );
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('Pil dostu: çubuk yine boşalır (tek seferlik)', (
        tester,
      ) async {
        final remaining = _remaining();
        await pumpIy(
          tester,
          _pill(remaining: remaining),
          palette: palette,
          size: _size,
          quality: VisualQuality.batterySaver,
        );
        remaining.value = 0.5;
        await tester.pump();
        expect(_fraction(tester), closeTo(0.5, 0.01));
        remaining.value = 0;
        await tester.pump();
        expect(_fraction(tester), closeTo(0, 0.01));
      });

      testWidgets('"Hazırım" Cam ve Modern\'de birincil, Oyun\'da vurgu '
          'düğmesi', (tester) async {
        await pumpIy(tester, _pill(), palette: palette, size: _size);
        final button = tester.widget<IyButton>(find.byType(IyButton));
        expect(
          button.variant,
          palette == IyPalette.oyun
              ? IyButtonVariant.accent
              : IyButtonVariant.primary,
        );
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('metin kontrastı ≥ 4.5:1: başlık ve düğme etiketi', (
        tester,
      ) async {
        final c = IyColors.forPalette(palette);
        await pumpIy(
          tester,
          ColoredBox(color: c.bgMid, child: _pill()),
          palette: palette,
          size: _size,
          reduceMotion: true,
        );
        await tester.pump();
        final data = await captureScreen(tester);
        for (final label in ['Önce soruyu oku', 'Hazırım']) {
          final finder = findTextCI(label);
          final worst = worstRingContrast(
            data,
            _size.width.round(),
            _size.height.round(),
            tester.getRect(finder),
            textColorOf(tester, finder),
          );
          expect(
            worst,
            greaterThanOrEqualTo(kBodyContrast),
            reason: '$label: ${worst.toStringAsFixed(2)}:1',
          );
        }
      });

      testWidgets('düğme ekran okuyucuda etkin düğme olarak okunur', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(tester, _pill(), palette: palette, size: _size);
        final data = tester
            .getSemantics(pressableLabelled('Hazırım'))
            .getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isEnabled, Tristate.isTrue);
        expect(trUpper(data.label), contains('HAZIRIM'));
        handle.dispose();
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('kaldırılınca bekleyen zamanlayıcı kalmaz', (tester) async {
        await pumpIy(tester, _pill(), palette: palette, size: _size);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
        expect(tester.hasRunningAnimations, isFalse);
      });
    });
  }

  // Kullanıcı kararı 2026-12-16: Modern'de hap ve "Hazırım" verilen
  // genişliği doldurur (şıklarla aynı genişlik çizgisinde, ortalı); Oyun ve
  // Cam'da hap içeriği kadardır.
  group('IyReadingPill genişlik', () {
    for (final scale in [1.0, 1.6]) {
      testWidgets('modern ×$scale: hap ve düğme genişliği doldurur, çubuk '
          'hapın içini kaplar, taşma yok', (tester) async {
        await pumpIy(
          tester,
          _pill(),
          palette: IyPalette.modern,
          size: _size,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        final group = tester.getRect(find.byType(IyReadingPill));
        expect(group.width, closeTo(_size.width - 40, 0.5));
        expect(group.center.dx, closeTo(_size.width / 2, 0.5));
        final surface = tester.getRect(find.byType(IySurface));
        final track = tester.getRect(find.byKey(IyReadingPill.trackKey));
        expect(
          track.width,
          closeTo(surface.width - 2 * IyDetail.readingPillPadX, 1),
          reason: 'çubuk hapın içini kaplar',
        );
        final button = tester.getRect(pressableLabelled('Hazırım'));
        expect(button.height, greaterThanOrEqualTo(48));
        if (scale == 1.0) {
          // Yan yana: düğme hapın sağında, yuvanın yüksekliğini aşmaz.
          expect(button.right, closeTo(group.right, 0.5));
          expect(
            button.height,
            lessThan(group.height + 0.5),
            reason: 'düğme yuvanın yüksekliğine uzamaz',
          );
        } else {
          // ×1.6 (ölçeğe bölünmüş genişlik < ${IyDetail.readingPillStackBelow}):
          // hap tam satır, düğme altında ortalı (A6: hap üç satıra bölünmesin).
          expect(button.top, greaterThanOrEqualTo(surface.bottom));
          expect(button.center.dx, closeTo(group.center.dx, 0.5));
        }
      });
    }

    // A6 tur B: ×1.6'da (ölçeğe bölünmüş genişlik 350/1.6 ≈ 219 < 240) hap
    // tam satır olur ve başlık tek satırda kalır; düğmeler alt satıra iner.
    testWidgets('modern ×1.6 + sesli okuma düğmesi: başlık tek satır, '
        'düğmeler hapın altında', (tester) async {
      await pumpIy(
        tester,
        Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: IyReadingPill(
              remaining: _full,
              onReady: () {},
              aside: IyReadAloudButton(
                key: const ValueKey('oku'),
                label: 'Soruyu sesli oku',
                onPressed: () {},
              ),
            ),
          ),
        ),
        palette: IyPalette.modern,
        size: _size,
        textScale: 1.6,
      );
      expect(tester.takeException(), isNull);
      final title = tester.getRect(findTextCI('Önce soruyu oku'));
      final oneLine = IyDetail.readingTitleSize * 1.2 * 1.6;
      expect(title.height, lessThan(oneLine * 1.5), reason: 'tek satır');
      final surface = tester.getRect(find.byType(IySurface));
      final ready = tester.getRect(pressableLabelled('Hazırım'));
      final aside = tester.getRect(find.byKey(const ValueKey('oku')));
      expect(ready.top, greaterThanOrEqualTo(surface.bottom));
      expect(aside.top, greaterThanOrEqualTo(surface.bottom));
      await tester.pumpWidget(const SizedBox());
    });

    for (final palette in [
      IyPalette.oyun,
      IyPalette.camNight,
      IyPalette.camDay,
    ]) {
      testWidgets('${palette.name}: hap içeriği kadar, çubuk en çok '
          '${IyDetail.readingBarWidth} dp', (tester) async {
        await pumpIy(tester, _pill(), palette: palette, size: _size);
        final group = tester.getRect(find.byType(IyReadingPill));
        expect(group.width, lessThan(_size.width - 40));
        expect(
          tester.getSize(find.byKey(IyReadingPill.trackKey)).width,
          lessThanOrEqualTo(IyDetail.readingBarWidth),
        );
      });
    }
  });

  // Okuma evresinin başı (dolu çubuk, hareketi azalt) ve yarısı (hareketli).
  goldenMatrix(
    'iy_reading_pill/start',
    (context) => IyScene(
      children: [
        Center(
          child: IyReadingPill(remaining: _full, onReady: _noop),
        ),
      ],
    ),
    size: _size,
  );

  final half = ValueNotifier<double>(0.5);
  goldenMatrix(
    'iy_reading_pill/half',
    (context) => IyScene(
      children: [
        Center(
          child: IyReadingPill(remaining: half, onReady: _noop),
        ),
      ],
    ),
    size: _size,
    reduceMotion: false,
  );
}

void _noop() {}
