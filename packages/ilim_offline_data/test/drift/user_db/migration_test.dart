// user.db şema göçü testleri. Şema değişince paket klasöründe:
//   dart run drift_dev make-migrations
//   dart run drift_dev schema generate drift_schemas/user_db \
//     test/drift/user_db/generated
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import '../../user_support.dart' show sampleRound;
import 'generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('kayıtlı şema sürümleri güncel sürümü içerir', () async {
    final database = UserDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    expect(GeneratedHelper.versions.last, database.schemaVersion);
  });

  test('sıfırdan oluşturulan şema kayıtlı güncel sürümle aynı', () async {
    final database = UserDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, database.schemaVersion);
  });

  test('v1 veritabanı güncel kodla açılır ve veri korunur', () async {
    final schema = await verifier.schemaAt(1);
    addTearDown(schema.close);
    schema.rawDatabase.execute(
      "INSERT INTO app_meta (\"key\", value) VALUES ('kukla', '1')",
    );
    final database = UserDatabase(schema.newConnection());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, database.schemaVersion);

    final rows = await database.select(database.appMeta).get();
    expect(rows.single.value, '1');
  });

  test('v1 → güncel: profil ve ayar korunur; görünüm varsayılanla '
      'eklenir', () async {
    final schema = await verifier.schemaAt(1);
    addTearDown(schema.close);
    schema.rawDatabase
      ..execute(
        'INSERT INTO profiles (id, name, age, level, theme_mode, avatar_id, '
        "created_at, last_used_at) VALUES (1, 'Kukla', 9, 'filiz', 'cam', "
        "'kiz-cocuk', 10, 20)",
      )
      ..execute(
        'INSERT INTO profile_settings (profile_id, mixed, topic_ids_json, '
        "difficulty, count, mode, penalty, remember) VALUES (1, 1, '[]', "
        "'medium', 20, 'classic', 0, 1)",
      );
    final database = UserDatabase(schema.newConnection());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, database.schemaVersion);

    final repository = DriftProfileRepository(database);
    final profile = (await repository.byId(1))!;
    expect(profile.name, 'Kukla');
    expect(profile.age, 9);
    expect(profile.themeChoice, ThemeChoice.cam);
    expect(
      profile.lastUsedAt,
      DateTime.fromMicrosecondsSinceEpoch(20, isUtc: true),
    );
    expect(profile.appearance, const AppearancePrefs());
    expect((await repository.settingsFor(1))!.count, 20);
    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.data.values.single, database.schemaVersion);
  });

  test('v2 → v3: yazı boyutu adları çarpana eşlenir; profile bağlı '
      'satırlar korunur', () async {
    final schema = await verifier.schemaAt(2);
    addTearDown(schema.close);
    for (final (id, size) in [
      (1, 'normal'),
      (2, 'large'),
      (3, 'larger'),
      (4, 'largest'),
      (5, 'bilinmeyen'),
    ]) {
      schema.rawDatabase
        ..execute(
          'INSERT INTO profiles (id, name, age, level, theme_mode, avatar_id, '
          'created_at, last_used_at, cam_appearance, text_size, '
          "reduce_motion, reduce_transparency) VALUES ($id, 'P$id', 20, "
          "'yetiskin', 'auto', 'dede', 10, 20, 'day', '$size', 1, 0)",
        )
        ..execute(
          'INSERT INTO profile_settings (profile_id, mixed, topic_ids_json, '
          "difficulty, count, mode, penalty, remember) VALUES ($id, 1, '[]', "
          "'medium', 15, 'classic', 0, 1)",
        );
    }
    final database = UserDatabase(schema.newConnection());
    addTearDown(database.close);

    // Güncel sürüme kadar zincirleme göç (v2 → v3 → v4 ...). Şema v4 olunca
    // `migrateAndValidate(database, 3)` yanlış olurdu: veritabanı kodu v3'te
    // durmaz. v3'e özgü veri dönüşümü (yazı boyutu → çarpan) aşağıda
    // doğrulanır.
    await verifier.migrateAndValidate(database, database.schemaVersion);

    final repository = DriftProfileRepository(database);
    final scales = [
      for (var id = 1; id <= 5; id++)
        (await repository.byId(id))!.appearance.textScale,
    ];
    expect(scales, [1.0, 1.3, 1.6, 2.0, 1.0]);
    final first = (await repository.byId(2))!.appearance;
    expect(first.camAppearance, CamAppearance.day);
    expect(first.reduceMotion, isTrue);
    expect(first.reduceTransparency, isFalse);
    for (var id = 1; id <= 5; id++) {
      expect((await repository.settingsFor(id))!.count, 15);
    }
  });

  group('v3 → v4: tura özgü puanlama ayarı (A4 P4, karar 15)', () {
    const penaltyConfig =
        '{"topics":["ilmihal.namaz"],"difficulty":"mixed",'
        '"question_count":10,"penalty":true}';
    const plainConfig =
        '{"topics":[],"difficulty":"hard","question_count":10,'
        '"penalty":false}';
    const legacyPayload =
        '{"v":1,"run_id":"eski-ceza","profile_id":1,"answers":[]}';

    /// v3 şemasında bir profil, iki eski tur (biri eksi puan açık), turlarına
    /// bağlı cevaplar ve giden kutusu kayıtlarını kurar.
    Future<UserDatabase> openLegacy() async {
      final schema = await verifier.schemaAt(3);
      addTearDown(schema.close);
      void insertRound(String runId, String config, String mode) {
        schema.rawDatabase
          ..execute(
            'INSERT INTO rounds (run_id, profile_id, config_json, source, '
            'mode, pack_version, started_at, finished_at, paused, raw_score, '
            'streak_bonus, score, bar_capacity, correct_count, wrong_count, '
            'late_count, best_streak, median_correct_ms) VALUES '
            "('$runId', 1, '$config', 'standard', '$mode', '1.0.0', 100, "
            '200, 1, -40, 60, 20, 1000, 4, 5, 1, 3, NULL)',
          )
          ..execute(
            'INSERT INTO round_answers (run_id, idx, question_id, choice, '
            'correct, reading_ms, answer_ms, points, bonus) VALUES '
            "('$runId', 0, 'kukla-0001', 1, 1, 0, 1500, 90, 0), "
            "('$runId', 1, 'kukla-0002', NULL, 0, 0, 10000, 0, 0)",
          );
      }

      schema.rawDatabase.execute(
        'INSERT INTO profiles (id, name, age, level, theme_mode, avatar_id, '
        "created_at, last_used_at) VALUES (1, 'Kukla', 30, 'yetiskin', "
        "'auto', 'kukla-avatar', 10, 20)",
      );
      insertRound('eski-ceza', penaltyConfig, 'relaxed');
      insertRound('eski-sade', plainConfig, 'untimed');
      schema.rawDatabase.execute(
        'INSERT INTO outbox (profile_id, kind, payload_json, created_at, '
        "sent_at) VALUES (1, 'round_finished', '$legacyPayload', 300, 400)",
      );
      final database = UserDatabase(schema.newConnection());
      addTearDown(database.close);
      await verifier.migrateAndValidate(database, database.schemaVersion);
      return database;
    }

    test('kayıtlı şema sürümü en az 4', () async {
      final database = UserDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      expect(database.schemaVersion, greaterThanOrEqualTo(4));
      expect(GeneratedHelper.versions, contains(4));
    });

    test(
      'yeni sütunlar var; boş değer yalnız ortalama süre ve c için',
      () async {
        final database = UserDatabase(NativeDatabase.memory());
        addTearDown(database.close);

        final info = await database
            .customSelect('PRAGMA table_info(rounds)')
            .get();
        final columns = {
          for (final row in info)
            row.read<String>('name'): (
              type: row.read<String>('type').toUpperCase(),
              notNull: row.read<int>('notnull') == 1,
            ),
        };

        for (final name in [
          'scoring_version',
          'penalty_points',
          'penalty_enabled',
          'streak_step',
          'streak_cap',
        ]) {
          expect(columns, contains(name));
          expect(columns[name]!.notNull, isTrue, reason: '$name NOT NULL');
        }
        for (final name in ['average_response_ms', 'guarantee_percent']) {
          expect(columns, contains(name));
          expect(columns[name]!.notNull, isFalse, reason: '$name boş olabilir');
          expect(columns[name]!.type, 'INTEGER');
        }
        // Eski sütunlar yerinde.
        for (final name in [
          'raw_score',
          'streak_bonus',
          'score',
          'bar_capacity',
          'late_count',
          'best_streak',
          'median_correct_ms',
          'mode',
        ]) {
          expect(columns, contains(name));
        }
      },
    );

    test('eski satırlar v2 varsayılanlarını alır; ceza bayrağı ayardan '
        'türetilir', () async {
      final database = await openLegacy();

      final rows = await database
          .customSelect('SELECT * FROM rounds ORDER BY run_id')
          .get();
      final byRun = {
        for (final row in rows) row.read<String>('run_id'): row.data,
      };

      expect(byRun.keys, ['eski-ceza', 'eski-sade']);
      for (final data in byRun.values) {
        // Henüz puanlanmış kayıt yok: v2 kuralı (karar 10 ve 15).
        expect(data['scoring_version'], 2);
        expect(data['penalty_points'], 0);
        expect(data['average_response_ms'], isNull);
        expect(data['guarantee_percent'], isNull);
        expect(data['streak_step'], 3);
        expect(data['streak_cap'], 5);
      }
      // penalty_enabled, eski `config_json.penalty` değerinden gelir: sabit 0
      // olsaydı eksi puan açık tur "kapalı" görünür ve sunucu puanı yanlış
      // yeniden hesaplardı.
      expect(byRun['eski-ceza']!['penalty_enabled'], 1);
      expect(byRun['eski-sade']!['penalty_enabled'], 0);
    });

    test('eski veriler aynen korunur', () async {
      final database = await openLegacy();

      final rows = await database
          .customSelect('SELECT * FROM rounds ORDER BY run_id')
          .get();
      for (final row in rows) {
        final d = row.data;
        expect(d['profile_id'], 1);
        expect(d['source'], 'standard');
        expect(d['pack_version'], '1.0.0');
        expect(d['started_at'], 100);
        expect(d['finished_at'], 200);
        expect(d['paused'], 1);
        // Eksi ham puan göçte düzeltilmez ya da kırpılmaz.
        expect(d['raw_score'], -40);
        expect(d['streak_bonus'], 60);
        expect(d['score'], 20);
        expect(d['bar_capacity'], 1000);
        expect(d['correct_count'], 4);
        expect(d['wrong_count'], 5);
        expect(d['late_count'], 1);
        expect(d['best_streak'], 3);
        expect(d['median_correct_ms'], isNull);
      }
      expect(
        {
          for (final r in rows)
            r.read<String>('run_id'): r.read<String>('mode'),
        },
        {'eski-ceza': 'relaxed', 'eski-sade': 'untimed'},
      );
      expect(await _count(database, 'round_answers'), 4);
      expect(await _count(database, 'profiles'), 1);
      final outbox = await database.select(database.outbox).getSingle();
      // Eski giden kutusu kaydı yeniden yazılmaz: yük sürümü 1 kalır, gönderim
      // anı korunur.
      expect(outbox.payloadJson, legacyPayload);
      expect(outbox.createdAt, 300);
      expect(outbox.sentAt, 400);
    });

    test(
      'depo eski turu okur: boş değerler null, ayarlar varsayılan',
      () async {
        final database = await openLegacy();
        final rounds = DriftRoundRepository(database);

        final penalized = (await rounds.byRunId('eski-ceza'))!;
        final plain = (await rounds.byRunId('eski-sade'))!;

        expect(penalized.scoringVersion, 2);
        expect(penalized.penaltyPoints, 0);
        expect(penalized.averageResponseMs, isNull);
        expect(penalized.guaranteePercent, isNull);
        expect(penalized.streakStep, 3);
        expect(penalized.streakCap, 5);
        expect(penalized.penaltyEnabled, isTrue);
        expect(plain.penaltyEnabled, isFalse);
        expect(penalized.rawScore, -40);
        expect(penalized.totalScore, 20);
        expect(penalized.mode, QuizMode.relaxed);
        expect(plain.mode, QuizMode.untimed);
        expect(penalized.answers, hasLength(2));
      },
    );

    test(
      'göçten sonra yeni tur yazılır; geçmişte eski ve yeni birlikte',
      () async {
        final database = await openLegacy();
        final rounds = DriftRoundRepository(database);
        final fresh = sampleRound(
          profileId: 1,
          runId: 'yeni',
          finishedAt: DateTime.utc(2026, 12, 15),
          rawScore: -90,
          streakBonus: 30,
          totalScore: 0,
        );

        await rounds.saveFinished(fresh);

        expect(await rounds.byRunId('yeni'), fresh);
        // Bitiş anı yeniden eskiye; eski iki turun bitiş anı eşit, o zaman
        // run_id büyük olan önce gelir.
        expect((await rounds.history(1)).map((r) => r.runId), [
          'yeni',
          'eski-sade',
          'eski-ceza',
        ]);
        expect(await _count(database, 'rounds'), 3);
        expect(await _count(database, 'outbox'), 2);
      },
    );

    test(
      'yabancı anahtarlar sağlam: profil silinince her şey silinir',
      () async {
        final database = await openLegacy();

        final violations = await database
            .customSelect('PRAGMA foreign_key_check')
            .get();
        expect(violations, isEmpty);

        await DriftProfileRepository(database).delete(1);

        expect(await _count(database, 'rounds'), 0);
        expect(await _count(database, 'round_answers'), 0);
        expect(await _count(database, 'outbox'), 0);
      },
    );

    test('v1 ve v2 başlangıçlı zincir de v4 sütunlarına varır', () async {
      for (final start in [1, 2]) {
        final schema = await verifier.schemaAt(start);
        addTearDown(schema.close);
        final database = UserDatabase(schema.newConnection());
        addTearDown(database.close);

        await verifier.migrateAndValidate(database, database.schemaVersion);

        final info = await database
            .customSelect('PRAGMA table_info(rounds)')
            .get();
        final names = {for (final row in info) row.read<String>('name')};
        expect(
          names,
          containsAll([
            'scoring_version',
            'penalty_points',
            'average_response_ms',
            'guarantee_percent',
            'penalty_enabled',
            'streak_step',
            'streak_cap',
          ]),
          reason: 'v$start başlangıç',
        );
      }
    });
  });

  group('v4 → v5: sıralama, geçmiş ve rozet (A5)', () {
    /// v4 şemasında bir profil, farklı türden turlar, cevaplar, iki rozet ve
    /// bir giden kutusu kaydı.
    Future<UserDatabase> openV4() async {
      final schema = await verifier.schemaAt(4);
      addTearDown(schema.close);
      final raw = schema.rawDatabase
        ..execute(
          'INSERT INTO profiles (id, name, age, level, theme_mode, avatar_id, '
          "created_at, last_used_at) VALUES (1, 'Kukla', 30, 'yetiskin', "
          "'auto', 'a', 10, 20)",
        );
      void insertRound(
        String runId, {
        String mode = 'classic',
        String source = 'standard',
        int paused = 0,
        int? guarantee = 80,
        int correct = 10,
        int questions = 10,
        int finished = 200,
      }) {
        final config = jsonEncode({
          'topics': <String>[],
          'difficulty': 'medium',
          'question_count': questions,
          'penalty': false,
        });
        raw
          ..execute(
            'INSERT INTO rounds (run_id, profile_id, config_json, source, '
            'mode, pack_version, started_at, finished_at, paused, raw_score, '
            'streak_bonus, score, bar_capacity, correct_count, wrong_count, '
            'late_count, best_streak, guarantee_percent) VALUES '
            "('$runId', 1, '$config', '$source', "
            "'$mode', '1.0.0', 100, $finished, $paused, 900, 0, 900, 1000, "
            '$correct, 0, 0, 3, ${guarantee ?? 'NULL'})',
          )
          ..execute(
            'INSERT INTO round_answers (run_id, idx, question_id, choice, '
            'correct, reading_ms, answer_ms, points, bonus) VALUES '
            "('$runId', 0, 'kukla-0001', 1, 1, 0, 1500, 90, 0)",
          );
      }

      insertRound('temiz', finished: 201);
      insertRound('arali', paused: 1, finished: 202);
      insertRound('eski', guarantee: null);
      insertRound('rahat', mode: 'relaxed');
      insertRound('suresiz', mode: 'untimed');
      insertRound('tekrar', source: 'review');
      insertRound('yedi', correct: 7);
      insertRound('onbes', questions: 15);
      insertRound('sekiz', correct: 8);
      raw
        ..execute(
          'INSERT INTO badges (profile_id, badge_id, earned_at) VALUES '
          "(1, 'first_step', 111), (1, 'streak_master', 222)",
        )
        ..execute(
          'INSERT INTO outbox (profile_id, kind, payload_json, created_at) '
          "VALUES (1, 'round_finished', '{}', 300)",
        );
      final database = UserDatabase(schema.newConnection());
      addTearDown(database.close);
      await verifier.migrateAndValidate(database, database.schemaVersion);
      return database;
    }

    test(
      'bayraklar RoundRules ile aynı; belirsiz kayıt hız adayı değil',
      () async {
        final database = await openV4();
        final rows = await database
            .customSelect('SELECT * FROM rounds ORDER BY run_id')
            .get();
        final speed = {
          for (final row in rows)
            if (row.read<int>('speed_eligible') == 1)
              row.read<String>('run_id'),
        };
        expect(speed, {'temiz', 'sekiz'});

        final repository = DriftRoundRepository(database);
        for (final row in rows) {
          final runId = row.read<String>('run_id');
          final round = (await repository.byRunId(runId))!;
          expect(
            row.read<int>('counts_toward_score') == 1,
            RoundRules.countsTowardScore(round),
            reason: runId,
          );
          expect(
            row.read<int>('speed_eligible') == 1,
            RoundRules.qualifiesForFastest(round),
            reason: runId,
          );
          expect(row.data['local_day'], isNull);
        }
      },
    );

    test('veri korunur: cevap zamanı turun bitişi, konu boş', () async {
      final database = await openV4();

      expect(await _count(database, 'rounds'), 9);
      expect(await _count(database, 'round_answers'), 9);
      expect(await _count(database, 'outbox'), 1);
      final answers = await database
          .customSelect(
            'SELECT a.*, r.finished_at AS finished FROM round_answers a '
            'JOIN rounds r ON r.run_id = a.run_id',
          )
          .get();
      for (final answer in answers) {
        expect(answer.data['answered_at'], answer.data['finished']);
        expect(answer.data['topic_id'], isNull);
        expect(answer.data['difficulty'], isNull);
        expect(answer.data['points'], 90);
      }
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    });

    test('badges yeniden kurulur: eski satırlar durur, detail boş', () async {
      final database = await openV4();

      final rows = await database
          .customSelect('SELECT * FROM badges ORDER BY badge_id')
          .get();
      expect(
        [for (final row in rows) row.data],
        [
          {
            'profile_id': 1,
            'badge_id': 'first_step',
            'earned_at': 111,
            'run_id': '',
            'detail': '',
          },
          {
            'profile_id': 1,
            'badge_id': 'streak_master',
            'earned_at': 222,
            'run_id': '',
            'detail': '',
          },
        ],
      );
      // Yeni birincil anahtar: aynı rozet farklı ayrıntıyla eklenebilir.
      await database.customStatement(
        'INSERT INTO badges (profile_id, badge_id, detail, earned_at) VALUES '
        "(1, 'topic_master', 'kukla', 1), (1, 'topic_master', 'ornek', 1)",
      );
      await DriftProfileRepository(database).delete(1);
      for (final table in ['rounds', 'round_answers', 'badges', 'outbox']) {
        expect(await _count(database, table), 0, reason: table);
      }
    });

    test('v1, v2, v3 ve v4 başlangıçlarında indeksler', () async {
      for (final start in [1, 2, 3, 4]) {
        final schema = await verifier.schemaAt(start);
        addTearDown(schema.close);
        final database = UserDatabase(schema.newConnection());
        addTearDown(database.close);

        await verifier.migrateAndValidate(database, database.schemaVersion);

        final rows = await database
            .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
            .get();
        final names = {for (final row in rows) row.read<String>('name')};
        expect(
          names,
          containsAll([
            'rounds_profile_history',
            'rounds_finished',
            'rounds_profile_score',
            'answers_question_time',
          ]),
          reason: 'v$start başlangıç',
        );
        expect(names, isNot(contains('rounds_profile')), reason: 'v$start');
      }
    });
  });

  group('v5 → v6: ses, sesli okuma, titreşim ve yüksek kontrast (A6)', () {
    const soundColumns = {
      'sound_muted': '0',
      'sfx_enabled': '1',
      'sfx_correct': '1',
      'sfx_wrong': '1',
      'sfx_tap': '0',
      'sfx_streak': '1',
      'sfx_badge': '1',
      'sfx_round_end': '1',
      'sfx_volume': '80',
      'background_sound': "'off'",
      'background_volume': '35',
      'haptics': '1',
      'instrument_free': '0',
      'high_contrast': '0',
    };

    /// v5 şemasında, görünümü özelleştirilmiş iki profil ve bağlı satırlar.
    Future<UserDatabase> openV5() async {
      final schema = await verifier.schemaAt(5);
      addTearDown(schema.close);
      schema.rawDatabase
        ..execute(
          'INSERT INTO profiles (id, name, age, level, theme_mode, avatar_id, '
          'created_at, last_used_at, cam_appearance, reduce_motion, '
          'reduce_transparency, text_scale) VALUES '
          "(1, 'Kukla', 5, 'fidan', 'oyun', 'a', 10, 20, 'day', 1, 1, 1.5), "
          "(2, 'Ornek', 40, 'yetiskin', 'auto', 'b', 11, 21, 'system', 0, "
          '0, 1.0)',
        )
        ..execute(
          'INSERT INTO profile_settings (profile_id, mixed, topic_ids_json, '
          "difficulty, count, mode, penalty, remember) VALUES (1, 1, '[]', "
          "'medium', 25, 'classic', 0, 1)",
        )
        ..execute(
          'INSERT INTO outbox (profile_id, kind, payload_json, created_at) '
          "VALUES (1, 'round_finished', '{}', 300)",
        );
      final database = UserDatabase(schema.newConnection());
      addTearDown(database.close);
      await verifier.migrateAndValidate(database, database.schemaVersion);
      return database;
    }

    test('kayıtlı şema sürümü 6 ve güncel sürüm en az 6', () async {
      final database = UserDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      expect(GeneratedHelper.versions, contains(6));
      expect(database.schemaVersion, greaterThanOrEqualTo(6));
    });

    test('sütun sözleşmesi: tür, boş olmama ve varsayılan', () async {
      final database = UserDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      final info = await database
          .customSelect('PRAGMA table_info(profiles)')
          .get();
      final columns = {
        for (final row in info)
          row.read<String>('name'): (
            type: row.read<String>('type').toUpperCase(),
            notNull: row.read<int>('notnull') == 1,
            defaultValue: row.readNullable<String>('dflt_value'),
          ),
      };

      for (final entry in soundColumns.entries) {
        final column = columns[entry.key];
        expect(column, isNotNull, reason: entry.key);
        expect(column!.notNull, isTrue, reason: '${entry.key} NOT NULL');
        expect(column.defaultValue, entry.value, reason: entry.key);
      }
      for (final name in ['sfx_volume', 'background_volume']) {
        expect(columns[name]!.type, 'INTEGER', reason: name);
      }
      expect(columns['background_sound']!.type, 'TEXT');
      // read_aloud boş olabilir: NULL yaş varsayılanı demektir.
      expect(columns['read_aloud']!.notNull, isFalse);
      expect(columns['read_aloud']!.defaultValue, isNull);
    });

    test('eski satırlar varsayılanları alır; eski veri korunur', () async {
      final database = await openV5();
      final repository = DriftProfileRepository(database);

      final first = (await repository.byId(1))!;
      final second = (await repository.byId(2))!;
      for (final profile in [first, second]) {
        expect(profile.sound, const SoundPrefs(sfxTap: false));
        expect(profile.sound.readAloud, isNull);
        expect(profile.appearance.highContrast, isFalse);
      }
      // Eski görünüm tercihleri aynen.
      expect(first.name, 'Kukla');
      expect(first.age, 5);
      expect(first.themeChoice, ThemeChoice.oyun);
      expect(first.appearance.camAppearance, CamAppearance.day);
      expect(first.appearance.reduceMotion, isTrue);
      expect(first.appearance.reduceTransparency, isTrue);
      expect(first.appearance.textScale, 1.5);
      expect(second.name, 'Ornek');
      // Yaş varsayılanı: 5 yaşta açık, 40 yaşta kapalı.
      expect(SoundRules.effectiveReadAloud(first.sound, first.age), isTrue);
      expect(SoundRules.effectiveReadAloud(second.sound, second.age), isFalse);
      // Bağlı satırlar yerinde.
      expect((await repository.settingsFor(1))!.count, 25);
      expect(await _count(database, 'outbox'), 1);
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
      final version = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.data.values.single, database.schemaVersion);
    });

    test('ham satır: yeni sütunlar sütun varsayılanlarında', () async {
      final database = await openV5();

      final rows = await database
          .customSelect('SELECT * FROM profiles ORDER BY id')
          .get();
      for (final row in rows) {
        expect(row.data['sound_muted'], 0);
        expect(row.data['sfx_enabled'], 1);
        expect(row.data['sfx_tap'], 0);
        expect(row.data['sfx_volume'], 80);
        expect(row.data['background_sound'], 'off');
        expect(row.data['background_volume'], 35);
        expect(row.data['read_aloud'], isNull);
        expect(row.data['haptics'], 1);
        expect(row.data['instrument_free'], 0);
        expect(row.data['high_contrast'], 0);
      }
    });

    test('göçten sonra tercihler yazılır ve okunur', () async {
      final database = await openV5();
      final repository = DriftProfileRepository(database);
      final first = (await repository.byId(1))!;
      final tuned = first.copyWith(
        sound: const SoundPrefs(
          muted: true,
          sfxTap: true,
          background: BackgroundSound.nature,
          readAloud: false,
        ),
        appearance: first.appearance.copyWith(highContrast: true),
      );

      await repository.update(tuned);

      expect(await repository.byId(1), tuned);
      // Öteki profil etkilenmez.
      expect(
        (await repository.byId(2))!.sound,
        const SoundPrefs(sfxTap: false),
      );
    });

    test('v1, v2, v3, v4 ve v5 başlangıçlı zincir v6 varsayılanlarına varır', () async {
      for (final start in [1, 2, 3, 4, 5]) {
        final schema = await verifier.schemaAt(start);
        addTearDown(schema.close);
        schema.rawDatabase.execute(
          'INSERT INTO profiles (id, name, age, level, theme_mode, avatar_id, '
          "created_at, last_used_at) VALUES (1, 'Kukla', 9, 'filiz', 'cam', "
          "'kiz-cocuk', 10, 20)",
        );
        final database = UserDatabase(schema.newConnection());
        addTearDown(database.close);

        await verifier.migrateAndValidate(database, database.schemaVersion);

        final profile = (await DriftProfileRepository(database).byId(1))!;
        expect(
          profile.sound,
          const SoundPrefs(sfxTap: false),
          reason: 'v$start başlangıç',
        );
        expect(profile.appearance, const AppearancePrefs(), reason: 'v$start');
        expect(profile.name, 'Kukla');
        expect(profile.themeChoice, ThemeChoice.cam);
        final info = await database
            .customSelect('PRAGMA table_info(profiles)')
            .get();
        final names = {for (final row in info) row.read<String>('name')};
        expect(
          names,
          containsAll([...soundColumns.keys, 'read_aloud']),
          reason: 'v$start başlangıç',
        );
        expect(names, isNot(contains('text_size')), reason: 'v$start');
      }
    });
  });
}

Future<int> _count(UserDatabase database, String table) async {
  final row = await database
      .customSelect('SELECT count(*) AS n FROM $table')
      .getSingle();
  return row.read<int>('n');
}
