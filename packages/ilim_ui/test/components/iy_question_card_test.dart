import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/round_expectations.dart';
import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Soru kartı (tuval `*-Soru.dc.html`): konu ve zorluk etiketi, soru metni,
/// isteğe bağlı "Soruyu sesli oku" düğmesi.
///
/// - Oyun: beyaz 3B kart (en az 168 dp), iki ayrı hap (konu, zorluk).
/// - Cam: cam kart (en az 172 dp), tek hap "Konu · Orta".
/// - Modern: kartsız metin (en az 150 dp), "KONU · ORTA".
///
/// Hadis künyesi bu karta girmez (A4 karar 7): kaynak A5 açıklama ekranında
/// gösterilir. Düğme yalnızca `onReadAloud` verilince çizilir (yetenek
/// yokken Dal 1'de hiç görünmez).
const _topic = 'Kukla konu';
const _difficulty = 'Orta';
const _text = 'Kukla soru metni nedir?';
final _long = List.generate(8, (i) => 'Kukla soru cümlesi ${i + 1}').join(', ');

const _size = Size(390, 520);

/// Uzun soru metni 1.6 ölçekte kartı uzatır; sahne kartı sığdıracak kadar
/// uzundur (kart kırpmaz, uzar).
const _tall = Size(390, 1300);

double _minHeight(IyPalette palette) => switch (palette) {
  IyPalette.oyun => 168,
  IyPalette.modern => 150,
  _ => 172,
};

Widget _card({String text = _text, VoidCallback? onReadAloud}) => Padding(
  padding: const EdgeInsets.all(20),
  child: Align(
    alignment: Alignment.topCenter,
    child: IyQuestionCard(
      topic: _topic,
      difficulty: _difficulty,
      text: text,
      onReadAloud: onReadAloud,
    ),
  ),
);

void main() {
  for (final palette in allPalettes) {
    group('IyQuestionCard · ${palette.name}', () {
      testWidgets('konu, zorluk ve soru metni görünür', (tester) async {
        await pumpIy(tester, _card(), palette: palette, size: _size);
        final all = visibleText(tester, find.byType(IyQuestionCard));
        expect(all, contains(trUpper(_topic)));
        expect(all, contains(trUpper(_difficulty)));
        expect(findTextCI(_text), findsOneWidget);
      });

      testWidgets('soru metninden başka metin yok: hadis künyesi vb. '
          'bulunmaz (karar 7)', (tester) async {
        await pumpIy(tester, _card(), palette: palette, size: _size);
        final allowed = {
          trUpper(_topic),
          trUpper(_difficulty),
          trUpper('$_topic · $_difficulty'),
          trUpper(_text),
        };
        final seen = <String>[];
        for (final t in tester.widgetList<Text>(
          find.descendant(
            of: find.byType(IyQuestionCard),
            matching: find.byType(Text),
          ),
        )) {
          final s = t.data ?? t.textSpan?.toPlainText() ?? '';
          if (s.trim().isNotEmpty) seen.add(trUpper(s));
        }
        expect(seen, isNotEmpty);
        for (final s in seen) {
          expect(allowed, contains(s), reason: 'beklenmeyen metin: "$s"');
        }
      });

      testWidgets('en az tuvaldeki yükseklikte', (tester) async {
        await pumpIy(tester, _card(), palette: palette, size: _size);
        expect(
          tester.getSize(find.byType(IyQuestionCard)).height,
          greaterThanOrEqualTo(_minHeight(palette)),
        );
      });

      testWidgets('sesli oku düğmesi yalnız onReadAloud verilince çizilir', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(tester, _card(), palette: palette, size: _size);
        expect(
          find.byType(IyPressable),
          findsNothing,
          reason: 'kart dokunulmaz',
        );
        expect(find.bySemanticsLabel('Soruyu sesli oku'), findsNothing);

        await pumpIy(
          tester,
          _card(onReadAloud: () {}),
          palette: palette,
          size: _size,
        );
        expect(find.byType(IyPressable), findsOneWidget);
        expect(find.bySemanticsLabel('Soruyu sesli oku'), findsOneWidget);
        handle.dispose();
      });

      testWidgets('sesli oku düğmesi ≥ 48 × 48 dp, dokununca bir kez çağrılır, '
          'düğme olarak okunur', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        for (final scale in [1.0, 1.6]) {
          await pumpIy(
            tester,
            _card(onReadAloud: () => taps++),
            palette: palette,
            size: _size,
            textScale: scale,
          );
          final size = tester.getSize(find.byType(IyPressable));
          expect(size.width, greaterThanOrEqualTo(48), reason: '×$scale');
          expect(size.height, greaterThanOrEqualTo(48), reason: '×$scale');
        }
        final data = tester
            .getSemantics(find.bySemanticsLabel('Soruyu sesli oku'))
            .getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        await tester.tap(find.byType(IyPressable));
        await tester.pump();
        expect(taps, 1);
        handle.dispose();
      });

      testWidgets('düğme soru metnini örtmez', (tester) async {
        await pumpIy(
          tester,
          _card(onReadAloud: () {}),
          palette: palette,
          size: _size,
        );
        final button = tester.getRect(find.byType(IyPressable));
        final text = tester.getRect(findTextCI(_text));
        expect(button.overlaps(text), isFalse);
      });

      testWidgets('metin ölçeği 1.6 ve uzun soru: taşma yok, metin kartın '
          'içinde', (tester) async {
        await pumpIy(
          tester,
          _card(text: _long, onReadAloud: () {}),
          palette: palette,
          size: _tall,
          textScale: 1.6,
        );
        expect(tester.takeException(), isNull);
        final card = tester.getRect(find.byType(IyQuestionCard));
        final text = tester.getRect(findTextCI(_long));
        expect(card.contains(text.topLeft), isTrue);
        expect(
          card.contains(text.bottomRight - const Offset(0.5, 0.5)),
          isTrue,
        );
        // Uzun metin kartı uzatır; sabit yükseklikte kırpmaz.
        expect(card.height, greaterThanOrEqualTo(text.height));
        expect(card.width, lessThanOrEqualTo(_size.width));
      });

      testWidgets('soru metni gövde metni kontrastında (≥ 4.5:1)', (
        tester,
      ) async {
        final c = IyColors.forPalette(palette);
        await pumpIy(
          tester,
          ColoredBox(color: c.bgMid, child: _card()),
          palette: palette,
          size: _size,
          reduceMotion: true,
        );
        await tester.pump();
        final data = await captureScreen(tester);
        final finder = findTextCI(_text);
        final worst = worstRingContrast(
          data,
          _size.width.round(),
          _size.height.round(),
          tester.getRect(finder),
          textColorOf(tester, finder),
        );
        expect(
          worst,
          greaterThanOrEqualTo(kBodyContrast),
          reason: '${worst.toStringAsFixed(2)}:1',
        );
      });

      testWidgets(
        'uzun soruda kaydırma ya da kırpma yok: soru metni tam çizilir',
        (tester) async {
          await pumpIy(
            tester,
            _card(text: _long),
            palette: palette,
            size: const Size(390, 900),
          );
          // Metin tek parça ve kesilmemiş: son sözcüğü de metinde.
          final shown = tester.widget<Text>(findTextCI(_long));
          expect(shown.overflow, anyOf(isNull, TextOverflow.clip));
          expect(shown.maxLines, isNull);
          expect(tester.takeException(), isNull);
        },
      );
    });
  }

  // Kullanıcı kararı 2026-12-16: Modern'de etiket ve soru metni ortalı
  // (tuvaldeki sola yaslı düzenden bilinçli sapma); Oyun ve Cam tuvaldeki
  // gibi sola yaslı kalır.
  group('yatay hizalama', () {
    for (final scale in [1.0, 1.6]) {
      for (final readAloud in [false, true]) {
        testWidgets('Modern ×$scale${readAloud ? ', sesli oku düğmesiyle' : ''}'
            ': etiket ve soru metni kartın ortasında (≤ 1 dp)', (tester) async {
          for (final text in [_text, _long]) {
            await pumpIy(
              tester,
              _card(text: text, onReadAloud: readAloud ? () {} : null),
              palette: IyPalette.modern,
              size: _tall,
              textScale: scale,
            );
            final center = tester.getCenter(find.byType(IyQuestionCard)).dx;
            final label = paintedTextRect(
              tester,
              findTextCI('$_topic · $_difficulty'),
            );
            final question = paintedTextRect(tester, findTextCI(text));
            expect(
              label.center.dx,
              closeTo(center, 1),
              reason: 'etiket $label / $center',
            );
            expect(
              question.center.dx,
              closeTo(center, 1),
              reason: 'soru $question / $center',
            );
            final shown = tester.widget<Text>(findTextCI(text));
            expect(shown.textAlign, TextAlign.center);
          }
        });
      }
    }

    for (final palette in [
      IyPalette.oyun,
      IyPalette.camNight,
      IyPalette.camDay,
    ]) {
      testWidgets('${palette.name}: soru metni sola yaslı (tuval)', (
        tester,
      ) async {
        await pumpIy(tester, _card(), palette: palette, size: _size);
        final box = tester.getRect(findTextCI(_text));
        final painted = paintedTextRect(tester, findTextCI(_text));
        // Metin kutudan dar: sola yaslı ile ortalı burada ayrışır.
        expect(painted.width, lessThan(box.width - 10));
        expect(painted.left, closeTo(box.left, 1));
      });
    }
  });

  for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
    group('IyQuestionCard Yüksek kalite · ${palette.name}', () {
      testWidgets(
        'Cam kart tuvaldeki bulanıklığı (22, doygunluk 1.6) kullanır',
        (tester) async {
          await pumpIy(
            tester,
            IyGlassScope(child: _card()),
            palette: palette,
            size: _size,
            quality: VisualQuality.high,
          );
          final filters = tester.widgetList<BackdropFilter>(
            find.descendant(
              of: find.byType(IyQuestionCard),
              matching: find.byType(BackdropFilter),
            ),
          );
          expect(filters, isNotEmpty);
          expect(filters.first.filter.toString(), contains('22.0'));
        },
      );

      testWidgets('Dengeli ve şeffaflığı azaltta bulanıklık yok', (
        tester,
      ) async {
        for (final (quality, reduce) in [
          (VisualQuality.balanced, false),
          (VisualQuality.batterySaver, false),
          (VisualQuality.high, true),
        ]) {
          await pumpIy(
            tester,
            IyGlassScope(child: _card()),
            palette: palette,
            size: _size,
            quality: quality,
            reduceTransparency: reduce,
          );
          expect(
            find.descendant(
              of: find.byType(IyQuestionCard),
              matching: find.byType(BackdropFilter),
            ),
            findsNothing,
            reason: '$quality reduceTransparency: $reduce',
          );
        }
      });
    });
  }

  testWidgets('Oyun ve Modern Yüksek kalitede de bulanıklık çizmez (cam yok)', (
    tester,
  ) async {
    for (final palette in [IyPalette.oyun, IyPalette.modern]) {
      await pumpIy(
        tester,
        IyGlassScope(child: _card()),
        palette: palette,
        size: _size,
        quality: VisualQuality.high,
      );
      expect(find.byType(BackdropFilter), findsNothing, reason: palette.name);
    }
  });

  // A6 tur B: sesli oku düğmesi üç durumda (okunmadı, okunuyor) ve ses
  // simgeleri ayrışır.
  group('IyReadAloudButton durumları', () {
    Finder glyphOf(IyGlyph g) =>
        find.byWidgetPredicate((w) => w is IyGlyphIcon && w.glyph == g);

    for (final palette in IyPalette.values) {
      testWidgets('okunuyor: durdur karesi ve vurgu zemini · '
          '${palette.name}', (tester) async {
        Widget button({required bool speaking}) => IyReadAloudButton(
          label: 'Soruyu sesli oku',
          onPressed: () {},
          speaking: speaking,
        );
        await pumpIy(
          tester,
          button(speaking: false),
          palette: palette,
          reduceMotion: true,
        );
        expect(glyphOf(IyGlyph.speaker), findsOneWidget);
        expect(glyphOf(IyGlyph.stop), findsNothing);
        final iy = IyTheme.of(tester.element(find.byType(IyReadAloudButton)));
        Color? restFill() {
          for (final box in tester.widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(IyReadAloudButton),
              matching: find.byType(DecoratedBox),
            ),
          )) {
            final d = box.decoration;
            if (d is BoxDecoration && d.color != null && d.color!.a > 0) {
              return d.color;
            }
          }
          return null;
        }

        final rest = restFill();

        await pumpIy(
          tester,
          button(speaking: true),
          palette: palette,
          reduceMotion: true,
        );
        expect(glyphOf(IyGlyph.stop), findsOneWidget);
        expect(glyphOf(IyGlyph.speaker), findsNothing);
        // Oyun ve Modern düz dolgu taşır; Cam'da vurgu cam türüyle gelir
        // (selected). Düz dolgu olanlarda zemin değişir.
        if (palette == IyPalette.oyun) {
          expect(restFill(), iy.colors.oyun!.turquoise);
          expect(restFill(), isNot(rest));
        } else if (palette == IyPalette.modern) {
          expect(restFill(), iy.colors.modern!.accentSoft);
          expect(restFill(), isNot(rest));
        }
        // Simge, vurgu zemininin üstünde ≥ 3:1 (arayüz simgesi).
        final glyph = tester.widget<IyGlyphIcon>(glyphOf(IyGlyph.stop));
        final fill = restFill() ?? iy.colors.bgMid;
        if (palette == IyPalette.oyun || palette == IyPalette.modern) {
          expect(
            contrastRatio(glyph.color, fill),
            greaterThanOrEqualTo(3),
            reason: palette.name,
          );
        }
      });
    }

    testWidgets('durdur karesi dolu ve belirgin; iki dalgalı hoparlör üst '
        'çubuk içindir', (tester) async {
      expect(IyGlyph.stop.filled, isTrue);
      expect(IyGlyph.stop.paths.single, 'M7 7h10v10H7z');
      expect(IyGlyph.speaker.paths.length, 2, reason: 'gövde + tek dalga');
      expect(IyGlyph.speakerWaves.paths.length, 3, reason: 'gövde + iki dalga');
    });
  });

  goldenMatrix(
    'iy_question_card/read_aloud_states',
    (context) => IyScene(
      children: [
        Row(
          spacing: 16,
          children: [
            IyReadAloudButton(label: 'Soruyu sesli oku', onPressed: () {}),
            IyReadAloudButton(
              label: 'Okumayı durdur',
              onPressed: () {},
              speaking: true,
            ),
          ],
        ),
      ],
    ),
    size: const Size(390, 140),
  );

  goldenMatrix(
    'iy_question_card/with_read_aloud',
    (context) => IyScene(
      children: [
        IyQuestionCard(
          topic: _topic,
          difficulty: _difficulty,
          text: _text,
          onReadAloud: () {},
        ),
      ],
    ),
    size: _size,
  );

  goldenMatrix(
    'iy_question_card/long_text',
    (context) => IyScene(
      children: [
        IyQuestionCard(topic: _topic, difficulty: _difficulty, text: _long),
      ],
    ),
    size: _tall,
  );
}
