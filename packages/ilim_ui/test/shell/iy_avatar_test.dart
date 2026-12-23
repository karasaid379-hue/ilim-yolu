import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

Finder get _art => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is VectorArtPainter,
);

void main() {
  for (final palette in allPalettes) {
    group('IyAvatar · ${palette.name}', () {
      testWidgets('yerleşik avatar üretilmiş çiziciyi kullanır', (
        tester,
      ) async {
        await pumpIy(
          tester,
          const Center(
            child: IyAvatar(source: BuiltInAvatar(AvatarId.dede), size: 60),
          ),
          palette: palette,
        );
        expect(_art, findsOneWidget);
        final painter =
            (tester.widget(_art) as CustomPaint).painter! as VectorArtPainter;
        expect(painter.art, generatedAvatarArt['dede']);
        expect(tester.getSize(find.byType(IyAvatar)), const Size(60, 60));
      });

      testWidgets('görüntü avatarı Image.memory kullanır, çizici kullanmaz', (
        tester,
      ) async {
        await pumpIy(
          tester,
          Center(
            child: IyAvatar(
              source: ImageAvatar(Uint8List.fromList(const [1, 2, 3])),
              size: 48,
            ),
          ),
          palette: palette,
        );
        expect(_art, findsNothing);
        final image = tester.widget<Image>(find.byType(Image));
        // Gösterilen boyutta çözülür (cacheWidth = 48 dp × 1.0 piksel oranı).
        final resized = image.image as ResizeImage;
        expect(resized.imageProvider, isA<MemoryImage>());
        expect(resized.width, 48);
        expect(tester.takeException(), isNull);
      });

      testWidgets('etiket yoksa ekran okuyucudan gizlenir, varsa okunur', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IyAvatar(source: BuiltInAvatar(AvatarId.nine)),
                IyAvatar(
                  source: BuiltInAvatar(AvatarId.dede),
                  semanticLabel: 'Dede',
                ),
              ],
            ),
          ),
          palette: palette,
        );
        expect(find.bySemanticsLabel('Dede'), findsOneWidget);
        expect(find.bySemanticsLabel('Nine'), findsNothing);
        handle.dispose();
      });

      testWidgets('çerçeve ve zemin tokenlardan gelir', (tester) async {
        await pumpIy(
          tester,
          const Center(
            child: IyAvatar(source: BuiltInAvatar(AvatarId.dede), size: 60),
          ),
          palette: palette,
        );
        final shell = IyShellLook.forPalette(palette);
        final deco = tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((d) => d.decoration)
            .whereType<BoxDecoration>()
            .firstWhere((d) => d.shape == BoxShape.circle);
        expect(deco.color, shell.avatarFill);
        expect((deco.border! as Border).top.color, shell.avatarBorder);
        expect((deco.border! as Border).top.width, shell.avatarBorderWidth);
      });
    });
  }

  goldenMatrix(
    'iy_avatar',
    (context) => IyScene(
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final id in [
              AvatarId.dede,
              AvatarId.kizSacli,
              AvatarId.amblemHatem,
              AvatarId.amblemLale,
            ])
              IyAvatar(source: BuiltInAvatar(id), size: 72),
          ],
        ),
        Wrap(
          spacing: 12,
          children: [
            for (final size in [24.0, 36.0, 48.0])
              IyAvatar(source: const BuiltInAvatar(AvatarId.nine), size: size),
          ],
        ),
      ],
    ),
  );
}
