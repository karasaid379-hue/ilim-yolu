import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

void main() {
  for (final palette in allPalettes) {
    group('IyAvatarPicker · ${palette.name}', () {
      testWidgets('Karakter sekmesi 10, Amblem sekmesi 6 avatar gösterir', (
        tester,
      ) async {
        await pumpIy(
          tester,
          IyAvatarPicker(selected: null, onSelected: (_) {}),
          palette: palette,
        );
        expect(find.byType(IyAvatar), findsNWidgets(10));
        await tester.tap(find.text('Amblem'));
        await tester.pump();
        expect(find.byType(IyAvatar), findsNWidgets(6));
        await tester.tap(find.text('Karakter'));
        await tester.pump();
        expect(find.byType(IyAvatar), findsNWidgets(10));
      });

      testWidgets('seçili avatar amblemse Amblem sekmesi açılır', (
        tester,
      ) async {
        await pumpIy(
          tester,
          IyAvatarPicker(selected: AvatarId.amblemHilal, onSelected: (_) {}),
          palette: palette,
        );
        expect(find.byType(IyAvatar), findsNWidgets(6));
      });

      testWidgets('dokununca seçilen kimlik bildirilir', (tester) async {
        AvatarId? picked;
        await pumpIy(
          tester,
          IyAvatarPicker(selected: null, onSelected: (id) => picked = id),
          palette: palette,
        );
        await tester.tap(find.byType(IyAvatar).at(2));
        expect(picked, AvatarId.characters[2]);
      });

      testWidgets('seçim Semantics.selected ve onay işaretiyle bildirilir', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          IyAvatarPicker(selected: AvatarId.nine, onSelected: (_) {}),
          palette: palette,
        );
        final selected = tester
            .getSemantics(find.bySemanticsLabel('Nine'))
            .getSemanticsData();
        final other = tester
            .getSemantics(find.bySemanticsLabel('Dede'))
            .getSemanticsData();
        expect(selected.flagsCollection.isSelected, Tristate.isTrue);
        expect(selected.flagsCollection.isButton, isTrue);
        expect(other.flagsCollection.isSelected, Tristate.isFalse);
        // Renkten bağımsız ikinci ipucu: yalnızca seçili hücrede onay işareti.
        expect(
          find.descendant(
            of: find.ancestor(
              of: find.byType(IyAvatar).at(1),
              matching: find.byType(IyPressable),
            ),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.size.width < 30,
            ),
          ),
          findsWidgets,
        );
        handle.dispose();
      });

      testWidgets('her hücrenin dokunma hedefi en az 48 dp', (tester) async {
        await pumpIy(
          tester,
          IyAvatarPicker(selected: null, onSelected: (_) {}),
          palette: palette,
        );
        expectMinTarget(tester);
      });

      testWidgets('ek sekme yuvası Dal 1\'de gizli', (tester) async {
        await pumpIy(
          tester,
          IyAvatarPicker(selected: null, onSelected: (_) {}),
          palette: palette,
        );
        expect(find.text('Yapay zekâ'), findsNothing);
        expect(find.byType(IySegmented<int>), findsOneWidget);
        final seg = tester.widget<IySegmented<int>>(
          find.byType(IySegmented<int>),
        );
        expect(seg.segments, hasLength(2));
      });

      testWidgets('yuva null döndürürse de gizli kalır', (tester) async {
        await pumpIy(
          tester,
          IyAvatarPicker(
            selected: null,
            onSelected: (_) {},
            extraTabBuilder: (_) => null,
          ),
          palette: palette,
        );
        final seg = tester.widget<IySegmented<int>>(
          find.byType(IySegmented<int>),
        );
        expect(seg.segments, hasLength(2));
      });

      testWidgets('yuva doluysa üçüncü sekme görünür ve içeriğini çizer', (
        tester,
      ) async {
        await pumpIy(
          tester,
          IyAvatarPicker(
            selected: null,
            onSelected: (_) {},
            extraTabBuilder: (context) => IyAvatarExtraTab(
              label: 'Ek',
              builder: (context) => const Text('ek içerik'),
            ),
          ),
          palette: palette,
        );
        expect(find.text('Ek'), findsOneWidget);
        expect(find.text('ek içerik'), findsNothing);
        await tester.tap(find.text('Ek'));
        await tester.pump();
        expect(find.text('ek içerik'), findsOneWidget);
        expect(find.byType(IyAvatar), findsNothing);
        await tester.tap(find.text('Amblem'));
        await tester.pump();
        expect(find.text('ek içerik'), findsNothing);
        expect(find.byType(IyAvatar), findsNWidgets(6));
      });
    });
  }

  goldenMatrix(
    'iy_avatar_picker',
    (context) => IyScene(
      children: [
        IyAvatarPicker(selected: AvatarId.erkekKivircik, onSelected: (_) {}),
      ],
    ),
  );

  goldenMatrix(
    'iy_avatar_picker_emblem',
    (context) => IyScene(
      children: [
        IyAvatarPicker(selected: AvatarId.amblemKitap, onSelected: (_) {}),
      ],
    ),
  );
}
