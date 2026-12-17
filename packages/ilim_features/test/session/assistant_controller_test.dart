import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

final class _Recording implements IntentParser {
  final texts = <String>[];
  Object? error;

  @override
  String get id => RuleBasedIntentParser.parserId;

  @override
  Future<IntentParseResult> parse(String text, IntentContext context) async {
    texts.add(text);
    if (error != null) throw error!;
    return Unclear();
  }
}

void main() {
  ProviderContainer container({
    IntentParser? parser,
    Profile? profile,
    FakeProfiles? profiles,
  }) {
    final p = profile ?? sampleProfile();
    final c = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(
          profiles ?? FakeProfiles(profiles: [p]),
        ),
        roundRepositoryProvider.overrideWithValue(FakeRounds()),
        mistakeRepositoryProvider.overrideWithValue(FakeMistakes(FakeRounds())),
        questionRepositoryProvider.overrideWithValue(FakeQuestions()),
        contentRepositoryProvider.overrideWithValue(
          FakeContent(sampleCatalog()),
        ),
        deviceSettingsRepositoryProvider.overrideWithValue(
          FakeDeviceSettings(),
        ),
        initialProfileProvider.overrideWithValue(p),
        clockProvider.overrideWithValue(() => testNow),
        if (parser != null) intentParserProvider.overrideWithValue(parser),
      ],
    );
    addTearDown(c.dispose);
    // autoDispose denetleyici test boyunca açık kalsın.
    c.listen(assistantControllerProvider, (_, _) {});
    return c;
  }

  test('varsayılan ayrıştırıcı cihazdaki kural tabanlı ayrıştırıcıdır', () {
    final c = container();
    expect(c.read(intentParserProvider), isA<RuleBasedIntentParser>());
    expect(c.read(assistantControllerProvider.notifier).onDevice, isTrue);
  });

  test('komut kırpılır, en çok 200 karakter; boş komut yok sayılır', () async {
    final parser = _Recording();
    final c = container(parser: parser);
    final notifier = c.read(assistantControllerProvider.notifier);
    await notifier.submit('   ');
    expect(parser.texts, isEmpty);
    await notifier.submit('  ${'a' * 250}  ');
    expect(parser.texts.single, 'a' * 200);
    expect(c.read(assistantControllerProvider), isA<AssistantUnclear>());
  });

  test('200 sınırı birleşik karakterleri (emoji, şapkalı harf) bölmez', () {
    const family = '👨‍👩‍👧';
    final text = '${'a' * 199}$family$family';
    expect(limitAssistantCommand(text), '${'a' * 199}$family');
    const hat = 'a\u0302';
    expect(limitAssistantCommand(hat * 201), hat * assistantMaxCommandLength);
  });

  group('checkParseResult', () {
    final catalog = sampleCatalog();
    Parsed parsed(Set<String> topics, IntentSource source) => Parsed(
      intent: QuizIntent(
        kind: QuizIntentKind.createRound,
        topics: SelectedTopics(topics),
      ),
      source: source,
    );

    test('kural tabanlı sonuç olduğu gibi geçer', () {
      final result = parsed({'ilmihal.namaz'}, IntentSource.rules);
      expect(
        checkParseResult(
          result,
          parserId: RuleBasedIntentParser.parserId,
          catalog: catalog,
        ),
        result,
      );
    });

    test(
      'yapay zekâ sonucu: geçerliyse geçer, katalog dışıysa anlaşılamadı',
      () {
        final ok = parsed({'ilmihal.namaz'}, IntentSource.llm);
        expect(checkParseResult(ok, parserId: 'llm', catalog: catalog), ok);
        expect(
          checkParseResult(
            parsed({'yok.uydurma'}, IntentSource.llm),
            parserId: 'llm',
            catalog: catalog,
          ),
          Unclear(),
        );
        // Kural kimliğiyle gelse de kaynağı llm olan sonuç doğrulanır.
        expect(
          checkParseResult(
            parsed({'yok.uydurma'}, IntentSource.llm),
            parserId: RuleBasedIntentParser.parserId,
            catalog: catalog,
          ),
          Unclear(),
        );
      },
    );

    test('önerilen kimliklerden katalogda olmayanlar süzülür', () {
      expect(
        checkParseResult(
          Unclear(suggestedTopicIds: ['yok.uydurma', 'ilmihal.namaz']),
          parserId: RuleBasedIntentParser.parserId,
          catalog: catalog,
        ),
        Unclear(suggestedTopicIds: ['ilmihal.namaz']),
      );
      expect(
        checkParseResult(
          Refused(
            reason: RefusalReason.knowledgeQuestion,
            suggestedTopicIds: ['yok.uydurma', 'ilmihal.namaz'],
          ),
          parserId: RuleBasedIntentParser.parserId,
          catalog: catalog,
        ),
        Refused(
          reason: RefusalReason.knowledgeQuestion,
          suggestedTopicIds: ['ilmihal.namaz'],
        ),
      );
    });
  });

  test('sağlayıcı atıldıktan sonra gelen sonuç durum yazmaz', () async {
    final parser = _Recording();
    final c = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(
          FakeProfiles(profiles: [sampleProfile()]),
        ),
        roundRepositoryProvider.overrideWithValue(FakeRounds()),
        mistakeRepositoryProvider.overrideWithValue(FakeMistakes(FakeRounds())),
        questionRepositoryProvider.overrideWithValue(FakeQuestions()),
        contentRepositoryProvider.overrideWithValue(
          FakeContent(sampleCatalog()),
        ),
        deviceSettingsRepositoryProvider.overrideWithValue(
          FakeDeviceSettings(),
        ),
        initialProfileProvider.overrideWithValue(sampleProfile()),
        clockProvider.overrideWithValue(() => testNow),
        intentParserProvider.overrideWithValue(parser),
      ],
    );
    addTearDown(c.dispose);
    final sub = c.listen(assistantControllerProvider, (_, _) {});
    final notifier = c.read(assistantControllerProvider.notifier);
    final pending = notifier.submit('Bana namazdan 20 soru sor');
    sub.close();
    await pumpEventQueue();
    expect(c.read(assistantControllerProvider.exists), isFalse);
    await expectLater(pending, completes);
  });

  test('ayrıştırıcı hatası anlaşılamadı olur; metin loglanmaz', () async {
    final parser = _Recording()..error = StateError('gizli');
    final c = container(parser: parser);
    final log = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add(message ?? '');
    try {
      await c
          .read(assistantControllerProvider.notifier)
          .submit('Kişisel komut metni');
    } finally {
      debugPrint = original;
    }
    expect(c.read(assistantControllerProvider), isA<AssistantUnclear>());
    expect(log.join(), isNot(contains('Kişisel')));
    expect(log.join(), isNot(contains('gizli')));
    expect(log.single, contains('StateError'));
  });

  test('Başla dışında tur başlamaz; Başla turu ve taslağı ayarlar', () async {
    final c = container();
    final notifier = c.read(assistantControllerProvider.notifier);
    expect(notifier.start(), isNull);
    await notifier.submit('Bana namazdan 20 soru sor');
    expect(c.read(pendingRoundProvider), isNull);

    await notifier.beginChange();
    expect(c.read(roundOverrideProvider)?.count, 20);
    // Kayıtlı ayar değişmez.
    expect((await c.read(sessionSettingsProvider.future)).count, 10);

    final config = notifier.start()!;
    expect(c.read(pendingRoundProvider), config);
    expect(c.read(roundOverrideProvider), isNull);
  });

  test('reset açılış durumuna döner', () async {
    final c = container();
    final notifier = c.read(assistantControllerProvider.notifier);
    await notifier.submit('Bana namazdan 20 soru sor');
    expect(c.read(assistantControllerProvider), isA<AssistantReady>());
    notifier.reset();
    expect(c.read(assistantControllerProvider), isA<AssistantIdle>());
    expect(c.read(assistantControllerProvider).command, isNull);
  });

  test('üretim varsayılanında tanıyıcı yok, mikrofon gizli', () async {
    final c = container(profile: sampleProfile(age: 30));
    expect(c.read(speechRecognizerProvider), isA<NoSpeechRecognizer>());
    final sub = c.listen(micVisibleProvider, (_, _) {});
    addTearDown(sub.close);
    expect(await c.read(micVisibleProvider.future), isFalse);
  });
}
