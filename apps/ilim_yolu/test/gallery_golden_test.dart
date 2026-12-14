import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/dev/gallery_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Galeri sayfasının tamamı, dört palette, metin ölçeği 1.0; bölüm bölüm
/// `goldens/gallery/<palet>_<bölüm>.png`.
///
/// Sayfa tek ekranda çizilsin diye görünüm içeriğin boyu kadar uzatılır;
/// her bölüm, zemini ve kartlarıyla birlikte tam sayfa görüntüsünden kesilir.
/// Güncellemek için: `flutter test --update-goldens --tags golden`.
const double _width = 390;

Future<ui.Image> _crop(ui.Image source, Rect rect) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
      .drawImageRect(source, rect, Offset.zero & rect.size, Paint());
  return recorder.endRecording().toImage(
    rect.width.round(),
    rect.height.round(),
  );
}

void main() {
  for (final palette in IyPalette.values) {
    testWidgets('galeri tam sayfa · ${palette.name} · ×1.0', tags: ['golden'], (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(_width, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: GalleryScreen(initialPalette: palette),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      // İçeriğin boyu: son bölümün altı + sayfa iç boşluğu.
      final pad = IyTheme.of(tester.element(find.byKey(GallerySection.nav.key)))
          .spacing
          .l;
      final height =
          tester.getRect(find.byKey(GallerySection.nav.key)).bottom + pad;
      tester.view.physicalSize = Size(_width, height.ceilToDouble());
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);

      final page = await tester.runAsync(
        () => captureImage(tester.element(find.byType(GalleryScreen))),
      );
      final screen = Offset.zero & Size(_width, height);
      // Sayfa başı: başlık ve ayar kartı (tema, ölçek, kalite, anahtarlar).
      final parts = <String, Rect>{
        'ayarlar': Rect.fromLTRB(
          0,
          0,
          _width,
          tester.getRect(find.byKey(galleryControlsKey)).bottom + pad,
        ),
        for (final section in GallerySection.values)
          section.name: tester
              .getRect(find.byKey(section.key))
              .inflate(pad)
              .intersect(screen),
      };
      for (final MapEntry(key: name, value: rect) in parts.entries) {
        final image = await tester.runAsync(() => _crop(page!, rect));
        await expectLater(
          image,
          matchesGoldenFile('goldens/gallery/${palette.name}_$name.png'),
        );
      }
    });
  }
}
