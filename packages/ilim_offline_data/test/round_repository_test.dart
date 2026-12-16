import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'user_support.dart';

void main() {
  late UserDatabase database;
  late FakeClock clock;
  late DriftRoundRepository rounds;
  late int profileId;

  setUp(() async {
    database = memoryUserDatabase();
    clock = FakeClock();
    rounds = DriftRoundRepository(database, clock: clock);
    final profile = await DriftProfileRepository(
      database,
      clock: clock,
    ).create(name: 'Kukla', age: 30, avatarId: 'kukla-avatar');
    profileId = profile.id;
  });

  Future<void> expectCounts({
    required int roundRows,
    required int answerRows,
    required int outboxRows,
  }) async {
    expect(await rowCount(database, 'rounds'), roundRows);
    expect(await rowCount(database, 'round_answers'), answerRows);
    expect(await rowCount(database, 'outbox'), outboxRows);
  }

  test('tur, cevaplar ve giden kutusu yazılır ve geri okunur', () async {
    final round = sampleRound(profileId: profileId);

    await rounds.saveFinished(round);

    expect(await rounds.byRunId(round.runId), round);
    expect(await rounds.byRunId('yok'), isNull);
    await expectCounts(roundRows: 1, answerRows: 3, outboxRows: 1);
    final entry = (await DriftOutboxReader(database).pending()).single;
    expect(entry.kind, roundFinishedOutboxKind);
    expect(entry.payloadJson, encodeRoundPayload(round));
    expect(entry.createdAt, clock.time);
    final config = await database.select(database.rounds).getSingle();
    expect(jsonDecode(config.configJson), {
      'topics': ['kukla.ilk', 'ornek.iki'],
      'difficulty': 'mixed',
      'question_count': 10,
      'penalty': true,
    });
    expect(config.score, 192);
  });

  test('cevapsız ve doğrusu olmayan tur da geri okunur', () async {
    final round = sampleRound(
      profileId: profileId,
      topicIds: const {},
      medianCorrectMs: null,
      answers: const [],
    );

    await rounds.saveFinished(round);

    expect(await rounds.byRunId(round.runId), round);
  });

  group('atomiklik', () {
    test('yinelenen cevap sırası: hiçbir şey yazılmaz', () async {
      final round = sampleRound(
        profileId: profileId,
        answers: [answer(0, 'kukla-0001'), answer(0, 'ornek-0001')],
      );

      await expectLater(rounds.saveFinished(round), throwsA(anything));

      await expectCounts(roundRows: 0, answerRows: 0, outboxRows: 0);
    });

    test('yük üretimi hata atarsa hiçbir şey yazılmaz', () async {
      final failing = DriftRoundRepository(
        database,
        encodePayload: (_) => throw StateError('kukla hata'),
      );

      await expectLater(
        failing.saveFinished(sampleRound(profileId: profileId)),
        throwsStateError,
      );

      await expectCounts(roundRows: 0, answerRows: 0, outboxRows: 0);
    });

    test('olmayan profilin turu yazılmaz', () async {
      await expectLater(
        rounds.saveFinished(sampleRound(profileId: profileId + 1)),
        throwsA(anything),
      );

      await expectCounts(roundRows: 0, answerRows: 0, outboxRows: 0);
    });

    // Tuzaklar: işlem ortasında gerçek bir veritabanı hatası üretmek için
    // SQLite tetikleyicisi kullanılır (üretim koduna kanca gerekmez).
    for (final table in ['round_answers', 'outbox']) {
      test(
        '$table yazımı işlem ortasında patlarsa hiçbir satır kalmaz; aynı '
        'run_id ile yeniden kayıt başarılı (kayıpsız yeniden deneme)',
        () async {
          // round_answers: ilk cevap yazılır, ikincisi patlar (önceki
          // yazımlar geri alınmalı). outbox: tur ve bütün cevaplar yazılır,
          // son adım patlar.
          final when = table == 'round_answers'
              ? "WHEN NEW.question_id = 'patlat' "
              : '';
          await database.customStatement(
            'CREATE TRIGGER kukla_patlat BEFORE INSERT ON $table '
            "${when}BEGIN SELECT RAISE(ABORT, 'kukla hata'); END",
          );
          final failing = sampleRound(
            profileId: profileId,
            answers: [
              answer(0, 'kukla-0001'),
              answer(1, 'patlat'),
              answer(2, 'kukla-0003'),
            ],
          );

          await expectLater(rounds.saveFinished(failing), throwsA(anything));
          await expectCounts(roundRows: 0, answerRows: 0, outboxRows: 0);
          expect(await rounds.byRunId(failing.runId), isNull);
          expect(await rounds.recentRoundQuestionIds(profileId), isEmpty);

          // Hata giderilir; "Tekrar dene" aynı run_id ile aynı turu yazar.
          await database.customStatement('DROP TRIGGER kukla_patlat');
          await rounds.saveFinished(failing);

          expect(await rounds.byRunId(failing.runId), failing);
          await expectCounts(
            roundRows: 1,
            answerRows: failing.answers.length,
            outboxRows: 1,
          );
        },
      );
    }
  });

  group('idempotent kayıt (K5)', () {
    // Bu grup, eski "aynı run_id ikinci kez yazılamaz" (throwsA) testinin
    // yerine geçer. Eski beklenti gerçekten yanlış hale geldi: A4 K5, "Tekrar
    // dene" düğmesi aynı run_id ile yeniden kayıt ister; ilk yazım cevap
    // vermeden kopmuş olabilir, ikinci çağrı hata atarsa kullanıcı turunu
    // kaybeder. Korunan asıl güvence (ikinci çağrı ikinci satır YAZMAZ, ilk
    // kayıt bozulmaz) aşağıda sıkı biçimde sınanır.
    test('aynı run_id iki kez: hata yok, tek tur, N cevap, tek giden kutusu '
        'kaydı', () async {
      final round = sampleRound(profileId: profileId);
      await rounds.saveFinished(round);

      await rounds.saveFinished(round);

      expect(await rounds.byRunId(round.runId), round);
      await expectCounts(roundRows: 1, answerRows: 3, outboxRows: 1);
    });

    test(
      'ikinci çağrı ilk kaydı ve giden kutusu satırını değiştirmez',
      () async {
        final round = sampleRound(profileId: profileId);
        await rounds.saveFinished(round);
        final before = await DriftOutboxReader(database).pending();
        clock.advance(const Duration(hours: 1));

        await rounds.saveFinished(round);

        final after = await DriftOutboxReader(database).pending();
        expect(after, hasLength(1));
        expect(after.single.id, before.single.id);
        expect(after.single.createdAt, before.single.createdAt);
        expect(after.single.payloadJson, before.single.payloadJson);
      },
    );

    test('birçok kez ve eşzamanlı çağrı yine tek kayıt bırakır', () async {
      final round = sampleRound(profileId: profileId);

      await Future.wait([
        for (var i = 0; i < 5; i++) rounds.saveFinished(round),
      ]);
      await rounds.saveFinished(round);

      await expectCounts(roundRows: 1, answerRows: 3, outboxRows: 1);
      expect(await rounds.byRunId(round.runId), round);
    });

    test('gönderilmiş giden kutusu kaydı varken yeniden kayıt tekrar '
        'göndermez', () async {
      final round = sampleRound(profileId: profileId);
      await rounds.saveFinished(round);
      await DriftOutboxReader(database).markSent([1]);

      await rounds.saveFinished(round);

      await expectCounts(roundRows: 1, answerRows: 3, outboxRows: 1);
      expect(await DriftOutboxReader(database).pending(), isEmpty);
    });

    test('farklı run_id\'li turlar bağımsız yazılır', () async {
      await rounds.saveFinished(sampleRound(profileId: profileId, runId: 'a'));
      await rounds.saveFinished(sampleRound(profileId: profileId, runId: 'b'));
      await rounds.saveFinished(sampleRound(profileId: profileId, runId: 'a'));

      await expectCounts(roundRows: 2, answerRows: 6, outboxRows: 2);
    });

    test('yük üretimi ilk denemede patlar, ikinci denemede aynı run_id ile '
        'yazılır', () async {
      var calls = 0;
      final flaky = DriftRoundRepository(
        database,
        clock: clock,
        encodePayload: (round) {
          if (calls++ == 0) throw StateError('kukla hata');
          return encodeRoundPayload(round);
        },
      );
      final round = sampleRound(profileId: profileId);

      await expectLater(flaky.saveFinished(round), throwsStateError);
      await expectCounts(roundRows: 0, answerRows: 0, outboxRows: 0);
      await flaky.saveFinished(round);

      expect(await flaky.byRunId(round.runId), round);
      await expectCounts(roundRows: 1, answerRows: 3, outboxRows: 1);
    });

    test('olmayan profil: idempotent değil, hâlâ hata verir', () async {
      // İdempotentlik "var olan tur" içindir; bozuk girdiyi yutmaz.
      final orphan = sampleRound(profileId: profileId + 99);

      await expectLater(rounds.saveFinished(orphan), throwsA(anything));
      await expectLater(rounds.saveFinished(orphan), throwsA(anything));

      await expectCounts(roundRows: 0, answerRows: 0, outboxRows: 0);
    });
  });

  group('puanlama ayarı ve yeni alanlar (şema v4)', () {
    Future<Map<String, Object?>> rawRow(String runId) async {
      // Test verisi: run_id'ler sabit, kesme işareti yok.
      final row = await database
          .customSelect("SELECT * FROM rounds WHERE run_id = '$runId'")
          .getSingle();
      return row.data;
    }

    test('her alan kendi sütununa yazılır ve geri okunur', () async {
      final round = sampleRound(profileId: profileId);

      await rounds.saveFinished(round);

      final row = await rawRow(round.runId);
      expect(row['scoring_version'], 2);
      expect(row['penalty_points'], 66);
      expect(row['average_response_ms'], 2345);
      expect(row['guarantee_percent'], 80);
      expect(row['penalty_enabled'], 1);
      expect(row['streak_step'], 3);
      expect(row['streak_cap'], 5);
      // Eski sütunlar da kendi yerinde (yer değiştirme yok).
      expect(row['raw_score'], 180);
      expect(row['streak_bonus'], 12);
      expect(row['score'], 192);
      expect(row['late_count'], 1);
      expect(row['best_streak'], 2);
      expect(row['mode'], 'relaxed');

      final loaded = (await rounds.byRunId(round.runId))!;
      expect(loaded.scoringVersion, 2);
      expect(loaded.penaltyPoints, 66);
      expect(loaded.averageResponseMs, 2345);
      expect(loaded.guaranteePercent, 80);
      expect(loaded.penaltyEnabled, isTrue);
      expect(loaded.streakStep, 3);
      expect(loaded.streakCap, 5);
      expect(loaded, round);
    });

    test('sabit değil: farklı değerler gidiş-dönüşte korunur', () async {
      // v3 sürümü, c=60, adım 4, tavan 7, eksi puan kapalı, ceza yok: hiçbiri
      // varsayılan v2 değeri değil. Depo sabit yazıyorsa burada düşer.
      final round = sampleRound(
        profileId: profileId,
        runId: 'ayri',
        penaltyEnabled: false,
        scoringVersion: 3,
        penaltyPoints: 0,
        averageResponseMs: 777,
        guaranteePercent: 60,
        streakStep: 4,
        streakCap: 7,
      );

      await rounds.saveFinished(round);

      final row = await rawRow('ayri');
      expect(row['scoring_version'], 3);
      expect(row['penalty_points'], 0);
      expect(row['average_response_ms'], 777);
      expect(row['guarantee_percent'], 60);
      expect(row['penalty_enabled'], 0);
      expect(row['streak_step'], 4);
      expect(row['streak_cap'], 7);
      final loaded = (await rounds.byRunId('ayri'))!;
      expect(loaded.scoringVersion, 3);
      expect(loaded.guaranteePercent, 60);
      expect(loaded.penaltyEnabled, isFalse);
      expect(loaded.streakStep, 4);
      expect(loaded.streakCap, 7);
      expect(loaded, round);
    });

    test('boş değerler NULL yazılır ve null okunur', () async {
      final round = sampleRound(
        profileId: profileId,
        runId: 'bos',
        averageResponseMs: null,
        guaranteePercent: null,
        medianCorrectMs: null,
        answers: const [],
      );

      await rounds.saveFinished(round);

      final row = await rawRow('bos');
      expect(row['average_response_ms'], isNull);
      expect(row['guarantee_percent'], isNull);
      expect(row['median_correct_ms'], isNull);
      final loaded = (await rounds.byRunId('bos'))!;
      expect(loaded.averageResponseMs, isNull);
      expect(loaded.guaranteePercent, isNull);
      expect(loaded, round);
    });

    test(
      'negatif ham puan olduğu gibi saklanır; toplam 0, ceza pozitif',
      () async {
        final round = sampleRound(
          profileId: profileId,
          runId: 'eksi',
          rawScore: -132,
          streakBonus: 9,
          totalScore: 0,
          penaltyPoints: 132,
        );

        await rounds.saveFinished(round);

        final row = await rawRow('eksi');
        expect(row['raw_score'], -132);
        expect(row['streak_bonus'], 9);
        expect(row['score'], 0);
        expect(row['penalty_points'], 132);
        final loaded = (await rounds.byRunId('eksi'))!;
        expect(loaded.rawScore, -132);
        expect(loaded.totalScore, 0);
        expect(loaded.penaltyPoints, 132);
        expect((await rounds.history(profileId)).single.rawScore, -132);
      },
    );

    test('giden kutusu yükü sürüm 2 ve turun ayarını taşır', () async {
      final round = sampleRound(profileId: profileId);

      await rounds.saveFinished(round);

      final entry = (await DriftOutboxReader(database).pending()).single;
      final payload = jsonDecode(entry.payloadJson) as Map<String, Object?>;
      expect(payload['v'], 2);
      expect(payload['scoring_version'], 2);
      expect(payload['guarantee_percent'], 80);
      expect(payload['penalty_enabled'], true);
      expect(payload['streak_step'], 3);
      expect(payload['streak_cap'], 5);
      expect(payload['penalty_points'], 66);
      expect(payload['average_response_ms'], 2345);
      expect(entry.payloadJson, encodeRoundPayload(round));
      // Kişisel veri ve puan yok.
      final text = entry.payloadJson;
      for (final key in ['"name"', '"age"', '"level"', '"score"', '"points"']) {
        expect(text, isNot(contains(key)), reason: key);
      }
    });

    test('config_json eski biçimini korur (geri uyum)', () async {
      await rounds.saveFinished(sampleRound(profileId: profileId));

      final config = await database.select(database.rounds).getSingle();
      expect(jsonDecode(config.configJson), {
        'topics': ['kukla.ilk', 'ornek.iki'],
        'difficulty': 'mixed',
        'question_count': 10,
        'penalty': true,
      });
    });
  });

  group('geçmiş', () {
    FinishedRound numbered(int n) => sampleRound(
      profileId: profileId,
      runId: 'tur-$n',
      finishedAt: DateTime.utc(2026, 1, n),
      answers: [answer(0, 'soru-$n'), answer(1, 'ortak')],
    );

    setUp(() async {
      // Yazım sırası tarih sırasından farklı.
      for (final n in [2, 4, 1, 3]) {
        await rounds.saveFinished(numbered(n));
      }
    });

    test('history yeniden eskiye ve sınırlı döner', () async {
      expect(await rounds.history(profileId), [
        for (final n in [4, 3, 2, 1]) numbered(n),
      ]);
      expect(await rounds.history(profileId, limit: 2), [
        numbered(4),
        numbered(3),
      ]);
      expect(await rounds.history(profileId + 1), isEmpty);
    });

    // Eski `recentQuestionIds` (son 3 turun düz kümesi) kaldırıldı; yerine tur
    // başına küme veren `recentRoundQuestionIds` geldi (A4 P3, karar S3).
    test(
      'recentRoundQuestionIds her tur için bir küme, yeniden eskiye',
      () async {
        expect(await rounds.recentRoundQuestionIds(profileId), [
          {'soru-4', 'ortak'},
          {'soru-3', 'ortak'},
          {'soru-2', 'ortak'},
          {'soru-1', 'ortak'},
        ]);
        expect(await rounds.recentRoundQuestionIds(profileId, rounds: 1), [
          {'soru-4', 'ortak'},
        ]);
        expect(await rounds.recentRoundQuestionIds(profileId, rounds: 2), [
          {'soru-4', 'ortak'},
          {'soru-3', 'ortak'},
        ]);
        expect(
          await rounds.recentRoundQuestionIds(profileId, rounds: 0),
          isEmpty,
        );
        expect(await rounds.recentRoundQuestionIds(profileId + 1), isEmpty);
      },
    );

    test('finishedTimes yeniden eskiye; since sonrası', () async {
      expect(await rounds.finishedTimes(profileId), [
        for (final n in [4, 3, 2, 1]) DateTime.utc(2026, 1, n),
      ]);
      expect(
        await rounds.finishedTimes(profileId, since: DateTime.utc(2026, 1, 2)),
        [DateTime.utc(2026, 1, 4), DateTime.utc(2026, 1, 3)],
      );
      expect(await rounds.finishedTimes(profileId + 1), isEmpty);
    });
  });

  group('recentRoundQuestionIds', () {
    FinishedRound round(
      String runId,
      int day, {
      int? profile,
      List<String> questions = const [],
    }) => sampleRound(
      profileId: profile ?? profileId,
      runId: runId,
      finishedAt: DateTime.utc(2026, 2, day),
      answers: [for (final (index, id) in questions.indexed) answer(index, id)],
    );

    test('varsayılan 5 tur: 7 turdan en yeni 5\'i, yeniden eskiye', () async {
      for (var day = 1; day <= 7; day++) {
        await rounds.saveFinished(
          round('t$day', day, questions: ['a$day', 'ortak']),
        );
      }

      final recent = await rounds.recentRoundQuestionIds(profileId);

      expect(recent, [
        for (final day in [7, 6, 5, 4, 3]) {'a$day', 'ortak'},
      ]);
      expect(
        await rounds.recentRoundQuestionIds(profileId, rounds: 7),
        hasLength(7),
      );
      expect(
        await rounds.recentRoundQuestionIds(profileId, rounds: 50),
        hasLength(7),
      );
    });

    test(
      'sıra history ile aynı; bitiş anı eşitse run_id büyük olan yeni',
      () async {
        await rounds.saveFinished(round('tur-a', 1, questions: ['qa']));
        await rounds.saveFinished(round('tur-b', 1, questions: ['qb']));
        await rounds.saveFinished(round('tur-c', 2, questions: ['qc']));

        final recent = await rounds.recentRoundQuestionIds(profileId);

        expect(recent, [
          {'qc'},
          {'qb'},
          {'qa'},
        ]);
        expect(
          [for (final r in await rounds.history(profileId)) r.runId],
          ['tur-c', 'tur-b', 'tur-a'],
        );
      },
    );

    test(
      'süresi dolan ve yanlış cevaplanan sorular da sorulmuş sayılır',
      () async {
        await rounds.saveFinished(
          sampleRound(
            profileId: profileId,
            runId: 'karisik',
            answers: [
              answer(0, 'dogru'),
              answer(1, 'yanlis', choice: 0),
              answer(2, 'bos', choice: null),
            ],
          ),
        );

        expect(await rounds.recentRoundQuestionIds(profileId), [
          {'dogru', 'yanlis', 'bos'},
        ]);
      },
    );

    test('profil ayrımı: her profil yalnız kendi turlarını görür', () async {
      final other = await DriftProfileRepository(
        database,
        clock: clock,
      ).create(name: 'Kukla İki', age: 9, avatarId: 'kukla-avatar');
      await rounds.saveFinished(round('benim-1', 1, questions: ['a1']));
      await rounds.saveFinished(round('benim-2', 2, questions: ['a2']));
      // Diğer profilin turu daha yeni; benimkini etkilememeli.
      await rounds.saveFinished(
        round('onun-1', 3, profile: other.id, questions: ['b1']),
      );

      expect(await rounds.recentRoundQuestionIds(profileId), [
        {'a2'},
        {'a1'},
      ]);
      expect(await rounds.recentRoundQuestionIds(other.id), [
        {'b1'},
      ]);
      expect(await rounds.recentRoundQuestionIds(other.id + 1), isEmpty);
    });

    test('yalnız bitmiş turlar: yarım kalan kayıt geçmişe girmez', () async {
      await rounds.saveFinished(round('tam', 1, questions: ['a1']));
      // Aynı cevap sırası iki kez: kayıt geri alınır, tur hiç yazılmamış olur.
      await expectLater(
        rounds.saveFinished(
          sampleRound(
            profileId: profileId,
            runId: 'yarim',
            finishedAt: DateTime.utc(2026, 2, 2),
            answers: [answer(0, 'x1'), answer(0, 'x2')],
          ),
        ),
        throwsA(anything),
      );

      expect(await rounds.recentRoundQuestionIds(profileId), [
        {'a1'},
      ]);
    });

    test('hiç tur yoksa boş liste', () async {
      expect(await rounds.recentRoundQuestionIds(profileId), isEmpty);
    });
  });
}
