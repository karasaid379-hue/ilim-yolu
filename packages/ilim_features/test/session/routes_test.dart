import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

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
    expect(find.byType(RoundPlaceholderScreen), findsNothing);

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
    expect(find.byType(RoundPlaceholderScreen), findsOneWidget);
  });

  testWidgets('son profil silinince profil oluşturma açılır', (tester) async {
    final app = await pumpApp(tester, profile: sampleProfile());
    await app.container.read(activeProfileProvider.notifier).delete(1);
    await settle(tester);
    expect(app.location, profileCreatePath);
  });
}
