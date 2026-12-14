import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// Dört palet: Oyun, Cam gece, Cam gündüz, Modern.
const allPalettes = IyPalette.values;

/// [finder] ile bulunan her [IyPressable] en az [min] × [min] dp'dir.
void expectMinTarget(WidgetTester tester, {double min = 44, Finder? within}) {
  final finder = within == null
      ? find.byType(IyPressable)
      : find.descendant(of: within, matching: find.byType(IyPressable));
  expect(finder, findsWidgets);
  for (final element in finder.evaluate()) {
    final size = tester.getSize(find.byElementPredicate((e) => e == element));
    expect(
      size.width,
      greaterThanOrEqualTo(min),
      reason: 'genişlik ${size.width}',
    );
    expect(
      size.height,
      greaterThanOrEqualTo(min),
      reason: 'yükseklik ${size.height}',
    );
  }
}

/// Anlamsal ağaçta [label] etiketli düğümün verisi.
SemanticsData semanticsOf(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData();
