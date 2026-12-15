import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Golden matrisinin bir hücresi: palet ve metin ölçeği.
typedef GoldenCell = ({IyPalette palette, double textScale});

/// Dört palet (Oyun, Cam gece, Cam gündüz, Modern) × metin ölçeği 1.0 ve 1.6.
const goldenTextScales = <double>[1.0, 1.6];

/// Golden matrisinin bütün hücreleri.
Iterable<GoldenCell> goldenCells() sync* {
  for (final palette in IyPalette.values) {
    for (final scale in goldenTextScales) {
      yield (palette: palette, textScale: scale);
    }
  }
}

/// Palet için tema.
ThemeData themeForPalette(IyPalette palette) => switch (palette) {
  IyPalette.oyun => buildIyTheme(AppTheme.oyun),
  IyPalette.camNight => buildIyTheme(AppTheme.cam),
  IyPalette.camDay => buildIyTheme(
    AppTheme.cam,
    camBrightness: Brightness.light,
  ),
  IyPalette.modern => buildIyTheme(AppTheme.modern),
};

/// [builder]'ı her hücrede çizer ve `goldens/<name>/<palet>_<ölçek>.png`
/// dosyasıyla karşılaştırır. Testler `golden` etiketi taşır; güncellemek için:
/// `flutter test --update-goldens --tags golden`.
void goldenMatrix(
  String name,
  Widget Function(BuildContext context) builder, {
  Size size = const Size(390, 844),
  Future<void> Function(WidgetTester tester)? beforeCapture,
  bool reduceMotion = true,
  bool reduceTransparency = false,
  VisualQuality quality = VisualQuality.balanced,
  List<IyPalette> palettes = IyPalette.values,
}) {
  for (final cell in goldenCells().where((c) => palettes.contains(c.palette))) {
    final scale = cell.textScale.toStringAsFixed(1);
    testWidgets('$name · ${cell.palette.name} · ×$scale', tags: ['golden'], (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: themeForPalette(cell.palette),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(cell.textScale)),
            child: child!,
          ),
          home: IyVisualSettings(
            quality: quality,
            reduceMotion: reduceMotion,
            reduceTransparency: reduceTransparency,
            camBrightness: cell.palette == IyPalette.camDay
                ? Brightness.light
                : Brightness.dark,
            child: Material(
              type: MaterialType.transparency,
              child: Builder(builder: builder),
            ),
          ),
        ),
      );
      await tester.pump();
      if (beforeCapture != null) await beforeCapture(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name/${cell.palette.name}_$scale.png'),
      );
    });
  }
}
