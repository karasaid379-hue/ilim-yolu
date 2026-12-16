import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart';

void main() {
  testWidgets('profil yokken her konum profil oluşturmaya gider', (
    tester,
  ) async {
    for (final path in [homePath, settingsPath, roundPath, '/yok']) {
      final app = await pumpApp(tester, initialLocation: path);
      expect(app.location, profileCreatePath, reason: path);
    }
  });

  testWidgets('profil varken rotalar açılır', (tester) async {
    for (final (path, type) in [
      (homePath, HomeScreen),
      (settingsPath, QuizSettingsScreen),
      (profilePath, ProfileScreen),
      (leaderboardPath, LeaderboardPlaceholderScreen),
    ]) {
      final app = await pumpApp(
        tester,
        profile: sampleProfile(),
        initialLocation: path,
      );
      expect(app.location, path);
      expect(find.byType(type), findsOneWidget, reason: path);
    }
  });

  testWidgets('Başla\'ya basılmadan yarışma açılmaz (K8)', (tester) async {
    final app = await pumpApp(
      tester,
      profile: sampleProfile(),
      initialLocation: roundPath,
    );
    expect(app.location, homePath);
    expect(find.byType(RoundScreen), findsNothing);

    app.container
        .read(pendingRoundProvider.notifier)
        .start(
          RoundConfig(
            topics: TopicSelection.mixed,
            difficulty: Difficulty.medium,
            requestedCount: 10,
            availableCount: 10,
            timeMode: QuizMode.classic,
            penalty: false,
            level: AgeLevel.yetiskin,
            agePreset: AgeRules.forAge(19).preset,
          ),
        );
    app.router.go(roundPath);
    await settle(tester);
    expect(app.location, roundPath);
    expect(find.byType(RoundScreen), findsOneWidget);
  });

  testWidgets('/tur bekleyen ayarla yarışma ekranını açar; sorular '
      'yüklenir ve geri sayım başlar', (tester) async {
    final app = await pumpApp(
      tester,
      profile: sampleProfile(),
      questions: FakeQuestions.fromList(kuklaQuestions(10)),
      reduceMotion: true,
    );
    app.container
        .read(pendingRoundProvider.notifier)
        .start(kuklaConfig(age: 19));
    app.router.go(roundPath);
    // Ekranda sürekli bir Ticker çalışır: pumpAndSettle bitmez.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(app.location, roundPath);
    expect(find.byType(RoundScreen), findsOneWidget);
    expect(find.byType(IyCountdown), findsOneWidget);
    expect(app.container.read(pendingRoundProvider), isNotNull);
  });

  testWidgets('/sonuc/:runId profil varken açılır, bekleyen ayar gerekmez', (
    tester,
  ) async {
    expect(sonucLocation('run-1'), '/sonuc/run-1');
    final app = await pumpApp(
      tester,
      profile: sampleProfile(),
      initialLocation: sonucLocation('run-1'),
    );
    expect(app.location, sonucLocation('run-1'));
    expect(find.byType(ResultPlaceholderScreen), findsOneWidget);
    expect(find.byType(RoundScreen), findsNothing);
  });

  testWidgets('/sonuc/:runId profil yokken profil oluşturmaya gider', (
    tester,
  ) async {
    final app = await pumpApp(tester, initialLocation: sonucLocation('run-1'));
    expect(app.location, profileCreatePath);
  });

  testWidgets('son profil silinince profil oluşturma açılır', (tester) async {
    final app = await pumpApp(tester, profile: sampleProfile());
    await app.container.read(activeProfileProvider.notifier).delete(1);
    await settle(tester);
    expect(app.location, profileCreatePath);
  });
}
