import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_offline_data/content_pack_writer.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/bootstrap.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Cihazsız tur akışı (A4 P6, G26): gerçek yönlendirici, gerçek drift
/// depoları (bellek içi kullanıcı veritabanı, diske yazılmış kukla paket),
/// elle ilerletilen monotonik saat. Ağ yok, `sleep` yok.
///
/// Profil → ana ekranda Başla (karışık konu, karışık zorluk) → 10 soru →
/// tur kaydı, giden kutusu ve günlük ilerleme. Aynı akışın cihazdaki eşi:
/// `integration_test/offline_smoke_test.dart`.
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
            levels: const [AgeLevel.genc, AgeLevel.yetiskin],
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
        minLevel: AgeLevel.genc,
      ),
      Topic(
        id: 'iman.melekler',
        groupId: 'iman',
        name: 'Melekler',
        order: 2,
        minLevel: AgeLevel.genc,
      ),
      Topic(
        id: 'siyer_ahlak.ornek',
        groupId: 'siyer_ahlak',
        name: 'Örnek konu',
        order: 3,
        minLevel: AgeLevel.genc,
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
  }) async {
    reduceMotion(tester);
    now = Duration.zero;
    final environment = memoryEnvironment(
      contentPackState: ContentPackState.ready(dummyManifest(dev: false)),
    );
    // Açılıştaki gibi: geri tarama tamamlanmadan rozet verilmez.
    await environment.runDataBackfill();
    final profile = await environment.profiles.create(
      name: 'Kukla',
      age: age,
      avatarId: 'dede',
    );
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

  Future<void> answer(WidgetTester tester, {required bool correct}) async {
    final question = state(tester).question!;
    final index = correct
        ? question.answerIndex
        : (question.answerIndex + 1) % question.choices.length;
    await advance(tester, 2000);
    // Küçük test penceresinde (800×600) alttaki şıklar kaydırılarak açılır.
    await tester.ensureVisible(find.byType(IyAnswerTile).at(index));
    await tester.pump();
    await tester.tap(find.byType(IyAnswerTile).at(index));
    await tester.pump();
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
}
