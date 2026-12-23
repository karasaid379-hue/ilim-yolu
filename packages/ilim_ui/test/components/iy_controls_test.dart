import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

const _faces = <({Color face, Color edge})>[
  (face: Color(0xFF3CCF6E), edge: Color(0xFF24A052)),
];

List<IySegment<int>> _segments() => const [
  IySegment(value: 0, label: 'Kolay'),
  IySegment(value: 1, label: 'Orta'),
  IySegment(value: 2, label: 'Zor'),
  IySegment(value: 3, label: 'Karışık'),
];

void main() {
  for (final palette in allPalettes) {
    testWidgets(
      '1.6 ölçekte sayı ve segment etiketi bölünmez · ${palette.name}',
      (tester) async {
        await pumpIy(
          tester,
          Column(
            children: [
              IyStepper(value: 10, min: 0, max: 50, onChanged: (_) {}),
              IySegmented<int>(
                segments: const [
                  IySegment(value: 0, label: 'Kolay'),
                  IySegment(value: 1, label: 'Orta'),
                  IySegment(value: 2, label: 'Zor'),
                  IySegment(value: 3, label: 'Karışık'),
                ],
                selected: 3,
                onChanged: (_) {},
              ),
            ],
          ),
          palette: palette,
          textScale: 1.6,
        );
        final ten = tester.getSize(find.text('10'));
        final one = TextPainter(
          text: const TextSpan(text: '1'),
          textDirection: TextDirection.ltr,
        )..layout();
        expect(ten.height, lessThan(one.height * 4), reason: '10 tek satır');
        final mixed = tester.getSize(find.text('Karışık'));
        final kolay = tester.getSize(find.text('Kolay'));
        expect(mixed.height, kolay.height, reason: 'Karışık tek satır');
      },
    );
  }

  for (final palette in allPalettes) {
    testWidgets('IySegmented ${palette.name}: ölçek 2.0\'da metin küçülmez, '
        'seçenekler alt satıra geçer', (tester) async {
      Widget segmented() => IySegmented<int>(
        segments: const [
          IySegment(value: 0, label: 'Kolay'),
          IySegment(value: 1, label: 'Orta'),
          IySegment(value: 2, label: 'Zor'),
          IySegment(value: 3, label: 'Karışık'),
        ],
        selected: 3,
        onChanged: (_) {},
      );
      await pumpIy(
        tester,
        Column(children: [SizedBox(width: 300, child: segmented())]),
        palette: palette,
      );
      final normalHeight = tester.getSize(find.byType(IySegmented<int>)).height;
      final normalFont = tester
          .widget<Text>(find.text('Karışık'))
          .style!
          .fontSize!;

      await pumpIy(
        tester,
        Column(children: [SizedBox(width: 300, child: segmented())]),
        palette: palette,
        textScale: 2,
      );
      expect(
        find.descendant(
          of: find.byType(IySegmented<int>),
          matching: find.byType(FittedBox),
        ),
        findsNothing,
      );
      // Yazı tipi boyutu aynı; ölçek yalnız metin ölçekleyicisiyle uygulanır.
      expect(
        tester.widget<Text>(find.text('Karışık')).style!.fontSize,
        normalFont,
      );
      expect(
        tester.getSize(find.byType(IySegmented<int>)).height,
        greaterThan(normalHeight),
        reason: 'sığmayan seçenekler ikinci satıra geçer',
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final palette in allPalettes) {
    group('IyChip · ${palette.name}', () {
      testWidgets('dokununca tersini bildirir, hedef ≥ 48, seçili duyurulur', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        bool? last;
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: IyChip(
              label: 'Namaz',
              selected: false,
              onChanged: (v) => last = v,
            ),
          ),
          palette: palette,
        );
        expectMinTarget(tester);
        await tester.tap(find.byType(IyChip));
        expect(last, isTrue);
        final data = semanticsOf(tester, find.byType(IyChip));
        expect(data.flagsCollection.isSelected, Tristate.isFalse);
        expect(data.label, 'Namaz');
        handle.dispose();
      });

      testWidgets('seçiliyken seçili olarak duyurulur', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: IyChip(label: 'Oruç', selected: true, onChanged: (_) {}),
          ),
          palette: palette,
        );
        final data = semanticsOf(tester, find.byType(IyChip));
        expect(data.flagsCollection.isSelected, Tristate.isTrue);
        handle.dispose();
      });

      testWidgets('metin ölçeği 1.6: uzun etiket taşmaz, en az 48 dp', (
        tester,
      ) async {
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: IyChip(
                label: 'Esmâ-ül Hüsnâ ve İman esasları',
                selected: true,
                onChanged: (_) {},
              ),
            ),
          ),
          palette: palette,
          textScale: 1.6,
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(IyChip)).height,
          greaterThanOrEqualTo(48),
        );
      });
    });

    group('IySegmented · ${palette.name}', () {
      testWidgets('seçim değişir; her seçeneğin hedefi ≥ 48', (tester) async {
        int? picked;
        await pumpIy(
          tester,
          IySegmented<int>(
            segments: _segments(),
            selected: 1,
            expand: true,
            onChanged: (v) => picked = v,
          ),
          palette: palette,
        );
        expectMinTarget(tester);
        await tester.tap(find.text('Zor'));
        expect(picked, 2);
      });

      testWidgets('seçili seçenek selected olarak duyurulur', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          IySegmented<int>(
            segments: _segments(),
            selected: 1,
            onChanged: (_) {},
          ),
          palette: palette,
        );
        final sel = semanticsOf(tester, find.bySemanticsLabel('Orta'));
        final other = semanticsOf(tester, find.bySemanticsLabel('Kolay'));
        expect(sel.flagsCollection.isSelected, Tristate.isTrue);
        expect(other.flagsCollection.isSelected, Tristate.isFalse);
        handle.dispose();
      });

      testWidgets('metin ölçeği 1.6 taşmaz', (tester) async {
        await pumpIy(
          tester,
          IySegmented<int>(
            segments: _segments(),
            selected: 3,
            expand: true,
            onChanged: (_) {},
          ),
          palette: palette,
          textScale: 1.6,
        );
        expect(tester.takeException(), isNull);
      });
    });

    group('IySwitch · ${palette.name}', () {
      testWidgets('açılıp kapanır, hedef ≥ 48, toggled duyurulur', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var value = false;
        await pumpIy(
          tester,
          StatefulBuilder(
            builder: (context, setState) => Align(
              alignment: Alignment.topLeft,
              child: IySwitch(
                value: value,
                semanticLabel: 'Bu ayarları hatırla',
                onChanged: (v) => setState(() => value = v),
              ),
            ),
          ),
          palette: palette,
        );
        expectMinTarget(tester);
        var data = semanticsOf(tester, find.byType(IySwitch));
        expect(data.flagsCollection.isToggled, Tristate.isFalse);
        expect(data.label, 'Bu ayarları hatırla');
        await tester.tap(find.byType(IySwitch));
        await tester.pumpAndSettle();
        expect(value, isTrue);
        data = semanticsOf(tester, find.byType(IySwitch));
        expect(data.flagsCollection.isToggled, Tristate.isTrue);
        handle.dispose();
      });

      testWidgets('düğme konumu açıkken sağa kayar; boyutlar tokendan', (
        tester,
      ) async {
        final comp = IyComponents.forPalette(palette);
        Future<double> knobLeft(bool value) async {
          await pumpIy(
            tester,
            Align(
              alignment: Alignment.topLeft,
              child: IySwitch(
                value: value,
                semanticLabel: 'a',
                onChanged: (_) {},
              ),
            ),
            palette: palette,
            reduceMotion: true,
          );
          await tester.pump();
          final track = tester.getTopLeft(
            find.descendant(
              of: find.byType(IySwitch),
              matching: find.byType(SizedBox).first,
            ),
          );
          final knob = find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                (w.decoration is BoxDecoration) &&
                (w.decoration as BoxDecoration).shape == BoxShape.circle,
          );
          return tester.getTopLeft(knob).dx - track.dx;
        }

        final off = await knobLeft(false);
        final on = await knobLeft(true);
        expect(on, greaterThan(off));
        expect(
          on - off,
          closeTo(
            comp.switchWidth -
                comp.switchKnob -
                2 * ((comp.switchHeight - comp.switchKnob) / 2),
            1.5,
          ),
        );
      });
    });

    group('IyStepper · ${palette.name}', () {
      testWidgets('artırır ve azaltır; sınırda düğme devre dışı', (
        tester,
      ) async {
        var value = 10;
        await pumpIy(
          tester,
          StatefulBuilder(
            builder: (context, setState) => Align(
              alignment: Alignment.topLeft,
              child: IyStepper(
                value: value,
                min: 10,
                max: 50,
                step: 5,
                decreaseLabel: 'Soru sayısını azalt',
                increaseLabel: 'Soru sayısını artır',
                onChanged: (v) => setState(() => value = v),
              ),
            ),
          ),
          palette: palette,
        );
        expectMinTarget(tester);
        // En altta: azalt etkisiz.
        await tester.tap(
          find.bySemanticsLabel('Soru sayısını azalt'),
          warnIfMissed: false,
        );
        expect(value, 10);
        await tester.tap(find.bySemanticsLabel('Soru sayısını artır'));
        await tester.pump();
        expect(value, 15);
        await tester.tap(find.bySemanticsLabel('Soru sayısını azalt'));
        await tester.pump();
        expect(value, 10);
        for (var i = 0; i < 12; i++) {
          await tester.tap(
            find.bySemanticsLabel('Soru sayısını artır'),
            warnIfMissed: false,
          );
          await tester.pump();
        }
        expect(value, 50);
      });

      testWidgets('düğmeler 48 × 48 ve etiketli', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: IyStepper(value: 10, min: 0, max: 50, onChanged: (_) {}),
          ),
          palette: palette,
        );
        expectMinTarget(tester);
        expect(find.bySemanticsLabel('Azalt'), findsOneWidget);
        expect(find.bySemanticsLabel('Artır'), findsOneWidget);
        handle.dispose();
      });
    });
  }

  group('Oyun renk yüzleri', () {
    testWidgets('Oyun segmenti verilen yüz rengini kullanır', (tester) async {
      await pumpIy(
        tester,
        IySegmented<int>(
          segments: [
            IySegment(value: 0, label: 'Kolay', face: _faces.first),
            const IySegment(value: 1, label: 'Orta'),
          ],
          selected: 0,
          onChanged: (_) {},
        ),
        palette: IyPalette.oyun,
      );
      final deco = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.color == _faces.first.face);
      expect(deco, isNotEmpty);
    });
  });

  goldenMatrix(
    'iy_controls',
    (context) => IyScene(
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            IyChip(label: 'Namaz', selected: true, onChanged: (_) {}),
            IyChip(label: 'Oruç', selected: false, onChanged: (_) {}),
            IyChip(label: 'Abdest', selected: false, onChanged: (_) {}),
          ],
        ),
        IySegmented<int>(
          segments: _segments(),
          selected: 1,
          expand: true,
          onChanged: (_) {},
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IySwitch(value: true, semanticLabel: 'Açık', onChanged: (_) {}),
            IySwitch(value: false, semanticLabel: 'Kapalı', onChanged: (_) {}),
            IyStepper(value: 10, min: 10, max: 50, step: 5, onChanged: (_) {}),
          ],
        ),
      ],
    ),
    size: const Size(390, 520),
  );
}
