import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

/// Türkçe ses yardım kartı yenilenir: kullanıcı sesi cihaz ayarından yükleyip
/// dönünce (`resumed`) ve Ses ekranı yeniden açılınca okuyucu yeniden
/// sorgulanır; uygulama yeniden açılana kadar eski kart kalmaz.
void main() {
  final noVoice = ReadAloudCapabilities.none;
  final withVoice = ReadAloudCapabilities(
    available: true,
    onDevice: true,
    locales: const [readAloudLocaleTr],
  );

  /// Her `capabilities()` çağrısında güncel değeri döndüren, çağrıları
  /// sayan okuyucu.
  FakeQuestionReadAloud reader(ReadAloudCapabilities initial) =>
      FakeQuestionReadAloud(capabilities: initial);

  testWidgets('uygulama öne dönünce (resumed) kart yeniden denetlenir', (
    tester,
  ) async {
    final fake = reader(noVoice);
    await pumpApp(
      tester,
      profile: sampleProfile(age: 19),
      initialLocation: soundPath,
      overrides: [questionReadAloudProvider.overrideWithValue(fake)],
    );
    expect(find.byKey(soundVoiceHelpKey), findsOneWidget);

    // Kullanıcı Ayarlar'a gidip Türkçe sesi yükledi ve döndü.
    fake.capabilitiesValue = withVoice;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await settle(tester);
    expect(
      find.byKey(soundVoiceHelpKey),
      findsOneWidget,
      reason: 'arka plandayken yenilenmez',
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(find.byKey(soundVoiceHelpKey), findsNothing);
  });

  testWidgets('Ses ekranı yeniden açılınca yetenek yeniden sorulur', (
    tester,
  ) async {
    final fake = reader(noVoice);
    final harness = await pumpApp(
      tester,
      profile: sampleProfile(age: 19),
      initialLocation: soundPath,
      overrides: [questionReadAloudProvider.overrideWithValue(fake)],
    );
    expect(find.byKey(soundVoiceHelpKey), findsOneWidget);

    harness.router.go(profilePath);
    await settle(tester);
    expect(find.byKey(soundVoiceHelpKey), findsNothing);
    fake.capabilitiesValue = withVoice;
    harness.router.go(soundPath);
    await settle(tester);
    expect(find.byKey(soundVoiceHelpKey), findsNothing);
  });
}
