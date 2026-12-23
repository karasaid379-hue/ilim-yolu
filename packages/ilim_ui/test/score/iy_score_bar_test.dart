import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_ui/src/score/score_shapes.dart' show markerPathCacheSize;
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';
import 'score_test_helpers.dart';

Widget _bar(
  int raw,
  int bonus, {
  int capacity = 1000,
  int? pendingDrop,
  Widget? badge,
  Widget? numberAccessory,
  VoidCallback? onDropLanded,
  VoidCallback? onFilled,
  ValueChanged<int>? onStarLit,
}) => Padding(
  padding: const EdgeInsets.fromLTRB(20, 80, 20, 0),
  child: Align(
    alignment: Alignment.topCenter,
    child: IyScoreBar(
      rawScore: raw,
      streakBonus: bonus,
      capacity: capacity,
      pendingDrop: pendingDrop,
      badge: badge,
      numberAccessory: numberAccessory,
      onDropLanded: onDropLanded,
      onFilled: onFilled,
      onStarLit: onStarLit,
    ),
  ),
);

/// Değerleri dışarıdan değiştirilebilen bar.
class _Host extends StatefulWidget {
  const _Host({
    required this.raw,
    required this.bonus,
    this.pending,
    this.onLanded,
    this.onFilled,
    this.onStarLit,
  });

  final int raw, bonus;
  final int? pending;
  final VoidCallback? onLanded, onFilled;
  final ValueChanged<int>? onStarLit;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late int raw = widget.raw;
  late int bonus = widget.bonus;
  late int? pending = widget.pending;

  void set({int? raw, int? bonus, int? pending, bool clearPending = false}) =>
      setState(() {
        this.raw = raw ?? this.raw;
        this.bonus = bonus ?? this.bonus;
        if (clearPending) {
          this.pending = null;
        } else if (pending != null) {
          this.pending = pending;
        }
      });

  @override
  Widget build(BuildContext context) => _bar(
    raw,
    bonus,
    pendingDrop: pending,
    badge: const IyStreakBadge(streak: 4),
    onDropLanded: widget.onLanded,
    onFilled: widget.onFilled,
    onStarLit: widget.onStarLit,
  );
}

String _overflowLabel(IyPalette palette) => switch (palette) {
  IyPalette.oyun => 'TAŞTI!',
  IyPalette.modern => 'Taştı',
  _ => 'Taştı!',
};

_HostState _host(WidgetTester tester) =>
    tester.state<_HostState>(find.byType(_Host));

double _sec(Duration d) => d.inMicroseconds / Duration.microsecondsPerSecond;

IyScoreBarState _bs(WidgetTester tester) =>
    tester.state<IyScoreBarState>(find.byType(IyScoreBar));

/// Barın bir karesindeki `MaskFilter` (bulanıklık) sayısı.
int _blurCount(RenderObject bar) {
  var count = 0;
  expect(
    bar,
    paints..everything((method, args) {
      for (final a in args) {
        if (a is Paint && a.maskFilter != null) count++;
      }
      return true;
    }),
  );
  return count;
}

void main() {
  test('süreler tokenlardan: dolum 700, taşma kayması 1200, nefes 2400, '
      'halka 600, pop 420, ön kenar 250, damla 700 + 300', () {
    const m = IyMotion();
    expect(m.scoreFill, const Duration(milliseconds: 700));
    expect(m.overflowShift, const Duration(milliseconds: 1200));
    expect(m.overflowPulse, const Duration(milliseconds: 2400));
    expect(m.starBurst, const Duration(milliseconds: 600));
    expect(m.starPop, const Duration(milliseconds: 420));
    expect(m.leadFade, const Duration(milliseconds: 250));
    expect(m.bonusDropFall, const Duration(milliseconds: 700));
    expect(m.bonusDropSplash, const Duration(milliseconds: 300));
    expect(m.fullSweep, const Duration(milliseconds: 700));
    expect(m.pop, const Duration(milliseconds: 500));
    expect(m.easeDrop, const Cubic(0.55, 0, 1, 0.45));
    expect(m.easeFill, const Cubic(0.16, 1, 0.3, 1));
    expect(m.easeOverflow, const Cubic(0.37, 0, 0.63, 1));
  });

  test('v4 tokenları: taşma renk dönüşümü, sekiz kollu yıldız işaret', () {
    expect(IyScoreTokens.overflowLayer, 'same-bar-color-shift');
    expect(IyScoreTokens.thresholdIcon, 'sekiz-kollu-yildiz');
    for (final palette in allPalettes) {
      final look = IyScoreLook.forPalette(palette);
      expect(look.bar.sweepWidth, 0.3, reason: palette.name);
      expect(IyScoreTokens.starThresholds, hasLength(3));
      expect(look.star.turnDeg, 45, reason: palette.name);
      expect(look.star.burstScale, [1, 2], reason: palette.name);
      expect(look.star.popScale, [(0.0, 0.7), (0.45, 1.18), (1.0, 1.0)]);
    }
  });

  test('tuval geometrisi (G): Cam x0 16, w 318; tüp üstü tuval + işaret '
      'payı (kullanıcı kararı 2026-12-14)', () {
    // Tüp üstü tuvalde Cam 60, Oyun 56, Modern 54'tür. Görsel denetimden
    // sonra eşik işaretleri seri rozetinin basamak noktalarına binmesin diye
    // başlık satırı ile bar arası açıldı (tokens.json score.$aciklama):
    // Cam +10, Oyun +2, Modern +11.
    // Cam-Soru: kart iç boşluğu 14/16, satır 32, aralık 14 → 24.
    final cam = IyScoreLook.forPalette(IyPalette.camNight);
    expect(14 + cam.header.rowHeight + cam.header.rowGap, 60 + 10);
    expect(cam.bar.inset, 0);
    // Oyun-Soru: G = {x0: 22, w: 306, barTop: 56}; kart boşluğu 12/16.
    final oyun = IyScoreLook.forPalette(IyPalette.oyun);
    expect(16 + oyun.bar.inset, 22);
    expect(318 - 2 * oyun.bar.inset, 306);
    expect(12 + oyun.header.rowHeight + oyun.header.rowGap, 56 + 2);
    // Modern-Soru: G = {w: 350, barTop: 54}; üst boşluk 14.
    final modern = IyScoreLook.forPalette(IyPalette.modern);
    expect(14 + modern.header.rowHeight + modern.header.rowGap, 54 + 11);
  });

  test('taşma tonu bonustan ve ham puandan ayrı bir renk; izin üstünde '
      'seçilir (görsel denetim 2026-12-14)', () {
    for (final palette in allPalettes) {
      final look = IyScoreLook.forPalette(palette);
      final c = IyColors.forPalette(palette);
      final bar = look.bar;
      Color mid(List<Color> l) => l[l.length ~/ 2];
      final over = mid(bar.overflow);
      // Renk farkı (CIE76 ΔE): taşma, bonus ve ham puan aynı tonda okunmaz.
      expect(
        _deltaE(over, mid(bar.bonus)),
        greaterThan(25),
        reason: '${palette.name}: taşma / bonus',
      );
      expect(
        _deltaE(over, mid(bar.raw)),
        greaterThan(25),
        reason: '${palette.name}: taşma / ham',
      );
      // Taşma tonu boş izle (zemin üstünde) karışmaz: degradenin en belirgin
      // durağı ize karşı arayüz eşiği 3:1'i geçer (gündüzdeki inci beyazı
      // #FFFFFF/#FFFBE8/#FFF1C4 açık izde 1.1:1 ile "boş bar" gibi okunuyordu).
      final track = overlayColor(bar.track, c.bgMid);
      expect(
        bar.overflow.map((o) => contrastRatio(o, track)).reduce(math.max),
        greaterThanOrEqualTo(kLargeContrast),
        reason: '${palette.name}: taşma / iz',
      );
    }
  });

  for (final palette in allPalettes) {
    group('IyScoreBar · ${palette.name}', () {
      testWidgets('"+puan" yükselişi sayının ve "Taştı!" etiketinin sağında '
          '(yer yoksa üstünde) durur; hiçbir metnin ve seri rozetinin üstüne '
          'binmez (1.0 ve 1.6, 2–4 basamak)', (tester) async {
        for (final scale in [1.0, 1.6]) {
          for (final raw in [98, 307, 1307]) {
            await pumpIy(
              tester,
              _bar(
                raw,
                0,
                badge: const IyStreakBadge(streak: 6),
                numberAccessory: const IyPointsRise(points: 98),
              ),
              palette: palette,
              textScale: scale,
              reduceMotion: true,
            );
            final why = '×$scale, $raw';
            final rise = tester.getRect(find.byType(IyPointsRise));
            final texts = find.descendant(
              of: find.byType(IyScoreBar),
              matching: find.byType(Text),
            );
            final inRise = find.descendant(
              of: find.byType(IyPointsRise),
              matching: find.byType(Text),
            );
            final riseTexts = tester.widgetList(inRise).toSet();
            var others = 0;
            for (final e in texts.evaluate()) {
              if (riseTexts.contains(e.widget)) continue;
              final r = tester.getRect(find.byElementPredicate((x) => x == e));
              expect(rise.overlaps(r), isFalse, reason: '$why: $r / $rise');
              others++;
            }
            expect(others, greaterThan(0), reason: why);
            final number = tester.getRect(
              find.descendant(
                of: find.byType(IyScoreBar),
                matching: find.byWidgetPredicate(
                  (w) => w is Text && RegExp(r'^\d').hasMatch(w.data ?? ''),
                ),
              ),
            );
            // Yer varsa sayının (ya da etiketin) sağında, alt kenarı hizalı;
            // yoksa satırın üstünde.
            expect(
              rise.left >= number.right || rise.bottom <= number.top,
              isTrue,
              reason: '$why: $rise / $number',
            );
            if (raw < 1000 && scale == 1.0) {
              expect(rise.left, greaterThanOrEqualTo(number.right));
              expect(rise.bottom, closeTo(number.bottom, 1), reason: why);
            }
            final badge = tester.getRect(find.byType(IyStreakBadge));
            expect(rise.right, lessThanOrEqualTo(badge.left), reason: why);
            expect(rise.overlaps(badge), isFalse, reason: '$why: rozet');
          }
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('eşik işaretleri bar sınırında kalır; seri rozetinin '
          'noktalarına ve başlık satırına binmez (1.0 ve 1.6)', (tester) async {
        for (final scale in [1.0, 1.6]) {
          for (final raw in [0, 1000]) {
            await pumpIy(
              tester,
              _bar(raw, 0, badge: const IyStreakBadge(streak: 6)),
              palette: palette,
              textScale: scale,
              reduceMotion: true,
            );
            final look = IyScoreLook.forPalette(palette);
            final box = scoreBarBox(tester);
            final bar = box.localToGlobal(Offset.zero) & box.size;
            final badge = tester.getRect(find.byType(IyStreakBadge));
            final b = look.badge;
            final dots = Rect.fromLTRB(
              badge.left,
              badge.bottom,
              badge.right,
              badge.bottom + b.dotTop + b.dotSize + b.dotOutlineWidth / 2,
            );
            final rowBottom = bar.top - look.header.rowGap;
            final markers = IyScoreBar.markerRects(
              box.size,
              look.star,
            ).map((r) => r.shift(bar.topLeft));
            var i = 0;
            for (final m in markers) {
              final why = '${palette.name} ×$scale raw $raw işaret $i';
              expect(
                m.left,
                greaterThanOrEqualTo(bar.left - 0.01),
                reason: why,
              );
              expect(m.right, lessThanOrEqualTo(bar.right + 0.01), reason: why);
              expect(
                m.top,
                greaterThanOrEqualTo(rowBottom),
                reason: '$why: başlık satırına girer',
              );
              expect(
                m.overlaps(dots.inflate(1)),
                isFalse,
                reason: '$why: $m rozet noktalarına ($dots) biner',
              );
              i++;
            }
          }
        }
      });

      testWidgets('bar 318 dp genişlikte; yükseklik tokendan', (tester) async {
        await pumpIy(tester, _bar(694, 21), palette: palette);
        final look = IyScoreLook.forPalette(palette).bar;
        final box = scoreBarBox(tester);
        expect(box.size.height, look.height);
        final outer = tester.getSize(find.byType(IyScoreBar));
        expect(box.size.width, outer.width - 2 * look.inset);
        expect(outer.width, 350);
      });

      testWidgets('toplam = kapasite: bar uçtan uca dolu', (tester) async {
        await pumpIy(tester, _bar(0, 0), palette: palette, reduceMotion: true);
        var shot = await captureScreen(tester);
        var box = scoreBarBox(tester);
        final h = IyScoreLook.forPalette(palette).bar.height;
        // %95'teki nokta (son dilim çizgisi ile uçtaki yıldızın arası) ve
        // sağ uç (Oyun'da uç yıldızı barın üstünde durduğu için yalnız %95).
        final probes = [
          Offset(box.size.width * 0.95, h * 0.65),
          if (palette != IyPalette.oyun)
            Offset(box.size.width - h / 2, h * 0.65),
        ];
        final empty = [
          for (final p in probes) pixel(tester, shot, box.localToGlobal(p)),
        ];

        await pumpIy(
          tester,
          _bar(985, 15),
          palette: palette,
          reduceMotion: true,
        );
        shot = await captureScreen(tester);
        box = scoreBarBox(tester);
        final full = [
          for (final p in probes) pixel(tester, shot, box.localToGlobal(p)),
        ];
        for (var i = 0; i < probes.length; i++) {
          expect(full[i], isNot(closeToColor(empty[i], tolerance: 8)));
        }
        if (palette == IyPalette.modern) {
          // Modern düz renk: %95 ham puan, uçta altın bonus katmanı.
          expect(full[0], closeToColor(const Color(0xFF0E7C86)));
          expect(full[1], closeToColor(const Color(0xFFE0A100)));
        }
      });

      testWidgets('taşma: dolu barın rengi sağ uçtan dönüşür, sol aynı kalır; '
          'yeniden dolma ve ayrı kapsül yok (1141/1000 → cephe 0.141)', (
        tester,
      ) async {
        await pumpIy(
          tester,
          _bar(1000, 0),
          palette: palette,
          reduceMotion: true,
        );
        final sizeFull = scoreBarBox(tester).size;
        var shot = await captureScreen(tester);
        var box = scoreBarBox(tester);
        final probes = [
          for (final fy in [0.25, 0.5, 0.75]) barPoint(box, 0.93, fy),
        ];
        final fullRight = [for (final p in probes) pixel(tester, shot, p)];
        final leftFull = pixel(tester, shot, barPoint(box, 0.05, 0.5));
        final beyondFull = pixel(tester, shot, barPoint(box, 0.75, 0.5));

        await pumpIy(
          tester,
          _bar(1000, 141),
          palette: palette,
          reduceMotion: true,
        );
        final state = _bs(tester);
        expect(state.displayedFill, 1.0, reason: 'taban tam dolu kalır');
        expect(state.displayedRaw, 1.0);
        expect(state.displayedOverflow, closeTo(0.141, 1e-9));
        box = scoreBarBox(tester);
        expect(box.size, sizeFull, reason: 'bar dışına uzamaz');
        shot = await captureScreen(tester);
        // Ton barın üstünden altına bütün yüksekliği kaplar (ince kapsül yok).
        for (var i = 0; i < probes.length; i++) {
          expect(
            pixel(tester, shot, probes[i]),
            isNot(closeToColor(fullRight[i], tolerance: 8)),
            reason: 'yükseklik ${i + 1}',
          );
        }
        expect(
          pixel(tester, shot, barPoint(box, 0.05, 0.5)),
          closeToColor(leftFull),
          reason: 'sol taraf aynı kalır',
        );
        expect(
          pixel(tester, shot, barPoint(box, 0.75, 0.5)),
          closeToColor(beyondFull),
        );
        if (palette == IyPalette.modern) {
          // Taşma tonu kobalt: bonus altınından (E0A100) ayrı bir durum.
          for (final p in probes) {
            expect(
              pixel(tester, shot, p),
              closeToColor(const Color(0xFF1E5AA8)),
            );
          }
          expect(
            pixel(tester, shot, barPoint(box, 0.05, 0.5)),
            closeToColor(const Color(0xFF0E7C86)),
          );
        }
      });

      testWidgets('taşmada her ek puan uçtan bir yıldız saçılması başlatır', (
        tester,
      ) async {
        await pumpIy(tester, const _Host(raw: 900, bonus: 0), palette: palette);
        final state = _bs(tester);
        expect(state.spillCount, 0);
        _host(tester).set(raw: 1000, bonus: 50);
        await tester.pump();
        expect(state.spillCount, 1, reason: 'ilk taşma');
        // Dolgu bara ulaşmadan saçılma başlamaz.
        expect(state.spillActive, isFalse);
        await tester.pump(const IyMotion().scoreFill);
        await tester.pump(const Duration(milliseconds: 50));
        expect(state.spillActive, isTrue);
        await tester.pump(const IyMotion().overflowSpill);
        expect(state.spillActive, isFalse);
        _host(tester).set(bonus: 100);
        await tester.pump();
        expect(state.spillCount, 2, reason: 'her ek puanda yeniden');
        expect(state.spillActive, isTrue, reason: 'uç kıpırdamıyor, beklemez');
        _host(tester).set(bonus: 80);
        await tester.pump();
        expect(state.spillCount, 2, reason: 'taşma azalınca saçılma yok');
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('1105 → 1150: renk cephesi 1200 ms boyunca tekdüze artar', (
        tester,
      ) async {
        await pumpIy(
          tester,
          const _Host(raw: 1000, bonus: 105),
          palette: palette,
        );
        final state = _bs(tester);
        expect(state.displayedOverflow, closeTo(0.105, 1e-9));
        _host(tester).set(bonus: 150);
        await tester.pump();
        final window = state.overflowWindow;
        expect(
          window.end - window.start,
          closeTo(_sec(const IyMotion().overflowShift), 1e-9),
          reason: 'geçiş scoreFill ile değil overflowShift ile biter',
        );
        expect(window.start, closeTo(state.clockNow, 1e-9));
        expect(state.displayedOverflow, closeTo(0.105, 1e-6));
        expect(state.displayedFill, 1.0);
        var last = state.displayedOverflow;
        for (var ms = 100; ms < 1200; ms += 100) {
          await tester.pump(const Duration(milliseconds: 100));
          final v = state.displayedOverflow;
          expect(v, greaterThanOrEqualTo(last), reason: '$ms ms');
          expect(state.displayedFill, 1.0, reason: 'taban yeniden dolmaz');
          if (ms == 700) {
            expect(
              v,
              lessThan(0.15 - 1e-3),
              reason: 'scoreFill sonunda bitmez',
            );
          }
          last = v;
        }
        expect(last, lessThan(0.15));
        await tester.pump(const Duration(milliseconds: 100));
        expect(state.displayedOverflow, closeTo(0.15, 1e-9));
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('950 → 1050: renk cephesi dolgu bara ulaşınca başlar; '
          'onFilled bir kez, "Taştı" o karede', (tester) async {
        var filled = 0;
        final label = _overflowLabel(palette);
        await pumpIy(
          tester,
          _Host(raw: 950, bonus: 0, onFilled: () => filled++),
          palette: palette,
        );
        final state = _bs(tester);
        _host(tester).set(bonus: 100);
        await tester.pump();
        final start = state.clockNow;
        final fillEnd = start + _sec(const IyMotion().scoreFill);
        expect(state.overflowWindow.start, closeTo(fillEnd, 1e-9));
        for (final ms in [100, 300, 500, 690]) {
          await tester.pump(
            Duration(milliseconds: ms) -
                Duration(
                  microseconds: ((state.clockNow - start) * 1e6).round(),
                ),
          );
          expect(state.displayedOverflow, 0, reason: '$ms ms');
          expect(state.displayedFill, lessThan(1), reason: '$ms ms');
          expect(find.text(label), findsNothing, reason: '$ms ms');
          expect(filled, 0);
        }
        await tester.pump(const Duration(milliseconds: 20));
        expect(state.displayedFill, 1.0);
        expect(filled, 1);
        expect(state.sweepActive, isTrue, reason: 'süpürme ve cephe birlikte');
        expect(find.text(label), findsOneWidget);
        expect(state.displayedOverflow, greaterThan(0));
        await tester.pump(const Duration(milliseconds: 1200));
        expect(state.displayedOverflow, closeTo(0.05, 1e-9));
        expect(filled, 1);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('yanan işaret sayısı = yıldız sayısı (üç işaret, uçta yok)', (
        tester,
      ) async {
        for (final (raw, bonus) in [
          (0, 0),
          (290, 0),
          (300, 0),
          (694, 21),
          (799, 0),
          (985, 15),
          (1000, 141),
        ]) {
          await pumpIy(
            tester,
            _bar(raw, bonus),
            palette: palette,
            reduceMotion: true,
          );
          final g = ScoreBarGeometry(
            rawScore: raw,
            streakBonus: bonus,
            capacity: 1000,
          );
          final lit = _bs(tester).litMarkers;
          expect(lit.where((l) => l).length, g.stars, reason: '$raw + $bonus');
          expect(lit, hasLength(3), reason: 'uçta 4. işaret yok');
        }
      });

      testWidgets('işaret pop\'u eşik geçişinde bir kez; eşik inince yok', (
        tester,
      ) async {
        await pumpIy(tester, const _Host(raw: 250, bonus: 0), palette: palette);
        final state = _bs(tester);
        expect(state.popCount, 0);
        _host(tester).set(raw: 350);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 800));
        expect(state.popCount, 1);
        await tester.pump(const Duration(milliseconds: 800));
        expect(state.popCount, 1, reason: 'sürekli döngü yok');
        _host(tester).set(raw: 250);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1000));
        expect(state.litMarkers.first, isFalse);
        expect(state.popCount, 1, reason: 'eşik inince pop çalışmaz');
        expect(state.clockRunning, isFalse);
      });

      testWidgets('boşta saat durur: taşmasız, puanı olan bar tıklamaz', (
        tester,
      ) async {
        await pumpIy(tester, const _HostNoBadge(raw: 450), palette: palette);
        final state = _bs(tester);
        expect(state.clockRunning, isFalse);
        expect(tester.binding.transientCallbackCount, 0);
        tester.state<_HostNoBadgeState>(find.byType(_HostNoBadge)).raise(500);
        await tester.pump();
        expect(state.clockRunning, isTrue);
        expect(state.leadFactor, 1, reason: 'hareket sırasında ön kenar tam');
        // Dolgu (700) + ön kenar sönmesi (250).
        await tester.pump(const Duration(milliseconds: 960));
        expect(
          state.leadFactor,
          closeTo(IyScoreLook.forPalette(palette).bar.leadRest, 1e-9),
        );
        await tester.pump(const Duration(milliseconds: 16));
        expect(state.clockRunning, isFalse);
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('taşmada saat çalışır; pil dostunda ve hareketi azaltta '
          'durur', (tester) async {
        await pumpIy(tester, _bar(1000, 105), palette: palette);
        await tester.pump(const Duration(milliseconds: 500));
        expect(_bs(tester).clockRunning, isTrue);
        await pumpIy(
          tester,
          _bar(1000, 105),
          palette: palette,
          quality: VisualQuality.batterySaver,
        );
        expect(_bs(tester).clockRunning, isFalse);
        expect(tester.binding.transientCallbackCount, 0);
        await pumpIy(
          tester,
          _bar(1000, 105),
          palette: palette,
          reduceMotion: true,
        );
        expect(_bs(tester).clockRunning, isFalse);
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('hareketi azalt: değerler anında, ön kenar leadRest, halka '
          've süpürme yok', (tester) async {
        var filled = 0;
        await pumpIy(
          tester,
          _Host(raw: 250, bonus: 0, onFilled: () => filled++),
          palette: palette,
          reduceMotion: true,
        );
        final state = _bs(tester);
        final rest = IyScoreLook.forPalette(palette).bar.leadRest;
        expect(state.leadFactor, rest);
        _host(tester).set(raw: 1000, bonus: 105);
        await tester.pump();
        expect(state.displayedFill, 1.0);
        expect(state.displayedOverflow, closeTo(0.105, 1e-9));
        expect(state.leadFactor, rest);
        expect(state.litMarkers, everyElement(isTrue));
        expect(state.popCount, 0, reason: 'pop ve halka yok');
        expect(state.sweepActive, isFalse);
        expect(state.spillActive, isFalse, reason: 'yıldız saçılması yok');
        expect(state.tagScale, 1);
        expect(find.text(_overflowLabel(palette)), findsOneWidget);
        expect(filled, 1);
        expect(state.clockRunning, isFalse);
      });

      testWidgets('şeffaflığı azalt: opak iz, ışıma yok', (tester) async {
        final look = IyScoreLook.forPalette(palette).bar;
        expect(look.trackSolid.a, 1.0);
        await pumpIy(tester, _bar(450, 120), palette: palette);
        expect(scoreBarBox(tester), paints..rrect(color: look.track));
        await pumpIy(
          tester,
          _bar(450, 120),
          palette: palette,
          reduceTransparency: true,
        );
        final box = scoreBarBox(tester);
        expect(box, paints..rrect(color: look.trackSolid));
        expect(_blurCount(box), 0);
        await pumpIy(
          tester,
          _bar(1000, 105),
          palette: palette,
          reduceTransparency: true,
        );
        expect(_blurCount(scoreBarBox(tester)), 0);
        expect(_bs(tester).clockRunning, isFalse, reason: 'nefes çizilmez');
      });

      testWidgets('kare bütçesi: saveLayer yok, en çok 3 bulanıklık', (
        tester,
      ) async {
        await pumpIy(tester, _bar(900, 205), palette: palette);
        await tester.pump(const Duration(milliseconds: 300));
        final box = scoreBarBox(tester);
        expect(box, paintsExactlyCountTimes(#saveLayer, 0));
        expect(_blurCount(box), lessThanOrEqualTo(3));
        // Bar çizimi kendi katmanında (RepaintBoundary) yeniden çizilir.
        RenderObject? node = box.parent;
        var hops = 0;
        while (node != null && node is! RenderRepaintBoundary && hops < 3) {
          node = node.parent;
          hops++;
        }
        expect(node, isA<RenderRepaintBoundary>());
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('işaret yolları önbellekte: kareler yeni yol kurmaz', (
        tester,
      ) async {
        await pumpIy(tester, const _Host(raw: 250, bonus: 0), palette: palette);
        _host(tester).set(raw: 1000, bonus: 0);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 750));
        final cached = markerPathCacheSize;
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 40));
        }
        expect(markerPathCacheSize, cached);
        await tester.pumpWidget(const SizedBox());
      });

      // Karar 9 (2026-12-15): tur sırasında ekrandaki sayı `totalScore`dır
      // (ham puan + bonus, en az 0). Önceki v4 kuralı ("yalnızca ham puan")
      // bununla değişti: sayı ile barın dolumu tutar; damla bara değince
      // sayı da artar. En yüksek puan ve yüzde yine gösterilmez.
      testWidgets('ekran okuyucu toplamı (taşmada "taştı" ekiyle) okur', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(tester, _bar(694, 21), palette: palette);
        final node = tester.getSemantics(find.bySemanticsLabel('Puan'));
        final data = node.getSemanticsData();
        expect(data.label, 'Puan');
        expect(data.value, '715'); // örnek A: 694 + 21
        expectNoPercentOrMax(tester);
        await pumpIy(
          tester,
          _bar(1000, 105),
          palette: palette,
          reduceMotion: true,
        );
        final over = tester
            .getSemantics(find.bySemanticsLabel('Puan'))
            .getSemanticsData();
        // Taşmada toplam (örnek C: 1.105) ve durum okunur; yüzde ve kapasite
        // okunmaz.
        expect(over.value, '1.105, taştı');
        expect(over.value, isNot(contains('%')));
        expectNoPercentOrMax(tester);
        handle.dispose();
      });

      testWidgets(
        'sayı toplamdır (ham + bonus); binlik ayraç; "/" ve "%" yok',
        (tester) async {
          await pumpIy(tester, _bar(694, 21), palette: palette);
          expect(find.text('715'), findsOneWidget);
          expect(find.text('694'), findsNothing);
          await pumpIy(tester, _bar(1000, 105), palette: palette);
          expect(find.text('1.105'), findsOneWidget);
          expect(find.text('1.000'), findsNothing);
          expect(find.textContaining('/'), findsNothing);
          expect(find.textContaining('%'), findsNothing);
          expectNoPercentOrMax(tester);
          await tester.pumpWidget(const SizedBox());
        },
      );

      testWidgets('kusursuz tur: 1.000 + 105 = 1.105 ve "Taştı"', (
        tester,
      ) async {
        await pumpIy(
          tester,
          _bar(1000, 105),
          palette: palette,
          reduceMotion: true,
        );
        expect(find.text('1.105'), findsOneWidget);
        expect(find.text(_overflowLabel(palette)), findsOneWidget);
      });

      // Karar 11: görünen ham = min(max(0, ham), toplam); görünen bonus =
      // toplam − görünen ham. Sayı her zaman toplamdır ve 0'ın altına inmez.
      testWidgets('ham −20 + bonus 15: toplam 0, bar boş, sayı 0 ("-20" yok)', (
        tester,
      ) async {
        await pumpIy(
          tester,
          _bar(-20, 15),
          palette: palette,
          reduceMotion: true,
        );
        expect(find.text('0'), findsOneWidget);
        expect(find.text('-20'), findsNothing);
        expect(find.text('−20'), findsNothing);
        expect(find.text('15'), findsNothing);
        final bar = _bs(tester);
        expect(bar.displayedRaw, 0);
        expect(bar.displayedFill, 0);
        expect(find.text(_overflowLabel(palette)), findsNothing);
        expectNoPercentOrMax(tester);
      });

      testWidgets(
        'ham −40 + bonus 60: toplam 20; ham katman 0, bonus 20/1000',
        (tester) async {
          await pumpIy(
            tester,
            _bar(-40, 60),
            palette: palette,
            reduceMotion: true,
          );
          expect(find.text('20'), findsOneWidget);
          final bar = _bs(tester);
          expect(bar.displayedRaw, 0, reason: 'ham katman görünmez');
          expect(
            bar.displayedFill,
            closeTo(0.02, 1e-9),
            reason: 'bonus 20 / 1000',
          );
          expectNoPercentOrMax(tester);
        },
      );

      testWidgets('bonus düşene dek sayı artmaz; damla bara değince bonus '
          'sayıya girer', (tester) async {
        await pumpIy(tester, const _Host(raw: 450, bonus: 0), palette: palette);
        expect(find.text('450'), findsOneWidget);
        _host(tester).set(pending: 15);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('450'), findsOneWidget, reason: 'damla havada');
        // Damla bara değdi: çağıran bonusu katar ve bekleyeni temizler.
        _host(tester).set(bonus: 15, clearPending: true);
        await tester.pump();
        expect(find.text('465'), findsOneWidget);
        expect(find.text('450'), findsNothing);
        await tester.pump(const Duration(seconds: 2));
      });

      testWidgets('"Taştı" yalnızca kapasite aşılınca, ARB metniyle', (
        tester,
      ) async {
        final label = _overflowLabel(palette);
        await pumpIy(
          tester,
          _bar(985, 15),
          palette: palette,
          reduceMotion: true,
        );
        expect(find.text(label), findsNothing);
        await pumpIy(
          tester,
          _bar(1000, 15),
          palette: palette,
          reduceMotion: true,
        );
        expect(find.text(label), findsOneWidget);
      });

      testWidgets('hareketi azalt: damla anında iner, döngü yok', (
        tester,
      ) async {
        var landed = 0;
        await pumpIy(
          tester,
          _bar(
            1000,
            105,
            pendingDrop: 15,
            badge: const IyStreakBadge(streak: 6),
            onDropLanded: () => landed++,
          ),
          palette: palette,
          reduceMotion: true,
        );
        await tester.pump();
        expect(landed, 1);
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.binding.transientCallbackCount, 0);
        expect(find.text(_overflowLabel(palette)), findsOneWidget);
      });

      testWidgets('platform "animasyonları kapat" da hareketi azaltır', (
        tester,
      ) async {
        var landed = 0;
        await pumpIy(
          tester,
          _bar(500, 0, pendingDrop: 3, onDropLanded: () => landed++),
          palette: palette,
          disableAnimations: true,
        );
        await tester.pump();
        expect(landed, 1);
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('taşmada yıldız barın sağ ucuna iner', (tester) async {
        await pumpIy(
          tester,
          _bar(1000, 105, pendingDrop: 15),
          palette: palette,
        );
        await tester.pump(); // ölçüm karesi
        final width = tester.getSize(find.byType(IyScoreBar)).width;
        expect(_bs(tester).dropTarget.dx, greaterThan(width * 0.9));
        expect(_bs(tester).dropTarget.dx, lessThan(width));
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('damla 700 ms sonra iner, 300 ms sıçrar; tek denetleyici', (
        tester,
      ) async {
        var landed = 0;
        await pumpIy(
          tester,
          _Host(raw: 367, bonus: 9, pending: 9, onLanded: () => landed++),
          palette: palette,
        );
        await tester.pump(); // ölçüm karesi
        // Bar, rozet ve damla: her bileşende bir denetleyici.
        expect(tester.binding.transientCallbackCount, lessThanOrEqualTo(2));
        await tester.pump(const Duration(milliseconds: 690));
        expect(landed, 0);
        await tester.pump(const Duration(milliseconds: 20));
        expect(landed, 1);
        _host(tester).set(bonus: 18, clearPending: true);
        await tester.pump(const Duration(milliseconds: 400));
        expect(landed, 1);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('yarıda hareketi azalt açılırsa damla hemen iner', (
        tester,
      ) async {
        var landed = 0;
        final reduce = ValueNotifier<bool>(false);
        addTearDown(reduce.dispose);
        await pumpIy(
          tester,
          ValueListenableBuilder<bool>(
            valueListenable: reduce,
            builder: (context, value, _) => IyVisualSettings(
              reduceMotion: value,
              child: _bar(
                1000,
                105,
                pendingDrop: 15,
                onDropLanded: () => landed++,
              ),
            ),
          ),
          palette: palette,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(landed, 0);
        expect(tester.hasRunningAnimations, isTrue);
        reduce.value = true;
        await tester.pump();
        expect(landed, 1);
        expect(tester.hasRunningAnimations, isFalse);
        expect(find.text(_overflowLabel(palette)), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        expect(landed, 1);
      });

      testWidgets('taşmadan sonra güncelleme kabul ediliyor', (tester) async {
        await pumpIy(
          tester,
          const _Host(raw: 990, bonus: 60),
          palette: palette,
          reduceMotion: true,
        );
        var box = scoreBarBox(tester);
        var shot = await captureScreen(tester);
        final before = pixel(tester, shot, barPoint(box, 0.92, 0.5));
        // Karar 9: sayı toplamdır (990 + 60).
        expect(find.text('1.050'), findsOneWidget);

        _host(tester).set(raw: 1000, bonus: 105);
        await tester.pump();
        expect(find.text('1.105'), findsOneWidget);
        box = scoreBarBox(tester);
        shot = await captureScreen(tester);
        final after = pixel(tester, shot, barPoint(box, 0.92, 0.5));
        // 1050 → taşma 0.05; 1105 → 0.105: sağdan 0.08'deki nokta katmana
        // girer.
        expect(after, isNot(closeToColor(before, tolerance: 8)));
        expect(find.byType(IyScoreBar), findsOneWidget);
      });

      testWidgets('onStarLit: işaret dolgu eşiğe vardığı karede yanar ve '
          'yanan sayısıyla bildirilir (ses görselle birlikte)', (tester) async {
        final lit = <int>[];
        await pumpIy(
          tester,
          _Host(raw: 250, bonus: 0, onStarLit: lit.add),
          palette: palette,
          quality: VisualQuality.batterySaver,
        );
        expect(lit, isEmpty, reason: 'kurulurken bildirilmez');
        // 250 → 650: %30 ve %60 eşikleri dolgu ilerledikçe ayrı karelerde.
        _host(tester).set(raw: 650);
        await tester.pump();
        expect(lit, isEmpty, reason: 'dolgu henüz eşiğe varmadı');
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 40));
        }
        expect(lit, [1, 2]);
        expect(_bs(tester).litMarkers, [true, true, false]);
        // Puan düşüp yeniden çıkınca sayı yine bildirilir (tekrarı süzmek
        // çağıranın işidir).
        _host(tester).set(raw: 100);
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(_bs(tester).litMarkers, [false, false, false]);
        _host(tester).set(raw: 900);
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(lit, [1, 2, 1, 2, 3]);
      });

      testWidgets(
        'onStarLit hareketi azaltta değerin geldiği karenin sonunda',
        (tester) async {
          final lit = <int>[];
          await pumpIy(
            tester,
            _Host(raw: 0, bonus: 0, onStarLit: lit.add),
            palette: palette,
            reduceMotion: true,
          );
          _host(tester).set(raw: 850);
          await tester.pump();
          expect(lit, [3]);
          expect(tester.hasRunningAnimations, isFalse);
        },
      );

      testWidgets('kapasiteye ulaşınca onFilled bir kez (hareketle)', (
        tester,
      ) async {
        var filled = 0;
        await pumpIy(
          tester,
          _Host(raw: 900, bonus: 60, onFilled: () => filled++),
          palette: palette,
          quality: VisualQuality.batterySaver,
        );
        _host(tester).set(raw: 940);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 690));
        expect(filled, 0);
        await tester.pump(const Duration(milliseconds: 20));
        expect(filled, 1);
        // Süpürme biter; pil dostunda döngü olmadığından saat durur.
        await tester.pump(const Duration(milliseconds: 900));
        expect(tester.hasRunningAnimations, isFalse);
        _host(tester).set(bonus: 100);
        await tester.pump(const Duration(seconds: 1));
        expect(filled, 1);
      });

      testWidgets('hareketi azaltta onFilled ilk kareden sonra', (
        tester,
      ) async {
        var filled = 0;
        await pumpIy(
          tester,
          _Host(raw: 900, bonus: 60, onFilled: () => filled++),
          palette: palette,
          reduceMotion: true,
        );
        _host(tester).set(raw: 940);
        await tester.pump();
        expect(filled, 1);
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('taşmada nabız döngüsü tek denetleyiciyle çalışır', (
        tester,
      ) async {
        await pumpIy(tester, _bar(1000, 105), palette: palette);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.hasRunningAnimations, isTrue);
        expect(tester.binding.transientCallbackCount, 1);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('büyük ölçekte başlık küçültülmez, alt satıra sarılır', (
        tester,
      ) async {
        double numberSize() => tester.getSize(find.text('1.105')).height;
        await pumpIy(
          tester,
          _bar(1000, 105, badge: const IyStreakBadge(streak: 6)),
          palette: palette,
          reduceMotion: true,
        );
        final normal = numberSize();
        await pumpIy(
          tester,
          _bar(1000, 105, badge: const IyStreakBadge(streak: 6)),
          palette: palette,
          textScale: 2,
          reduceMotion: true,
        );
        expect(
          find.descendant(
            of: find.byType(IyScoreBar),
            matching: find.byType(FittedBox),
          ),
          findsNothing,
        );
        // Metin ölçeğiyle büyür, geri küçültülmez.
        expect(numberSize(), greaterThan(normal * 1.5));
        expect(tester.takeException(), isNull);
      });

      testWidgets('1.6 metin ölçeğinde taşma yok', (tester) async {
        await pumpIy(
          tester,
          _bar(1000, 105, badge: const IyStreakBadge(streak: 6)),
          palette: palette,
          textScale: 1.6,
          reduceMotion: true,
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  goldenMatrix('iy_score_bar/states', (context) => const _States());

  goldenMatrix(
    'iy_score_bar/reduce_transparency',
    (context) => const _States(),
    reduceTransparency: true,
  );

  // Hareket açık, oturmuş durum (nefes ışıması bir ara anda).
  goldenMatrix(
    'iy_score_bar/motion',
    (context) => const _States(),
    reduceMotion: false,
    beforeCapture: (tester) async {
      await tester.pump(const Duration(milliseconds: 600));
    },
  );

  // 1050 → 1141: renk cephesi yarı yolda (yeniden dolma yok).
  goldenMatrix(
    'iy_score_bar/overflow_shift',
    (context) => const IyScene(children: [_ShiftDemo()]),
    size: const Size(390, 260),
    reduceMotion: false,
    beforeCapture: (tester) async {
      await tester.pump(); // güncelleme
      await tester.pump(const Duration(milliseconds: 600));
    },
  );

  goldenMatrix(
    'iy_score_bar/drop_mid',
    (context) => const IyScene(
      children: [
        ScoreCard(
          child: IyScoreBar(
            rawScore: 367,
            streakBonus: 9,
            capacity: 1000,
            pendingDrop: 9,
            badge: IyStreakBadge(streak: 4),
          ),
        ),
      ],
    ),
    size: const Size(390, 260),
    reduceMotion: false,
    beforeCapture: (tester) async {
      await tester.pump(); // ölçüm
      await tester.pump(const Duration(milliseconds: 350));
    },
  );

  // Eksi ham puan (karar 11): ham −20 + bonus 15 → bar boş, sayı 0; ham −40 +
  // bonus 60 → ham katman yok, yalnız 20 puanlık bonus.
  goldenMatrix(
    'iy_score_bar/negative_raw',
    (context) => const _NegativeStates(),
  );

  // "Doldu!" anı: toplam 960 → 1000, dolgu uca ulaşınca ışık süpürmesi
  // (fullSweep) bir kez; kare süpürmenin ortasında.
  goldenMatrix(
    'iy_score_bar/filled_sweep',
    (context) => const IyScene(children: [_FillDemo()]),
    size: const Size(390, 260),
    reduceMotion: false,
    beforeCapture: (tester) async {
      await tester.pump(); // güncelleme
      // 700 ms dolum + 350 ms süpürme.
      await tester.pump(const Duration(milliseconds: 1050));
    },
  );
}

/// Eksi ham puanlı iki durum (karar 11).
class _NegativeStates extends StatelessWidget {
  const _NegativeStates();

  @override
  Widget build(BuildContext context) => const IyScene(
    gap: 20,
    children: [
      // Toplam 0: iki katman da boş, sayı 0.
      ScoreCard(
        child: IyScoreBar(rawScore: -20, streakBonus: 15, capacity: 1000),
      ),
      // Toplam 20: yalnız bonus katmanı.
      ScoreCard(
        child: IyScoreBar(
          rawScore: -40,
          streakBonus: 60,
          capacity: 1000,
          badge: IyStreakBadge(streak: 3),
        ),
      ),
    ],
  );
}

/// İlk kareden sonra toplamı 960'tan tam 1000'e (kapasite) çıkaran bar.
class _FillDemo extends StatefulWidget {
  const _FillDemo();

  @override
  State<_FillDemo> createState() => _FillDemoState();
}

class _FillDemoState extends State<_FillDemo> {
  int _raw = 900;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _raw = 940);
    });
  }

  @override
  Widget build(BuildContext context) => ScoreCard(
    child: IyScoreBar(
      rawScore: _raw,
      streakBonus: 60,
      capacity: 1000,
      badge: const IyStreakBadge(streak: 6),
    ),
  );
}

/// Golden durumları: normal, bonuslu, dolu, taşma, büyük taşma.
class _States extends StatelessWidget {
  const _States();

  @override
  Widget build(BuildContext context) => const IyScene(
    gap: 20,
    children: [
      // Normal: yalnız ham puan.
      ScoreCard(
        child: IyScoreBar(rawScore: 450, streakBonus: 0, capacity: 1000),
      ),
      // Bonuslu.
      ScoreCard(
        child: IyScoreBar(
          rawScore: 450,
          streakBonus: 120,
          capacity: 1000,
          badge: IyStreakBadge(streak: 3),
        ),
      ),
      // Dolu: toplam = kapasite.
      ScoreCard(
        child: IyScoreBar(
          rawScore: 1000,
          streakBonus: 0,
          capacity: 1000,
          badge: IyStreakBadge(streak: 5),
        ),
      ),
      // Taşma: örnek C (1000 + 105).
      ScoreCard(
        child: IyScoreBar(
          rawScore: 1000,
          streakBonus: 105,
          capacity: 1000,
          badge: IyStreakBadge(streak: 10),
        ),
      ),
      // Büyük taşma (1141 / 1000).
      ScoreCard(
        child: IyScoreBar(
          rawScore: 1000,
          streakBonus: 141,
          capacity: 1000,
          badge: IyStreakBadge(streak: 10),
        ),
      ),
    ],
  );
}

/// İlk kareden sonra 1050'den 1141'e çıkan bar.
class _ShiftDemo extends StatefulWidget {
  const _ShiftDemo();

  @override
  State<_ShiftDemo> createState() => _ShiftDemoState();
}

class _ShiftDemoState extends State<_ShiftDemo> {
  int _bonus = 50;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _bonus = 141);
    });
  }

  @override
  Widget build(BuildContext context) => ScoreCard(
    child: IyScoreBar(
      rawScore: 1000,
      streakBonus: _bonus,
      capacity: 1000,
      badge: const IyStreakBadge(streak: 10),
    ),
  );
}

/// Rozetsiz, ham puanı dışarıdan yükseltilebilen bar (saat sayımı için).
class _HostNoBadge extends StatefulWidget {
  const _HostNoBadge({required this.raw});

  final int raw;

  @override
  State<_HostNoBadge> createState() => _HostNoBadgeState();
}

class _HostNoBadgeState extends State<_HostNoBadge> {
  late int _raw = widget.raw;

  void raise(int raw) => setState(() => _raw = raw);

  @override
  Widget build(BuildContext context) => _bar(_raw, 0);
}

/// İki opak renk arasındaki CIE76 renk farkı (sRGB → Lab, D65).
double _deltaE(Color a, Color b) {
  List<double> lab(Color c) {
    double lin(double v) =>
        v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4) as double;
    final r = lin(c.r), g = lin(c.g), bl = lin(c.b);
    final x = (0.4124 * r + 0.3576 * g + 0.1805 * bl) / 0.95047;
    final y = 0.2126 * r + 0.7152 * g + 0.0722 * bl;
    final z = (0.0193 * r + 0.1192 * g + 0.9505 * bl) / 1.08883;
    double f(double t) =>
        t > 0.008856 ? math.pow(t, 1 / 3) as double : 7.787 * t + 16 / 116;
    return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
  }

  final p = lab(a), q = lab(b);
  return math.sqrt(
    math.pow(p[0] - q[0], 2) +
        math.pow(p[1] - q[1], 2) +
        math.pow(p[2] - q[2], 2),
  );
}
