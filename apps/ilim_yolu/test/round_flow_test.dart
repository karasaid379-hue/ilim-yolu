import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_audio/audio_testing.dart';
import 'package:ilim_audio/ilim_audio.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_offline_data/content_pack_writer.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:material_ui/material_ui.dart';

// Erişilebilirlik yönergeleri (dokunma hedefi, etiket, metin kontrastı) için
// ilim_features testlerinin ortak yardımcısı kullanılır; kopyası yoktur.
import '../../../packages/ilim_features/test/support/text_contrast.dart';
import 'support.dart';

/// Cihazsız tur akışı (A4 P6, G26): gerçek yönlendirici, gerçek drift
/// depoları (bellek içi kullanıcı veritabanı, diske yazılmış kukla paket),
/// elle ilerletilen monotonik saat. Ağ yok, `sleep` yok.
///
/// Profil → ana ekranda Başla (karışık konu, karışık zorluk) → 10 soru →
/// tur kaydı, giden kutusu ve günlük ilerleme. Aynı akışın cihazdaki eşi:
/// `integration_test/offline_smoke_test.dart`.
///
/// A6 erişilebilir tam tur (dosyanın sonundaki gruplar): Fidan (5 yaş) otomatik
/// okuma, ekran okuyucu varyantı (süresiz okuma evresi, "Hazırım", "Sonraki
/// soru", odak), yüksek kontrast, elle okuma ve Türkçe ses yokken tur. Sahte
/// ses, titreşim, soru okuyucu ve kaydeden duyurucu kullanılır; her adımda
/// `meetsGuideline` yönergeleri (Android 48 dp, iOS 44 dp, etiketli hedef,
/// metin kontrastı) denetlenir.
///
/// ÖNEMLİ: Bu testler ekran okuyucunun YERİNE GEÇMEZ. `accessibleNavigation`
/// bir bayraktır; gerçek TalkBack/VoiceOver okuma sırası, odak sesi, ses
/// çakışması ve duyuru zamanlaması yalnız gerçek cihazda sınanır ("açık
/// (cihaz)": PROGRESS ve docs/arastirma/…-a6-ses-cihaz-olcumleri.md).
void main() {
  /// Her konudan her zorluktan iki soru (18 soru); gençten yetişkine.
  List<Question> bank() => [
    for (final topic in const [
      'ilmihal.namaz',
      'iman.melekler',
      'siyer_ahlak.ornek',
    ])
      for (final difficulty in Difficulty.concrete)
        for (var n = 0; n < 2; n++)
          Question(
            id: '$topic-${difficulty.name}-$n',
            topicId: topic,
            levels: AgeLevel.values,
            difficulty: difficulty,
            text: 'Kukla soru $topic ${difficulty.name} $n',
            choices: const ['Kukla A', 'Kukla B', 'Kukla C', 'Kukla D'],
            answerIndex: n + 1,
            explanation: 'Kukla açıklama.',
            status: QuestionStatus.approved,
            version: 1,
          ),
  ];

  TopicCatalog catalog() => TopicCatalog(
    groups: const [
      TopicGroup(id: 'ilmihal', name: 'İlmihal', order: 1),
      TopicGroup(id: 'iman', name: 'İman', order: 2),
      TopicGroup(id: 'siyer_ahlak', name: 'Siyer-Ahlak', order: 3),
    ],
    topics: const [
      Topic(
        id: 'ilmihal.namaz',
        groupId: 'ilmihal',
        name: 'Namaz',
        order: 1,
        minLevel: AgeLevel.fidan,
      ),
      Topic(
        id: 'iman.melekler',
        groupId: 'iman',
        name: 'Melekler',
        order: 2,
        minLevel: AgeLevel.fidan,
      ),
      Topic(
        id: 'siyer_ahlak.ornek',
        groupId: 'siyer_ahlak',
        name: 'Örnek konu',
        order: 3,
        minLevel: AgeLevel.fidan,
      ),
    ],
  );

  /// Kukla paketi diske yazar ve salt okunur açar (gerçek soru deposu).
  Future<ContentDatabase> openBank(WidgetTester tester) async {
    final directory = Directory.systemTemp.createTempSync('ilim_yolu_tur');
    final file = File.fromUri(directory.uri.resolve('content.db'));
    await tester.runAsync(
      () => const ContentPackWriter().write(
        file,
        catalog: catalog(),
        questions: bank(),
        packVersion: '9.9.9',
        dev: false,
      ),
    );
    final database = ContentDatabase.openReadOnly(file);
    addTearDown(() async {
      await database.close();
      // Windows açık dosyayı sildirmez; kapandıktan sonra silinir.
      try {
        directory.deleteSync(recursive: true);
      } on FileSystemException {
        // Geçici klasör; işletim sistemi temizler.
      }
    });
    return database;
  }

  /// Elle ilerletilen monotonik saat.
  var now = Duration.zero;

  Future<({OfflineDataEnvironment environment, Profile profile})> start(
    WidgetTester tester, {
    required int age,
    FakeAudioKit? kit,
    List<String>? announcements,
    AppearancePrefs? appearance,
    bool screenReader = false,
    bool platformHighContrast = false,
    bool phone = false,
  }) async {
    if (screenReader || platformHighContrast) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(
            disableAnimations: true,
            accessibleNavigation: screenReader,
            highContrast: platformHighContrast,
          );
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    } else {
      reduceMotion(tester);
    }
    if (phone) {
      // 390 × 844 mantıksal piksel: tasarım tuvalinin ekranı (kaydırma yok).
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    now = Duration.zero;
    final environment = memoryEnvironment(
      contentPackState: ContentPackState.ready(dummyManifest(dev: false)),
    );
    // Açılıştaki gibi: geri tarama tamamlanmadan rozet verilmez.
    await environment.runDataBackfill();
    var profile = await environment.profiles.create(
      name: 'Kukla',
      age: age,
      avatarId: 'dede',
    );
    if (appearance != null) {
      profile = profile.copyWith(appearance: appearance);
      await environment.profiles.update(profile);
    }
    await environment.profiles.saveSettings(
      profile.id,
      ProfileSettings(difficulty: Difficulty.mixed),
    );
    final bankDatabase = await openBank(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          featureModulesProvider.overrideWithValue(const []),
          questionRepositoryProvider.overrideWithValue(
            DriftQuestionRepository(bankDatabase),
          ),
          contentRepositoryProvider.overrideWithValue(
            DriftContentRepository(bankDatabase),
          ),
          profileRepositoryProvider.overrideWithValue(environment.profiles),
          roundRepositoryProvider.overrideWithValue(environment.rounds),
          roundStatsRepositoryProvider.overrideWithValue(
            environment.roundStats,
          ),
          mistakeRepositoryProvider.overrideWithValue(environment.mistakes),
          badgeRepositoryProvider.overrideWithValue(environment.badges),
          deviceSettingsRepositoryProvider.overrideWithValue(
            environment.deviceSettings,
          ),
          initialProfileProvider.overrideWithValue(profile),
          parentGateProvider.overrideWithValue(const DialogParentGate()),
          contentPackStateProvider.overrideWithValue(
            environment.contentPackState,
          ),
          monotonicElapsedProvider.overrideWithValue(() => now),
          if (kit != null) ...[
            audioServiceProvider.overrideWithValue(kit.audio),
            hapticServiceProvider.overrideWithValue(kit.haptic),
            questionReadAloudProvider.overrideWithValue(kit.readAloud),
          ],
          if (announcements != null)
            roundAnnouncerProvider.overrideWithValue(announcements.add),
        ],
        child: const IlimYoluApp(),
      ),
    );
    await tester.pumpAndSettle();
    return (environment: environment, profile: profile);
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(IlimYoluApp)));

  RoundUiState state(WidgetTester tester) =>
      containerOf(tester).read(roundControllerProvider);

  /// En üstteki sayfanın konumu (push ile açılanlar dahil; `uri` push'ta
  /// alttaki konumda kalır).
  String location(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .routerDelegate
          .currentConfiguration
          .last
          .matchedLocation;

  /// Oyun teması etiketleri büyük harfle yazar (13 yaş Oyun temasıdır).
  Finder byLabel(String label) => find.byWidgetPredicate(
    (w) => w is Text && (w.data == label || w.data == trUpper(label)),
    description: 'metin "$label"',
  );

  /// Saat ve çerçeveyi birlikte ilerletir.
  Future<void> advance(WidgetTester tester, int ms) async {
    var left = ms;
    while (left > 0) {
      final step = left < 100 ? left : 100;
      now += Duration(milliseconds: step);
      await tester.pump(Duration(milliseconds: step));
      left -= step;
    }
  }

  Future<void> tapStart(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(homeStartKey));
    await tester.pump();
    await tester.tap(find.byKey(homeStartKey));
    // Sayfa geçişi; ekranda sürekli bir Ticker olduğu için pumpAndSettle yok.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Cevap evresine gelir (geri sayım; okuma evresi varsa "Hazırım").
  Future<void> toAsking(WidgetTester tester) async {
    var guard = 0;
    while (state(tester).phase != RoundPhase.asking && guard++ < 100) {
      if (state(tester).phase == RoundPhase.reading) {
        await tester.tap(byLabel('Hazırım'));
        await tester.pump();
      } else {
        await advance(tester, 100);
      }
    }
    expect(state(tester).phase, RoundPhase.asking);
  }

  /// Şıklardan doğru ya da yanlış olana dokunur (geri bildirim evresinde
  /// kalır).
  Future<void> tapChoice(WidgetTester tester, {required bool correct}) async {
    final question = state(tester).question!;
    final index = correct
        ? question.answerIndex
        : (question.answerIndex + 1) % question.choices.length;
    // Küçük test penceresinde (800×600) alttaki şıklar kaydırılarak açılır.
    await tester.ensureVisible(find.byType(IyAnswerTile).at(index));
    await tester.pump();
    await tester.tap(find.byType(IyAnswerTile).at(index));
    await tester.pump();
  }

  Future<void> answer(WidgetTester tester, {required bool correct}) async {
    await advance(tester, 2000);
    await tapChoice(tester, correct: correct);
    await advance(tester, 1400);
  }

  for (final (label, age, level) in [
    ('genç (13)', 13, AgeLevel.genc),
    ('yetişkin (19)', 19, AgeLevel.yetiskin),
  ]) {
    testWidgets('$label: 10 soruluk karışık tur oynanır, kaydedilir, giden '
        'kutusuna düşer, günlük ilerleme artar', (tester) async {
      final (:environment, :profile) = await start(tester, age: age);
      final container = containerOf(tester);
      final before = await container.read(dailyProgressProvider.future);
      expect(before.roundsToday, 0);

      await tapStart(tester);
      expect(location(tester), roundPath);
      final config = container.read(pendingRoundProvider)!;
      expect(config.topics, TopicSelection.mixed);
      expect(config.difficulty, Difficulty.mixed);
      expect(config.level, level);
      expect(config.questionCount, 10);

      final asked = <String>[];
      for (var i = 0; i < 10; i++) {
        await toAsking(tester);
        expect(state(tester).questionIndex, i);
        asked.add(state(tester).question!.id);
        // Dördüncü soru yanlış, öteki hepsi doğru.
        await answer(tester, correct: i != 3);
      }
      var guard = 0;
      while (state(tester).saveStatus != RoundSaveStatus.saved &&
          guard++ < 60) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final finished = state(tester);
      expect(finished.stage, RoundStage.finished);
      expect(finished.saveStatus, RoundSaveStatus.saved);
      expect(asked.toSet(), hasLength(10), reason: 'soru tekrarı yok');
      expect(
        {for (final id in asked) id.split('-').first},
        hasLength(greaterThan(1)),
        reason: 'karışık konu: birden çok konudan soru',
      );
      expect(
        {for (final id in asked) id.split('-')[1]},
        hasLength(greaterThan(1)),
        reason: 'karışık zorluk: birden çok zorluktan soru',
      );

      // Bir tur satırı, on cevap satırı.
      final history = (await tester.runAsync(
        () => environment.rounds.history(profile.id),
      ))!;
      expect(history, hasLength(1));
      final round = history.single;
      expect(round.runId, finished.runId);
      expect(round.questionCount, 10);
      expect(round.answers, hasLength(10));
      expect(round.correctCount, 9);
      expect(round.wrongCount, 1);
      expect(round.difficulty, Difficulty.mixed);
      expect(round.packVersion, '9.9.9');
      expect(round.scoringVersion, 2);
      expect(round.totalScore, finished.summary.totalScore);
      expect(
        [for (final a in round.answers) a.index],
        [for (var i = 0; i < 10; i++) i],
      );
      expect([for (final a in round.answers) a.questionId], asked);
      expect(
        round.answers.where((a) => a.topicId == null || a.difficulty == null),
        isEmpty,
      );

      // Rozet bu turla yazıldı; tek yanlış tekrar listesinde.
      final badges = (await tester.runAsync(
        () => environment.badges.byRunId(round.runId),
      ))!;
      expect([for (final b in badges) b.id], contains(BadgeId.firstStep));
      final wrong = (await tester.runAsync(
        () => environment.mistakes.unresolvedQuestionIds(profile.id),
      ))!;
      expect(wrong, hasLength(1));

      // Giden kutusunda tek kayıt, yük sürümü 2; kişisel veri yok.
      final outbox = (await tester.runAsync(environment.outbox.pending))!;
      expect(outbox, hasLength(1));
      expect(outbox.single.kind, roundFinishedOutboxKind);
      final payload =
          jsonDecode(outbox.single.payloadJson) as Map<String, Object?>;
      expect(payload['v'], 2);
      expect(payload['run_id'], round.runId);
      expect(payload['answers'], hasLength(10));
      expect(outbox.single.payloadJson, isNot(contains('Kukla')));
      expect(payload.containsKey('total_score'), isFalse);
      expect(payload.containsKey('score'), isFalse);

      // Günlük ilerleme bir artar.
      final after = await container.read(dailyProgressProvider.future);
      expect(after.roundsToday, 1);
      expect(after.streakDays, greaterThanOrEqualTo(1));

      // Sonucu gör: sonuç yoluna gider; bekleyen ayar silinir.
      await tester.tap(byLabel('Sonucu gör'));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(
        GoRouter.of(tester.element(find.byType(Navigator).first))
            .routerDelegate
            .currentConfiguration
            .uri
            .toString(),
        sonucLocation(round.runId, justFinished: true),
      );
      expect(container.read(pendingRoundProvider), isNull);
    });
  }

  testWidgets('turdan çıkış: hiçbir şey kaydedilmez, giden kutusu boş', (
    tester,
  ) async {
    final (:environment, :profile) = await start(tester, age: 19);
    await tapStart(tester);
    for (var i = 0; i < 2; i++) {
      await toAsking(tester);
      await answer(tester, correct: true);
    }
    await toAsking(tester);

    await tester.tap(find.byKey(roundExitKey));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byKey(roundExitConfirmKey));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(location(tester), homePath);
    expect(containerOf(tester).read(pendingRoundProvider), isNull);
    final history = (await tester.runAsync(
      () => environment.rounds.history(profile.id),
    ))!;
    expect(history, isEmpty);
    expect((await tester.runAsync(environment.outbox.pending))!, isEmpty);
    final after = await containerOf(tester).read(dailyProgressProvider.future);
    expect(after.roundsToday, 0);
  });

  testWidgets('ekran okuyucu: turda şıklar etiketli düğmedir', (tester) async {
    final handle = tester.ensureSemantics();
    await start(tester, age: 19);
    await tapStart(tester);
    await toAsking(tester);

    final tiles = find.byType(IyAnswerTile);
    expect(tiles, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      final data = tester.getSemantics(tiles.at(i)).getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue, reason: 'şık $i');
      expect(data.label, contains('Kukla'), reason: 'şık $i etiketi');
    }
    handle.dispose();
  });

  // -------------------------------------------------------------------------
  // A6: erişilebilir tam tur
  // -------------------------------------------------------------------------

  /// Birkaç çerçeve çizer (sayfa geçişleri; sürekli Ticker varken
  /// `pumpAndSettle` yok).
  Future<void> frames(WidgetTester tester, [int count = 12]) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Dört yönerge: Android 48 dp, iOS 44 dp, etiketli hedef, metin kontrastı.
  Future<void> guidelines(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 100));
    await expectAccessibilityGuidelines(tester);
  }

  /// Okuma evresine gelir (geri sayım biter).
  Future<void> toReading(WidgetTester tester) async {
    var guard = 0;
    while (state(tester).phase != RoundPhase.reading && guard++ < 100) {
      await advance(tester, 100);
    }
    expect(state(tester).phase, RoundPhase.reading);
  }

  /// Turun kalanını oynar ve kaydedilmesini bekler. [wrong]: yanlış
  /// cevaplanacak soru sıraları. [screenReader]: geri bildirimden sonra
  /// "Sonraki soru"ya dokunulur (tur kendiliğinden ilerlemez).
  Future<void> finishRound(
    WidgetTester tester, {
    Set<int> wrong = const {},
    bool screenReader = false,
  }) async {
    var guard = 0;
    while (state(tester).saveStatus != RoundSaveStatus.saved &&
        guard++ < 1500) {
      final s = state(tester);
      if (s.stage == RoundStage.failed) fail('tur başlatılamadı');
      if (s.stage == RoundStage.finished) {
        await tester.pump(const Duration(milliseconds: 50));
      } else if (s.phase == RoundPhase.reading) {
        await tester.ensureVisible(byLabel('Hazırım'));
        await tester.tap(byLabel('Hazırım'));
        await tester.pump();
      } else if (s.phase == RoundPhase.asking && s.chosenIndex == null) {
        await advance(tester, 1000);
        await tapChoice(
          tester,
          correct: !wrong.contains(state(tester).questionIndex),
        );
      } else if (screenReader && s.phase == RoundPhase.feedback) {
        await advance(tester, 100);
        await tester.ensureVisible(find.byKey(roundNextKey));
        await tester.tap(find.byKey(roundNextKey));
        await tester.pump();
      } else {
        await advance(tester, 100);
      }
    }
    expect(state(tester).saveStatus, RoundSaveStatus.saved);
  }

  /// Odak, [index]. sorunun soru kartındaki odak düğümünde mi.
  void expectFocusOnQuestion(WidgetTester tester, int index) {
    final runId = state(tester).runId;
    final focus = FocusManager.instance.primaryFocus;
    expect(focus, isNotNull, reason: 'odak yok');
    final expected = find.descendant(
      of: find.byKey(ValueKey('soru-odak-$runId-$index')),
      matching: find.byKey(roundQuestionFocusKey),
    );
    expect(expected, findsOneWidget, reason: 'soru $index odak sarmalı');
    expect(focus!.context, same(expected.evaluate().single));
  }

  testWidgets('Fidan (5 yaş): otomatik okuma, bitince cevap süresi, doğru ve '
      'yanlış sesleri ve duyuruları, sonuç, yanlış inceleme, sıralama ve '
      'geçmiş (her adımda yönergeler)', (tester) async {
    final handle = tester.ensureSemantics();
    final kit = FakeAudioKit(
      readAloud: FakeQuestionReadAloud(holdSpeaking: true),
    );
    final announcements = <String>[];
    final (:environment, :profile) = await start(
      tester,
      age: 5,
      kit: kit,
      announcements: announcements,
      phone: true,
    );
    final container = containerOf(tester);
    await tapStart(tester);
    expect(location(tester), roundPath);
    expect(container.read(pendingRoundProvider)!.level, AgeLevel.fidan);

    // 1. Okuma evresi: soru ve şıklar kendiliğinden okunur; cevap süresi
    // okuma bitene kadar başlamaz.
    await toReading(tester);
    final first = state(tester);
    expect(first.hasReadingPhase, isTrue);
    expect(first.readAloudAvailable, isTrue);
    expect(first.speaking, isTrue);
    expect(kit.fake.speakCalls, hasLength(1));
    final spoken = kit.fake.speakCalls.single;
    expect(spoken.locale, readAloudLocaleTr);
    expect(spoken.text, contains(first.question!.text));
    expect(spoken.text, contains('1. şık: Kukla A'));
    await guidelines(tester);
    await advance(tester, 2000);
    expect(state(tester).phase, RoundPhase.reading, reason: 'okuma sürüyor');
    expect(find.bySemanticsLabel('Okumayı durdur'), findsOneWidget);

    // 2. Okuma biter: cevap evresi (cevap süresi) başlar.
    kit.fake.finish();
    await tester.pump();
    expect(state(tester).phase, RoundPhase.asking);
    expect(state(tester).speaking, isFalse);
    expect(kit.audio.ducked, isFalse, reason: 'arka plan sesi geri gelir');
    await guidelines(tester);

    // 3. Doğru cevap: ses, titreşim ve duyuru.
    await advance(tester, 1500);
    await tapChoice(tester, correct: true);
    expect(state(tester).phase, RoundPhase.feedback);
    expect(kit.audio.events, contains(SoundEvent.correct));
    expect(kit.haptic.played, isNotEmpty);
    expect(announcements.last, matches(RegExp(r'^Doğru, \+\d+ puan$')));
    await guidelines(tester);
    await advance(tester, 1400);

    // 4. Yanlış cevap (ikinci soru): yumuşak uyarı sesi ve doğru şıkkı söyleyen
    // duyuru.
    await toReading(tester);
    expect(kit.fake.speakCalls, hasLength(2), reason: 'her soru okunur');
    kit.fake.holdSpeaking = false;
    kit.fake.finish();
    await tester.pump();
    await toAsking(tester);
    final second = state(tester).question!;
    await advance(tester, 1500);
    await tapChoice(tester, correct: false);
    expect(kit.audio.events, contains(SoundEvent.wrong));
    expect(
      announcements.last,
      'Yanlış. Doğru cevap: ${second.choices[second.answerIndex]}',
    );
    await guidelines(tester);
    await advance(tester, 1400);

    // 5. Kalan sorular (okuma artık anında biter); tur kaydedilir.
    await finishRound(tester);
    final finished = state(tester);
    expect(finished.stage, RoundStage.finished);
    expect(kit.fake.speakCalls, hasLength(finished.questionCount));
    expect(announcements, hasLength(finished.questionCount));
    expect(kit.audio.events, contains(SoundEvent.roundEnd));
    final history = (await tester.runAsync(
      () => environment.rounds.history(profile.id),
    ))!;
    expect(history, hasLength(1));
    expect(history.single.wrongCount, 1);

    // 6. Sonuç ekranı.
    await tester.tap(byLabel('Sonucu gör'));
    await frames(tester);
    expect(
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .routerDelegate
          .currentConfiguration
          .uri
          .toString(),
      sonucLocation(history.single.runId, justFinished: true),
    );
    await guidelines(tester);

    // 7. Sıralama (cihaz): sonuçtan açılır, geri dönülür.
    await tester.ensureVisible(byLabel('Sıralamaya bak'));
    await tester.tap(byLabel('Sıralamaya bak'));
    await frames(tester);
    expect(location(tester), leaderboardPath);
    await guidelines(tester);
    await tester.tap(find.bySemanticsLabel('Geri'));
    await frames(tester);

    // 8. Yanlış inceleme.
    await tester.ensureVisible(byLabel('Yanlışları incele'));
    await tester.tap(byLabel('Yanlışları incele'));
    await frames(tester);
    expect(
      location(tester),
      reviewLocation(history.single.runId, justFinished: true).split('?').first,
    );
    await guidelines(tester);

    // 9. Geri sonuca, oradan ana ekrana; Profil > Geçmiş.
    await tester.tap(find.bySemanticsLabel('Geri'));
    await frames(tester);
    expect(location(tester), startsWith('/sonuc/'));
    await tester.tap(find.bySemanticsLabel('Ana sayfaya dön'));
    await frames(tester);
    expect(location(tester), homePath);
    unawaited(
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .push(profilePath),
    );
    await frames(tester);
    await tester.ensureVisible(find.byKey(profileHistoryKey));
    await tester.tap(find.byKey(profileHistoryKey));
    await frames(tester);
    expect(location(tester), historyPath);
    await guidelines(tester);
    handle.dispose();
  });

  testWidgets('ekran okuyucu: okuma evresi süresiz, "Hazırım", cevap modu '
      'değişmez, duyuru, "Sonraki soru" (çift dokunuş tek ilerleme), odak '
      'yeni soru başlığında; tur tamamlanır', (tester) async {
    final handle = tester.ensureSemantics();
    final kit = FakeAudioKit(
      readAloud: FakeQuestionReadAloud(holdSpeaking: true),
    );
    final announcements = <String>[];
    final (:environment, :profile) = await start(
      tester,
      age: 19,
      kit: kit,
      announcements: announcements,
      screenReader: true,
      phone: true,
    );
    final container = containerOf(tester);
    await tapStart(tester);
    await toReading(tester);

    // Okuma evresi 19 yaşta da açılır ve süresizdir; otomatik okuma yoktur ama
    // elle okuma düğmesi vardır; arka plan sesi çalmaz (ekran okuyucu bayrağı).
    final s = state(tester);
    expect(s.screenReader, isTrue);
    expect(s.hasReadingPhase, isTrue);
    expect(s.readAloudAvailable, isTrue);
    expect(kit.fake.speakCalls, isEmpty);
    expect(kit.audio.lastScreenReader, isTrue);
    expect(find.byKey(roundReadAloudKey), findsOneWidget);
    expectFocusOnQuestion(tester, 0);
    await advance(tester, 60000);
    expect(state(tester).phase, RoundPhase.reading, reason: 'süresiz');
    expect(state(tester).questionIndex, 0);
    await guidelines(tester);

    // "Hazırım" cevap süresini başlatır; seçilen mod (klasik) değişmez.
    await tester.tap(byLabel('Hazırım'));
    await tester.pump();
    expect(state(tester).phase, RoundPhase.asking);
    expect(state(tester).timed, isTrue);
    expect(state(tester).config!.timeMode, QuizMode.classic);
    expect(container.read(pendingRoundProvider)!.timeMode, QuizMode.classic);
    await guidelines(tester);

    // Doğru cevap: duyuru; geri bildirimden sonra tur kendiliğinden ilerlemez.
    await advance(tester, 1500);
    await tapChoice(tester, correct: true);
    expect(state(tester).phase, RoundPhase.feedback);
    expect(announcements.single, matches(RegExp(r'^Doğru, \+\d+ puan$')));
    expect(kit.audio.events, contains(SoundEvent.correct));
    await advance(tester, 8000);
    expect(state(tester).phase, RoundPhase.feedback);
    expect(state(tester).questionIndex, 0);
    expect(find.byKey(roundNextKey), findsOneWidget);
    await guidelines(tester);

    // Hızlı çift dokunuş yalnız bir soru ilerletir; denetleyiciye gelen
    // ikinci çağrı da soruyu atlamaz.
    await tester.ensureVisible(find.byKey(roundNextKey));
    await tester.tap(find.byKey(roundNextKey));
    await tester.tap(find.byKey(roundNextKey));
    container.read(roundControllerProvider.notifier).advance();
    await tester.pump();
    expect(state(tester).questionIndex, 1);
    await toReading(tester);
    expect(state(tester).questionIndex, 1, reason: 'soru atlanmadı');
    expectFocusOnQuestion(tester, 1);
    expect(state(tester).config!.timeMode, QuizMode.classic);
    await guidelines(tester);

    // Yanlış cevap ve duyuru; sonra tur tamamlanır.
    await tester.tap(byLabel('Hazırım'));
    await tester.pump();
    await advance(tester, 1500);
    final q = state(tester).question!;
    await tapChoice(tester, correct: false);
    expect(
      announcements.last,
      'Yanlış. Doğru cevap: ${q.choices[q.answerIndex]}',
    );
    expect(kit.audio.events, contains(SoundEvent.wrong));
    await finishRound(tester, screenReader: true);
    expect(announcements, hasLength(state(tester).questionCount));
    expect(kit.fake.speakCalls, isEmpty, reason: 'otomatik okuma hiç olmadı');
    final history = (await tester.runAsync(
      () => environment.rounds.history(profile.id),
    ))!;
    expect(history.single.questionCount, state(tester).questionCount);
    expect(history.single.wrongCount, 1);
    handle.dispose();
  });

  for (final (label, fromProfile) in [
    ('uygulama anahtarı (profil)', true),
    ('platform ayarı (MediaQuery)', false),
  ]) {
    testWidgets('yüksek kontrast, $label: tur boyunca tema yüksek kontrast, '
        'tur tamamlanır', (tester) async {
      final handle = tester.ensureSemantics();
      final kit = FakeAudioKit();
      await start(
        tester,
        age: 19,
        kit: kit,
        phone: true,
        appearance: fromProfile
            ? const AppearancePrefs(highContrast: true)
            : null,
        platformHighContrast: !fromProfile,
      );
      bool highContrast() =>
          IyTheme.of(tester.element(find.byType(Navigator).first)).highContrast;

      expect(highContrast(), isTrue, reason: 'ana ekran');
      await tapStart(tester);
      expect(highContrast(), isTrue, reason: 'tur ekranı');
      await advance(tester, 4000);
      await tester.pump();
      await guidelines(tester);
      await advance(tester, 1000);
      await tapChoice(tester, correct: true);
      expect(highContrast(), isTrue);
      await guidelines(tester);
      await advance(tester, 1400);
      await finishRound(tester, wrong: {2});
      expect(state(tester).stage, RoundStage.finished);
      expect(highContrast(), isTrue, reason: 'tur sonu');
      await tester.tap(byLabel('Sonucu gör'));
      await frames(tester);
      expect(highContrast(), isTrue, reason: 'sonuç');
      await guidelines(tester);
      handle.dispose();
    });
  }

  for (final (age, hasReading) in [(8, true), (13, false)]) {
    testWidgets('$age yaş: otomatik okuma kapalı; elle okuma düğmesi '
        'çalışır, süre okumayla durmaz', (tester) async {
      final handle = tester.ensureSemantics();
      final kit = FakeAudioKit(
        readAloud: FakeQuestionReadAloud(holdSpeaking: true),
      );
      await start(tester, age: age, kit: kit, phone: true);
      await tapStart(tester);
      var guard = 0;
      while (state(tester).phase != RoundPhase.reading &&
          state(tester).phase != RoundPhase.asking &&
          guard++ < 100) {
        await advance(tester, 100);
      }

      // Otomatik okuma yok; düğme var (tercihten bağımsız).
      expect(state(tester).hasReadingPhase, hasReading);
      expect(state(tester).readAloudAvailable, isTrue);
      expect(kit.fake.speakCalls, isEmpty);
      expect(find.byKey(roundReadAloudKey), findsOneWidget);
      expect(find.bySemanticsLabel('Soruyu sesli oku'), findsOneWidget);
      await guidelines(tester);

      await tester.tap(find.byKey(roundReadAloudKey));
      await tester.pump();
      expect(kit.fake.speakCalls, hasLength(1));
      expect(state(tester).speaking, isTrue);
      expect(kit.audio.ducked, isTrue, reason: 'arka plan sesi kısılır');
      expect(find.bySemanticsLabel('Okumayı durdur'), findsOneWidget);
      await guidelines(tester);

      // Durdur: evre değişmez, okuma kesilir.
      final phase = state(tester).phase;
      await tester.tap(find.byKey(roundReadAloudKey));
      await tester.pump();
      expect(kit.fake.stopCalls, greaterThan(0));
      expect(state(tester).speaking, isFalse);
      expect(state(tester).phase, phase);
      expect(kit.audio.ducked, isFalse);

      if (hasReading) {
        // "Hazırım" cevap evresine geçirir.
        await tester.tap(byLabel('Hazırım'));
        await tester.pump();
      }
      expect(state(tester).phase, RoundPhase.asking);
      // Cevap evresinde tekrar dinlemek süreyi durdurmaz.
      final before = containerOf(tester)
          .read(roundControllerProvider.notifier)
          .timer
          .value
          .secondsLeft;
      await tester.tap(find.byKey(roundReadAloudKey));
      await tester.pump();
      expect(kit.fake.speakCalls, hasLength(2));
      await advance(tester, 3000);
      expect(state(tester).phase, RoundPhase.asking);
      expect(
        containerOf(tester)
            .read(roundControllerProvider.notifier)
            .timer
            .value
            .secondsLeft,
        lessThan(before),
      );
      handle.dispose();
    });
  }

  testWidgets('Türkçe ses yok: Ses ekranında yardım kartı, turda okuma '
      'düğmesi yok, tur çalışmaya devam eder', (tester) async {
    final handle = tester.ensureSemantics();
    final tts = FakeTtsPort()..languageInstalled = false;
    final kit = FakeAudioKit(
      readAloud: FlutterTtsQuestionReadAloud(
        tts: tts,
        session: FakeAudioSessionManager(),
      ),
    );
    final announcements = <String>[];
    final (:environment, :profile) = await start(
      tester,
      age: 5,
      kit: kit,
      announcements: announcements,
      phone: true,
    );
    unawaited(
      GoRouter.of(tester.element(find.byType(Navigator).first)).push(soundPath),
    );
    await frames(tester);
    expect(find.byKey(soundVoiceHelpKey), findsOneWidget);
    expect(find.text('Türkçe ses gerekli'), findsOneWidget);
    expect(
      find.textContaining('Metin okuma çıkışı bölümünde Türkçe ses'),
      findsOneWidget,
    );
    await guidelines(tester);
    expect(tts.installedChecks, contains(readAloudLocaleTr));
    await tester.tap(find.bySemanticsLabel('Geri'));
    await frames(tester);

    await tapStart(tester);
    await toReading(tester);
    // 5 yaşta okuma evresi yaş kuralıyla açılır; sesli okuma yoktur: süre ya
    // da "Hazırım" bitirir.
    final s = state(tester);
    expect(s.hasReadingPhase, isTrue);
    expect(s.readAloudAvailable, isFalse);
    expect(s.speaking, isFalse);
    expect(tts.spoken, isEmpty);
    expect(find.byKey(roundReadAloudKey), findsNothing);
    await guidelines(tester);

    await finishRound(tester, wrong: {1});
    expect(state(tester).stage, RoundStage.finished);
    expect(tts.spoken, isEmpty);
    final history = (await tester.runAsync(
      () => environment.rounds.history(profile.id),
    ))!;
    expect(history, hasLength(1));
    expect(history.single.wrongCount, 1);
    handle.dispose();
  });
}
