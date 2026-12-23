import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

void main() {
  test('üretilen sözlük tam olarak 16 avatarı içerir', () {
    expect(generatedAvatarArt, hasLength(16));
  });

  test('AvatarId listesi üretilen sözlükle eşleşir (kebab-case dosya adı)', () {
    final keys = generatedAvatarArt.keys.toSet();
    final ids = AvatarId.values.map((id) => id.slug).toSet();
    expect(ids, keys);
  });

  for (final entry in generatedAvatarArt.entries) {
    test('${entry.key} boş olmayan piksel çizer', () async {
      final art = entry.value;
      expect(art.width, 280);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      art.paintFitted(canvas, const Size(96, 96));
      final image = await recorder.endRecording().toImage(96, 96);
      final data = (await image.toByteData())!;
      var painted = 0;
      for (var i = 3; i < data.lengthInBytes; i += 4) {
        if (data.getUint8(i) > 0) painted++;
      }
      expect(painted, greaterThan(96 * 96 ~/ 4), reason: entry.key);
    });
  }

  testWidgets('avatar tablosu golden', tags: ['golden'], (tester) async {
    tester.view.physicalSize = const Size(4 * 120.0, 4 * 120.0);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final keys = generatedAvatarArt.keys.toList()..sort();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Wrap(
            children: [
              for (final k in keys)
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CustomPaint(
                    painter: VectorArtPainter(generatedAvatarArt[k]!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/avatar_sheet.png'),
    );
  });
}
