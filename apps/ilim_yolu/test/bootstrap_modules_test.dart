import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_yolu/bootstrap.dart';

import 'fake_module.dart';
import 'support.dart';

IntentParser boundParser(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(IlimYoluApp)))
        .read(intentParserProvider);

void main() {
  testWidgets('modüller cihaz verisiyle başlatılır', (tester) async {
    reduceMotion(tester);
    final environment = memoryEnvironment();
    final module = FakeModule();

    await bootstrap(
      modules: [module],
      data: factoryFor(environment),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();

    expect(module.context!.outbox, same(environment.outbox));
    expect(module.context!.contentPacks, same(environment.contentPacks));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(IlimYoluApp)),
    );
    expect(
      container.read(questionRepositoryProvider),
      same(environment.questions),
    );
    expect(
      container.read(contentRepositoryProvider),
      same(environment.content),
    );
    expect(
      container.read(profileRepositoryProvider),
      same(environment.profiles),
    );
    expect(container.read(roundRepositoryProvider), same(environment.rounds));
    expect(
      container.read(roundStatsRepositoryProvider),
      same(environment.roundStats),
    );
    expect(
      container.read(mistakeRepositoryProvider),
      same(environment.mistakes),
    );
    expect(container.read(badgeRepositoryProvider), same(environment.badges));
    expect(
      container.read(deviceSettingsRepositoryProvider),
      same(environment.deviceSettings),
    );
    expect(
      container.read(contentPackStateProvider),
      environment.contentPackState,
    );
  });

  testWidgets('hata atan modül çıkarılır, hata iletisi yazılmaz', (
    tester,
  ) async {
    final broken = FakeModule(
      id: 'bozuk',
      path: '/bozuk',
      error: StateError('gizli-ayrıntı'),
    );
    reduceMotion(tester);
    final working = FakeModule();
    final log = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add(message ?? '');
    try {
      await bootstrap(
        modules: [broken, working],
        data: factoryFor(memoryEnvironment()),
        audio: silentAudio,
      );
    } finally {
      debugPrint = original;
    }
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(IlimYoluApp)),
    );
    expect(container.read(featureModulesProvider), [working]);
    expect(log, ['Modül başlatılamadı: bozuk (StateError)']);
    expect(find.text('İlim Yolu'), findsOneWidget);
  });

  group('modül ayrıştırıcısı Rehber\'e bağlanır', () {
    testWidgets('modül yoksa cihazdaki kural ayrıştırıcısı kalır', (
      tester,
    ) async {
      reduceMotion(tester);
      await bootstrap(
        modules: const [],
        data: factoryFor(memoryEnvironment()),
        audio: silentAudio,
      );
      await tester.pumpAndSettle();
      expect(boundParser(tester), isA<RuleBasedIntentParser>());
    });

    testWidgets('ayrıştırıcısız modül varsayılanı değiştirmez', (tester) async {
      reduceMotion(tester);
      await bootstrap(
        modules: [FakeModule()],
        data: factoryFor(memoryEnvironment()),
        audio: silentAudio,
      );
      await tester.pumpAndSettle();
      expect(boundParser(tester), isA<RuleBasedIntentParser>());
    });

    testWidgets('ilk ayrıştırıcı veren başlatılmış modül kullanılır', (
      tester,
    ) async {
      reduceMotion(tester);
      final first = _NamedParser('birinci');
      final broken = FakeModule(
        id: 'bozuk',
        path: '/bozuk',
        error: StateError('x'),
        intentParser: _NamedParser('bozuk'),
      );
      await bootstrap(
        modules: [
          broken,
          FakeModule(id: 'bos', path: '/bos'),
          FakeModule(id: 'a', path: '/a', intentParser: first),
          FakeModule(id: 'b', path: '/b', intentParser: _NamedParser('b')),
        ],
        data: factoryFor(memoryEnvironment()),
        audio: silentAudio,
      );
      await tester.pumpAndSettle();
      expect(boundParser(tester), same(first));
    });
  });

  testWidgets('profil isteyen ayrıştırıcıya salt okunur okuyucu bağlanır', (
    tester,
  ) async {
    reduceMotion(tester);
    final environment = memoryEnvironment();
    // Bellek içi veritabanı gerçek zamanlayıcı ister.
    final created = await tester.runAsync(
      () => environment.profiles.create(
        name: 'Deneme',
        age: 34,
        avatarId: 'erkek-cocuk',
      ),
    );
    final parser = _ProfileAwareParser();
    await bootstrap(
      modules: [FakeModule(intentParser: parser)],
      data: factoryFor(environment),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();
    expect(boundParser(tester), same(parser));
    final reader = parser.profiles!;
    expect(reader.activeProfile()?.age, 34);
    expect(reader.activeProfile()?.key, moduleProfileKey(created!));
    final names = await tester.runAsync(reader.deviceProfileNames);
    expect(names, ['Deneme']);
  });

  test('moduleIntentParser: boş listede null', () {
    expect(moduleIntentParser(const []), isNull);
  });
}

final class _NamedParser implements IntentParser {
  _NamedParser(this.id);

  @override
  final String id;

  @override
  Future<IntentParseResult> parse(String text, IntentContext context) async =>
      Unclear();
}

final class _ProfileAwareParser implements ProfileAwareIntentParser {
  ModuleProfileReader? profiles;

  @override
  String get id => 'profil';

  @override
  void attachProfiles(ModuleProfileReader profiles) => this.profiles = profiles;

  @override
  Future<IntentParseResult> parse(String text, IntentContext context) async =>
      Unclear();
}
