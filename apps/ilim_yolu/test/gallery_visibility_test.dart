import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/dev/gallery_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/contrast_probe.dart';

/// Galeriyi [palette] ile telefon boyutunda açar ve animasyonların
/// (giriş, damla) oturmasını bekler.
Future<void> _open(WidgetTester tester, IyPalette palette) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: GalleryScreen(initialPalette: palette),
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  group('galeri metinleri okunur', () {
    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: her metin kendi yüzeyinde ≥ 4.5 '
          '(büyük metin ≥ 3.0)', (tester) async {
        await _open(tester, palette);

        final all = measureTextContrast(tester, find.byType(GalleryScreen));
        // Ölçüm boş dönmesin: galeride yüzlerce metin var.
        expect(all.length, greaterThan(150));
        final failing = all.where((r) => !r.passes).toList();
        expect(failing, isEmpty, reason: failing.map((r) => '\n  $r').join());
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('ölçüm beyaz kartta beyaz metni yakalar', (tester) async {
      // Yardımcının kendisi: rengi verilmemiş metin Oyun kartında yüzey metin
      // rengini almalı; zorla zemin metin rengi verilince düşmeli.
      await tester.pumpWidget(
        MaterialApp(
          theme: buildIyTheme(AppTheme.oyun),
          home: Builder(
            builder: (context) {
              final c = IyTheme.of(context).colors;
              return Scaffold(
                body: Column(
                  children: [
                    const IySurface(child: Text('kart')),
                    IySurface(
                      child: Text(
                        'zorla beyaz',
                        style: TextStyle(color: c.onBackground),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
      final results = {
        for (final r in measureTextContrast(tester, find.byType(Scaffold)))
          r.text: r,
      };
      expect(results['kart']!.passes, isTrue, reason: '${results['kart']}');
      expect(results['zorla beyaz']!.passes, isFalse);
      expect(results['zorla beyaz']!.ratio, closeTo(1, 0.01));
    });
  });

  group('zemin önizlemeleri', () {
    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: dört zemin bölümün içinde ve kendi '
          'paletinde çizilir', (tester) async {
        await _open(tester, palette);
        final section = tester.getRect(
          find.byKey(GallerySection.backgrounds.key),
        );

        for (final p in IyPalette.values) {
          final preview = find.byKey(galleryBackgroundKey(p));
          expect(preview, findsOneWidget, reason: p.name);
          final rect = tester.getRect(preview);
          expect(rect.width, greaterThan(100), reason: '${p.name} genişlik');
          expect(rect.height, greaterThan(100), reason: '${p.name} yükseklik');
          expect(
            section.contains(rect.topLeft) &&
                section.contains(rect.bottomRight - const Offset(1, 1)),
            isTrue,
            reason: '${p.name} önizlemesi $rect bölüm $section dışında',
          );

          // Zemin, tuval karesi boyutunda çizilir ve kutuya ölçeklenir.
          final Type type = switch (p) {
            IyPalette.oyun => OyunDesen,
            IyPalette.camNight || IyPalette.camDay => CamZemin,
            IyPalette.modern => ModernFiligran,
          };
          final background = find.descendant(
            of: preview,
            matching: find.byType(type),
          );
          expect(background, findsOneWidget, reason: p.name);
          final box = tester.renderObject<RenderBox>(background);
          expect(
            box.size,
            const Size(IyNurOrguTokens.frameWidth, IyNurOrguTokens.frameHeight),
          );
          final painted = tester.getRect(background);
          expect(painted.width, closeTo(rect.width, 0.5), reason: p.name);
          expect(painted.height, closeTo(rect.height, 0.5), reason: p.name);

          // Galerinin paleti değil önizlemenin paleti: Oyun deseni Modern
          // galeride de mavidir.
          final context = tester.element(background);
          expect(IyTheme.of(context).palette, p);
          if (p.isCam) {
            final zemin = tester.widget<CamZemin>(background);
            expect(
              zemin.brightness,
              p == IyPalette.camDay ? Brightness.light : Brightness.dark,
            );
          }
        }
      });
    }
  });
}
