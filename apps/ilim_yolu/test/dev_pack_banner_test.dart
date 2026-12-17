import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:ilim_yolu/dev_pack_banner.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

const _label = 'Geliştirme paketi';

Future<void> _open(WidgetTester tester, ContentPackState state) async {
  reduceMotion(tester);
  await bootstrap(
    modules: const [],
    data: factoryFor(memoryEnvironment(contentPackState: state)),
    audio: silentAudio,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('geliştirme paketinde etiket içeriğin üstünde görünür', (
    tester,
  ) async {
    await _open(tester, ContentPackState.ready(dummyManifest(dev: true)));

    expect(find.text(_label), findsOneWidget);
    expect(find.text('İlim Yolu'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text(_label)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(ProfileCreateScreen)).dy),
    );
  });

  testWidgets('üst güvenli alanı şerit kullanır', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 90);
    addTearDown(tester.view.resetPadding);

    await _open(tester, ContentPackState.ready(dummyManifest(dev: true)));

    final ratio = tester.view.devicePixelRatio;
    expect(
      tester.getTopLeft(find.text(_label)).dy,
      greaterThanOrEqualTo(90 / ratio),
    );
    final context = tester.element(find.byType(ProfileCreateScreen));
    expect(MediaQuery.paddingOf(context).top, 0);
  });

  for (final (name, state) in [
    ('yayın paketinde', ContentPackState.ready(dummyManifest(dev: false))),
    (
      'paket yokken',
      const ContentPackState.unavailable(ContentPackProblem.devPackRejected),
    ),
  ]) {
    testWidgets('$name etiket yok', (tester) async {
      await _open(tester, state);

      expect(find.text(_label), findsNothing);
      expect(find.text('İlim Yolu'), findsOneWidget);
    });
  }

  testWidgets('büyük metin ölçeğinde taşma olmaz', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _open(tester, ContentPackState.ready(dummyManifest(dev: true)));

    expect(find.text(_label), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('etiket kontrastı en az 4.5:1', () {
    final light = DevPackBanner.foreground.computeLuminance();
    final dark = DevPackBanner.background.computeLuminance();

    expect(
      (math.max(light, dark) + 0.05) / (math.min(light, dark) + 0.05),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('şerit renkleri tokenlardan gelir', (tester) async {
    await _open(tester, ContentPackState.ready(dummyManifest(dev: true)));

    final modern = IyColors.forPalette(IyPalette.modern);
    final material = tester.widget<Material>(
      find
          .ancestor(of: find.text(_label), matching: find.byType(Material))
          .first,
    );
    expect(material.color, modern.error);
    expect(
      tester.widget<Text>(find.text(_label)).style!.color,
      modern.onAccent,
    );
  });
}
