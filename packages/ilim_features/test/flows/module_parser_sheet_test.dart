/// Dal 1 ek yaması (B5): Rehber sayfası sonucun kaynağını gösterir ve
/// yapay zekâ sonucunda "Yanlış anladı" bağlantısı sunar. Kural sonucunda
/// (modülsüz Dal 1) görünüm değişmez.
///
/// Çocuk işareti notu (ADR 0023, 2026-12-20): modül [AssistantNote] iletirse
/// kartın altında "cihazında anlaşıldı" notu görünür; modül yokken görünmez.
library;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart'
    show FocusManager, RichText, Scrollable;

import '../support/assistant.dart';
import '../support/harness.dart';
import '../support/text_contrast.dart';

void main() {
  IyAssistantSource sourceOf(WidgetTester tester) =>
      tester.widget<IyAssistantSheet>(find.byType(IyAssistantSheet)).source;

  testWidgets('kural sonucu: "Cihazda çalışır", bildirim bağlantısı yok', (
    tester,
  ) async {
    await openAssistant(tester);
    expect(sourceOf(tester), IyAssistantSource.onDevice);
    await say(tester, 'Bana namazdan 20 soru sor.');
    expect(find.text('Yarışman Hazır!'), findsOneWidget);
    expect(sourceOf(tester), IyAssistantSource.onDevice);
    expect(find.text('Cihazda çalışır'), findsOneWidget);
    expect(find.text('Yanlış anladı'), findsNothing);
  });

  testWidgets('yapay zekâ sonucu: "Çevrimiçi" ve "Yanlış anladı"; '
      'dokununca teşekkür', (tester) async {
    var sent = 0;
    final parser = StubParser(
      Parsed(
        intent: QuizIntent(
          kind: QuizIntentKind.createRound,
          topics: SelectedTopics(const {'ilmihal.namaz'}),
          questionCount: 20,
        ),
        source: IntentSource.llm,
        reportMisunderstanding: () async => sent++,
      ),
    );
    await openAssistant(
      tester,
      overrides: [intentParserProvider.overrideWithValue(parser)],
    );
    // Açılışta sonuç yok: kaynak cihazda.
    expect(sourceOf(tester), IyAssistantSource.onDevice);
    await say(tester, 'namaz hakkında yirmi soru');
    expect(find.text('Yarışman Hazır!'), findsOneWidget);
    expect(sourceOf(tester), IyAssistantSource.online);
    expect(find.text('Çevrimiçi'), findsOneWidget);
    await tapText(tester, 'Yanlış anladı');
    expect(sent, 1);
    expect(find.text('Yanlış anladı'), findsNothing);
    expect(find.text('Teşekkürler, bildirimin alındı.'), findsOneWidget);
  });

  testWidgets('bildirimsiz yapay zekâ sonucunda bağlantı yok', (tester) async {
    final parser = StubParser(
      Parsed(
        intent: QuizIntent(
          kind: QuizIntentKind.createRound,
          topics: SelectedTopics(const {'ilmihal.namaz'}),
          questionCount: 20,
        ),
        source: IntentSource.llm,
      ),
    );
    await openAssistant(
      tester,
      overrides: [intentParserProvider.overrideWithValue(parser)],
    );
    await say(tester, 'namaz hakkında yirmi soru');
    expect(sourceOf(tester), IyAssistantSource.online);
    expect(find.text('Yanlış anladı'), findsNothing);
  });

  group('çocuk işareti notu', () {
    const command = '8 yaşındayım, imandan 10 soru sor';
    const informal =
        'Bu istek cihazında anlaşıldı. Çocuklar için ayrı bir profil '
        'açabilirsin.';
    const formal =
        'Bu istek cihazınızda anlaşıldı. Çocuklar için ayrı bir profil '
        'açabilirsiniz.';

    testWidgets('modül yokken (kural ayrıştırıcısı) not görünmez', (
      tester,
    ) async {
      await openAssistant(tester);
      await say(tester, command);
      expect(find.text('Yarışman Hazır!'), findsOneWidget);
      expect(find.byKey(assistantChildSignalNoteKey), findsNothing);
      expect(find.textContaining('cihazında anlaşıldı'), findsNothing);
    });

    testWidgets('not ileten ayrıştırıcı: kart kural sonucu, altında not; '
        'kaynak "Cihazda çalışır"', (tester) async {
      final parser = NotedRulesParser();
      await openAssistant(
        tester,
        overrides: [intentParserProvider.overrideWithValue(parser)],
      );
      // Açılışta not yok.
      expect(find.byKey(assistantChildSignalNoteKey), findsNothing);
      await say(tester, command);
      expect(find.text('Yarışman Hazır!'), findsOneWidget);
      expect(parser.plainCalls, 0);
      expect(find.text(informal), findsOneWidget);
      expect(sourceOf(tester), IyAssistantSource.onDevice);
      expect(find.text('Yanlış anladı'), findsNothing);
      // Not kartın altında, kapsam notunun üstünde.
      final note = tester.getTopLeft(find.byKey(assistantChildSignalNoteKey));
      expect(
        note.dy,
        greaterThan(tester.getBottomLeft(find.byType(AssistantCard)).dy),
      );
      expect(
        note.dy,
        lessThan(tester.getTopLeft(find.byKey(assistantScopeNoteKey)).dy),
      );
    });

    testWidgets('not boşsa görünmez', (tester) async {
      await openAssistant(
        tester,
        overrides: [
          intentParserProvider.overrideWithValue(NotedRulesParser(const {})),
        ],
      );
      await say(tester, 'Bana namazdan 20 soru sor.');
      expect(find.text('Yarışman Hazır!'), findsOneWidget);
      expect(find.byKey(assistantChildSignalNoteKey), findsNothing);
    });

    testWidgets('anlaşılamadı ve fetva reddinde de not görünür', (
      tester,
    ) async {
      await openAssistant(
        tester,
        overrides: [intentParserProvider.overrideWithValue(NotedRulesParser())],
      );
      await say(tester, '8 yaşındayım asdfgh');
      expect(find.text(informal), findsOneWidget);
      await say(tester, '8 yaşındayım, namazı kaçırırsam günah mı?');
      expect(find.text(informal), findsOneWidget);
      // Fetva reddinde kapsam notu tekrarlanmaz; çocuk notu yine görünür.
      expect(find.byKey(assistantScopeNoteKey), findsNothing);
    });

    testWidgets('Modern: "siz" dili', (tester) async {
      await openAssistant(
        tester,
        palette: IyPalette.modern,
        age: 40,
        overrides: [intentParserProvider.overrideWithValue(NotedRulesParser())],
      );
      await say(tester, command);
      expect(find.text(formal), findsOneWidget);
      expect(find.text(informal), findsNothing);
    });

    testWidgets('kapatıp açınca not silinir', (tester) async {
      await openAssistant(
        tester,
        overrides: [intentParserProvider.overrideWithValue(NotedRulesParser())],
      );
      await say(tester, command);
      expect(find.byKey(assistantChildSignalNoteKey), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Kapat').first);
      await settle(tester);
      await tester.ensureVisible(find.byKey(homeAssistantKey));
      await tester.tap(find.byKey(homeAssistantKey));
      await settle(tester);
      expect(find.byKey(assistantChildSignalNoteKey), findsNothing);
    });
  });

  group('çocuk işareti notu: büyük metin ve kontrast', () {
    for (final palette in IyPalette.values) {
      for (final scale in const [1.6, 2.0]) {
        testWidgets('${palette.name} · ×$scale: taşma yok, not görünür, '
            'kontrast ≥ 4.5', (tester) async {
          final semantics = tester.ensureSemantics();
          await openAssistant(
            tester,
            palette: palette,
            age: ageForPalette(palette),
            textScale: scale,
            overrides: [
              intentParserProvider.overrideWithValue(NotedRulesParser()),
            ],
          );
          await say(tester, '8 yaşındayım, imandan 10 soru sor');
          FocusManager.instance.primaryFocus?.unfocus();
          await settle(tester);
          expect(tester.takeException(), isNull);
          final panel = find
              .descendant(
                of: find.byType(IyAssistantSheet),
                matching: find.byType(Scrollable),
              )
              .first;
          await tester.scrollUntilVisible(
            find.byKey(assistantChildSignalNoteKey),
            100,
            scrollable: panel,
          );
          await settle(tester);
          expect(tester.takeException(), isNull);
          // Not sayfanın genişliğine sığar (satır kaydırılır, kesilmez).
          final note = tester.getRect(find.byKey(assistantChildSignalNoteKey));
          final sheet = tester.getRect(find.byType(IyAssistantSheet));
          expect(note.left, greaterThanOrEqualTo(sheet.left));
          expect(note.right, lessThanOrEqualTo(sheet.right));
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.byKey(assistantChildSignalNoteKey),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.didExceedMaxLines, isFalse);
          await expectTextContrast(
            tester,
            meetsGuideline(textContrastGuideline),
          );
          semantics.dispose();
        });
      }
    }
  });
}
