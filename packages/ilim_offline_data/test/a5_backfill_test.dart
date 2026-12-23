import 'dart:io';

import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'stats_support.dart';
import 'support.dart';
import 'user_support.dart';

/// Yalnız bildiği soruları veren kukla banka.
final class _Questions implements QuestionRepository {
  _Questions(this.known);

  final Set<String> known;

  @override
  Future<List<Question>> byIds(List<String> ids) async => [
    for (final id in ids)
      if (known.contains(id))
        Question(
          id: id,
          topicId: 'kukla.ilk',
          levels: const [AgeLevel.yetiskin],
          difficulty: Difficulty.medium,
          text: 'Kukla soru',
          choices: const ['A', 'B'],
          answerIndex: 0,
          explanation: 'Kukla.',
          sources: const [SourceRef(title: 'Kukla Eser')],
          status: QuestionStatus.approved,
          version: 1,
        ),
  ];

  @override
  Future<int> count(QuestionCriteria criteria) => throw UnimplementedError();

  @override
  Future<List<Question>> pick(QuestionCriteria criteria) =>
      throw UnimplementedError();

  @override
  Future<List<Question>> search(String query, {int limit = 20}) =>
      throw UnimplementedError();
}

final class _Content implements ContentRepository {
  @override
  Future<TopicCatalog> topicCatalog() async => dummyCatalog();
}

DateTime _istanbul(DateTime instant) => instant.add(const Duration(hours: 3));

void main() {
  late UserDatabase database;
  late int profileId;
  final questions = _Questions({for (var i = 0; i < 60; i++) 'soru-$i'});

  A5Backfill backfill(UserDatabase db, {ToLocalTime toLocal = _istanbul}) =>
      A5Backfill(
        db,
        questions: questions,
        content: _Content(),
        toLocal: toLocal,
      );

  Future<int> createProfile(UserDatabase db) async {
    final profile = await DriftProfileRepository(db)
        .create(name: 'Kukla', age: 30, avatarId: 'a');
    return profile.id;
  }

  /// Turu göçten yeni çıkmış gibi yazar: konu, zorluk ve yerel gün boş.
  Future<void> saveLegacy(UserDatabase db, FinishedRound round) async {
    await DriftRoundRepository(db).saveFinished(round);
    await db.customStatement(
      "UPDATE rounds SET local_day = NULL WHERE run_id = '${round.runId}'",
    );
    await db.customStatement(
      'UPDATE round_answers SET topic_id = NULL, difficulty = NULL '
      "WHERE run_id = '${round.runId}'",
    );
  }

  /// Yedi ardışık gün; 60 farklı bilinen soru; ikinci turda 15 art arda
  /// doğru.
  Future<void> seed(UserDatabase db, int profile) async {
    for (var day = 1; day <= 7; day++) {
      await saveLegacy(
        db,
        tur(
          'tur-$day',
          profileId: profile,
          // 21.30 UTC: İstanbul'da ertesi gün.
          finishedAt: DateTime.utc(2026, 11, day, 21, 30),
          bestStreak: day == 2 ? 15 : 3,
          answers: [
            for (var i = 0; i < 10; i++)
              cevap(i, day == 7 ? 'yok-$i' : 'soru-${(day - 1) * 10 + i}'),
          ],
        ),
      );
    }
  }

  Future<List<Map<String, Object?>>> dump(UserDatabase db, String sql) async =>
      [for (final row in await db.customSelect(sql).get()) row.data];

  Future<Object> snapshot(UserDatabase db) async => [
    await dump(db, 'SELECT run_id, local_day FROM rounds ORDER BY run_id'),
    await dump(
      db,
      'SELECT run_id, idx, topic_id, difficulty FROM round_answers '
      'ORDER BY run_id, idx',
    ),
    await dump(db, 'SELECT * FROM badges ORDER BY badge_id, detail'),
  ];

  setUp(() async {
    database = memoryUserDatabase();
    profileId = await createProfile(database);
    await seed(database, profileId);
  });

  test('konu, zorluk ve yerel gün doldurulur; pakette olmayan NULL', () async {
    await backfill(database).run(contentAvailable: true);

    final answers = await dump(
      database,
      'SELECT question_id, topic_id, difficulty FROM round_answers',
    );
    for (final answer in answers) {
      final known = (answer['question_id']! as String).startsWith('soru-');
      expect(answer['topic_id'], known ? 'kukla.ilk' : isNull);
      expect(answer['difficulty'], known ? 'medium' : isNull);
    }
    expect(
      await dump(
        database,
        "SELECT local_day FROM rounds WHERE run_id = 'tur-1'",
      ),
      [
        {'local_day': '2026-11-02'},
      ],
    );
  });

  test('geri tarama: rozet kazandıran turun anı ve kimliğiyle', () async {
    await backfill(database).run(contentAvailable: true);

    final badges = DriftBadgeRepository(database);
    final byId = {
      for (final badge in await badges.earned(profileId)) badge.id: badge,
    };
    expect(byId.keys.toSet(), {
      BadgeId.firstStep,
      BadgeId.streakMaster,
      BadgeId.streakChampion,
      BadgeId.sevenDays,
      BadgeId.topicMaster,
    });
    // 15 art arda doğrulu tur: Seri Şampiyonu.
    final champion = byId[BadgeId.streakChampion]!;
    expect(champion.runId, 'tur-2');
    expect(champion.earnedAt, DateTime.utc(2026, 11, 2, 21, 30));
    expect(byId[BadgeId.sevenDays]!.runId, 'tur-7');
    expect(byId[BadgeId.topicMaster]!.detail, 'kukla');
    expect(byId[BadgeId.topicMaster]!.runId, 'tur-5');
    // Eski turlara bağlıdır: yeni bir sonucun rozeti olarak görünmez.
    expect(await badges.byRunId('yeni-tur'), isEmpty);
  });

  test(
    'ikinci çalışma ve bayraksız yeniden çalışma bir şey değiştirmez',
    () async {
      await backfill(database).run(contentAvailable: true);
      final once = await snapshot(database);

      await backfill(database).run(contentAvailable: true);
      expect(await snapshot(database), once);

      await database.customStatement('DELETE FROM app_meta');
      await backfill(database).run(contentAvailable: true);
      expect(await snapshot(database), once);
    },
  );

  test(
    'yarıda kesilirse hiçbir şey kalmaz; yeniden çalışınca tamamlanır',
    () async {
      final before = await snapshot(database);
      // Bayrak yazımı (son adım) patlar.
      await database.customStatement(
        'CREATE TRIGGER kukla_patlat BEFORE INSERT ON app_meta '
        "BEGIN SELECT RAISE(ABORT, 'kukla hata'); END",
      );

      await expectLater(
        backfill(database).run(contentAvailable: true),
        throwsA(anything),
      );
      expect(await snapshot(database), before);

      await database.customStatement('DROP TRIGGER kukla_patlat');
      await backfill(database).run(contentAvailable: true);

      final clean = memoryUserDatabase();
      final other = await createProfile(clean);
      await seed(clean, other);
      await backfill(clean).run(contentAvailable: true);
      expect(await snapshot(database), await snapshot(clean));
    },
  );

  test('paket yoksa yalnız yerel gün yazılır; sonra tamamlanır', () async {
    await backfill(database).run(contentAvailable: false);

    expect(await rowCount(database, 'badges'), 0);
    expect(await rowCount(database, 'app_meta'), 0);
    expect(
      await dump(database, 'SELECT * FROM rounds WHERE local_day IS NULL'),
      isEmpty,
    );

    await backfill(database).run(contentAvailable: true);
    expect(await rowCount(database, 'app_meta'), 1);
    expect(await rowCount(database, 'badges'), 5);
  });

  test('DailyProgress öncekiyle aynı; saat dilimi değişince sabit', () async {
    final today = DateTime.utc(2026, 11, 8);
    DailyProgress progress(Iterable<LocalDay> days) => DailyProgress.compute([
      for (final day in days) RoundActivity(localDay: day),
    ], today: today);
    final rounds = DriftRoundRepository(database, toLocal: _istanbul);
    // Göç öncesi hesap: bitiş anlarının yerel günü.
    final before = progress([
      for (final time in await rounds.finishedTimes(profileId))
        LocalDay.of(_istanbul(time)),
    ]);

    await backfill(database).run(contentAvailable: true);

    expect(before, const DailyProgress(roundsToday: 1, streakDays: 7));
    expect(progress(await rounds.localDays(profileId)), before);

    DateTime elsewhere(DateTime t) => t.subtract(const Duration(hours: 8));
    await database.customStatement('DELETE FROM app_meta');
    await backfill(database, toLocal: elsewhere).run(contentAvailable: true);
    final moved = DriftRoundRepository(database, toLocal: elsewhere);
    expect(progress(await moved.localDays(profileId)), before);
  });

  test('iki ayrı açılışta rozet tek ve run_id sabit', () async {
    final file = fileIn(tempDirectory(), userDbFileName);
    UserDatabase open() => UserDatabase(NativeDatabase(file));

    var db = open();
    final profile = await createProfile(db);
    await seed(db, profile);
    await backfill(db).run(contentAvailable: true);
    final earned = await DriftBadgeRepository(db).earned(profile);
    await db.close();

    db = open();
    addTearDown(db.close);
    await backfill(db).run(contentAvailable: true);
    final badges = DriftBadgeRepository(db);
    await badges.award([
      for (final badge in earned)
        (
          profileId: badge.profileId,
          id: badge.id,
          detail: badge.detail,
          runId: 'baska-tur',
          earnedAt: DateTime.utc(2027),
        ),
    ]);

    expect(await badges.earned(profile), earned);
  });

  test(
    'eksik kalan rozet sonraki taramada kazandıran turun tarihiyle',
    () async {
      final db = UserDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final profile = await createProfile(db);
      final badges = DriftBadgeRepository(db);
      await backfill(db).run(contentAvailable: true);
      expect(await badges.historyComplete(), isTrue);

      final first = DateTime.utc(2026, 11);
      await DriftRoundRepository(db)
          .saveFinished(tur('kacan', profileId: profile, finishedAt: first));
      await badges.markHistoryIncomplete();
      // Paket yokken bayrak konmaz; rozet kaybolmaz, gecikir.
      await backfill(db).run(contentAvailable: false);
      expect(await badges.historyComplete(), isFalse);
      expect(await badges.earned(profile), isEmpty);

      await backfill(db).run(contentAvailable: true);

      expect(await badges.historyComplete(), isTrue);
      final step = (await badges.earned(profile))
          .singleWhere((b) => b.id == BadgeId.firstStep);
      expect((step.runId, step.earnedAt), ('kacan', first));
    },
  );

  group('rozetleri verilmeden kapanan uygulama', () {
    /// Yedi günlük geçmiş; son turun rozetleri verilmemiş.
    Future<(UserDatabase, int)> interrupted({bool knownTopics = true}) async {
      final db = memoryUserDatabase();
      final profile = await createProfile(db);
      await backfill(db).run(contentAvailable: true);
      final rounds = DriftRoundRepository(db, toLocal: _istanbul);
      final awarder = BadgeAwarder(
        stats: rounds,
        badges: DriftBadgeRepository(db),
      );
      for (var day = 1; day <= 7; day++) {
        final round = tur(
          'tur-$day',
          profileId: profile,
          finishedAt: DateTime.utc(2026, 11, day, 21, 30),
          bestStreak: day == 7 ? 15 : 3,
          answers: [
            for (var i = 0; i < 10; i++)
              cevap(
                i,
                'soru-${(day - 1) * 10 + i}',
                topicId: knownTopics ? 'kukla.ilk' : null,
              ),
          ],
        );
        await rounds.saveFinished(round);
        if (day < 7) {
          await awarder.awardAfter(
            round,
            groupOf: (topic) => dummyCatalog().topicById(topic)?.groupId,
          );
        }
      }
      return (db, profile);
    }

    Future<Object> badgeRows(UserDatabase db) =>
        dump(db, 'SELECT * FROM badges ORDER BY badge_id, detail');

    test('yalnız o tur değerlendirilir; geçmiş baştan taranmaz, sonuç geri '
        'taramayla aynı', () async {
      final (db, profile) = await interrupted();
      // Geçmiş taransaydı İlk Adım yeniden ilk tura (tur-1) yazılırdı.
      await db.customStatement(
        "DELETE FROM badges WHERE badge_id = 'first_step'",
      );

      await backfill(db).run(contentAvailable: true);

      final badges = DriftBadgeRepository(db);
      expect(await badges.historyComplete(), isTrue);
      expect(await rowCount(db, 'app_meta'), 1, reason: 'işaret silindi');
      final earned = {
        for (final b in await badges.earned(profile)) b.id: b.runId,
      };
      expect(earned[BadgeId.sevenDays], 'tur-7');
      expect(earned[BadgeId.streakChampion], 'tur-7');
      expect(earned[BadgeId.firstStep], 'tur-7', reason: 'taranmadı');

      // Aynı durum tam taramayla da aynı rozetleri verir.
      final (full, _) = await interrupted();
      await DriftBadgeRepository(full).markHistoryIncomplete();
      await backfill(full).run(contentAvailable: true);
      final (one, _) = await interrupted();
      await backfill(one).run(contentAvailable: true);
      expect(await badgeRows(one), await badgeRows(full));
    });

    test('iki tur beklerken ilkinin rozetleri kaybolmaz', () async {
      // tur-7 (15'lik seri) bekliyor; ardından serisiz bir tur kaydedilir ve
      // yalnız onun rozetleri değerlendirilir.
      final (db, profile) = await interrupted();
      final rounds = DriftRoundRepository(db, toLocal: _istanbul);
      final badges = DriftBadgeRepository(db);
      final next = tur(
        'tur-8',
        profileId: profile,
        finishedAt: DateTime.utc(2026, 11, 8, 21, 30),
        answers: [cevap(0, 'soru-80', topicId: 'kukla.ilk')],
      );
      await rounds.saveFinished(next);
      expect(await badges.historyComplete(), isFalse);
      await BadgeAwarder(stats: rounds, badges: badges).awardAfter(
        next,
        groupOf: (topic) => dummyCatalog().topicById(topic)?.groupId,
      );

      await backfill(db).run(contentAvailable: true);

      final earned = {
        for (final b in await badges.earned(profile)) b.id: b.runId,
      };
      expect(earned[BadgeId.streakChampion], 'tur-7');
      expect(earned[BadgeId.sevenDays], 'tur-7');
      expect(await badges.historyComplete(), isTrue);
      expect(await rowCount(db, 'app_meta'), 1, reason: 'işaret silindi');
    });

    test('değerlendirme yalnız kendi turunun işaretini kaldırır', () async {
      final (db, _) = await interrupted();
      final badges = DriftBadgeRepository(db);
      Future<Object> marker() =>
          dump(db, "SELECT value FROM app_meta WHERE key = 'badges_pending'");
      final waiting = await marker();

      await badges.award(const [], evaluatedRunId: 'tur-6');
      await badges.award(const []);
      expect(await marker(), waiting);

      await badges.award(const [], evaluatedRunId: 'tur-7');
      expect(await marker(), isNot(waiting));
    });

    test('aynı tur yeniden kaydedilince geçmiş taraması istenmez', () async {
      final (db, _) = await interrupted();
      final rounds = DriftRoundRepository(db, toLocal: _istanbul);
      await rounds.saveFinished((await rounds.byRunId('tur-7'))!);
      expect(await DriftBadgeRepository(db).historyComplete(), isTrue);
    });

    test('paket yoksa ya da konu bilinmiyorsa geri taramaya kalır', () async {
      final (db, profile) = await interrupted();
      await backfill(db).run(contentAvailable: false);
      final badges = DriftBadgeRepository(db);
      expect(await badges.historyComplete(), isFalse);
      await backfill(db).run(contentAvailable: true);
      expect(
        (await badges.earned(profile)).map((b) => b.id),
        contains(BadgeId.sevenDays),
      );

      final (unknown, other) = await interrupted(knownTopics: false);
      await backfill(unknown).run(contentAvailable: true);
      expect(
        (await DriftBadgeRepository(unknown).earned(other)).map((b) => b.id),
        contains(BadgeId.topicMaster),
        reason: 'geri tarama konuları doldurdu',
      );
    });
  });

  test('ortam: paket yoksa hata yok; kurulu paketle doldurur', () async {
    final empty = OfflineDataEnvironment.inMemory();
    addTearDown(empty.close);
    await empty.runDataBackfill();

    final device = tempDirectory();
    final assets = await FakeAssets.pack();
    final ready = await OfflineDataEnvironment.open(
      contentDirectory: Directory.fromUri(device.uri.resolve('content/')),
      userDirectory: Directory.fromUri(device.uri.resolve('user/')),
      readAsset: assets.read,
      allowDev: false,
    );
    addTearDown(ready.close);
    final profile = await ready.profiles.create(
      name: 'Kukla',
      age: 30,
      avatarId: 'a',
    );
    await ready.rounds.saveFinished(
      tur(
        'eski',
        profileId: profile.id,
        finishedAt: DateTime.utc(2026, 11),
        answers: [cevap(0, 'kukla-0001', topicId: null, difficulty: null)],
      ),
    );

    await ready.runDataBackfill();

    final answer = (await ready.rounds.byRunId('eski'))!.answers.single;
    expect(answer.topicId, 'kukla.ilk');
    expect(answer.difficulty, Difficulty.medium);
    expect(
      (await ready.badges.earned(profile.id)).map((b) => b.id),
      contains(BadgeId.firstStep),
    );
    expect(await ready.mistakes.unresolvedQuestionIds(profile.id), isEmpty);
    expect(await ready.roundStats.localDays(profile.id), hasLength(1));
  });
}
