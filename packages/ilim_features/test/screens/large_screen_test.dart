// Android 16: kenardan kenara çizim, ≥ 600 dp ekranda yön ve boyut
// kısıtının yok sayılması, öngörülü geri hareketi.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/all_screens.dart';
import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart';

/// Geniş ve yatay ekranlar ile sistem çubuğu payları.
const _screens = [
  (size: Size(600, 960), left: 0.0, top: 32.0, right: 0.0, bottom: 48.0),
  (size: Size(1280, 800), left: 0.0, top: 32.0, right: 0.0, bottom: 48.0),
  (size: Size(844, 390), left: 48.0, top: 24.0, right: 48.0, bottom: 24.0),
  (size: Size(390, 844), left: 0.0, top: 48.0, right: 0.0, bottom: 48.0),
];

/// Dokunulabilir her öğenin görünen kısmı sistem çubuklarının dışında mı.
void _expectInsideSafeArea(WidgetTester tester, Rect safe) {
  final targets = find.byWidgetPredicate(
    (w) => w is IyPressable || w is TextField,
  );
  for (final element in targets.hitTestable().evaluate()) {
    final box = element.renderObject! as RenderBox;
    var rect = box.localToGlobal(Offset.zero) & box.size;
    // Kaydırılan içerikte yalnız görünen kısım sayılır.
    element.visitAncestorElements((ancestor) {
      if (ancestor.widget is Scrollable) {
        final view = ancestor.renderObject! as RenderBox;
        rect = rect.intersect(view.localToGlobal(Offset.zero) & view.size);
      }
      return true;
    });
    if (rect.width <= 0 || rect.height <= 0) continue;
    expect(
      safe.inflate(0.5).contains(rect.topLeft) &&
          safe.inflate(0.5).contains(rect.bottomRight),
      isTrue,
      reason: '${element.widget} $rect sistem çubuğunun altında ($safe)',
    );
  }
}

void main() {
  for (final screen in _screens) {
    final size = screen.size;
    for (final palette in IyPalette.values) {
      for (final item in allScreens) {
        testWidgets('${item.name} · ${palette.name} · '
            '${size.width.toInt()}×${size.height.toInt()} ×1.6', (
          tester,
        ) async {
          final padding = FakeViewPadding(
            left: screen.left,
            top: screen.top,
            right: screen.right,
            bottom: screen.bottom,
          );
          tester.view
            ..padding = padding
            ..viewPadding = padding;
          await item.pump(tester, (
            palette: palette,
            size: size,
            textScale: 1.6,
            name: 'Kukla',
          ));
          expect(tester.takeException(), isNull);
          final safe = Rect.fromLTRB(
            screen.left,
            screen.top,
            size.width - screen.right,
            size.height - screen.bottom,
          );
          _expectInsideSafeArea(tester, safe);
          await scrollAllToEnd(tester);
          expect(tester.takeException(), isNull);
          _expectInsideSafeArea(tester, safe);
        });
      }
    }
  }

  group('öngörülü geri', () {
    /// Uygulamanın platforma "geri bende" dediği son değer.
    Future<List<bool>> record(WidgetTester tester) async {
      final calls = <bool>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
            calls.add(call.arguments as bool);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      return calls;
    }

    testWidgets('ana ekranda geri sisteme bırakılır', (tester) async {
      final calls = await record(tester);
      await pumpApp(tester, profile: sampleProfile());

      expect(calls, isNot(contains(true)));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('turda geri uygulamadadır ve çıkış onayı açar', (tester) async {
      final calls = await record(tester);
      final rig = await ScreenRig.open(tester);
      await rig.toAsking();
      await tester.pump();

      expect(calls.last, isTrue);

      await rig.systemBack();

      expect(rig.state.exitConfirmOpen, isTrue);
      expect(rig.location, roundPath);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });
}
