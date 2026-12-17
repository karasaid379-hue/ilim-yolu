import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_yolu/bootstrap.dart';

import 'fake_module.dart';
import 'support.dart';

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
}
