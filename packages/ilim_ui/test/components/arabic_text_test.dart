import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

/// Soru metninde Amiri yedeği ve yazı yönü. Metinler dini içerik değildir:
/// harf sırası ve anlamsız hareke dizileridir.
const _harfler = 'ا ب ت ث ج ح خ د ذ ر ز';

/// Üstün, şedde + üstün, şedde + esre, şedde + ötre (NFC sırası).
const _harekeli = 'بَ بَّ تِّ ثُّ';
const _karisik = 'Kukla harf dizisi: ا ب ت (üç harf)';

const _reviewCard = IyReviewCard(
  number: 1,
  tag: 'Kukla konu · Orta',
  question: _karisik,
  yourAnswer: 'Senin cevabın: س ش',
  correctAnswer: _harekeli,
  explanation: _harfler,
  sources: [],
);

Widget _scene() => Builder(
  builder: (context) => ColoredBox(
    // Cam'ın açık renk metni görünsün diye temanın zemini.
    color: IyTheme.of(context).colors.bgMid,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const IyQuestionCard(
            topic: 'Kukla konu',
            difficulty: 'Orta',
            text: _harfler,
          ),
          const IyQuestionCard(
            topic: 'Kukla konu',
            difficulty: 'Orta',
            text: _karisik,
          ),
          IyAnswerTile(letter: 'A', label: _harekeli, onPressed: () {}),
          // Oyun gerçek ekranda soruları beyaz yaprakta gösterir.
          if (IyTheme.of(context).palette == IyPalette.oyun)
            const IySurface(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: _reviewCard,
            )
          else
            _reviewCard,
        ],
      ),
    ),
  ),
);

void main() {
  test('yazı yönü: yalnız Arapça sağdan, Latin harfi olan soldan', () {
    expect(iyTextDirection(_harfler), TextDirection.rtl);
    expect(iyTextDirection(_harekeli), TextDirection.rtl);
    expect(iyTextDirection('س ش 12؟'), TextDirection.rtl);
    expect(iyTextDirection(_karisik), TextDirection.ltr);
    expect(iyTextDirection('س ile ش'), TextDirection.ltr);
    expect(iyTextDirection('Kukla soru?'), isNull);
    expect(iyTextDirection('12'), isNull);
  });

  for (final palette in IyPalette.values) {
    testWidgets('${palette.name}: soru, şık ve açıklama Amiri yedeğiyle', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpIy(
        tester,
        _scene(),
        palette: palette,
        size: const Size(390, 1600),
      );
      expect(tester.takeException(), isNull);

      for (final text in [_harfler, _harekeli, _karisik]) {
        final finder = find.text(text);
        expect(finder, findsWidgets, reason: text);
        for (final element in finder.evaluate()) {
          final paragraph = tester.widget<RichText>(
            find.descendant(
              of: find.byElementPredicate((e) => e == element),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.text.style!.fontFamilyFallback, [
            'packages/ilim_ui/Amiri',
          ], reason: '${palette.name}: $text');
          expect(
            paragraph.textDirection,
            text == _karisik ? TextDirection.ltr : TextDirection.rtl,
            reason: '${palette.name}: $text',
          );
        }
      }
    });
  }

  goldenMatrix(
    'arapca_metin',
    (context) => _scene(),
    size: const Size(390, 1300),
  );
}
