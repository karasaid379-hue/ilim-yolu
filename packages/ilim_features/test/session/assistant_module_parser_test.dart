/// Dal 1 ek yaması (B5): modül ayrıştırıcısının sonucu, kaynağı ve
/// "Yanlış anladı" bildirimi; modüllere açılan salt okunur profil bilgisi.
///
/// Ayrıştırıcı burada `llm` kimlikli sahtedir; gerçek `LlmIntentParser`
/// Dal 2'dedir ve Dal 1 testleri onu içe aktaramaz. Sahte, Dal 2'nin
/// sözleşmesini taklit eder: `source: IntentSource.llm` ve bildirim kapanışı.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart' show IyAssistantSource;
import 'package:material_ui/material_ui.dart' show debugPrint;

import '../support/fakes.dart';
import '../support/harness.dart';

/// Yapay zekâ ayrıştırıcısını taklit eden sahte.
final class _FakeLlmParser implements IntentParser {
  _FakeLlmParser(this.result);

  IntentParseResult Function() result;

  @override
  String get id => 'llm';

  @override
  Future<IntentParseResult> parse(String text, IntentContext context) async =>
      result();
}

/// Çocuk işaretinde Dal 2 modülünü taklit eden sahte: kural sonucu + not.
final class _NotedParser implements NoteAwareIntentParser {
  _NotedParser(this.notes);

  final Set<AssistantNote> notes;
  final _rules = RuleBasedIntentParser();

  @override
  String get id => 'llm';

  @override
  Future<IntentParseResult> parse(String text, IntentContext context) =>
      _rules.parse(text, context);

  @override
  Future<NotedParseResult> parseWithNotes(
    String text,
    IntentContext context,
  ) async => NotedParseResult(await _rules.parse(text, context), notes: notes);
}

Parsed _llm(Set<String> topics, {Future<void> Function()? report}) => Parsed(
  intent: QuizIntent(
    kind: QuizIntentKind.createRound,
    topics: SelectedTopics(topics),
    questionCount: 20,
  ),
  source: IntentSource.llm,
  reportMisunderstanding: report,
);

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
    c.listen(assistantControllerProvider, (_, _) {});
    return c;
  }

  group('modülsüz davranış değişmez', () {
    test('kural sonucu: kaynak cihazda, bildirim yok', () async {
      final c = container();
      await c
          .read(assistantControllerProvider.notifier)
          .submit('Bana namazdan 20 soru sor');
      final view = c.read(assistantControllerProvider) as AssistantReady;
      expect(view.parsed?.source, IntentSource.rules);
      expect(view.source, IntentSource.rules);
      expect(view.canReport, isFalse);
      expect(view.reported, isFalse);
      expect(assistantSourceOf(view), IyAssistantSource.onDevice);
    });

    test('report() kural sonucunda bir şey yapmaz', () async {
      final c = container();
      final notifier = c.read(assistantControllerProvider.notifier);
      await notifier.submit('Bana namazdan 20 soru sor');
      final before = c.read(assistantControllerProvider);
      notifier.report();
      expect(c.read(assistantControllerProvider), same(before));
    });
  });

  group('checkParseResult entegrasyonu (llm kimlikli ayrıştırıcı)', () {
    test('geçerli yapay zekâ sonucu kartı kurar; kaynak ve bildirim '
        'taşınır', () async {
      var sent = 0;
      final result = _llm({'ilmihal.namaz'}, report: () async => sent++);
      final c = container(parser: _FakeLlmParser(() => result));
      await c
          .read(assistantControllerProvider.notifier)
          .submit('namaz ile ilgili yirmi soru');
      final view = c.read(assistantControllerProvider) as AssistantReady;
      expect(view.parsed, same(result));
      expect(view.source, IntentSource.llm);
      expect(view.canReport, isTrue);
      expect(view.plan.config.questionCount, 20);
      expect(assistantSourceOf(view), IyAssistantSource.online);
      expect(sent, 0, reason: 'bildirim yalnız kullanıcı isteyince gider');
    });

    test('katalog dışı konulu yapay zekâ sonucu karta ulaşmaz', () async {
      final c = container(parser: _FakeLlmParser(() => _llm({'yok.uydurma'})));
      await c
          .read(assistantControllerProvider.notifier)
          .submit('uydurma konudan soru');
      final view = c.read(assistantControllerProvider);
      expect(view, isA<AssistantUnclear>());
      expect(assistantSourceOf(view), IyAssistantSource.onDevice);
    });

    test('bilinen ve bilinmeyen konu karışık gelirse karta ulaşmaz', () async {
      final c = container(
        parser: _FakeLlmParser(() => _llm({'ilmihal.namaz', 'yok.uydurma'})),
      );
      await c
          .read(assistantControllerProvider.notifier)
          .submit('namaz ve uydurma konudan soru');
      expect(c.read(assistantControllerProvider), isA<AssistantUnclear>());
    });

    test('yapay zekânın önerdiği bilinmeyen konu kimlikleri süzülür', () async {
      final c = container(
        parser: _FakeLlmParser(
          () => Unclear(suggestedTopicIds: const ['ilmihal.namaz']),
        ),
      );
      await c.read(assistantControllerProvider.notifier).submit('bilmem');
      final view = c.read(assistantControllerProvider) as AssistantUnclear;
      expect(view.suggestedTopicIds, ['ilmihal.namaz']);
    });
  });

  group('"Yanlış anladı" bildirimi', () {
    test('bir kez gönderilir; kart teşekküre döner', () async {
      final calls = Completer<void>();
      var sent = 0;
      final c = container(
        parser: _FakeLlmParser(
          () => _llm(
            {'ilmihal.namaz'},
            report: () async {
              sent++;
              calls.complete();
            },
          ),
        ),
      );
      final notifier = c.read(assistantControllerProvider.notifier);
      await notifier.submit('namaz ile ilgili yirmi soru');
      final before = c.read(assistantControllerProvider) as AssistantReady;
      notifier.report();
      await calls.future;
      final after = c.read(assistantControllerProvider) as AssistantReady;
      expect(sent, 1);
      expect(after.reported, isTrue);
      expect(after.canReport, isFalse);
      expect(after.plan, same(before.plan));
      expect(after.command, before.command);
      notifier.report();
      await Future<void>.delayed(Duration.zero);
      expect(sent, 1);
    });

    test('gönderim hatası kullanıcıya yansımaz, yalnız türü yazılır', () async {
      final log = <String>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => log.add(message ?? '');
      addTearDown(() => debugPrint = original);
      final c = container(
        parser: _FakeLlmParser(
          () => _llm({
            'ilmihal.namaz',
          }, report: () async => throw StateError('gizli-ayrıntı')),
        ),
      );
      final notifier = c.read(assistantControllerProvider.notifier);
      await notifier.submit('namaz ile ilgili yirmi soru');
      notifier.report();
      await Future<void>.delayed(Duration.zero);
      final view = c.read(assistantControllerProvider) as AssistantReady;
      expect(view.reported, isTrue);
      expect(log, ['Rehber: bildirim gönderilemedi (StateError)']);
    });

    test('[Değiştir] sonrası kart kullanıcının ayarıdır: bildirim ve '
        'yapay zekâ kaynağı kalkar', () async {
      final c = container(
        parser: _FakeLlmParser(
          () => _llm({'ilmihal.namaz'}, report: () async {}),
        ),
      );
      final notifier = c.read(assistantControllerProvider.notifier);
      await notifier.submit('namaz ile ilgili yirmi soru');
      await notifier.beginChange();
      final draft = c.read(roundOverrideProvider)!;
      c.read(roundOverrideProvider.notifier).set(draft.copyWith(count: 30));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      final view = c.read(assistantControllerProvider) as AssistantReady;
      expect(view.plan.config.questionCount, 30);
      expect(view.parsed, isNull);
      expect(view.canReport, isFalse);
      expect(view.source, IntentSource.rules);
    });
  });

  group('modüllere açılan salt okunur profil bilgisi', () {
    final nar = Profile(
      id: 2,
      name: 'Nar',
      age: 8,
      avatarId: 'erkek-cocuk',
      createdAt: DateTime.utc(2026, 12, 2),
      lastUsedAt: DateTime.utc(2026, 11, 30),
    );

    test('anahtar ve yaş; ad yok, toString değer yazmaz', () {
      final kukla = sampleProfile(age: 19);
      final c = container(profile: kukla);
      final view = c.read(moduleProfileProvider)!;
      expect(view.age, 19);
      expect(view.key, moduleProfileKey(kukla));
      expect(view.toString(), 'ModuleProfile');
      expect(view.key, isNot(contains(kukla.name)));
    });

    test('aynı yerel kimlikle yeniden oluşturulan profilin anahtarı '
        'farklıdır', () {
      final a = sampleProfile();
      final b = Profile(
        id: a.id,
        name: a.name,
        age: a.age,
        avatarId: a.avatarId,
        createdAt: a.createdAt.add(const Duration(seconds: 1)),
        lastUsedAt: a.lastUsedAt,
      );
      expect(moduleProfileKey(a), isNot(moduleProfileKey(b)));
    });

    test('profil yoksa null', () {
      final c = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(FakeProfiles()),
          initialProfileProvider.overrideWithValue(null),
        ],
      );
      addTearDown(c.dispose);
      expect(c.read(moduleProfileProvider), isNull);
    });

    test('cihazdaki bütün profil adları', () async {
      final kukla = sampleProfile();
      final c = container(
        profile: kukla,
        profiles: FakeProfiles(profiles: [kukla, nar]),
      );
      expect(
        await c.read(moduleDeviceProfileNamesProvider.future),
        unorderedEquals([kukla.name, 'Nar']),
      );
    });

    test('cihazdaki bütün profillerin anahtar ve yaşı (ad yok); okuyucu da '
        'aynısını verir', () async {
      final kukla = sampleProfile(age: 30);
      final c = container(
        profile: kukla,
        profiles: FakeProfiles(profiles: [kukla, nar]),
      );
      final all = await c.read(moduleDeviceProfilesProvider.future);
      expect(
        all,
        unorderedEquals([
          ModuleProfile(key: moduleProfileKey(kukla), age: 30),
          ModuleProfile(key: moduleProfileKey(nar), age: 8),
        ]),
      );
      expect(all.map((p) => p.toString()), everyElement('ModuleProfile'));
      final probe = Provider<ModuleProfileReader>(
        ProviderModuleProfileReader.new,
      );
      expect(await c.read(probe).deviceProfiles(), unorderedEquals(all));
    });

    test('okuyucu etkin profili ve adları canlı okur', () async {
      final kukla = sampleProfile(age: 30);
      final c = container(
        profile: kukla,
        profiles: FakeProfiles(profiles: [kukla, nar]),
      );
      final probe = Provider<ModuleProfileReader>(
        ProviderModuleProfileReader.new,
      );
      final reader = c.read(probe);
      expect(reader.activeProfile()?.age, 30);
      expect(
        await reader.deviceProfileNames(),
        unorderedEquals([kukla.name, 'Nar']),
      );
      await c
          .read(activeProfileProvider.notifier)
          .save(kukla.copyWith(age: 17));
      expect(reader.activeProfile()?.age, 17);
    });
  });

  group('not kanalı (AssistantNote, ADR 0023 çocuk işareti)', () {
    const child = {AssistantNote.childSignal};

    test('modülsüz ve notsuz ayrıştırıcıda not yok', () async {
      for (final parser in [
        null,
        _FakeLlmParser(() => _llm({'iman'})),
      ]) {
        final c = container(parser: parser);
        await c
            .read(assistantControllerProvider.notifier)
            .submit('Bana namazdan 20 soru sor');
        expect(c.read(assistantControllerProvider).notes, isEmpty);
      }
    });

    test('not her sonuç türünde taşınır; sonuç kural sonucu', () async {
      final c = container(parser: _NotedParser(child));
      final notifier = c.read(assistantControllerProvider.notifier);
      await notifier.submit('8 yaşındayım, namazdan 20 soru sor');
      final ready = c.read(assistantControllerProvider) as AssistantReady;
      expect(ready.notes, child);
      expect(ready.source, IntentSource.rules);
      expect(ready.canReport, isFalse);
      await notifier.submit('8 yaşındayım asdfgh');
      expect(c.read(assistantControllerProvider), isA<AssistantUnclear>());
      expect(c.read(assistantControllerProvider).notes, child);
      await notifier.submit('8 yaşındayım, namazı kaçırırsam günah mı?');
      expect(c.read(assistantControllerProvider), isA<AssistantRefused>());
      expect(c.read(assistantControllerProvider).notes, child);
    });

    test('Değiştir ve öneri aynı komutun notunu korur; reset siler', () async {
      final c = container(parser: _NotedParser(child));
      final notifier = c.read(assistantControllerProvider.notifier);
      await notifier.submit('8 yaşındayım, namazdan 20 soru sor');
      await notifier.beginChange();
      final draft = c.read(roundOverrideProvider)!;
      c.read(roundOverrideProvider.notifier).set(draft.copyWith(count: 30));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      final changed = c.read(assistantControllerProvider) as AssistantReady;
      expect(changed.plan.config.questionCount, 30);
      expect(changed.notes, child);

      await notifier.submit('8 yaşındayım asdfgh');
      await notifier.suggest(const ['ilmihal.namaz']);
      expect(c.read(assistantControllerProvider), isA<AssistantReady>());
      expect(c.read(assistantControllerProvider).notes, child);

      notifier.reset();
      expect(c.read(assistantControllerProvider).notes, isEmpty);
    });

    test('not seti dışarıdan değiştirilemez', () async {
      final notes = {AssistantNote.childSignal};
      final c = container(parser: _NotedParser(notes));
      await c
          .read(assistantControllerProvider.notifier)
          .submit('8 yaşındayım, namazdan 20 soru sor');
      final view = c.read(assistantControllerProvider);
      expect(
        () => view.notes.add(AssistantNote.childSignal),
        throwsUnsupportedError,
      );
    });
  });
}
