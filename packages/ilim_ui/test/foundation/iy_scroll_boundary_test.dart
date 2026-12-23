import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

class _Counting extends CustomPainter {
  _Counting(this.onPaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_Counting old) => false;
}

/// Kaydırırken açık, dururken kapalı boyama sınırı.
void main() {
  Widget page(VoidCallback onPaint, {ScrollController? controller}) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          controller: controller,
          child: IyScrollBoundary(
            child: CustomPaint(
              painter: _Counting(onPaint),
              child: const SizedBox(height: 3000, width: 400),
            ),
          ),
        ),
      );

  RenderObject boundary(WidgetTester tester) =>
      tester.renderObject(find.byType(IyScrollBoundary));

  testWidgets('yalnız kaydırma sürerken sınırdır; içerik yeniden '
      'boyanmaz', (tester) async {
    var paints = 0;
    await tester.pumpWidget(page(() => paints++));
    expect(boundary(tester).isRepaintBoundary, isFalse);
    expect(paints, 1);

    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(0, -40));
    await tester.pump();
    expect(boundary(tester).isRepaintBoundary, isTrue);
    paints = 0;
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, -10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(paints, 0);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(boundary(tester).isRepaintBoundary, isFalse);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.pixels, greaterThan(0));
  });

  testWidgets('kaydırıcı değişince ve ağaçtan çıkınca eskisini '
      'dinlemez', (tester) async {
    final first = ScrollController();
    final second = ScrollController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await tester.pumpWidget(page(() {}, controller: first));
    await tester.pumpWidget(page(() {}, controller: second));
    second.position.isScrollingNotifier.value = true;
    await tester.pump();
    expect(boundary(tester).isRepaintBoundary, isTrue);
    second.position.isScrollingNotifier.value = false;
    await tester.pump();
    expect(boundary(tester).isRepaintBoundary, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
}
