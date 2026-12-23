import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

/// Yüksek kontrast paletinde temsili bileşenler: gerçek çizimde metin kontrastı
/// (Flutter `textContrastGuideline`), 2 dp kenar, doğru/yanlışın renk + ikon +
/// metinle verilmesi ve etiketler. Token düzeyindeki 7:1 / 4.5:1 / 3:1
/// ölçümleri `test/tokens/high_contrast_test.dart` içindedir.

Widget _tile(
  String letter,
  String label, {
  IyAnswerState state = IyAnswerState.idle,
  int index = 0,
}) => IyAnswerTile(
  letter: letter,
  label: label,
  index: index,
  state: state,
  onPressed: () {},
);

List<Widget> _answers() => [
  _tile('A', 'Boşta: günde beş vakit'),
  _tile('B', 'Doğru: günde beş vakit', state: IyAnswerState.correct, index: 1),
  _tile('C', 'Yanlış: günde üç vakit', state: IyAnswerState.wrong, index: 2),
  _tile('D', 'Doğruyu göster: beş', state: IyAnswerState.reveal, index: 3),
  _tile('A', 'Sönük: altı', state: IyAnswerState.dim),
  const IyFeedbackPill(kind: IyFeedbackKind.correct, points: 97),
  const IyFeedbackPill(kind: IyFeedbackKind.wrong),
  const IyFeedbackPill(kind: IyFeedbackKind.late),
];

List<Widget> _controls() => [
  IyButton(label: 'Başla', onPressed: () {}),
  IyButton(
    label: 'Ayarlar',
    variant: IyButtonVariant.secondary,
    onPressed: () {},
  ),
  IySegmented<int>(
    segments: const [
      IySegment(value: 0, label: 'Kolay'),
      IySegment(value: 1, label: 'Orta'),
      IySegment(value: 2, label: 'Zor'),
    ],
    selected: 1,
    onChanged: (_) {},
  ),
  const IyTimerBar(fraction: 0.6, secondsLeft: 6),
  const IyTimerBar(fraction: 0.2, secondsLeft: 2),
  IyChip(label: 'Namaz', selected: true, onChanged: (_) {}),
];

/// Bir bileşen sahnesi: şıklar, düğmeler, hap, segment, süre çubuğu, çip.
Widget _scene() => IyScene(gap: 10, children: [..._answers(), ..._controls()]);

/// [root] altındaki çerçeve kalınlıkları: `DecoratedBox` çerçeveleri ve cam
/// kenarları ([IyGlassRimPainter]).
List<double> _strokeWidths(WidgetTester tester, Finder root) {
  final widths = <double>[];
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: root, matching: find.byType(DecoratedBox)),
  )) {
    final d = box.decoration;
    if (d is BoxDecoration && d.border is Border) {
      final b = d.border! as Border;
      if (b.top.style != BorderStyle.none && b.top.color.a > 0) {
        widths.add(b.top.width);
      }
    }
  }
  for (final paint in tester.widgetList<CustomPaint>(
    find.descendant(of: root, matching: find.byType(CustomPaint)),
  )) {
    final p = paint.foregroundPainter;
    if (p is IyGlassRimPainter && p.rim.border.a > 0) widths.add(p.rim.width);
  }
  return widths;
}

void main() {
  for (final palette in allPalettes) {
    for (final scale in [1.0, 1.6]) {
      group('yüksek kontrast · ${palette.name} · ×$scale', () {
        testWidgets('metin kontrastı ve dokunma hedefleri', (tester) async {
          final handle = tester.ensureSemantics();
          await pumpIy(
            tester,
            _scene(),
            palette: palette,
            textScale: scale,
            highContrast: true,
            reduceMotion: true,
            size: const Size(390, 2600),
          );
          await tester.pump();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('çerçeveler en az 2 dp', (tester) async {
          await pumpIy(
            tester,
            _scene(),
            palette: palette,
            textScale: scale,
            highContrast: true,
            reduceMotion: true,
            size: const Size(390, 2600),
          );
          await tester.pump();
          // Her şık ve her geri bildirim hapı çerçevelidir ve çerçeve ≥ 2 dp.
          for (final type in [IyAnswerTile, IyFeedbackPill, IySegmented<int>]) {
            final tiles = find.byType(type);
            expect(tiles, findsWidgets, reason: type.toString());
            for (var i = 0; i < tiles.evaluate().length; i++) {
              final widths = _strokeWidths(tester, tiles.at(i));
              expect(
                widths,
                isNotEmpty,
                reason: '${type.toString()}[$i] çerçevesiz',
              );
              for (final w in widths) {
                expect(w, greaterThanOrEqualTo(2), reason: '$type[$i]');
              }
            }
          }
        });
      });
    }

    testWidgets('doğru ve yanlış renk + ikon + metinle verilir · '
        '${palette.name}', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpIy(
        tester,
        IyScene(
          children: [
            _tile('B', 'Doğru şık', state: IyAnswerState.correct, index: 1),
            _tile('C', 'Yanlış şık', state: IyAnswerState.wrong, index: 2),
            _tile('D', 'Gösterilen doğru', state: IyAnswerState.reveal),
            const IyFeedbackPill(kind: IyFeedbackKind.correct),
            const IyFeedbackPill(kind: IyFeedbackKind.wrong),
          ],
        ),
        palette: palette,
        highContrast: true,
        reduceMotion: true,
      );
      await tester.pump();
      // Renk tek başına taşıyıcı değildir: her durumda yan simge çizilir...
      final glyphs = find.byType(IyGlyphIcon);
      expect(glyphs, findsAtLeastNWidgets(5), reason: 'doğru/yanlış simgeleri');
      // ... ve durum metinle de anlatılır (ekran okuyucu etiketi ve görünür
      // metin).
      expect(
        find.text(palette == IyPalette.oyun ? 'DOĞRU!' : 'Doğru!'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('Doğru şık, doğru cevap')),
        findsWidgets,
      );
      expect(
        find.bySemanticsLabel(RegExp('Yanlış şık, yanlış cevap')),
        findsWidgets,
      );
      handle.dispose();
    });

    testWidgets('normal paletle yüksek kontrast farklıdır · ${palette.name}', (
      tester,
    ) async {
      late IyTheme normal, high;
      Widget probe(void Function(IyTheme) set) => Builder(
        builder: (context) {
          set(IyTheme.of(context));
          return const SizedBox();
        },
      );
      await pumpIy(tester, probe((t) => normal = t), palette: palette);
      await pumpIy(
        tester,
        probe((t) => high = t),
        palette: palette,
        highContrast: true,
      );
      expect(normal.highContrast, isFalse);
      expect(high.highContrast, isTrue);
      expect(high.palette, normal.palette);
      expect(high.hairline, 2);
      expect(normal.hairline, 1);
      expect(high.colors.border, isNot(normal.colors.border));
    });
  }

  group('A6 tur B: yüksek kontrast düzeltmeleri', () {
    // Cam'da parlama ve altlık kapalı (docs/06 §5).
    for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
      testWidgets('gölge: parlama ve kart gölgesi kapanır · ${palette.name}', (
        tester,
      ) async {
        late IyTheme normal, high;
        Widget probe(void Function(IyTheme) set) => Builder(
          builder: (context) {
            set(IyTheme.of(context));
            return const SizedBox();
          },
        );
        await pumpIy(tester, probe((t) => normal = t), palette: palette);
        await pumpIy(
          tester,
          probe((t) => high = t),
          palette: palette,
          highContrast: true,
        );
        expect(normal.shadows.tintedGlow, isNotEmpty);
        expect(normal.shadows.card, isNotEmpty);
        expect(high.shadows.tintedGlow, isEmpty);
        expect(high.shadows.card, isEmpty);
        expect(high.shadows.orbGlow, isEmpty);
      });

      testWidgets('seçili çipte onay işareti çizilir (yalnız yüksek '
          'kontrast) · ${palette.name}', (tester) async {
        Widget chip(bool selected) =>
            IyChip(label: 'Namaz', selected: selected, onChanged: (_) {});
        Finder checks() => find.byWidgetPredicate(
          (w) => w is IyGlyphIcon && w.glyph == IyGlyph.check,
        );
        await pumpIy(
          tester,
          chip(true),
          palette: palette,
          highContrast: true,
          reduceMotion: true,
        );
        expect(checks(), findsOneWidget);
        await pumpIy(
          tester,
          chip(false),
          palette: palette,
          highContrast: true,
          reduceMotion: true,
        );
        expect(checks(), findsNothing);
        await pumpIy(tester, chip(true), palette: palette, reduceMotion: true);
        expect(
          checks(),
          findsNothing,
          reason: 'normal Cam: seçili durum dolgu ve ışımayla',
        );
      });

      testWidgets('metin katmanı (scrim) yüksek kontrastta saydam · '
          '${palette.name}', (tester) async {
        late Color normal, high;
        Widget probe(void Function(Color) set) => Builder(
          builder: (context) {
            set(CamZeminTextScrim.colorOf(context));
            return const SizedBox();
          },
        );
        await pumpIy(tester, probe((c) => normal = c), palette: palette);
        await pumpIy(
          tester,
          probe((c) => high = c),
          palette: palette,
          highContrast: true,
        );
        if (palette == IyPalette.camNight) expect(normal.a, greaterThan(0));
        expect(high.a, 0);
      });
    }

    testWidgets('Oyun: süre izi çerçevesi zeminden ayrışır (beyaz, 2 dp)', (
      tester,
    ) async {
      await pumpIy(
        tester,
        const IyTimerBar(fraction: 0.6, secondsLeft: 6),
        palette: IyPalette.oyun,
        highContrast: true,
        reduceMotion: true,
      );
      final iy = IyTheme.of(tester.element(find.byType(IyTimerBar)));
      Border? border;
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(IyTimerBar),
          matching: find.byType(DecoratedBox),
        ),
      )) {
        final d = box.decoration;
        if (d is BoxDecoration && d.border is Border) {
          border = d.border! as Border;
          break;
        }
      }
      expect(border, isNotNull);
      expect(border!.top.color, iy.colors.onBackground);
      expect(border.top.width, 2);
      expect(
        contrastRatio(border.top.color, iy.colors.bgTop),
        greaterThanOrEqualTo(3),
      );
    });

    // Kilitli (cihaz ayarı açık) anahtar: yüksek kontrastta tam opaklık ve
    // kilit simgesi; normalde %50 soluk.
    for (final palette in allPalettes) {
      testWidgets('kilitli anahtar · ${palette.name}', (tester) async {
        Widget lockedSwitch() => const IySwitch(
          value: true,
          onChanged: null,
          locked: true,
          semanticLabel: 'Hareketi azalt',
        );
        Finder lock() => find.byWidgetPredicate(
          (w) => w is IyGlyphIcon && w.glyph == IyGlyph.lock,
        );
        double opacity(WidgetTester t) => t
            .widget<Opacity>(
              find
                  .descendant(
                    of: find.byType(IySwitch),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;

        await pumpIy(
          tester,
          lockedSwitch(),
          palette: palette,
          highContrast: true,
          reduceMotion: true,
        );
        expect(opacity(tester), 1);
        expect(lock(), findsOneWidget);

        await pumpIy(
          tester,
          lockedSwitch(),
          palette: palette,
          reduceMotion: true,
        );
        expect(opacity(tester), 0.5);
        expect(lock(), findsNothing);
      });
    }
  });

  // Yüksek kontrast görünümü (4 palet × ×1.0 / ×1.6). Normal görünümün
  // goldenlarına dokunmaz; yalnızca bu dosyanın yeni küçük goldenları.
  goldenMatrix(
    'high_contrast_answers',
    (_) => IyScene(gap: 10, children: _answers()),
    size: const Size(390, 760),
    highContrast: true,
  );
  goldenMatrix(
    'high_contrast_controls',
    (_) => IyScene(gap: 12, children: _controls()),
    size: const Size(390, 700),
    highContrast: true,
  );
}
