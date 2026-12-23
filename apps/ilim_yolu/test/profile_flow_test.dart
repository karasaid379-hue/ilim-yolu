import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Uygulamanın gerçek veritabanıyla profil sekmesi: ebeveyn kapısı (K14)
/// ve Görünüm (K15) yeniden açılışta korunur.
void main() {
  Future<OfflineDataEnvironment> seeded() async {
    final environment = memoryEnvironment();
    await environment.profiles.create(name: 'Kukla', age: 19, avatarId: 'dede');
    return environment;
  }

  Future<void> start(
    WidgetTester tester,
    OfflineDataEnvironment environment,
  ) async {
    await tester.pumpWidget(const SizedBox());
    await bootstrap(
      modules: const [],
      data: factoryFor(environment),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();
  }

  BuildContext ctx(WidgetTester tester) =>
      tester.element(find.byType(Navigator).first);

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(ctx(tester));

  Future<void> go(WidgetTester tester, String location) async {
    GoRouter.of(ctx(tester)).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> openGate(WidgetTester tester) async {
    await go(tester, profilePath);
    await tester.ensureVisible(find.byKey(profileAddKey));
    await tester.tap(find.byKey(profileAddKey));
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, {required bool correct}) async {
    final question = container(tester).read(parentGateLogicProvider).question!;
    await tester.enterText(
      find.byKey(parentGateAnswerKey),
      '${correct ? question.answer : question.answer + 1}',
    );
    await tester.pump();
    await tester.tap(find.byKey(parentGateConfirmKey));
    await tester.pumpAndSettle();
  }

  testWidgets('uygulamada kapı kurulu; doğru cevapla ikinci profil eklenir', (
    tester,
  ) async {
    reduceMotion(tester);
    final environment = await seeded();
    await start(tester, environment);
    expect(container(tester).read(parentGateProvider), isA<DialogParentGate>());

    await openGate(tester);
    expect(find.byType(ParentGateDialog), findsOneWidget);
    await answer(tester, correct: true);
    await tester.enterText(find.byKey(profileNameFieldKey), 'Nar');
    await tester.enterText(find.byKey(profileAgeFieldKey), '8');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(profileStartKey));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(await environment.profiles.all(), hasLength(2));
    expect((await environment.profiles.lastUsed())?.name, 'Nar');
  });

  testWidgets('3 yanlıştan sonra uygulama yeniden açılınca bekleme sürer', (
    tester,
  ) async {
    reduceMotion(tester);
    final environment = await seeded();
    await start(tester, environment);
    await openGate(tester);
    for (var i = 0; i < 3; i++) {
      await answer(tester, correct: false);
    }
    expect(find.textContaining('saniye bekleyin'), findsOneWidget);
    expect(
      await environment.deviceSettings.parentGate(),
      const ParentGateRecord(failures: 3, lockedOut: true),
    );

    // Uygulama kapatılıp açılır: bekleme tam baştan başlar.
    await start(tester, environment);
    await openGate(tester);

    expect(
      find.text('Çok fazla yanlış deneme. 30 saniye bekleyin.'),
      findsOneWidget,
    );
    expect(find.byKey(parentGateAnswerKey), findsNothing);
    await tester.tap(find.byKey(parentGateCancelKey));
    await tester.pumpAndSettle();
  });

  testWidgets('Görünüm (tema ve görsel kalite) yeniden açılışta korunur', (
    tester,
  ) async {
    reduceMotion(tester);
    final environment = await seeded();
    await start(tester, environment);
    await go(tester, appearancePath);

    await tester.tap(find.byKey(appearanceThemeKey(ThemeChoice.modern)));
    await tester.pumpAndSettle();
    final quality = find.byKey(
      appearanceQualityKey(VisualQualityPreference.batterySaver),
    );
    await tester.ensureVisible(quality);
    await tester.tap(quality);
    await tester.pumpAndSettle();
    // Seçim anında uygulanır.
    expect(
      IyTheme.of(tester.element(find.byType(AppearanceScreen))).palette,
      IyPalette.modern,
    );

    await start(tester, environment);

    final home = tester.element(find.byType(HomeScreen));
    expect(IyTheme.of(home).palette, IyPalette.modern);
    expect(IyVisualSettings.of(home).quality, VisualQuality.batterySaver);
    expect(
      (await environment.profiles.lastUsed())?.themeChoice,
      ThemeChoice.modern,
    );
    expect(
      await environment.deviceSettings.visualQualityPreference(),
      VisualQualityPreference.batterySaver,
    );
  });
}
