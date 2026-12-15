import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/main_offline.dart' as app;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Çevrimdışı gerileme testi; gerçek giriş noktasından ve cihazdaki
/// paketten başlar (K12): profil oluştur → ayarları değiştir → Rehber'e
/// "Bana namazdan 20 soru sor" yaz → kart → Başla.
///
/// Bağlı cihaz/emülatör ister; `KAPI_ENTEGRASYON=1 bash tool/kapi.sh` ile
/// koşar. Aynı akışın cihazsız eşi:
/// `packages/ilim_features/test/flows/offline_assistant_flow_test.dart`.
///
/// Paket içeriği değişebildiğinden kartın sayısı sabitlenmez: Rehber hazır
/// kartı (gerekirse "N soruyla başla") gösterir ve Başla turu açar.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Döngüsel animasyonlar (Cam zemini, Başlat düğmesi) "hareketi azalt"
  /// ile durur; yine de bekleme sınırlıdır.
  Future<void> settle(WidgetTester tester) => tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 10),
  );

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  BuildContext ctx(WidgetTester tester) =>
      tester.element(find.byType(Navigator).first);

  String location(WidgetTester tester) =>
      GoRouter.of(ctx(tester)).routerDelegate.currentConfiguration.uri.path;

  testWidgets('profil → ayarlar → Rehber → kart → Başla', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await app.main();
    await settle(tester);

    // 1. Profil: ilk açılışta oluşturulur; önceki koşudan kaldıysa kullanılır.
    if (find.byType(ProfileCreateScreen).evaluate().isNotEmpty) {
      await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
      await tester.enterText(find.byKey(profileAgeFieldKey), '19');
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
      await tapVisible(tester, find.byKey(profileStartKey));
    }
    expect(find.byType(HomeScreen), findsOneWidget);

    // 2. Kayıtlı ayar değişir: mod "Rahat" (soru sayısını etkilemez).
    await tapVisible(tester, find.byKey(homeSettingsKey));
    expect(location(tester), settingsPath);
    await tapVisible(tester, find.text('20 sn'));
    await tapVisible(tester, find.byKey(settingsSaveKey));
    expect(location(tester), homePath);
    final container = ProviderScope.containerOf(ctx(tester));
    expect(
      container.read(sessionSettingsProvider).value?.mode,
      QuizMode.relaxed,
    );

    // 3. Rehber.
    await tapVisible(tester, find.byKey(homeAssistantKey));
    expect(find.byType(AssistantSheet), findsOneWidget);
    final field = find.descendant(
      of: find.byType(IyAssistantSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'Bana namazdan 20 soru sor');
    await tester.pump();
    await tapVisible(tester, find.bySemanticsLabel('Gönder'));

    // 4. Kart; Başla'ya basılmadan tur açılmaz (K8).
    expect(find.byType(IyQuizReadyCard), findsOneWidget);
    expect(
      tester.widget<IyQuizReadyCard>(find.byType(IyQuizReadyCard)).variant,
      IyQuizReadyVariant.ready,
    );
    expect(location(tester), homePath);
    expect(container.read(pendingRoundProvider), isNull);

    // 5. Başla.
    final start = find.descendant(
      of: find.byType(IyQuizReadyCard),
      matching: find.byWidgetPredicate((w) {
        if (w is! Text) return false;
        final text = w.data ?? '';
        // Oyun teması etiketi büyük harfle yazar.
        return text == 'Başla' ||
            text == 'BAŞLA' ||
            text.endsWith('soruyla başla') ||
            text.endsWith('SORUYLA BAŞLA');
      }),
    );
    expect(start, findsOneWidget);
    await tapVisible(tester, start);
    expect(location(tester), roundPath);
    final config = container.read(pendingRoundProvider)!;
    expect(config.topics, SelectedTopics({'ilmihal.namaz'}));
    expect(config.timeMode, QuizMode.relaxed);
  });
}
