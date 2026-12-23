import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:ilim_yolu/data_error_app.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_module.dart';

const _title = 'Veriler açılamadı';

/// Veri ortamı açılamayan bir başlatma; günlüğe yazılanları döndürür.
Future<List<String>> _bootstrapFailing(
  WidgetTester tester, {
  FakeModule? module,
}) async {
  final log = <String>[];
  final original = debugPrint;
  debugPrint = (message, {wrapWidth}) => log.add(message ?? '');
  try {
    await bootstrap(
      modules: [?module],
      data: () async => throw StateError('gizli-ayrıntı'),
    );
  } finally {
    debugPrint = original;
  }
  await tester.pumpAndSettle();
  return log;
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  testWidgets('veri açılamazsa boş ekran yerine hata ekranı gelir', (
    tester,
  ) async {
    final module = FakeModule();

    final log = await _bootstrapFailing(tester, module: module);

    expect(find.byType(DataErrorApp), findsOneWidget);
    expect(find.text(_title), findsOneWidget);
    expect(find.textContaining('Hiçbir kayıt silinmedi'), findsOneWidget);
    expect(find.byType(IlimYoluApp), findsNothing);
    expect(module.context, isNull);
    // Hata iletisi yazılmaz; yalnızca türü.
    expect(log, ['Veri açılamadı (StateError)']);
    expect(find.textContaining('gizli'), findsNothing);
  });

  testWidgets('küçük ekranda ve büyük metin ölçeğinde taşma olmaz', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 240);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _bootstrapFailing(tester);

    expect(find.text(_title), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('metin kontrastı en az 4.5:1', (tester) async {
    await _bootstrapFailing(tester);

    final theme = Theme.of(tester.element(find.text(_title)));
    for (final finder in [
      find.text(_title),
      find.textContaining('Hiçbir kayıt silinmedi'),
    ]) {
      final style = tester.widget<Text>(finder).style!;
      expect(
        _contrast(style.color!, theme.scaffoldBackgroundColor),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  for (final highContrast in [false, true]) {
    testWidgets('${highContrast ? 'yüksek kontrast' : 'normal'}: kontrast ve '
        'dokunma hedefleri', (tester) async {
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(highContrast: highContrast);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _bootstrapFailing(tester);

      expect(
        IyTheme.of(tester.element(find.text(_title))).highContrast,
        highContrast,
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  testWidgets('yeniden deneme de başarısızsa canlı bölgede söylenir', (
    tester,
  ) async {
    await _bootstrapFailing(tester);
    expect(find.text('Yine açılamadı.'), findsNothing);
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) {};
    try {
      await tester.tap(find.byType(IyButton));
      // Açılış denemesi sahte zaman dışında da ilerler.
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
    } finally {
      debugPrint = original;
    }

    expect(
      tester.getSemantics(find.text('Yine açılamadı.')),
      isSemantics(isLiveRegion: true),
    );
  });
}
