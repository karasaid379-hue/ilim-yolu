import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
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
///
/// Sonra (A4) gerçek paketle karışık konu ve karışık zorlukta 10 soruluk bir
/// tur oynanır. Cihazdaki veritabanı koşular arasında kalır; bu yüzden
/// sayılar "önce/sonra" farkı olarak ölçülür. Turdan sonra sonuç ekranından
/// sıralamaya gidilir (A5). Giden kutusu bu girişten
/// okunamaz; yükü (sürüm 2) cihazsız eşi `test/round_flow_test.dart` doğrular.
///
/// Uçak modu (A6): bu test ağsız çalışmalıdır. Ses motoru yalnız uygulamayla
/// gelen asset'leri yükler, sesli okuma cihaz üstündedir; ikisi de ağ
/// gerektirmez. Test gerçek giriş noktasındaki GERÇEK ses kurulumunu doğrular
/// (motor ve metin okuyucu eklentisi); ses açılamazsa bile tur sessiz sürer.
/// Cihazda uçak modunda koşturulması "açık (cihaz)" maddesidir (PROGRESS).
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

  /// Oyun teması etiketleri büyük harfle yazar.
  Finder label(String text) => find
      .byWidgetPredicate(
        (w) => w is Text && (w.data == text || w.data == trUpper(text)),
      )
      .first;

  /// [count] çerçeve çizer (sürekli animasyon varken pumpAndSettle yerine).
  Future<void> pumpFrames(WidgetTester tester, int count) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  BuildContext ctx(WidgetTester tester) =>
      tester.element(find.byType(Navigator).first);

  String location(WidgetTester tester) =>
      GoRouter.of(ctx(tester))
          .routerDelegate
          .currentConfiguration
          .last
          // En üstteki sayfa (push ile açılanlar dahil).
          .matchedLocation;

  testWidgets('profil → ayarlar → Rehber → kart → Başla → tur', (tester) async {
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

    // Gerçek giriş noktası gerçek ses kurulumunu kullanır (sahte değil).
    final audioContainer = ProviderScope.containerOf(ctx(tester));
    expect(
      audioContainer.read(audioServiceProvider),
      isA<EngineAudioService>(),
    );
    expect(
      audioContainer.read(questionReadAloudProvider),
      isA<FlutterTtsQuestionReadAloud>(),
    );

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
    // Tur ekranında sürekli bir Ticker çalışır: pumpAndSettle bitmez.
    await tester.ensureVisible(start);
    await tester.pump();
    await tester.tap(start);
    await pumpFrames(tester, 12);
    expect(location(tester), roundPath);
    final config = container.read(pendingRoundProvider)!;
    expect(config.topics, SelectedTopics({'ilmihal.namaz'}));
    expect(config.timeMode, QuizMode.relaxed);
    expect(find.byType(RoundScreen), findsOneWidget);

    // 6. Turdan çık: onay istenir; hiçbir şey kaydedilmez.
    final profile = container.read(activeProfileProvider)!;
    final rounds = container.read(roundRepositoryProvider);
    final roundsBefore = (await rounds.history(profile.id)).length;
    await tester.tap(find.byKey(roundExitKey));
    await pumpFrames(tester, 4);
    await tester.tap(find.byKey(roundExitConfirmKey));
    await pumpFrames(tester, 12);
    expect(location(tester), homePath);
    expect(container.read(pendingRoundProvider), isNull);
    expect((await rounds.history(profile.id)).length, roundsBefore);

    // 7. Karışık konu, karışık zorluk: 10 soruluk tur oynanır.
    final dailyBefore = await container.read(dailyProgressProvider.future);
    final scoreBefore = await container.read(profileScoreProvider.future);
    container
        .read(pendingRoundProvider.notifier)
        .start(
          RoundConfig(
            topics: TopicSelection.mixed,
            difficulty: Difficulty.mixed,
            requestedCount: 10,
            availableCount: 10,
            timeMode: QuizMode.classic,
            penalty: false,
            level: AgeLevel.fromAge(profile.age),
            agePreset: AgeRules.forAge(profile.age).preset,
          ),
        );
    GoRouter.of(ctx(tester)).go(roundPath);
    await pumpFrames(tester, 12);
    expect(find.byType(RoundScreen), findsOneWidget);

    var guard = 0;
    while (container.read(roundControllerProvider).saveStatus !=
            RoundSaveStatus.saved &&
        guard++ < 900) {
      final state = container.read(roundControllerProvider);
      if (state.stage == RoundStage.failed) fail('tur başlatılamadı');
      if (state.phase == RoundPhase.reading) {
        await tester.ensureVisible(label('Hazırım'));
        await tester.tap(label('Hazırım'));
      } else if (state.phase == RoundPhase.asking &&
          state.chosenIndex == null) {
        // Gerçek saat: kısa bir bekleme, sonra doğru şık.
        await tester.pump(const Duration(milliseconds: 300));
        final tile = find.byType(IyAnswerTile).at(state.question!.answerIndex);
        // Küçük ekranda alttaki şıklar kaydırılarak açılır.
        await tester.ensureVisible(tile);
        await tester.tap(tile);
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    final finished = container.read(roundControllerProvider);
    expect(finished.saveStatus, RoundSaveStatus.saved);
    expect(finished.summary.correctCount, 10);

    final history = await rounds.history(profile.id);
    expect(history.length, roundsBefore + 1, reason: 'bir tur satırı');
    final round = history.firstWhere((r) => r.runId == finished.runId);
    expect(round.questionCount, 10);
    expect(round.answers, hasLength(10), reason: 'on cevap satırı');
    expect(round.difficulty, Difficulty.mixed);
    expect(round.scoringVersion, 2);
    expect(round.totalScore, finished.summary.totalScore);
    final dailyAfter = await container.read(dailyProgressProvider.future);
    expect(dailyAfter.roundsToday, dailyBefore.roundsToday + 1);

    await tester.tap(label('Sonucu gör'));
    await pumpFrames(tester, 12);
    expect(
      GoRouter.of(ctx(tester)).routerDelegate.currentConfiguration.uri
          .toString(),
      sonucLocation(round.runId, justFinished: true),
    );
    expect(container.read(pendingRoundProvider), isNull);

    // 8. Sıralama: açılışta "Bu cihaz" / "Bu hafta"; "sen" satırında yeni
    // turla artmış haftalık puan.
    await settle(tester);
    await tapVisible(tester, label('Sıralamaya bak'));
    expect(location(tester), leaderboardPath);
    final week = scoreBefore.week + round.totalScore;
    final me = find.byKey(boardMeKey);
    final l10n = AppLocalizations.of(tester.element(me));
    expect(
      find.descendant(of: me, matching: find.text(l10n.scoreValue(week))),
      findsOneWidget,
    );
    expect(
      find.descendant(of: me, matching: find.text(l10n.boardThisWeek)),
      findsOneWidget,
    );
  });
}
