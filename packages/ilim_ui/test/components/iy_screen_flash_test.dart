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

/// Tuval (design/canvas-kaynak/*-Soru.dc.html) tam ekran geri bildirimi:
///
/// - Cam: `flash .9s ease-out` (opaklık 0 → 1 (%18) → 0), merkezi %50 / %62
///   olan radyal degrade: doğru rgba(34,197,94,.36), yanlış rgba(220,60,70,
///   .34); %70'te saydam.
/// - Modern: `fade .9s` (0 → 1 (%20) → 0), kenarlarda 4 px iç halka ve 60 px
///   iç ışıma: doğru rgba(27,127,83,.55 / .18), yanlış rgba(192,57,43,.55 /
///   .16).
/// - Oyun: tuvalde tam ekran parlama yoktur (yalnızca "pop" hapı ve sallanan
///   şık); bileşen bu temada hiçbir şey çizmez.
///
/// Hareketi azalt ve Pil dostu: parlama hiç çizilmez (geri bildirim hap,
/// simge ve şık durumuyla zaten verilir). Doğrulama piksel farkıyla yapılır;
/// bileşenin iç yapısına bakılmaz.

const _size = Size(390, 844);

/// Merkez: tuvaldeki `circle at 50% 62%`.
const _center = Offset(195, 523);

/// Üst orta: radyal degradenin %70 sınırının dışı (uzaklık 503 > 391).
const _topMid = Offset(195, 20);

/// Sol kenar ortası (Modern iç halka) ve ekran ortası.
const _leftEdge = Offset(2, 422);
const _screenMid = Offset(195, 422);

/// Tepe: Cam %18 = 162 ms, Modern %20 = 180 ms; ikisinde de 170 ms tepeye
/// yakındır.
const _peak = Duration(milliseconds: 170);

/// Zemin: Cam'da orta gri (tuvaldeki karanlık zemin yerine tarafsız; renk
/// kayması iki yönde ölçülebilsin), Modern'de açık gri.
Color _baseFor(IyPalette palette) => palette == IyPalette.modern
    ? const Color(0xFFF0F0F0)
    : const Color(0xFF808080);

Widget _scene(Color base, {IyFeedbackKind? kind}) => SizedBox.expand(
  child: Stack(
    fit: StackFit.expand,
    children: [
      ColoredBox(color: base),
      if (kind != null) IyScreenFlash(kind: kind),
    ],
  ),
);

Future<ByteData> _baseline(
  WidgetTester tester,
  IyPalette palette, {
  bool reduceMotion = false,
  VisualQuality quality = VisualQuality.balanced,
  bool disableAnimations = false,
}) async {
  await pumpIy(
    tester,
    _scene(_baseFor(palette)),
    palette: palette,
    size: _size,
    reduceMotion: reduceMotion,
    quality: quality,
    disableAnimations: disableAnimations,
  );
  await tester.pump();
  await tester.pump(_peak);
  return captureScreen(tester);
}

/// Parlamayı kurar, ilk kareyi çizer ve [at] kadar ilerletir.
Future<void> _flash(
  WidgetTester tester,
  IyPalette palette,
  IyFeedbackKind kind, {
  bool reduceMotion = false,
  VisualQuality quality = VisualQuality.balanced,
  bool disableAnimations = false,
}) async {
  await pumpIy(
    tester,
    _scene(_baseFor(palette), kind: kind),
    palette: palette,
    size: _size,
    reduceMotion: reduceMotion,
    quality: quality,
    disableAnimations: disableAnimations,
  );
  await tester.pump(); // denetleyicinin ilk karesi: geçen süre 0
}

int _red(Color c) => (c.r * 255).round();
int _green(Color c) => (c.g * 255).round();
int _blue(Color c) => (c.b * 255).round();

/// [after] pikselinin [before]'a göre kanal farkı (r, g, b).
(int, int, int) _delta(Color before, Color after) => (
  _red(after) - _red(before),
  _green(after) - _green(before),
  _blue(after) - _blue(before),
);

int _maxAbs((int, int, int) d) =>
    [d.$1.abs(), d.$2.abs(), d.$3.abs()].reduce((a, b) => a > b ? a : b);

void main() {
  test('süre tokendan 900 ms (tuval flash .9s)', () {
    expect(const IyMotion().flash, const Duration(milliseconds: 900));
  });

  for (final palette in allPalettes) {
    final cam = palette.isCam;
    final modern = palette == IyPalette.modern;
    final oyun = palette == IyPalette.oyun;

    group('IyScreenFlash · ${palette.name}', () {
      if (cam) {
        testWidgets('doğru: merkezde yeşil, üst kenarda iz yok (radyal)', (
          tester,
        ) async {
          final base = await _baseline(tester, palette);
          await _flash(tester, palette, IyFeedbackKind.correct);
          await tester.pump(_peak);
          final shot = await captureScreen(tester);
          final (dr, dg, _) = _delta(
            pixel(tester, base, _center),
            pixel(tester, shot, _center),
          );
          // rgba(34,197,94,.36) gri 128 üstünde: R −34, G +25.
          expect(dg, greaterThanOrEqualTo(12), reason: 'ΔG $dg');
          expect(dr, lessThanOrEqualTo(-15), reason: 'ΔR $dr');
          expect(
            _maxAbs(
              _delta(
                pixel(tester, base, _topMid),
                pixel(tester, shot, _topMid),
              ),
            ),
            lessThanOrEqualTo(3),
            reason: 'radyal degrade %70\'te saydam',
          );
        });

        testWidgets('yanlış: merkezde kırmızı', (tester) async {
          final base = await _baseline(tester, palette);
          await _flash(tester, palette, IyFeedbackKind.wrong);
          await tester.pump(_peak);
          final shot = await captureScreen(tester);
          final (dr, dg, _) = _delta(
            pixel(tester, base, _center),
            pixel(tester, shot, _center),
          );
          // rgba(220,60,70,.34) gri 128 üstünde: R +31, G −23.
          expect(dr, greaterThanOrEqualTo(15), reason: 'ΔR $dr');
          expect(dg, lessThanOrEqualTo(-12), reason: 'ΔG $dg');
        });
      }

      if (modern) {
        testWidgets('doğru: kenarda yeşil iç halka, ortada iz yok', (
          tester,
        ) async {
          final base = await _baseline(tester, palette);
          await _flash(tester, palette, IyFeedbackKind.correct);
          await tester.pump(_peak);
          final shot = await captureScreen(tester);
          final edge = pixel(tester, shot, _leftEdge);
          // rgba(27,127,83,.55) açık gri üstünde: G − R ≈ +55.
          expect(
            _green(edge) - _red(edge),
            greaterThanOrEqualTo(30),
            reason: 'kenar yeşilimsi olmalı',
          );
          expect(
            _maxAbs(
              _delta(
                pixel(tester, base, _screenMid),
                pixel(tester, shot, _screenMid),
              ),
            ),
            lessThanOrEqualTo(3),
            reason: 'ekran ortası etkilenmez',
          );
        });

        testWidgets('yanlış: kenarda kırmızı iç halka', (tester) async {
          await _flash(tester, palette, IyFeedbackKind.wrong);
          await tester.pump(_peak);
          final shot = await captureScreen(tester);
          final edge = pixel(tester, shot, _leftEdge);
          // rgba(192,57,43,.55) açık gri üstünde: R − G ≈ +74.
          expect(
            _red(edge) - _green(edge),
            greaterThanOrEqualTo(30),
            reason: 'kenar kırmızımsı olmalı',
          );
        });
      }

      if (oyun) {
        for (final kind in [IyFeedbackKind.correct, IyFeedbackKind.wrong]) {
          testWidgets('${kind.name}: tuvalde tam ekran parlama yok; hiçbir şey '
              'çizilmez ve animasyon çalışmaz', (tester) async {
            final base = await _baseline(tester, palette);
            await _flash(tester, palette, kind);
            expect(tester.hasRunningAnimations, isFalse);
            await tester.pump(_peak);
            final shot = await captureScreen(tester);
            expect(pixelDiff(base, shot, 390).count, 0);
          });
        }
      }

      if (cam || modern) {
        testWidgets('opaklık eğrisi: 0 ms\'de yok, tepede en güçlü, sonra '
            'azalır, 900 ms\'de biter', (tester) async {
          final base = await _baseline(tester, palette);
          final probe = cam ? _center : _leftEdge;
          int strength(ByteData shot) {
            final (r, g, b) = _delta(
              pixel(tester, base, probe),
              pixel(tester, shot, probe),
            );
            return r.abs() + g.abs() + b.abs();
          }

          await _flash(tester, palette, IyFeedbackKind.correct);
          // 0 ms: opaklık 0.
          expect(
            pixelDiff(base, await captureScreen(tester), 390).count,
            0,
            reason: '0 ms',
          );
          await tester.pump(_peak);
          final atPeak = strength(await captureScreen(tester));
          await tester.pump(const Duration(milliseconds: 230)); // 400 ms
          final mid = strength(await captureScreen(tester));
          await tester.pump(const Duration(milliseconds: 200)); // 600 ms
          final tail = strength(await captureScreen(tester));
          expect(atPeak, greaterThan(mid), reason: 'tepe > 400 ms');
          expect(mid, greaterThan(tail), reason: '400 ms > 600 ms');
          expect(tail, greaterThan(0), reason: '600 ms: hâlâ görünür');
          await tester.pump(const Duration(milliseconds: 340)); // 940 ms
          expect(
            pixelDiff(base, await captureScreen(tester), 390).count,
            0,
            reason: '940 ms: bitti',
          );
        });

        testWidgets('süre IyMotion.flash: 880 ms\'de sürer, 940 ms\'de biter; '
            'sonra animasyon kalmaz', (tester) async {
          await _flash(tester, palette, IyFeedbackKind.correct);
          expect(tester.hasRunningAnimations, isTrue);
          await tester.pump(const Duration(milliseconds: 880));
          expect(tester.hasRunningAnimations, isTrue);
          await tester.pump(const Duration(milliseconds: 60));
          expect(tester.hasRunningAnimations, isFalse);
        });
      }

      testWidgets('"süre doldu": parlama yok', (tester) async {
        final base = await _baseline(tester, palette);
        await _flash(tester, palette, IyFeedbackKind.late);
        expect(tester.hasRunningAnimations, isFalse);
        await tester.pump(_peak);
        expect(pixelDiff(base, await captureScreen(tester), 390).count, 0);
      });

      for (final (name, reduceMotion, quality, disable) in [
        ('hareketi azalt', true, VisualQuality.balanced, false),
        ('Pil dostu', false, VisualQuality.batterySaver, false),
        ('platform "animasyonları kapat"', false, VisualQuality.balanced, true),
      ]) {
        testWidgets('$name: parlama çizilmez ve animasyon çalışmaz', (
          tester,
        ) async {
          final base = await _baseline(
            tester,
            palette,
            reduceMotion: reduceMotion,
            quality: quality,
            disableAnimations: disable,
          );
          for (final kind in [IyFeedbackKind.correct, IyFeedbackKind.wrong]) {
            await _flash(
              tester,
              palette,
              kind,
              reduceMotion: reduceMotion,
              quality: quality,
              disableAnimations: disable,
            );
            expect(tester.hasRunningAnimations, isFalse, reason: kind.name);
            await tester.pump(_peak);
            expect(
              pixelDiff(base, await captureScreen(tester), 390).count,
              0,
              reason: '${kind.name}: durağan parlama da yok',
            );
          }
        });
      }

      testWidgets('dokunmayı engellemez ve ekran okuyucuya girmez', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpIy(
          tester,
          SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => taps++,
                  child: Semantics(
                    label: 'Altta kalan düğme',
                    button: true,
                    child: ColoredBox(color: _baseFor(palette)),
                  ),
                ),
                const IyScreenFlash(kind: IyFeedbackKind.correct),
              ],
            ),
          ),
          palette: palette,
          size: _size,
        );
        await tester.pump();
        await tester.pump(_peak);
        await tester.tapAt(const Offset(195, 523));
        expect(taps, 1, reason: 'parlama dokunuşu yutmamalı');
        // Parlama anlamsal ağaca hiçbir düğüm eklemez.
        expect(semanticsLabels(tester), ['Altta kalan düğme']);
        await tester.pump(const Duration(seconds: 2));
        handle.dispose();
      });

      testWidgets('kaldırılınca bekleyen zamanlayıcı kalmaz', (tester) async {
        await _flash(tester, palette, IyFeedbackKind.correct);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      });

      testWidgets('anahtar değişince parlama yeniden başlar', (tester) async {
        final base = await _baseline(tester, palette);
        final key = ValueNotifier<int>(0);
        addTearDown(key.dispose);
        await pumpIy(
          tester,
          ValueListenableBuilder<int>(
            valueListenable: key,
            builder: (context, value, _) => SizedBox.expand(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: _baseFor(palette)),
                  IyScreenFlash(
                    key: ValueKey(value),
                    kind: IyFeedbackKind.correct,
                  ),
                ],
              ),
            ),
          ),
          palette: palette,
          size: _size,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1200)); // ilki bitti
        expect(pixelDiff(base, await captureScreen(tester), 390).count, 0);
        key.value = 1; // sonraki soru, yeni parlama
        await tester.pump();
        await tester.pump(_peak);
        final again = pixelDiff(base, await captureScreen(tester), 390).count;
        if (oyun) {
          expect(again, 0);
        } else {
          expect(again, greaterThan(1000), reason: 'yeniden başlamalı');
        }
        await tester.pump(const Duration(seconds: 1));
      });
    });
  }

  // Tepe anı (hareket açık, 170 ms). Oyun'da zemin değişmez: tuvalde yoktur.
  for (final kind in [IyFeedbackKind.correct, IyFeedbackKind.wrong]) {
    goldenMatrix(
      'iy_screen_flash/${kind.name}',
      (context) => Stack(
        fit: StackFit.expand,
        children: [
          const IyScene(
            children: [
              IySurface(
                padding: EdgeInsets.all(16),
                child: Text('Kukla soru metni'),
              ),
              IySurface(padding: EdgeInsets.all(16), child: Text('Kukla şık')),
            ],
          ),
          IyScreenFlash(kind: kind),
        ],
      ),
      reduceMotion: false,
      beforeCapture: (tester) async {
        await tester.pump();
        await tester.pump(_peak);
      },
    );
  }
}
