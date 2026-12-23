/// `OnlineModule`, sunucu adresi biçimi ve ayrıştırıcının profil bağlaması
/// ile geliştirici izi.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_online_features/ilim_online_features.dart';

import 'support/catalog.dart';
import 'support/online_harness.dart';

final class _Reader implements ModuleProfileReader {
  _Reader(this.profile, [this.names = const []]);

  ModuleProfile? profile;
  final List<String> names;
  int nameReads = 0;

  @override
  ModuleProfile? activeProfile() => profile;

  @override
  Future<List<String>> deviceProfileNames() async {
    nameReads++;
    return names;
  }

  @override
  Future<List<ModuleProfile>> deviceProfiles() async => [?profile];
}

void main() {
  final catalog = testCatalog();
  final context = testContext(catalog);
  const text = 'Bana namazdan 20 soru sor';

  group('OnlineModule', () {
    test('kimlik, ayrıştırıcı, bölüm; kart ve sıralama kaynağı yok', () async {
      final transport = FakeTransport();
      final module = testModule(
        transport: transport,
        store: MemoryOnlineAssistStore(),
      );
      expect(module.id, OnlineModule.moduleId);
      expect(module.intentParser, same(module.parser));
      expect(module.parser.id, 'llm');
      expect(module.settingsSections, hasLength(1));
      expect(module.homeCards, isEmpty);
      expect(module.leaderboardSources, isEmpty);
      expect(module.routes, isEmpty);
      expect(module.developerPreview, isFalse);
      // Başlatma ağ çağrısı yapmaz.
      await module.init(
        ModuleContext(outbox: _NoOutbox(), contentPacks: _NoPacks()),
      );
      expect(transport.calls, 0);
    });

    test('geliştirici önizlemesi (debug testte) rota ve iz açar', () {
      final module = testModule(
        transport: FakeTransport(),
        store: MemoryOnlineAssistStore(),
        developerPreview: true,
      );
      expect(module.developerPreview, isTrue);
      expect(module.parser.trace, isTrue);
      expect(module.routes, hasLength(1));
    });
  });

  group('normalizeServerUrl', () {
    test('geçerli adresler, sonu /', () {
      expect(
        normalizeServerUrl('http://10.0.2.2:8080'),
        'http://10.0.2.2:8080/',
      );
      expect(
        normalizeServerUrl(' https://ornek.test/api/ '),
        'https://ornek.test/api/',
      );
      expect(
        normalizeServerUrl('http://localhost:8080/'),
        'http://localhost:8080/',
      );
    });

    test('geçersiz adresler null', () {
      for (final raw in [
        '',
        '   ',
        'localhost:8080',
        'ftp://ornek.test',
        'http://',
        'https://ornek.test/?a=1',
        'https://ornek.test/#x',
        'https://kullanici:sifre@ornek.test/',
        '/yalniz/yol',
      ]) {
        expect(normalizeServerUrl(raw), isNull, reason: raw);
      }
    });
  });

  group('LlmIntentParser profil bağlaması', () {
    late FakeTransport transport;
    late MemoryOnlineAssistStore store;

    setUp(() async {
      transport = FakeTransport();
      store = MemoryOnlineAssistStore();
      await store.enable(
        'p1',
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
    });

    LlmIntentParser parser({bool trace = false}) => LlmIntentParser(
      api: AssistantApi(transport),
      store: store,
      appVersion: '1.0.0',
      trace: trace,
    );

    test('okuyucu bağlanmadan sunucu çağrılmaz; sonuç kural sonucu', () async {
      final p = parser();
      expect(
        await p.parse(text, context),
        RuleBasedIntentParser().parseText(text, catalog),
      );
      expect(transport.calls, 0);
    });

    test('bağlanan okuyucu her komutta canlı okunur', () async {
      final p = parser();
      final reader = _Reader(const ModuleProfile(key: 'p1', age: 17), ['Ali']);
      p.attachProfiles(reader);
      await p.parse(text, context);
      expect(transport.calls, 0, reason: '17 yaş');
      // Saklı onay 18 altında silindi.
      expect(await store.read('p1'), OnlineAssistSettings.off);

      await store.enable(
        'p1',
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      reader.profile = const ModuleProfile(key: 'p1', age: 30);
      await p.parse(text, context);
      expect(transport.parseCalls, 1);
      expect(reader.nameReads, greaterThan(0));

      reader.profile = null;
      await p.parse(text, context);
      expect(transport.parseCalls, 1);
    });

    test('modülün ayrıştırıcısı Dal 1 not kanalını uygular: çocuk '
        'işaretinde ağ yok, kural sonucu ve not', () async {
      final module = testModule(transport: transport, store: store);
      final p = module.intentParser!;
      expect(p, isA<NoteAwareIntentParser>());
      (p as LlmIntentParser).attachProfiles(
        _Reader(const ModuleProfile(key: 'p1', age: 30)),
      );
      const child = '8 yaşındayım, imandan 10 soru sor';
      final noted = await p.parseWithNotes(child, context);
      expect(noted.result, RuleBasedIntentParser().parseText(child, catalog));
      expect(noted.notes, {AssistantNote.childSignal});
      expect(transport.calls, 0);
      expect((await store.read('p1')).enabled, isTrue);
    });

    test('iz yalnız açıkken tutulur; metin loglanmaz', () async {
      final quiet = parser()
        ..attachProfiles(_Reader(const ModuleProfile(key: 'p1', age: 30)));
      await quiet.parse(text, context);
      expect(quiet.lastTrace, isNull);

      final traced = parser(trace: true)
        ..attachProfiles(_Reader(const ModuleProfile(key: 'p1', age: 30)));
      await traced.parse(text, context);
      final trace = traced.lastTrace!;
      expect(trace.outcome, 'status:disabled');
      expect(trace.cleanText, text);
      expect(trace.usedModel, isFalse);
      expect(trace.toString(), 'LlmParseTrace');

      final young = parser(trace: true)
        ..attachProfiles(_Reader(const ModuleProfile(key: 'p9', age: 12)));
      await young.parse(text, context);
      expect(young.lastTrace!.outcome, 'local:underAge');
      expect(young.lastTrace!.cleanText, isNull);
    });
  });
}

final class _NoOutbox implements OutboxReader {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('ağ ya da okuma beklenmez');
}

final class _NoPacks implements ContentPackSource {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('okuma beklenmez');
}
