import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/audio_services.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:ilim_yolu/data/device_data.dart';
import 'package:ilim_yolu/data/trial_build.dart';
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
/// Cihazda uçak modunda koşturulması "açık (cihaz)" maddesidir.
///
/// İkinci test (A7) kapat/aç sonrası profil ve geçmişin korunmasını ve veri
/// sıfırlamadan sonra ilk kurulum akışını sınar. Cihazdaki gerçek kayıtlara
/// DOKUNMAZ: geçici bir klasörde çalışır. "Kapat/aç" aynı süreçte
/// veritabanlarının kapatılıp yeniden açılmasıdır; sürecin öldürülmesi ve
/// Android'in "verileri temizle" düğmesi elle cihaz turundadır.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Döngüsel animasyonlar (Cam zemini, Başlat düğmesi) "hareketi azalt"
  /// ile durur; yine de bekleme sınırlıdır.
  Future<void> settle(WidgetTester tester) => tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 10),
  );

  /// Eşzamansız adımlar (veritabanı yazımı arka plan isolate'inde) için:
  /// [settle] onlar bitmeden dönebilir; koşul sağlanana kadar en çok 15 sn.
  Future<void> waitUntil(
    WidgetTester tester,
    bool Function() ready,
    String what,
  ) async {
    final watch = Stopwatch()..start();
    while (!ready()) {
      if (watch.elapsed > const Duration(seconds: 15)) {
        fail('15 sn içinde olmadı: $what');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  bool shown(Finder finder) => finder.evaluate().isNotEmpty;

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

  Future<void> createProfile(WidgetTester tester) async {
    await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
    await tester.enterText(find.byKey(profileAgeFieldKey), '19');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester);
    await tapVisible(tester, find.byKey(profileStartKey));
    await waitUntil(
      tester,
      () => shown(find.byType(HomeScreen)),
      'profil oluşturma sonrası ana ekran',
    );
  }

  /// Karışık konu ve zorlukta 10 soruluk turu başlatır.
  Future<void> startMixedRound(
    WidgetTester tester,
    ProviderContainer container, {
    required QuizMode timeMode,
  }) async {
    final profile = container.read(activeProfileProvider)!;
    container
        .read(pendingRoundProvider.notifier)
        .start(
          RoundConfig(
            topics: TopicSelection.mixed,
            difficulty: Difficulty.mixed,
            requestedCount: 10,
            availableCount: 10,
            timeMode: timeMode,
            penalty: false,
            level: AgeLevel.fromAge(profile.age),
            agePreset: AgeRules.forAge(profile.age).preset,
          ),
        );
    GoRouter.of(ctx(tester)).go(roundPath);
    await pumpFrames(tester, 12);
    expect(find.byType(RoundScreen), findsOneWidget);
  }

  /// Açık turu her soruyu doğru cevaplayarak kayda kadar oynar.
  Future<void> playToSaved(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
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
  }

  /// Her sorunun sonucunu yazar; yanlış cevap ve süre dolması ayrı düşürür.
  void expectAllCorrect(FinishedRound round) {
    for (final a in round.answers) {
      final outcome = a.choice == null
          ? 'süre doldu'
          : (a.correct ? 'doğru' : 'YANLIŞ');
      debugPrint(
        'cevap ${a.index + 1} ${a.questionId}: $outcome, '
        'answerMs=${a.answerMs}',
      );
    }
    expect(
      [
        for (final a in round.answers)
          if (a.choice != null && !a.correct) a.questionId,
      ],
      isEmpty,
      reason: 'yanlış cevap (doğru şıkka dokunuldu)',
    );
    expect(
      [
        for (final a in round.answers)
          if (a.choice == null) a.questionId,
      ],
      isEmpty,
      reason: 'süre doldu: cevap süresi içinde dokunulamadı',
    );
  }

  testWidgets('profil → ayarlar → Rehber → kart → Başla → tur', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await app.main();
    await settle(tester);
    await waitUntil(
      tester,
      () =>
          shown(find.byType(ProfileCreateScreen)) ||
          shown(find.byType(HomeScreen)),
      'açılış',
    );

    // 1. Profil: ilk açılışta oluşturulur; önceki koşudan kaldıysa kullanılır.
    if (find.byType(ProfileCreateScreen).evaluate().isNotEmpty) {
      await createProfile(tester);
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

    // 2. Kayıtlı ayar değişir: mod "Rahat" (soru sayısını etkilemez) ve
    // zorluk "Karışık": Rehber'in kartı, pakette namazın orta sorusu olup
    // olmamasına bağlı kalmasın (içerik değişebilir).
    await tapVisible(tester, find.byKey(homeSettingsKey));
    expect(location(tester), settingsPath);
    await tapVisible(tester, find.text('20 sn'));
    await tapVisible(
      tester,
      find.descendant(
        of: find.byType(IySegmented<Difficulty>),
        matching: label('Karışık'),
      ),
    );
    await tapVisible(tester, find.byKey(settingsSaveKey));
    final container = ProviderScope.containerOf(ctx(tester));
    await waitUntil(
      tester,
      () =>
          location(tester) == homePath &&
          container.read(sessionSettingsProvider).value?.mode ==
              QuizMode.relaxed,
      'ayarların kaydı ve ana ekran',
    );
    expect(location(tester), homePath);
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
    await waitUntil(
      tester,
      () => shown(find.byType(IyQuizReadyCard)),
      'Rehber kartı',
    );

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
    // Klavye kartın üstünde kalırsa dokunuş ıskalanır; kapanmasını bekle.
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester);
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
    // Rahat (20 sn): emülatör duraklaması süreyi doldurmasın. Klasik kip
    // ikinci testte sınanır.
    await startMixedRound(tester, container, timeMode: QuizMode.relaxed);
    await playToSaved(tester, container);
    final finished = container.read(roundControllerProvider);
    expect(finished.saveStatus, RoundSaveStatus.saved);

    final history = await rounds.history(profile.id);
    expect(history.length, roundsBefore + 1, reason: 'bir tur satırı');
    final round = history.firstWhere((r) => r.runId == finished.runId);
    expectAllCorrect(round);
    expect(finished.summary.correctCount, 10);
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
    final week = scoreBefore.week + round.totalScore;
    final me = find.byKey(boardMeKey);
    await waitUntil(
      tester,
      () => location(tester) == leaderboardPath && shown(me),
      'sıralama ekranı',
    );
    expect(location(tester), leaderboardPath);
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

  testWidgets('kapat/aç korur; veri sıfırlanınca ilk kurulum', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final root = await Directory.systemTemp.createTemp('ilim_smoke');
    final vault = UserDataVault(root);
    OfflineDataEnvironment? environment;
    addTearDown(() async {
      await environment?.close();
      await root.delete(recursive: true);
    });

    Future<ProviderContainer> launch() async {
      final opened = await OfflineDataEnvironment.open(
        contentDirectory: Directory.fromUri(root.uri.resolve('content/')),
        userDirectory: vault.userDirectory,
        readAsset: readBundledPack,
        allowDev: true,
        allowTrial: kTrialBuild,
      );
      environment = opened;
      await bootstrap(
        modules: const [],
        data: () async => opened,
        vault: () async => vault,
        audio: (_) => const AppAudio.silent(),
      );
      await settle(tester);
      await waitUntil(
        tester,
        () =>
            shown(find.byType(ProfileCreateScreen)) ||
            shown(find.byType(HomeScreen)),
        'açılış',
      );
      return ProviderScope.containerOf(ctx(tester));
    }

    Future<void> close() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 100));
      await environment?.close();
      environment = null;
    }

    // 1. İlk kurulum, profil ve bir tur.
    var container = await launch();
    expect(find.byType(ProfileCreateScreen), findsOneWidget);
    await createProfile(tester);
    await startMixedRound(tester, container, timeMode: QuizMode.classic);
    await playToSaved(tester, container);
    final finished = container.read(roundControllerProvider);
    expect(finished.saveStatus, RoundSaveStatus.saved);
    final profile = container.read(activeProfileProvider)!;
    expectAllCorrect(
      (await container.read(roundRepositoryProvider).history(profile.id))
          .single,
    );

    // 2. Kapat/aç: profil ve geçmiş durur.
    await close();
    container = await launch();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(container.read(activeProfileProvider)?.id, profile.id);
    expect(container.read(activeProfileProvider)?.name, profile.name);
    final history = await container
        .read(roundRepositoryProvider)
        .history(profile.id);
    expect(history.single.runId, finished.runId);
    expect(history.single.totalScore, finished.summary.totalScore);

    // 3. Sıfırlama: eski veri geri gelmez, ilk kurulum açılır.
    await close();
    await vault.discardCurrent();
    container = await launch();
    expect(find.byType(ProfileCreateScreen), findsOneWidget);
    expect(await container.read(profileRepositoryProvider).all(), isEmpty);
    await createProfile(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    final fresh = container.read(activeProfileProvider)!;
    expect(
      await container.read(roundRepositoryProvider).history(fresh.id),
      isEmpty,
    );
    await close();
  });
}
