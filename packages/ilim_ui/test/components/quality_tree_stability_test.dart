import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/golden_matrix.dart';

/// Kalite (Dengeli ↔ Yüksek, "Otomatik"in oturum içindeki kendiliğinden
/// geçişi dahil) ve şeffaflığı azalt değişince cam bileşenlerin ağacı aynı
/// kalır: içerideki durum (sayaç, metin alanının odağı) sıfırlanmaz, boyut
/// değişmez.
class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int value = 0;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 60, height: 24, child: Text('$value'));
}

/// Aynı ağacı yalnızca ayarları değiştirerek yeniden kurar (sıfırlamadan).
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required VisualQuality quality,
  bool reduceTransparency = false,
  IyPalette palette = IyPalette.camNight,
  Alignment alignment = Alignment.center,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: themeForPalette(palette),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: IyVisualSettings(
        quality: quality,
        reduceTransparency: reduceTransparency,
        camBrightness: palette == IyPalette.camDay
            ? Brightness.light
            : Brightness.dark,
        child: Material(
          type: MaterialType.transparency,
          child: IyGlassScope(
            child: Align(alignment: alignment, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Sırayla denenen ayarlar: her geçiş en az bir kez ağacı değiştirebilirdi.
const _steps = <(VisualQuality, bool)>[
  (VisualQuality.balanced, false),
  (VisualQuality.high, false),
  (VisualQuality.batterySaver, false),
  (VisualQuality.high, true),
  (VisualQuality.high, false),
  (VisualQuality.balanced, false),
];

void main() {
  group('kalite değişince durum korunur', () {
    final cases = <String, Widget>{
      'IySurface': const IySurface(child: _Counter()),
      'IySurface (iç içe)': const IySurface(
        padding: EdgeInsets.all(12),
        child: IySurface(kind: IySurfaceKind.selected, child: _Counter()),
      ),
      'IyGlassPane (tarifli)': IyGlassPane(
        fillTop: const Color(0x33FFFFFF),
        fillBottom: const Color(0x11FFFFFF),
        rim: const IyGlassRim(border: Color(0x44FFFFFF)),
        radius: BorderRadius.circular(12),
        backdrop: IyGlassBackdrop.answer,
        child: const _Counter(),
      ),
      'IyBackdropBlur': const IyBackdropBlur(
        blur: IyGlassBackdrop.orb,
        circle: true,
        child: _Counter(),
      ),
    };
    for (final MapEntry(key: name, value: widget) in cases.entries) {
      testWidgets(name, (tester) async {
        await _pump(tester, widget, quality: VisualQuality.balanced);
        tester.state<_CounterState>(find.byType(_Counter)).value = 7;
        for (final (quality, reduce) in _steps.skip(1)) {
          await _pump(
            tester,
            widget,
            quality: quality,
            reduceTransparency: reduce,
          );
          expect(
            tester.state<_CounterState>(find.byType(_Counter)).value,
            7,
            reason: '$quality reduceTransparency=$reduce',
          );
        }
      });
    }
  });

  testWidgets('Akıllı Rehber: kalite değişince metin alanı odağını ve '
      'yazılanı korur', (tester) async {
    final controller = TextEditingController(text: 'namaz');
    addTearDown(controller.dispose);
    Widget sheet() => IyAssistantSheet(
      onClose: () {},
      onSubmit: (_) {},
      controller: controller,
      source: IyAssistantSource.onDevice,
      examples: const [],
      child: const SizedBox(height: 10),
    );
    for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        sheet(),
        quality: VisualQuality.balanced,
        palette: palette,
        alignment: Alignment.bottomCenter,
      );
      await tester.showKeyboard(find.byType(EditableText));
      final node = tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode;
      expect(node.hasFocus, isTrue);
      for (final (quality, reduce) in _steps.skip(1)) {
        await _pump(
          tester,
          sheet(),
          quality: quality,
          reduceTransparency: reduce,
          palette: palette,
          alignment: Alignment.bottomCenter,
        );
        final now = tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode;
        expect(now.hasFocus, isTrue, reason: '${palette.name} $quality');
        expect(controller.text, 'namaz');
      }
    }
  });

  group('üst düzey anahtar Yüksek\'te de aynı boyutta', () {
    for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
      testWidgets(palette.name, (tester) async {
        final sizes = <VisualQuality, List<Size>>{};
        for (final quality in VisualQuality.values) {
          await _pump(
            tester,
            IySwitch(value: true, semanticLabel: 'Ses', onChanged: (_) {}),
            quality: quality,
            palette: palette,
          );
          sizes[quality] = [
            tester.getSize(find.byType(IySwitch)),
            tester.getSize(find.byType(IyBackdropBlur)),
            for (final box in tester.renderObjectList<RenderBox>(
              find.descendant(
                of: find.byType(IyBackdropBlur),
                matching: find.byType(DecoratedBox),
              ),
            ))
              box.size,
          ];
        }
        final balanced = sizes[VisualQuality.balanced]!;
        expect(balanced[1], const Size(54, 32), reason: 'tuvaldeki yol');
        expect(balanced.skip(2), everyElement(isNot(Size.zero)));
        expect(sizes[VisualQuality.high], balanced);
        expect(sizes[VisualQuality.batterySaver], balanced);
      });
    }
  });

  group('gerçek camın içindeki tarifli pane', () {
    List<Color> paneFill(WidgetTester tester) {
      final decoration = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(IyAnswerTile),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((d) => d.gradient != null || d.color != null);
      return decoration.gradient is LinearGradient
          ? (decoration.gradient! as LinearGradient).colors
          : [decoration.color!];
    }

    Widget tileInCard() => IySurface(
      padding: const EdgeInsets.all(12),
      child: IyAnswerTile(
        letter: 'A',
        label: 'Günde beş vakit',
        index: 0,
        onPressed: () {},
      ),
    );

    Widget tileAlone() => IyAnswerTile(
      letter: 'A',
      label: 'Günde beş vakit',
      index: 0,
      onPressed: () {},
    );

    for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
      testWidgets('${palette.name}: ikinci bulanıklık yok, imitationUnderlay '
          'var', (tester) async {
        final glass = IyGlass.forPalette(palette);
        await _pump(
          tester,
          tileAlone(),
          quality: VisualQuality.balanced,
          palette: palette,
        );
        final plain = paneFill(tester);

        await tester.pumpWidget(const SizedBox());
        await _pump(
          tester,
          tileInCard(),
          quality: VisualQuality.high,
          palette: palette,
        );
        expect(
          find.descendant(
            of: find.byType(IyAnswerTile),
            matching: find.byType(BackdropFilter),
          ),
          findsNothing,
        );
        expect(paneFill(tester), [
          for (final c in plain) Color.alphaBlend(c, glass.imitationUnderlay),
        ]);
      });
    }
  });
}
