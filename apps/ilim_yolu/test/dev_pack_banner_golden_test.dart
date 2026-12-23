import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/dev_pack_banner.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/golden_matrix.dart';
import 'support.dart';

Widget _banner(ContentPackState state) => ProviderScope(
  overrides: [contentPackStateProvider.overrideWithValue(state)],
  child: DevPackBanner(
    child: Builder(
      builder: (context) => ColoredBox(
        color: IyTheme.of(context).colors.bgMid,
        child: const SizedBox.expand(),
      ),
    ),
  ),
);

void main() {
  goldenMatrix(
    'dev_pack_banner',
    (context) => _banner(ContentPackState.ready(dummyManifest(dev: true))),
    size: const Size(390, 160),
  );

  testWidgets('şerit durum çubuğu simgelerini açık renkli yapar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: themeForPalette(IyPalette.modern),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _banner(ContentPackState.ready(dummyManifest(dev: true))),
      ),
    );

    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.descendant(
        of: find.byType(DevPackBanner),
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      ),
    );
    expect(region.value.statusBarIconBrightness, Brightness.light);
    expect(region.value.statusBarBrightness, Brightness.dark);
  });

  testWidgets('şerit yokken durum çubuğu ayarı da yok', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: themeForPalette(IyPalette.modern),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _banner(ContentPackState.ready(dummyManifest(dev: false))),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(DevPackBanner),
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      ),
      findsNothing,
    );
  });
}
