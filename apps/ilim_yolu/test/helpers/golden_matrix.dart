import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Dört palet (Oyun, Cam gece, Cam gündüz, Modern) × metin ölçeği 1.0 ve 1.6.
///
/// `packages/ilim_ui/test/helpers/golden_matrix.dart` ile aynı matristir
/// (test klasörleri paketler arası içe aktarılamaz).
const goldenTextScales = <double>[1.0, 1.6];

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

/// [builder]'ı her palet ve metin ölçeğinde çizer ve
/// `goldens/<name>/<palet>_<ölçek>.png` dosyasıyla karşılaştırır. Testler
/// `golden` etiketi taşır; güncellemek için:
/// `flutter test --update-goldens --tags golden`.
void goldenMatrix(
  String name,
  Widget Function(BuildContext context) builder, {
  Size size = const Size(390, 844),
}) {
  for (final palette in IyPalette.values) {
    for (final scale in goldenTextScales) {
      final scaleName = scale.toStringAsFixed(1);
      testWidgets('$name · ${palette.name} · ×$scaleName', tags: ['golden'], (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: themeForPalette(palette),
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: IyVisualSettings(
              reduceMotion: true,
              camBrightness: palette == IyPalette.camDay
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
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$name/${palette.name}_$scaleName.png'),
        );
      });
    }
  }
}
