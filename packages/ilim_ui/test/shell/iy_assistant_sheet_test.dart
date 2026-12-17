import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';
import 'shell_samples.dart';

const _examples = [
  IyAssistantExample(
    label: 'Namazdan 20 soru',
    command: 'Bana namazdan 20 soru sor.',
  ),
  IyAssistantExample(
    label: 'Oruç · kolay',
    command: 'Oruçtan kolay sorular sor.',
  ),
  IyAssistantExample(
    label: 'Risale-i Nur',
    command: 'Risale-i Nur’dan 10 soru sor.',
  ),
  IyAssistantExample(
    label: 'Yanlışlarımı tekrar',
    command: 'Yanlışlarımı tekrar et.',
  ),
];

Widget _sheet({
  Widget? card,
  IyAssistantSource source = IyAssistantSource.onDevice,
  ValueChanged<String>? onSubmit,
  VoidCallback? onClose,
  VoidCallback? onMic,
  bool listening = false,
  TextEditingController? controller,
  String? nurSays,
}) => Padding(
  padding: const EdgeInsets.only(top: 100),
  child: Builder(
    builder: (context) => IyAssistantSheet(
      onClose: onClose ?? () {},
      onSubmit: onSubmit ?? (_) {},
      source: source,
      nurSays: nurSays,
      examples: _examples,
      onMic: onMic,
      listening: listening,
      controller: controller,
      child:
          card ??
          IyQuizReadyCard(
            variant: IyQuizReadyVariant.ready,
            command: 'Bana namazdan 20 soru sor.',
            rows: sampleRows,
            onStart: () {},
            onChange: () {},
          ),
    ),
  ),
);

void main() {
  for (final palette in allPalettes) {
    group('IyAssistantSheet · ${palette.name}', () {
      testWidgets('başlık, kaynak etiketi ve örnek çipler', (tester) async {
        await pumpIy(tester, _sheet(), palette: palette);
        expect(
          find.text(
            palette == IyPalette.oyun ? 'Akıllı Rehber Nur' : 'Akıllı Rehber',
          ),
          findsOneWidget,
        );
        expect(find.text('Cihazda çalışır'), findsOneWidget);
        expect(find.text('Çevrimiçi'), findsNothing);
        expect(find.text('Namazdan 20 soru'), findsOneWidget);
      });

      testWidgets('çevrimiçi etiketi', (tester) async {
        await pumpIy(
          tester,
          _sheet(source: IyAssistantSource.online),
          palette: palette,
        );
        expect(find.text('Çevrimiçi'), findsOneWidget);
        expect(find.text('Cihazda çalışır'), findsNothing);
      });

      testWidgets('Nur yalnızca Oyun\'da ve konuşma metni verilince çıkar', (
        tester,
      ) async {
        await pumpIy(tester, _sheet(nurSays: 'Hazırladım!'), palette: palette);
        expect(
          find.byType(IyNurMascot),
          palette == IyPalette.oyun ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Hazırladım!'),
          palette == IyPalette.oyun ? findsOneWidget : findsNothing,
        );
      });

      testWidgets('metin gönderilir, kırpılır ve alan temizlenir', (
        tester,
      ) async {
        final sent = <String>[];
        await pumpIy(tester, _sheet(onSubmit: sent.add), palette: palette);
        await tester.enterText(find.byType(TextField), '  oruçtan 10 soru  ');
        await tester.tap(find.bySemanticsLabel('Gönder'));
        await tester.pump();
        expect(sent, ['oruçtan 10 soru']);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty,
        );
      });

      testWidgets('boş metin gönderilmez', (tester) async {
        final sent = <String>[];
        await pumpIy(tester, _sheet(onSubmit: sent.add), palette: palette);
        await tester.tap(find.bySemanticsLabel('Gönder'));
        await tester.pump();
        expect(sent, isEmpty);
      });

      testWidgets('metin alanı en çok 200 karakter alır', (tester) async {
        await pumpIy(tester, _sheet(), palette: palette);
        await tester.enterText(find.byType(TextField), 'a' * 250);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          hasLength(IyAssistantSheet.maxLength),
        );
        expect(IyAssistantSheet.maxLength, 200);
      });

      testWidgets('örnek çipe dokunmak komutu gönderir', (tester) async {
        final sent = <String>[];
        await pumpIy(tester, _sheet(onSubmit: sent.add), palette: palette);
        await tester.tap(find.text('Oruç · kolay'));
        expect(sent, ['Oruçtan kolay sorular sor.']);
      });

      testWidgets('mikrofon geri çağrısı yoksa gizli, varsa görünür', (
        tester,
      ) async {
        await pumpIy(tester, _sheet(), palette: palette);
        expect(find.byIcon(Icons.mic_none_rounded), findsNothing);
        var taps = 0;
        await pumpIy(tester, _sheet(onMic: () => taps++), palette: palette);
        expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
        await tester.tap(find.byIcon(Icons.mic_none_rounded));
        expect(taps, 1);
      });

      testWidgets('dinlerken "Dinliyorum…" görünür ve canlı bölgede duyulur', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          _sheet(onMic: () {}, listening: true),
          palette: palette,
          reduceMotion: true,
        );
        expect(find.text('Dinliyorum…'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        final data = tester
            .getSemantics(find.bySemanticsLabel('Dinliyorum…'))
            .getSemanticsData();
        expect(data.flagsCollection.isLiveRegion, isTrue);
        handle.dispose();
      });

      testWidgets('hareketi azaltta ses dalgası ve Nur döngüsü yok', (
        tester,
      ) async {
        await pumpIy(
          tester,
          _sheet(onMic: () {}, listening: true, nurSays: 'Merhaba'),
          palette: palette,
          reduceMotion: true,
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('hareket açıkken dinleme dalgası döner', (tester) async {
        await pumpIy(
          tester,
          _sheet(onMic: () {}, listening: true),
          palette: palette,
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('kapat düğmesi çalışır ve dokunma hedefleri ≥ 48 dp', (
        tester,
      ) async {
        var closed = 0;
        await pumpIy(
          tester,
          _sheet(onClose: () => closed++, onMic: () {}),
          palette: palette,
        );
        expectMinTarget(tester);
        await tester.tap(find.bySemanticsLabel('Kapat'));
        expect(closed, 1);
      });

      testWidgets('uzun kartta yalnızca kart kayar; alan ve çipler yerinde', (
        tester,
      ) async {
        final card = IyQuizReadyCard(
          variant: IyQuizReadyVariant.ready,
          command: 'x',
          rows: sampleRows,
          notes: [
            for (var i = 0; i < 12; i++)
              'Uyarı satırı numara $i, biraz uzun bir metin.',
          ],
        );
        await pumpIy(tester, _sheet(card: card), palette: palette);
        final fieldBefore = tester.getTopLeft(find.byType(TextField));
        final chipBefore = tester.getTopLeft(find.text('Namazdan 20 soru'));
        final scrollable = find.ancestor(
          of: find.byType(IyQuizReadyCard),
          matching: find.byType(Scrollable),
        );
        await tester.drag(find.byType(IyQuizReadyCard), const Offset(0, -300));
        await tester.pump();
        expect(
          tester.state<ScrollableState>(scrollable.first).position.pixels,
          greaterThan(0),
        );
        expect(tester.getTopLeft(find.byType(TextField)), fieldBefore);
        expect(tester.getTopLeft(find.text('Namazdan 20 soru')), chipBefore);
        expect(tester.takeException(), isNull);
      });

      testWidgets('metin ölçeği 1.6\'da taşma yok', (tester) async {
        await pumpIy(
          tester,
          _sheet(
            onMic: () {},
            nurSays: 'Hazırladım! Bir bak, beğenirsen başla.',
          ),
          palette: palette,
          textScale: 1.6,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('büyük metin ölçeğinde başlık kelime ortasından bölünmez '
          've kaynak etiketi görünür kalır (1.6 ve 2.0)', (tester) async {
        final title = palette == IyPalette.oyun
            ? 'Akıllı Rehber Nur'
            : 'Akıllı Rehber';
        for (final scale in [1.0, 1.6, 2.0]) {
          // Galerideki gibi sayfa kenar boşluklu (16 dp) dar alan.
          await pumpIy(
            tester,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _sheet(onMic: () {}),
            ),
            palette: palette,
            textScale: scale,
          );
          expect(tester.takeException(), isNull);
          final text = find.text(title);
          final paragraph = tester.renderObject<RenderParagraph>(text);
          final style = tester.widget<Text>(text).style!;
          for (final word in title.split(' ')) {
            final painter = TextPainter(
              text: TextSpan(text: word, style: style),
              textDirection: TextDirection.ltr,
              textScaler: TextScaler.linear(scale),
            )..layout();
            expect(
              painter.width,
              lessThanOrEqualTo(paragraph.size.width + 0.5),
              reason: '"$word" ×$scale: başlık ${paragraph.size.width} dp',
            );
            painter.dispose();
          }
          final badge = tester.getRect(find.text('Cihazda çalışır'));
          final close = tester.getRect(
            find.byWidgetPredicate(
              (w) => w is IyPressable && w.semanticLabel == 'Kapat',
            ),
          );
          expect(badge.right, lessThanOrEqualTo(close.left), reason: '×$scale');
        }
      });
    });
  }

  for (final (name, builder) in <(String, Widget Function())>[
    (
      'hazir',
      () => _sheet(
        nurSays: 'Hazırladım! Bir bak, beğenirsen başla.',
        onMic: () {},
      ),
    ),
    (
      'cevrimici',
      () => _sheet(
        source: IyAssistantSource.online,
        nurSays: 'Hazırladım! Bir bak, beğenirsen başla.',
      ),
    ),
    (
      'dinliyor',
      () => _sheet(onMic: () {}, listening: true, nurSays: 'Seni dinliyorum!'),
    ),
  ]) {
    goldenMatrix('iy_assistant_sheet_$name', (context) {
      final iy = IyTheme.of(context);
      return Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    iy.colors.bgTop,
                    iy.colors.bgMid,
                    iy.colors.bgBottom,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(child: ColoredBox(color: iy.shell.sheetScrim)),
          Positioned.fill(child: builder()),
        ],
      );
    });
  }
}
