/// Akıllı Rehber testlerinin yardımcıları.
library;

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'harness.dart';

/// Ana ekranı kurar ve Rehber'i komut çubuğundan açar.
Future<Harness> openAssistant(
  WidgetTester tester, {
  int age = 19,
  FakeQuestions? questions,
  List<Override> overrides = const [],
  IyPalette palette = IyPalette.camNight,
  double textScale = 1,
  Size size = const Size(390, 844),
  AppearancePrefs appearance = const AppearancePrefs(),
}) async {
  final app = await pumpApp(
    tester,
    palette: palette,
    textScale: textScale,
    size: size,
    profile: sampleProfile(age: age).copyWith(appearance: appearance),
    questions: questions,
    overrides: overrides,
  );
  await tester.ensureVisible(find.byKey(homeAssistantKey));
  await tester.tap(find.byKey(homeAssistantKey));
  await settle(tester);
  return app;
}

/// Rehber'in metin alanı.
TextEditingController assistantField(WidgetTester tester) => tester
    .widget<TextField>(
      find.descendant(
        of: find.byType(IyAssistantSheet),
        matching: find.byType(TextField),
      ),
    )
    .controller!;

/// Komutu yazar ve gönderir.
Future<void> say(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(IyAssistantSheet),
      matching: find.byType(TextField),
    ),
    text,
  );
  await tester.pump();
  final send = find.bySemanticsLabel('Gönder');
  await tester.ensureVisible(send);
  await tester.pump();
  await tester.tap(send);
  await settle(tester);
}

/// Görünür kılıp metne dokunur.
Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

/// Sabit sonuç döndüren ayrıştırıcı.
final class StubParser implements IntentParser {
  /// Ayrıştırıcı.
  StubParser(this.result);

  /// Sonuç.
  final IntentParseResult result;

  @override
  String get id => 'stub';

  @override
  Future<IntentParseResult> parse(String text, IntentContext context) async =>
      result;
}

/// Sonucu test tamamlayana kadar bekleyen ayrıştırıcı.
final class HeldParser implements IntentParser {
  /// Bekleyen sonuç.
  Completer<IntentParseResult>? pending;

  @override
  String get id => RuleBasedIntentParser.parserId;

  @override
  Future<IntentParseResult> parse(String text, IntentContext context) =>
      (pending = Completer<IntentParseResult>()).future;
}

/// Rehber'in yerleşim testlerindeki durumlar: ad, komut, banka, geçersiz
/// kılmalar.
List<(String, String?, FakeQuestions?, List<Override>)> assistantStates() => [
  ('açılış', null, null, const []),
  ('hazır', 'Bana namazdan 20 soru sor.', null, const []),
  (
    'az soru',
    'Bana namazdan 20 soru sor.',
    FakeQuestions(available: (_) => 12),
    const [],
  ),
  (
    '0 soru',
    'Bana namazdan 20 soru sor.',
    FakeQuestions(available: (_) => 0),
    const [],
  ),
  ('yanlış tekrarı', 'Yanlışlarımı tekrar sor', null, const []),
  ('anlaşılamadı', 'asdfgh', null, const []),
  ('fetva reddi', 'Namazı kaçırırsam günah mı?', null, const []),
  (
    'bilgi sorusu reddi',
    'Bir soru',
    null,
    [
      intentParserProvider.overrideWithValue(
        StubParser(
          Refused(
            reason: RefusalReason.knowledgeQuestion,
            suggestedTopicIds: ['ilmihal.namaz'],
          ),
        ),
      ),
    ],
  ),
];
