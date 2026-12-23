import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

const _avatar = BuiltInAvatar(AvatarId.kizSacli);

Widget _list() => IySurface(
  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 4; i++)
        IyLeaderRow(
          rank: i + 1,
          name: const [
            'Sabırlı Arı',
            'Neşeli Güvercin',
            'Cesur Kartal',
            'Vefalı Bülbül',
          ][i],
          value: const ['4.820', '4.515', '4.270', '3.415'][i],
          detail: 'Filiz · ${52 - i * 4} tur',
          avatar: _avatar,
          showDivider: i < 3,
        ),
    ],
  ),
);

Widget _me() => const IyLeaderRow(
  rank: 14,
  name: 'Sevimli Kumru',
  value: '2.610',
  detail: 'Bu hafta 21 tur',
  avatar: BuiltInAvatar(AvatarId.amblemHatem),
  isMe: true,
);

void main() {
  for (final palette in allPalettes) {
    group('IyLeaderRow · ${palette.name}', () {
      testWidgets('ad, ikinci satır, değer ve sıra görünür', (tester) async {
        await pumpIy(
          tester,
          const Align(
            alignment: Alignment.topCenter,
            child: IyLeaderRow(
              rank: 4,
              name: 'Vefalı Bülbül',
              value: '3.415',
              detail: 'Filiz · 35 tur',
              avatar: _avatar,
            ),
          ),
          palette: palette,
        );
        expect(find.text('Vefalı Bülbül'), findsOneWidget);
        expect(find.text('Filiz · 35 tur'), findsOneWidget);
        expect(find.text('3.415'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        final shell = IyShellLook.forPalette(palette);
        expect(
          tester.getSize(find.byType(IyLeaderRow)).height,
          greaterThanOrEqualTo(shell.rowMinHeight),
        );
      });

      testWidgets('kendi satırı "(sen)" ("(siz)" Modern) ve #sıra gösterir', (
        tester,
      ) async {
        await pumpIy(
          tester,
          Align(alignment: Alignment.topCenter, child: _me()),
          palette: palette,
        );
        final suffix = palette == IyPalette.modern ? '(siz)' : '(sen)';
        expect(find.text('Sevimli Kumru $suffix'), findsOneWidget);
        expect(find.text('#14'), findsOneWidget);
        final shell = IyShellLook.forPalette(palette);
        expect(
          tester.getSize(find.byType(IyLeaderRow)).height,
          greaterThanOrEqualTo(shell.meMinHeight),
        );
      });

      testWidgets('ekran okuyucu satırı tek etiketle okur', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          const Align(
            alignment: Alignment.topCenter,
            child: IyLeaderRow(
              rank: 2,
              name: 'Cesur Kartal',
              value: '4.270',
              detail: 'Filiz · 44 tur',
              avatar: _avatar,
            ),
          ),
          palette: palette,
        );
        expect(
          find.bySemanticsLabel('2. sıra, Cesur Kartal, 4.270, Filiz · 44 tur'),
          findsOneWidget,
        );
        handle.dispose();
      });

      testWidgets('metin ölçeği 1.6\'da taşma yok', (tester) async {
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [_list(), _me()],
            ),
          ),
          palette: palette,
          textScale: 1.6,
        );
        expect(tester.takeException(), isNull);
      });

      for (final scale in [1.6, 2.0]) {
        testWidgets(
          'metin ölçeği $scale, dar ekran (360 dp): sözcükler bölünmez, '
          'metin satır kenarlarına yaslanmaz',
          (tester) async {
            await pumpIy(
              tester,
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [_list(), _me()],
                  ),
                ),
              ),
              palette: palette,
              textScale: scale,
              size: const Size(360, 1400),
            );
            expect(tester.takeException(), isNull);
            final gap = IyTheme.of(
              tester.element(find.byType(IyLeaderRow).first),
            ).spacing.xs;
            for (final row in find.byType(IyLeaderRow).evaluate()) {
              final rowRect = tester.getRect(find.byWidget(row.widget));
              final texts = find.descendant(
                of: find.byWidget(row.widget),
                matching: find.byType(RichText),
              );
              for (final e in texts.evaluate()) {
                final paragraph = e.renderObject! as RenderParagraph;
                final text = paragraph.text.toPlainText();
                // Her sözcük kendi satırına sığar: sözcük ortasından bölünme
                // olmaz.
                for (final word in text.split(' ')) {
                  final painter = TextPainter(
                    text: TextSpan(text: word, style: paragraph.text.style),
                    textDirection: TextDirection.ltr,
                    textScaler: paragraph.textScaler,
                  )..layout();
                  expect(
                    painter.width,
                    lessThanOrEqualTo(paragraph.constraints.maxWidth + 0.01),
                    reason: '"$word" ($text)',
                  );
                  painter.dispose();
                }
                final r = tester.getRect(
                  find.byElementPredicate((x) => x == e),
                );
                expect(r.top, greaterThanOrEqualTo(rowRect.top + gap - 0.01));
                expect(
                  r.bottom,
                  lessThanOrEqualTo(rowRect.bottom - gap + 0.01),
                  reason: '"$text" alt kenara yaslanmaz',
                );
              }
            }
          },
        );
      }
    });
  }

  testWidgets('Modern: ilk üç sıra madalya rozetli, dördüncü değil', (
    tester,
  ) async {
    await pumpIy(
      tester,
      Align(alignment: Alignment.topCenter, child: _list()),
      palette: IyPalette.modern,
    );
    final shell = IyShellLook.forPalette(IyPalette.modern);
    final colors = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.shape == BoxShape.circle && d.color != null)
        .map((d) => d.color)
        .toList();
    expect(colors, contains(shell.medal1Face));
    expect(colors, contains(shell.medal2Face));
    expect(colors, contains(shell.medal3Face));
  });

  goldenMatrix(
    'iy_leader_row',
    (context) => IyScene(children: [_list(), _me()]),
  );
}
