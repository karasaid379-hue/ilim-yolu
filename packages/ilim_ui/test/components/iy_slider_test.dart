import 'dart:ui' show SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

String _spoken(double v) => 'yüzde ${(v * 100).round()}';

/// Durumu tutan sarmalayıcı: değişiklikleri ve bitişleri kaydeder.
class _Host extends StatefulWidget {
  const _Host({required this.changes, required this.ends, this.initial = 1});

  final List<double> changes;
  final List<double> ends;
  final double initial;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late double value = widget.initial;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        Text('${(value * 100).round()}', key: const ValueKey('deger')),
        IySlider(
          key: const ValueKey('kaydirici'),
          value: value,
          min: 1,
          max: 2,
          step: 0.1,
          semanticLabel: 'Yazı boyutu',
          semanticValue: _spoken,
          onChanged: (v) {
            widget.changes.add(v);
            setState(() => value = v);
          },
          onChangeEnd: widget.ends.add,
        ),
      ],
    ),
  );
}

void main() {
  final slider = find.byKey(const ValueKey('kaydirici'));

  for (final palette in IyPalette.values) {
    testWidgets('dokunma alanı ≥ 48 dp · ${palette.name}', (tester) async {
      await pumpIy(
        tester,
        const _Host(changes: [], ends: []),
        palette: palette,
      );
      expect(tester.getSize(slider).height, greaterThanOrEqualTo(48));
    });
  }

  testWidgets('sürüklerken her adımda değişir, kayıt yalnız bitişte', (
    tester,
  ) async {
    final changes = <double>[];
    final ends = <double>[];
    await pumpIy(tester, _Host(changes: changes, ends: ends));
    final rect = tester.getRect(slider);
    final gesture = await tester.startGesture(rect.centerLeft);
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(rect.centerLeft + Offset(rect.width * i / 10, 0));
      await tester.pump();
    }
    expect(ends, isEmpty, reason: 'sürükleme sürerken kayıt yok');
    expect(changes.last, 2.0);
    expect(changes.length, greaterThan(3));
    // Değerler 0.1 adımlıdır, artık yok.
    for (final v in changes) {
      expect((v * 10).round() / 10, v);
    }
    // Önizleme (değer metni) sürüklerken güncellenir.
    expect(find.text('200'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(ends, [2.0]);
  });

  testWidgets('dokununca o konuma gider ve bir kez biter', (tester) async {
    final changes = <double>[];
    final ends = <double>[];
    await pumpIy(tester, _Host(changes: changes, ends: ends));
    final rect = tester.getRect(slider);
    await tester.tapAt(rect.center);
    await tester.pump();
    expect(changes.single, 1.5);
    expect(ends, [1.5]);
  });

  testWidgets('ekran okuyucu: kaydırıcı, değer, artır/azalt bir adım', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final changes = <double>[];
    final ends = <double>[];
    await pumpIy(tester, _Host(changes: changes, ends: ends, initial: 1.3));
    final node = tester.getSemantics(slider);
    expect(
      node,
      matchesSemantics(
        isSlider: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        label: 'Yazı boyutu',
        value: 'yüzde 130',
        increasedValue: 'yüzde 140',
        decreasedValue: 'yüzde 120',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    tester.semantics.performAction(
      find.semantics.byLabel('Yazı boyutu'),
      SemanticsAction.increase,
    );
    await tester.pump();
    expect(changes, [1.4]);
    expect(ends, [1.4]);
    tester.semantics.performAction(
      find.semantics.byLabel('Yazı boyutu'),
      SemanticsAction.decrease,
    );
    await tester.pump();
    expect(changes, [1.4, 1.3]);
    semantics.dispose();
  });

  testWidgets('uçta artır yok; devre dışıyken eylem yok', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpIy(tester, const _Host(changes: [], ends: [], initial: 2));
    expect(
      tester.getSemantics(slider),
      matchesSemantics(
        isSlider: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        label: 'Yazı boyutu',
        value: 'yüzde 200',
        decreasedValue: 'yüzde 190',
        hasDecreaseAction: true,
      ),
    );
    await pumpIy(
      tester,
      const IySlider(
        key: ValueKey('kaydirici'),
        value: 1.5,
        min: 1,
        max: 2,
        step: 0.1,
        onChanged: null,
        semanticLabel: 'Yazı boyutu',
        semanticValue: _spoken,
      ),
    );
    expect(
      tester.getSemantics(slider),
      matchesSemantics(
        isSlider: true,
        hasEnabledState: true,
        label: 'Yazı boyutu',
        value: 'yüzde 150',
        increasedValue: 'yüzde 160',
        decreasedValue: 'yüzde 140',
      ),
    );
    semantics.dispose();
  });

  testWidgets('klavye: ok tuşları bir adım ilerletir', (tester) async {
    final changes = <double>[];
    final ends = <double>[];
    await pumpIy(tester, _Host(changes: changes, ends: ends, initial: 1.5));
    Focus.of(tester.element(find.byType(LayoutBuilder).last)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(changes, [1.6, 1.5, 1.4]);
    expect(ends, [1.6, 1.5, 1.4]);
  });

  goldenMatrix(
    'iy_slider',
    (context) => IyScene(
      children: [
        for (final v in [1.0, 1.3, 2.0])
          IySlider(
            value: v,
            min: 1,
            max: 2,
            step: 0.1,
            onChanged: (_) {},
            semanticLabel: 'Yazı boyutu',
            semanticValue: _spoken,
          ),
        const IySlider(
          value: 1.6,
          min: 1,
          max: 2,
          step: 0.1,
          onChanged: null,
          semanticLabel: 'Yazı boyutu',
          semanticValue: _spoken,
        ),
      ],
    ),
    size: const Size(390, 360),
  );
}
