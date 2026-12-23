import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/round_expectations.dart';
import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Tur bilgi alanı (geri sayımda puan barının yerinde; tuvalde yok,
/// türetildi): en çok üç kısa satır, Oyun'da beyaz 3B kart, Cam'da soluk
/// cam, Modern'de kartsız ince çizgili bölüm. Metinler ekranın ARB'sinden
/// gelir; burada kukla metinler kullanılır (dinî içerik yok).
const _size = Size(390, 320);

const _lines = [
  IyRoundInfoLine(
    glyph: IyGlyph.clockSimple,
    text: 'Kukla bilgi satırı bir: süre ve puan kuralı burada yazar.',
  ),
  IyRoundInfoLine(glyph: IyGlyph.book, text: 'Kukla bilgi satırı iki.'),
  IyRoundInfoLine(glyph: IyGlyph.flame, text: 'Kukla bilgi satırı üç.'),
];

Widget _info({List<IyRoundInfoLine> lines = _lines}) => Padding(
  padding: const EdgeInsets.all(20),
  child: Align(
    alignment: Alignment.bottomCenter,
    child: IyRoundInfo(lines: lines),
  ),
);

void main() {
  test('1–3 satır', () {
    expect(() => IyRoundInfo(lines: const []), throwsAssertionError);
    expect(
      () => IyRoundInfo(lines: [..._lines, _lines.first]),
      throwsAssertionError,
    );
  });

  for (final palette in allPalettes) {
    group('IyRoundInfo · ${palette.name}', () {
      testWidgets('bütün satırlar sırayla görünür; genişliği doldurur', (
        tester,
      ) async {
        await pumpIy(tester, _info(), palette: palette, size: _size);
        final tops = [
          for (final line in _lines) tester.getRect(find.text(line.text)).top,
        ];
        expect(tops, orderedEquals([...tops]..sort()));
        expect(
          tester.getSize(find.byType(IyRoundInfo)).width,
          _size.width - 40,
        );
      });

      testWidgets('ekran okuyucu tek blok olarak okur; simgeler okunmaz', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(tester, _info(), palette: palette, size: _size);
        final node = tester.getSemantics(find.byType(IyRoundInfo));
        expect(node.label, _lines.map((l) => l.text).join('\n'));
        var children = 0;
        node.visitChildren((_) {
          children++;
          return true;
        });
        expect(children, 0, reason: 'satırlar ayrı düğüm değil');
        handle.dispose();
      });

      testWidgets('×1.6: satırlar sarar, alan büyür, taşma yok', (
        tester,
      ) async {
        await pumpIy(tester, _info(), palette: palette, size: _size);
        final small = tester.getSize(find.byType(IyRoundInfo)).height;
        await pumpIy(
          tester,
          _info(),
          palette: palette,
          size: _size,
          textScale: 1.6,
        );
        expect(tester.takeException(), isNull);
        final info = tester.getRect(find.byType(IyRoundInfo));
        expect(info.height, greaterThan(small));
        for (final line in _lines) {
          final text = tester.getRect(find.text(line.text));
          expect(info.contains(text.topLeft), isTrue);
          expect(info.contains(text.bottomRight - const Offset(1, 1)), isTrue);
          expect(tester.widget<Text>(find.text(line.text)).maxLines, isNull);
        }
      });

      testWidgets('animasyon yok (hareketi azalt kapalıyken de)', (
        tester,
      ) async {
        await pumpIy(tester, _info(), palette: palette, size: _size);
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('yüzey: Oyun ve Cam yüzeyli, Modern kartsız', (tester) async {
        await pumpIy(tester, _info(), palette: palette, size: _size);
        expect(
          find.descendant(
            of: find.byType(IyRoundInfo),
            matching: find.byType(IySurface),
          ),
          palette == IyPalette.modern ? findsNothing : findsOneWidget,
        );
      });

      for (final scale in [1.0, 1.6]) {
        testWidgets('×$scale: metin kontrastı ≥ 4.5:1', (tester) async {
          final c = IyColors.forPalette(palette);
          await pumpIy(
            tester,
            ColoredBox(color: c.bgMid, child: _info()),
            palette: palette,
            size: _size,
            textScale: scale,
            reduceMotion: true,
          );
          await tester.pump();
          final data = await captureScreen(tester);
          final rects = [
            for (final line in _lines) tester.getRect(find.text(line.text)),
          ];
          for (var i = 0; i < _lines.length; i++) {
            final finder = find.text(_lines[i].text);
            final worst = worstRingContrast(
              data,
              _size.width.round(),
              _size.height.round(),
              rects[i],
              textColorOf(tester, finder),
              exclude: [
                for (var j = 0; j < rects.length; j++)
                  if (j != i) rects[j],
              ],
            );
            expect(
              worst,
              greaterThanOrEqualTo(kBodyContrast),
              reason: 'satır $i: ${worst.toStringAsFixed(2)}:1',
            );
          }
        });
      }
    });
  }

  goldenMatrix(
    'iy_round_info/three_lines',
    (context) => IyScene(
      children: [
        const SizedBox(height: 120),
        IyRoundInfo(lines: _lines),
      ],
    ),
    size: _size,
  );
  goldenMatrix(
    'iy_round_info/one_line',
    (context) => IyScene(
      children: [
        const SizedBox(height: 180),
        IyRoundInfo(lines: [_lines.first]),
      ],
    ),
    size: _size,
  );
}
