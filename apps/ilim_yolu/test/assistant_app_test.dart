import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Uygulamada Akıllı Rehber'in kurulumu: komut çubuğu sayfayı açar, cihaz
/// üstü ayrıştırıcı ve üretim varsayılanında mikrofon yok (K13).
void main() {
  testWidgets('komut çubuğu Rehber\'i açar; cihaz üstü, mikrofonsuz', (
    tester,
  ) async {
    reduceMotion(tester);
    // Rehber çubuğu yalnız soru paketi kuruluyken görünür.
    final environment = memoryEnvironment(
      contentPackState: ContentPackState.ready(dummyManifest(dev: false)),
    );
    await environment.profiles.create(name: 'Kukla', age: 19, avatarId: 'dede');
    await tester.pumpWidget(const SizedBox());
    await bootstrap(
      modules: const [],
      data: factoryFor(environment),
      audio: silentAudio,
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    expect(container.read(intentParserProvider), isA<RuleBasedIntentParser>());
    expect(container.read(speechRecognizerProvider), isA<NoSpeechRecognizer>());

    await tester.ensureVisible(find.byKey(homeAssistantKey));
    await tester.tap(find.byKey(homeAssistantKey));
    await tester.pumpAndSettle();

    expect(find.byType(AssistantSheet), findsOneWidget);
    expect(find.text('Cihazda çalışır'), findsOneWidget);
    expect(find.bySemanticsLabel('Sesle söyle'), findsNothing);

    // Fetva sorusu konu kataloğundan bağımsız reddedilir.
    await tester.enterText(
      find.descendant(
        of: find.byType(IyAssistantSheet),
        matching: find.byType(TextField),
      ),
      'Namazı kaçırırsam günah mı?',
    );
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Gönder'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<IyQuizReadyCard>(find.byType(IyQuizReadyCard)).variant,
      IyQuizReadyVariant.refusedRuling,
    );
    expect(container.read(pendingRoundProvider), isNull);
  });
}
