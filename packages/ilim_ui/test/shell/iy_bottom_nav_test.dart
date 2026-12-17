import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

void main() {
  for (final palette in allPalettes) {
    group('IyBottomNav · ${palette.name}', () {
      testWidgets('üç hedef: Ana sayfa, Sıralama, Profil', (tester) async {
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.bottomCenter,
            child: IyBottomNav(
              current: IyNavDestination.home,
              onSelected: (_) {},
            ),
          ),
          palette: palette,
        );
        expect(find.text('Ana sayfa'), findsOneWidget);
        expect(find.text('Sıralama'), findsOneWidget);
        expect(find.text('Profil'), findsOneWidget);
      });

      testWidgets('dokunma hedefleri en az 48 dp, seçim bildirilir', (
        tester,
      ) async {
        IyNavDestination? picked;
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.bottomCenter,
            child: IyBottomNav(
              current: IyNavDestination.home,
              onSelected: (d) => picked = d,
            ),
          ),
          palette: palette,
        );
        expectMinTarget(tester);
        await tester.tap(find.text('Sıralama'));
        expect(picked, IyNavDestination.leaderboard);
        await tester.tap(find.text('Profil'));
        expect(picked, IyNavDestination.profile);
      });

      testWidgets('seçili hedef Semantics.selected, diğerleri değil', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.bottomCenter,
            child: IyBottomNav(
              current: IyNavDestination.leaderboard,
              onSelected: (_) {},
            ),
          ),
          palette: palette,
        );
        SemanticsData data(String label) => tester
            .getSemantics(find.bySemanticsLabel(label))
            .getSemanticsData();
        expect(data('Sıralama').flagsCollection.isSelected, Tristate.isTrue);
        expect(data('Ana sayfa').flagsCollection.isSelected, Tristate.isFalse);
        expect(data('Profil').flagsCollection.isButton, isTrue);
        handle.dispose();
      });

      testWidgets('metin ölçeği 1.6\'da taşma yok', (tester) async {
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.bottomCenter,
            child: IyBottomNav(
              current: IyNavDestination.profile,
              onSelected: (_) {},
            ),
          ),
          palette: palette,
          textScale: 1.6,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'metin ölçeği 2.0, dar ekranda (312 dp): taşma yok, etiketler tam, '
        'hedefler 48 dp ve dokunulabilir',
        (tester) async {
          IyNavDestination? picked;
          await pumpIy(
            tester,
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: IyBottomNav(
                  current: IyNavDestination.home,
                  onSelected: (d) => picked = d,
                ),
              ),
            ),
            palette: palette,
            textScale: 2,
            size: const Size(360, 800),
          );
          expect(tester.takeException(), isNull);
          final bar = tester.getRect(find.byType(IyBottomNav));
          for (final label in ['Ana sayfa', 'Sıralama', 'Profil']) {
            final text = tester.getRect(find.text(label));
            expect(
              bar.left <= text.left && text.right <= bar.right,
              isTrue,
              reason: '$label çubuğun içinde',
            );
            final paragraph = tester.renderObject<RenderParagraph>(
              find.text(label),
            );
            expect(paragraph.didExceedMaxLines, isFalse, reason: label);
          }
          expectMinTarget(tester);
          await tester.tap(find.text('Profil'));
          expect(picked, IyNavDestination.profile);
        },
      );

      testWidgets('sığdığında küçültülmez (metin ölçeği 1.0)', (tester) async {
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.bottomCenter,
            child: IyBottomNav(
              current: IyNavDestination.home,
              onSelected: (_) {},
            ),
          ),
          palette: palette,
        );
        final fitted = tester.renderObject<RenderFittedBox>(
          find.descendant(
            of: find.byType(IyBottomNav),
            matching: find.byType(FittedBox),
          ),
        );
        final child = fitted.child!;
        expect(child.size.width, fitted.size.width);
      });
    });
  }

  goldenMatrix('iy_bottom_nav', (context) {
    return IyScene(
      children: [
        for (final d in IyNavDestination.values)
          IyBottomNav(current: d, onSelected: (_) {}),
      ],
    );
  });
}
