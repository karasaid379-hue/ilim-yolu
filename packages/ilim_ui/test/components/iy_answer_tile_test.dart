import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

Widget _tile({
  IyAnswerState state = IyAnswerState.idle,
  bool reading = false,
  VoidCallback? onPressed,
  String letter = 'A',
  String label = '5',
  int index = 0,
}) => IyAnswerTile(
  letter: letter,
  label: label,
  index: index,
  state: state,
  reading: reading,
  onPressed: onPressed ?? () {},
);

List<Widget> _fiveStates() => [
  _tile(letter: 'A', label: 'Boşta: günde beş vakit', index: 0),
  _tile(
    letter: 'B',
    label: 'Doğru: günde beş vakit',
    index: 1,
    state: IyAnswerState.correct,
  ),
  _tile(
    letter: 'C',
    label: 'Yanlış: günde üç vakit',
    index: 2,
    state: IyAnswerState.wrong,
  ),
  _tile(
    letter: 'D',
    label: 'Doğruyu göster: beş',
    index: 3,
    state: IyAnswerState.reveal,
  ),
  _tile(letter: 'A', label: 'Sönük: altı', state: IyAnswerState.dim),
  _tile(letter: 'B', label: 'Okuma süresi: yedi', reading: true, index: 1),
];

void main() {
  for (final palette in allPalettes) {
    group('IyAnswerTile · ${palette.name}', () {
      testWidgets(
        'beş durum ve okuma: her biri en az 56 dp (ölçek 1.0 ve 1.6)',
        (tester) async {
          for (final scale in [1.0, 1.6]) {
            await pumpIy(
              tester,
              Column(children: _fiveStates()),
              palette: palette,
              textScale: scale,
              size: const Size(390, 1500),
              reduceMotion: true,
            );
            expect(tester.takeException(), isNull);
            final tiles = find.byType(IyAnswerTile);
            expect(tiles, findsNWidgets(6));
            for (var i = 0; i < 6; i++) {
              expect(
                tester.getSize(tiles.at(i)).height,
                greaterThanOrEqualTo(56),
                reason: 'durum $i ×$scale',
              );
            }
          }
          expect(
            IyComponents.forPalette(palette).answerHeight,
            greaterThanOrEqualTo(56),
          );
        },
      );

      testWidgets('sonuç durumlarında kutu yerleşim genişliğinde kalır '
          '(yan boşluğa taşmaz)', (tester) async {
        for (final state in IyAnswerState.values) {
          await pumpIy(
            tester,
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(width: 300, child: _tile(state: state)),
              ),
            ),
            palette: palette,
            reduceMotion: true,
          );
          final face = find.descendant(
            of: find.byType(IyAnswerTile),
            matching: switch (palette) {
              IyPalette.oyun => find.byType(IyDepth),
              IyPalette.modern => find.byType(AnimatedContainer),
              _ => find.byType(IyGlassPane),
            },
          );
          final rect = tester.getRect(face.first);
          expect(rect.left, closeTo(20, 0.01), reason: state.name);
          expect(rect.width, closeTo(300, 0.01), reason: state.name);
        }
      });

      if (palette.isCam) {
        testWidgets('doğru ve yanlış şık buzlu cam: yarı saydam degrade ve '
            'üst ışık (boşta ve doğruyu göster gibi)', (tester) async {
          final comp = IyComponents.forPalette(palette);
          for (final (name, look) in [
            ('doğru', comp.answerCorrect),
            ('yanlış', comp.answerWrong),
            ('doğruyu göster', comp.answerReveal),
            ('boşta', comp.answerIdle),
          ]) {
            expect(look.fill.a, lessThan(1), reason: name);
            expect(look.fillEnd.a, lessThan(1), reason: name);
            expect(look.highlight.a, greaterThan(0), reason: name);
          }
          await pumpIy(
            tester,
            _tile(state: IyAnswerState.correct),
            palette: palette,
            reduceMotion: true,
          );
          final pane = tester.widget<IyGlassPane>(
            find.descendant(
              of: find.byType(IyAnswerTile),
              matching: find.byType(IyGlassPane),
            ),
          );
          expect(pane.fillTop.a, lessThan(1));
          expect(pane.fillBottom.a, lessThan(1));
        });
      }

      testWidgets('ekran okuyucu etiketi "A şıkkı: 5"', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(tester, _tile(), palette: palette);
        final data = semanticsOf(tester, find.byType(IyAnswerTile));
        expect(data.label, 'A şıkkı: 5');
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        handle.dispose();
      });

      testWidgets('sonuç durumlarında etiket sonucu da söyler', (tester) async {
        final handle = tester.ensureSemantics();
        final expected = {
          IyAnswerState.correct: 'A şıkkı: 5, doğru cevap',
          IyAnswerState.wrong: 'A şıkkı: 5, yanlış cevap',
          IyAnswerState.reveal: 'A şıkkı: 5, doğru şık',
          IyAnswerState.dim: 'A şıkkı: 5',
        };
        for (final e in expected.entries) {
          await pumpIy(
            tester,
            _tile(state: e.key),
            palette: palette,
            reduceMotion: true,
          );
          expect(
            semanticsOf(tester, find.byType(IyAnswerTile)).label,
            e.value,
            reason: e.key.name,
          );
        }
        handle.dispose();
      });

      testWidgets('yalnızca boşta ve okuma dışında dokunulabilir', (
        tester,
      ) async {
        var taps = 0;
        for (final entry in {
          IyAnswerState.idle: true,
          IyAnswerState.correct: false,
          IyAnswerState.wrong: false,
          IyAnswerState.reveal: false,
          IyAnswerState.dim: false,
        }.entries) {
          taps = 0;
          await pumpIy(
            tester,
            _tile(state: entry.key, onPressed: () => taps++),
            palette: palette,
            reduceMotion: true,
          );
          await tester.tap(find.byType(IyAnswerTile), warnIfMissed: false);
          expect(taps, entry.value ? 1 : 0, reason: entry.key.name);
        }
        await pumpIy(
          tester,
          _tile(reading: true, onPressed: () => taps++),
          palette: palette,
          reduceMotion: true,
        );
        taps = 0;
        await tester.tap(find.byType(IyAnswerTile), warnIfMissed: false);
        expect(taps, 0);
      });

      testWidgets('doğru ve yanlış yalnızca renkle verilmez: simge de var', (
        tester,
      ) async {
        await pumpIy(
          tester,
          Column(
            children: [
              _tile(state: IyAnswerState.correct),
              _tile(state: IyAnswerState.wrong),
              _tile(state: IyAnswerState.reveal),
              _tile(),
            ],
          ),
          palette: palette,
          reduceMotion: true,
          size: const Size(390, 700),
        );
        Finder glyph(IyGlyph g) =>
            find.byWidgetPredicate((w) => w is IyGlyphIcon && w.glyph == g);
        expect(glyph(IyGlyph.check), findsNWidgets(2));
        expect(glyph(IyGlyph.close), findsOneWidget);
      });

      testWidgets(
        'okuma süresinde ve sönükken saydamlık tokendan: dolgu ayrı, metin ayrı',
        (tester) async {
          final comp = IyComponents.forPalette(palette);
          Color labelColor() => tester
              .widget<Text>(
                find.descendant(
                  of: find.byType(IyAnswerTile),
                  matching: find.text('5'),
                ),
              )
              .style!
              .color!;
          Color fillColor() {
            final box = tester.widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(IyAnswerTile),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            );
            final deco = box.decoration as BoxDecoration;
            return deco.color ?? deco.gradient!.colors.first;
          }

          // Okuma süresi: boşta görünümü, okuma saydamlıklarıyla.
          await pumpIy(tester, _tile(reading: true), palette: palette);
          // Açılış animasyonu için bir Opacity sarmalayıcı olabilir, ama
          // okuma/sönük saydamlığı onunla verilmez (değeri 1.0 kalır).
          expect(
            find.descendant(
              of: find.byType(IyAnswerTile),
              matching: find.byWidgetPredicate(
                (w) => w is Opacity && w.opacity != 1.0,
              ),
            ),
            findsNothing,
            reason: 'saydamlık Opacity ile değil renk alfasıyla verilir',
          );
          final idle = comp.answerIdle;
          expect(
            labelColor().a,
            closeTo(idle.text.a * comp.readingTextOpacity, 0.01),
          );
          expect(
            fillColor().a,
            closeTo(idle.fill.a * comp.readingOpacity, 0.01),
          );

          // Sönük şık.
          await pumpIy(
            tester,
            _tile(state: IyAnswerState.dim),
            palette: palette,
            reduceMotion: true,
          );
          final dim = comp.answerDim;
          expect(
            labelColor().a,
            closeTo(dim.text.a * comp.dimTextOpacity, 0.01),
          );
          expect(fillColor().a, closeTo(dim.fill.a * comp.dimOpacity, 0.01));
          // Metin dolgudan az sönük çizilir (kontrast için).
          expect(comp.dimTextOpacity, greaterThanOrEqualTo(comp.dimOpacity));
          expect(
            comp.readingTextOpacity,
            greaterThanOrEqualTo(comp.readingOpacity),
          );
        },
      );
    });
  }

  group('yanlış cevapta sallanma', () {
    var restX = 0.0;
    Future<double> dxAt(
      WidgetTester tester,
      IyPalette palette, {
      required bool reduce,
      required Duration at,
    }) async {
      Widget app(IyAnswerState s) => Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 300, child: _tile(state: s)),
      );
      await pumpIy(
        tester,
        app(IyAnswerState.idle),
        palette: palette,
        reduceMotion: reduce,
      );
      final rest = tester.getTopLeft(find.text('5')).dx;
      restX = rest;
      // Aynı ağaçta durumu değiştir.
      await tester.pumpWidget(
        _rebuild(tester, app(IyAnswerState.wrong), palette, reduce),
      );
      await tester.pump(at);
      return tester.getTopLeft(find.text('5')).dx - rest;
    }

    for (final palette in allPalettes) {
      testWidgets('${palette.name}: hareket açıkken yatayda oynar', (
        tester,
      ) async {
        final dx = await dxAt(
          tester,
          palette,
          reduce: false,
          at: const Duration(milliseconds: 90),
        );
        expect(dx.abs(), greaterThan(0.5));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.hasRunningAnimations, isFalse);
        // Hareket bitince yerine oturur.
        expect(tester.getTopLeft(find.text('5')).dx, closeTo(restX, 0.01));
      });

      testWidgets('${palette.name}: hareketi azaltta sallanma yok', (
        tester,
      ) async {
        final dx = await dxAt(
          tester,
          palette,
          reduce: true,
          at: const Duration(milliseconds: 90),
        );
        expect(dx, 0);
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets(
        '${palette.name}: platform hareketi azaltında da sallanma yok',
        (tester) async {
          Widget app(IyAnswerState s) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 300, child: _tile(state: s)),
          );
          await pumpIy(
            tester,
            app(IyAnswerState.idle),
            palette: palette,
            disableAnimations: true,
          );
          final rest = tester.getTopLeft(find.text('5')).dx;
          await tester.pumpWidget(
            _rebuild(
              tester,
              app(IyAnswerState.wrong),
              palette,
              false,
              disableAnimations: true,
            ),
          );
          await tester.pump(const Duration(milliseconds: 90));
          expect(tester.getTopLeft(find.text('5')).dx, rest);
        },
      );
    }
  });

  goldenMatrix(
    'iy_answer_tile',
    (context) => IyScene(gap: 10, children: _fiveStates()),
    size: const Size(390, 900),
  );
}

/// [pumpIy] ağacı sıfırladığı için, aynı ağaçta durum değişimi sınanırken
/// aynı sarmalayıcılarla yeniden kurulur.
Widget _rebuild(
  WidgetTester tester,
  Widget child,
  IyPalette palette,
  bool reduce, {
  bool disableAnimations = false,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  // Aynı ThemeData örneği: yoksa AnimatedTheme 200 ms geçiş başlatır.
  theme: tester.widget<MaterialApp>(find.byType(MaterialApp)).theme,
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
    child: c!,
  ),
  home: IyVisualSettings(
    reduceMotion: reduce,
    camBrightness: palette == IyPalette.camDay
        ? Brightness.light
        : Brightness.dark,
    child: Material(type: MaterialType.transparency, child: child),
  ),
);
