import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

void main() {
  for (final palette in allPalettes) {
    group('IyTextField · ${palette.name}', () {
      testWidgets('metin girilir ve bildirilir; alan yüksekliği tokendan', (
        tester,
      ) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        String? changed;
        await pumpIy(
          tester,
          IyTextField(
            label: 'Adın',
            controller: controller,
            onChanged: (v) => changed = v,
          ),
          palette: palette,
        );
        await tester.enterText(find.byType(TextField), 'Zeynep');
        expect(controller.text, 'Zeynep');
        expect(changed, 'Zeynep');
        final comp = IyComponents.forPalette(palette);
        // Yükseklik çerçeve dahil (border-box): alanı saran kutu token kadar.
        final box = find
            .ancestor(of: find.byType(TextField), matching: find.byType(Center))
            .first;
        expect(
          tester.getSize(box).height,
          greaterThanOrEqualTo(comp.fieldHeight),
        );
      });

      testWidgets('sayı alanı: sayı klavyesi, yalnızca rakam, en çok 2 hane', (
        tester,
      ) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await pumpIy(
          tester,
          IyTextField.numeric(label: 'Yaşın', controller: controller),
          palette: palette,
        );
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.keyboardType, TextInputType.number);
        await tester.enterText(find.byType(TextField), 'a1b2c3');
        expect(controller.text, '12');
        await tester.enterText(find.byType(TextField), '7');
        expect(controller.text, '7');
      });

      testWidgets('metin alanı sayı klavyesi açmaz', (tester) async {
        await pumpIy(
          tester,
          const IyTextField(label: 'Adın'),
          palette: palette,
        );
        expect(
          tester.widget<TextField>(find.byType(TextField)).keyboardType,
          isNot(TextInputType.number),
        );
      });

      testWidgets('etiket ekran okuyucuya alan adı olarak verilir', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          const IyTextField.numeric(label: 'Yaşın'),
          palette: palette,
        );
        expect(find.bySemanticsLabel(RegExp('Yaşın')), findsWidgets);
        final data = semanticsOf(tester, find.byType(TextField));
        expect(data.flagsCollection.isTextField, isTrue);
        handle.dispose();
      });

      testWidgets('odaklanınca çerçeve odak rengine döner', (tester) async {
        final comp = IyComponents.forPalette(palette);
        await pumpIy(
          tester,
          const IyTextField(label: 'Adın'),
          palette: palette,
        );
        Color border() {
          // Çerçeveler ağaç sırasıyla: kutu çerçevesi ya da cam kenarı
          // ([IyGlassFinish]). Cam'da odak çerçevesi, yüzeyin üstüne
          // bindirilen son kutudur.
          final borders = tester
              .widgetList(
                find.descendant(
                  of: find.byType(IyTextField),
                  matching: find.byWidgetPredicate(
                    (w) => w is DecoratedBox || w is IyGlassFinish,
                  ),
                ),
              )
              .map<Color?>(
                (w) => switch (w) {
                  IyGlassFinish(:final rim) => rim.border,
                  DecoratedBox(
                    decoration: BoxDecoration(:final Border border),
                  ) =>
                    border.top.color,
                  _ => null,
                },
              )
              .whereType<Color>();
          return borders.last;
        }

        expect(border(), comp.fieldBorder);
        await tester.tap(find.byType(TextField));
        await tester.pump();
        expect(border(), comp.fieldFocusBorder);
      });

      testWidgets('metin ölçeği 1.6 taşmaz', (tester) async {
        await pumpIy(
          tester,
          const Column(
            children: [
              IyTextField(label: 'Takma adın', hint: 'Bir ad yaz'),
              IyTextField.numeric(label: 'Yaşın', hint: 'Yaş'),
            ],
          ),
          palette: palette,
          textScale: 1.6,
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  goldenMatrix(
    'iy_text_field',
    (context) => IyScene(
      children: [
        IyTextField(
          label: 'Adın',
          controller: TextEditingController(text: 'Zeynep'),
        ),
        IyTextField.numeric(
          label: 'Yaşın',
          controller: TextEditingController(text: '12'),
        ),
        const IyTextField.numeric(label: 'Yaşın', hint: 'Yaş'),
      ],
    ),
    size: const Size(390, 560),
  );
}
