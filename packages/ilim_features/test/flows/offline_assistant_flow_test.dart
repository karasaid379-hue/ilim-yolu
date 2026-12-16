import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assistant.dart';
import '../support/harness.dart';

/// Çevrimdışı gerileme testinin (integration_test/offline_smoke_test.dart)
/// cihazsız eşi (K12): profil oluştur → ayarları değiştir → Rehber'e
/// "Bana namazdan 20 soru sor" yaz → kart → Başla.
void main() {
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('profil → ayarlar → Rehber → kart → Başla (K12)', (tester) async {
    final app = await pumpApp(tester);
    expect(app.location, profileCreatePath);

    // 1. Profil oluşturulur.
    await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
    await tester.enterText(find.byKey(profileAgeFieldKey), '19');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester);
    await tapVisible(tester, find.byKey(profileStartKey));
    expect(app.location, homePath);
    expect(find.byType(HomeScreen), findsOneWidget);

    // 2. Kayıtlı ayar değişir: zorluk "Zor".
    await tapVisible(tester, find.byKey(homeSettingsKey));
    expect(app.location, settingsPath);
    await tapVisible(tester, find.text('Zor'));
    await tapVisible(tester, find.byKey(settingsSaveKey));
    expect(app.location, homePath);
    expect(
      app.container.read(sessionSettingsProvider).value?.difficulty,
      Difficulty.hard,
    );

    // 3. Rehber açılır, komut yazılır.
    await tapVisible(tester, find.byKey(homeAssistantKey));
    expect(find.byType(AssistantSheet), findsOneWidget);
    await say(tester, 'Bana namazdan 20 soru sor');

    // 4. Kart: konu ve sayı komuttan, zorluk kayıtlı ayardan.
    expect(find.text('Yarışman Hazır!'), findsOneWidget);
    expect(find.text('Namaz'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('Zor'), findsOneWidget);
    expect(find.text('kayıtlı ayar'), findsNWidgets(2));
    // Başla'ya basılmadan tur açılmaz (K8).
    expect(app.location, homePath);
    expect(app.container.read(pendingRoundProvider), isNull);

    // 5. Başla.
    await tapText(tester, 'Başla');
    expect(find.byType(AssistantSheet), findsNothing);
    expect(app.location, roundPath);
    expect(find.byType(RoundScreen), findsOneWidget);
    final config = app.container.read(pendingRoundProvider)!;
    expect(config.topics, SelectedTopics({'ilmihal.namaz'}));
    expect(config.questionCount, 20);
    expect(config.difficulty, Difficulty.hard);
    // Rehber kayıtlı ayarı değiştirmez.
    expect(app.container.read(sessionSettingsProvider).value?.count, isNot(20));
  });

  testWidgets('Oyun temasında aynı akış, büyük harfli BAŞLA', (tester) async {
    final app = await openAssistant(tester, age: 8, palette: IyPalette.oyun);
    await say(tester, 'Bana namazdan 10 soru sor');
    expect(find.text('BAŞLA'), findsOneWidget);
    await tapText(tester, 'BAŞLA');
    expect(app.location, roundPath);
  });
}
