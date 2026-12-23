// Android 16: manifest bildirimleri ve veri hatası ekranlarının geniş, yatay
// ve kenardan kenara yerleşimi.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/data_error_app.dart';
import 'package:material_ui/material_ui.dart';

const _screens = [
  Size(320, 568),
  Size(600, 960),
  Size(1280, 800),
  Size(844, 390),
];

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  test('öngörülü geri açık', () {
    expect(manifest, contains('android:enableOnBackInvokedCallback="true"'));
  });

  test('yön ya da boyut kısıtı yok (≥ 600 dp yok sayılır)', () {
    for (final attribute in const [
      'android:screenOrientation',
      'android:resizeableActivity',
      'android:maxAspectRatio',
      'android:minAspectRatio',
    ]) {
      expect(manifest, isNot(contains(attribute)));
    }
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is File && file.path.endsWith('.dart')) {
        expect(
          file.readAsStringSync(),
          isNot(contains('setPreferredOrientations')),
          reason: file.path,
        );
      }
    }
  });

  for (final size in _screens) {
    for (final problem in [
      UserDataProblem.unavailable,
      UserDataProblem.newerVersion,
    ]) {
      testWidgets('veri hatası ${problem.name} · '
          '${size.width.toInt()}×${size.height.toInt()} ×2.0', (tester) async {
        const padding = FakeViewPadding(top: 32, bottom: 48);
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1
          ..padding = padding
          ..viewPadding = padding;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(DataErrorApp(problem: problem, onRetry: () {}));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byType(IyButton));
        await tester.pumpAndSettle();
        final button = tester.getRect(find.byType(IyButton));
        expect(button.top, greaterThanOrEqualTo(32));
        expect(button.bottom, lessThanOrEqualTo(size.height - 48));
        // Açık zeminde koyu sistem simgeleri.
        final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
        );
        expect(region.value.statusBarIconBrightness, Brightness.dark);
      });
    }
  }
}
