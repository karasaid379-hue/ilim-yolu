import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

void main() {
  Future<void> tapStart(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(homeStartKey));
    await tester.tap(find.byKey(homeStartKey));
    await settle(tester);
  }

  testWidgets('son kullanılan profil doğrudan ana ekranı açar (K2)', (
    tester,
  ) async {
    final app = await pumpApp(tester, profile: sampleProfile());
    expect(app.location, homePath);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Kukla'), findsOneWidget);
    expect(find.text('İlim Yolu'), findsOneWidget);
  });

  testWidgets('tur kaydı yokken 0/5 ve Seri 0 (K18)', (tester) async {
    await pumpApp(tester, profile: sampleProfile());
    expect(find.text('Seri 0'), findsOneWidget);
    expect(find.text('Bugün 0/5 tur'), findsOneWidget);
  });

  testWidgets('bugünkü turlar ve seri gösterilir', (tester) async {
    DateTime at(int day, int hour) => DateTime(2026, 12, day, hour).toUtc();
    await pumpApp(
      tester,
      palette: IyPalette.oyun,
      profile: sampleProfile(age: 10),
      rounds: FakeRounds(times: [at(15, 9), at(15, 12), at(14, 20), at(13, 8)]),
    );
    expect(find.text('3 gün seri'), findsOneWidget);
    expect(find.text('Günlük hedef 2/5'), findsOneWidget);
  });

  testWidgets('ayar özeti ve ayarlar düğmesi', (tester) async {
    final app = await pumpApp(tester, profile: sampleProfile());
    expect(find.text('Karışık · Orta · 10 soru'), findsOneWidget);
    await tester.tap(find.byKey(homeSettingsKey));
    await settle(tester);
    expect(app.location, settingsPath);
    expect(find.byType(QuizSettingsScreen), findsOneWidget);
  });

  testWidgets('kayıtlı konu özetlenir', (tester) async {
    final profiles = FakeProfiles(profiles: [sampleProfile()]);
    profiles.settings[1] = ProfileSettings(
      topics: SelectedTopics(['ilmihal.namaz']),
      difficulty: Difficulty.hard,
      count: 20,
    );
    await pumpApp(tester, profile: sampleProfile(), profiles: profiles);
    expect(find.text('Namaz · Zor · 20 soru'), findsOneWidget);
  });

  testWidgets('Başlat turu başlatır; basılmadan tur yok (K8)', (tester) async {
    final app = await pumpApp(tester, profile: sampleProfile());
    expect(app.container.read(pendingRoundProvider), isNull);
    expect(find.text('10 soru · yaklaşık 2 dk'), findsOneWidget);

    await tapStart(tester);

    final config = app.container.read(pendingRoundProvider)!;
    expect(config.questionCount, 10);
    expect(config.topics, TopicSelection.mixed);
    expect(config.level, AgeLevel.yetiskin);
    expect(app.location, roundPath);
    expect(find.byType(RoundScreen), findsOneWidget);
  });

  group('az soru (20 istendi, 12 var)', () {
    Future<Harness> open(WidgetTester tester) {
      final profiles = FakeProfiles(profiles: [sampleProfile()]);
      profiles.settings[1] = ProfileSettings(count: 20);
      return pumpApp(
        tester,
        profile: sampleProfile(),
        profiles: profiles,
        questions: FakeQuestions(available: (_) => 12),
      );
    }

    testWidgets('onay ister; vazgeçince tur başlamaz', (tester) async {
      final app = await open(tester);
      await tapStart(tester);
      expect(
        find.text('20 soru istedin; bu seçimde 12 soru var.'),
        findsOneWidget,
      );
      expect(find.text('12 soruyla başla'), findsOneWidget);

      await tester.tap(find.text('Vazgeç'));
      await settle(tester);
      expect(app.container.read(pendingRoundProvider), isNull);
      expect(app.location, homePath);
    });

    testWidgets('onaylanınca 12 soruyla başlar', (tester) async {
      final app = await open(tester);
      await tapStart(tester);
      await tester.tap(find.byKey(fewQuestionsStartKey));
      await settle(tester);
      final config = app.container.read(pendingRoundProvider)!;
      expect(config.requestedCount, 20);
      expect(config.questionCount, 12);
      expect(app.location, roundPath);
    });
  });

  testWidgets('plan yenilenirken Başlat devre dışı; bitince açılır', (
    tester,
  ) async {
    final app = await pumpApp(tester, profile: sampleProfile());
    IyStartButton start() =>
        tester.widget<IyStartButton>(find.byKey(homeStartKey));
    expect(start().onPressed, isNotNull);

    app.container.invalidate(homeRoundPlanProvider);
    await tester.pump();
    expect(start().onPressed, isNull);

    await settle(tester);
    expect(start().onPressed, isNotNull);
    expect(app.container.read(pendingRoundProvider), isNull);
  });

  testWidgets('hiç soru yoksa Başlat çalışmaz ve not görünür', (tester) async {
    final app = await pumpApp(
      tester,
      profile: sampleProfile(),
      questions: FakeQuestions(available: (_) => 0),
    );
    expect(
      find.text(
        'Bu seçimde soru yok. Ayarlardan konuları ya da zorluğu değiştir.',
      ),
      findsOneWidget,
    );
    await tapStart(tester);
    expect(app.container.read(pendingRoundProvider), isNull);
    expect(app.location, homePath);
  });

  testWidgets('Modern: hadis kartı yok; puan/sıra şeridi boş tabloyla', (
    tester,
  ) async {
    await pumpApp(
      tester,
      palette: IyPalette.modern,
      profile: sampleProfile(age: 38),
    );
    expect(find.text('Hayırlı akşamlar,'), findsOneWidget);
    expect(find.text('gün seri'), findsOneWidget);
    expect(find.text('bugün tur'), findsOneWidget);
    // Haftalık puan 0; tabloda olmayan profilin sırası yazılmaz.
    expect(find.text('bu hafta puan'), findsOneWidget);
    expect(find.text('cihazda sıra'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('—'), findsOneWidget);
    for (final absent in ['ligde sıra', 'MÜSLİM']) {
      expect(find.textContaining(absent), findsNothing, reason: absent);
    }
    expect(find.text('Başlat'), findsOneWidget);
  });

  testWidgets('profil düğmesinde puan yok', (tester) async {
    await pumpApp(tester, palette: IyPalette.oyun, profile: sampleProfile());
    expect(find.textContaining('puan'), findsNothing);
    expect(find.text('BAŞLAT'), findsOneWidget);
  });

  testWidgets('Rehber çubuğu kanca yokken dokunulmaz, varken açar', (
    tester,
  ) async {
    await pumpApp(
      tester,
      profile: sampleProfile(),
      overrides: [assistantLauncherProvider.overrideWithValue(null)],
    );
    await tester.ensureVisible(find.byKey(homeAssistantKey));
    final pressable = tester.widget<IyPressable>(find.byKey(homeAssistantKey));
    expect(pressable.onPressed, isNull);
    expect(find.byIcon(Icons.mic), findsNothing);

    var opened = 0;
    await pumpApp(
      tester,
      profile: sampleProfile(),
      overrides: [assistantLauncherProvider.overrideWithValue((_) => opened++)],
    );
    await tester.ensureVisible(find.byKey(homeAssistantKey));
    await tester.tap(find.byKey(homeAssistantKey));
    await tester.pump();
    expect(opened, 1);
  });

  testWidgets('alt menü ve kupa düğmesi', (tester) async {
    final app = await pumpApp(tester, profile: sampleProfile());
    await tester.tap(find.text('Sıralama').last);
    await settle(tester);
    expect(app.location, leaderboardPath);
    await tester.tap(find.bySemanticsLabel('Geri'));
    await settle(tester);
    expect(app.location, homePath);

    await tester.tap(find.text('Profil').last);
    await settle(tester);
    expect(app.location, profilePath);
  });
}
