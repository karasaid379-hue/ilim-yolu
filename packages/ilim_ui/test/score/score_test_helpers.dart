import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Puan barının tuvaldeki gibi bir kart içinde durduğu sahne öğesi.
class ScoreCard extends StatelessWidget {
  /// Kartı kurar.
  const ScoreCard({required this.child, super.key});

  /// Kartın içeriği (puan barı).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = IyTheme.of(context).spacing;
    return IySurface(
      padding: EdgeInsets.fromLTRB(s.l, s.m, s.l, s.xl),
      child: child,
    );
  }
}

/// [IyScoreBar] içindeki bar çiziminin kutusu.
RenderBox scoreBarBox(WidgetTester tester, {Finder? within}) {
  final look = IyTheme.of(
    tester.element(within ?? find.byType(IyScoreBar).first),
  ).score.bar;
  final boxes = tester
      .renderObjectList<RenderBox>(
        find.descendant(
          of: within ?? find.byType(IyScoreBar).first,
          matching: find.byType(CustomPaint),
        ),
      )
      .where((b) => b.size.height == look.height && b.size.width > 50)
      .toList();
  expect(boxes, hasLength(1), reason: 'bar çizimi bulunamadı');
  return boxes.single;
}

/// Ekranın tamamının görüntüsü (cihaz piksel oranı 1).
Future<ByteData> captureScreen(WidgetTester tester) async {
  final element = find.byType(MaterialApp).evaluate().single;
  late ByteData data;
  await tester.runAsync(() async {
    final image = await captureImage(element);
    data = (await image.toByteData())!;
    image.dispose();
  });
  return data;
}

/// [data] görüntüsünde genel koordinattaki [p] pikselinin rengi.
Color pixel(WidgetTester tester, ByteData data, Offset p) {
  final width = tester.view.physicalSize.width.round();
  final i = (p.dy.floor() * width + p.dx.floor()) * 4;
  return Color.fromARGB(
    data.getUint8(i + 3),
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
}

/// Bar içinde, sol üstten [fx] genişlik oranı ve [fy] yükseklik oranındaki
/// noktanın genel koordinatı.
Offset barPoint(RenderBox bar, double fx, double fy) =>
    bar.localToGlobal(Offset(bar.size.width * fx, bar.size.height * fy));

/// Renklerin kanal başına en çok [tolerance] farkla eşit olduğunu sınar.
Matcher closeToColor(Color expected, {int tolerance = 3}) =>
    predicate<Color>((c) {
      int ch(double v) => (v * 255).round();
      return (ch(c.r) - ch(expected.r)).abs() <= tolerance &&
          (ch(c.g) - ch(expected.g)).abs() <= tolerance &&
          (ch(c.b) - ch(expected.b)).abs() <= tolerance;
    }, 'renk ≈ $expected');

final RegExp _forbidden = RegExp(r'%|/\s*\d');

/// Ekrandaki bütün metinlerde ve anlamsal ağaçta yüzde ya da "/ sayı" yok.
void expectNoPercentOrMax(WidgetTester tester) {
  for (final t in tester.widgetList<Text>(find.byType(Text))) {
    final s = t.data ?? t.textSpan?.toPlainText() ?? '';
    expect(_forbidden.hasMatch(s), isFalse, reason: 'metin: "$s"');
  }
  for (final r in tester.widgetList<RichText>(find.byType(RichText))) {
    final s = r.text.toPlainText();
    expect(_forbidden.hasMatch(s), isFalse, reason: 'metin: "$s"');
  }
  // Görünümün anlamsal ağacı görünümün kendi `PipelineOwner`ındadır;
  // `rootPipelineOwner.semanticsOwner` kökü boş döner (ağaç taranmıyordu).
  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  void visit(SemanticsNode node) {
    final d = node.getSemanticsData();
    for (final s in [d.label, d.value, d.hint, d.tooltip]) {
      expect(_forbidden.hasMatch(s), isFalse, reason: 'anlamsal: "$s"');
    }
    node.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  if (root != null) visit(root);
}
