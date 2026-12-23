/// user.db erişimi.
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:ilim_core/ilim_core.dart' show RoundRules;

import 'user_data_suspicion.dart';
import 'user_database.steps.dart';
import 'user_db_health.dart';
import 'user_write_gate.dart';

part 'user_database.g.dart';

/// Zaman damgası sütunlarına yazılan değer (epoch'tan beri mikrosaniye).
int toDbTime(DateTime time) => time.microsecondsSinceEpoch;

/// Zaman damgası sütunundan okunan an (UTC).
DateTime fromDbTime(int value) =>
    DateTime.fromMicrosecondsSinceEpoch(value, isUtc: true);

/// Kullanıcı verisi veritabanı.
@DriftDatabase(include: {'user.drift'})
class UserDatabase extends _$UserDatabase {
  /// [executor] üzerinde bir veritabanı açar. Boş bir veritabanında şema
  /// oluşturulur.
  ///
  /// [fullCheckLimit]'ten büyük bir dosya yazmaya kapalı açılır: okumalar
  /// çalışır, yazmalar [runFullCheck] temiz bitene kadar bekler
  /// ([UserWriteGate]).
  UserDatabase(
    QueryExecutor executor, {
    int fullCheckLimit = fullCheckLimitBytes,
  }) : this._(executor, UserWriteGate(), fullCheckLimit);

  UserDatabase._(QueryExecutor executor, this._gate, this._fullCheckLimit)
    : super(_gate.guard(executor));

  final UserWriteGate _gate;
  final int _fullCheckLimit;

  File? _unchecked;
  Future<UserDataCheck>? _fullCheck;

  /// Yazmalar tam denetimi ([runFullCheck]) bekliyor mu. Veritabanı
  /// açıldıktan sonra anlamlıdır.
  bool get awaitsFullCheck => _gate.isClosed;

  /// Büyük dosyanın tamamını denetler ve sonuca göre bekleyen yazmaları
  /// bırakır ya da düşürür; ikinci çağrı aynı sonucu verir.
  ///
  /// Temizse yazmalar sırayla sürer. Bozuksa hiçbir yazma bırakılmaz, hepsi
  /// [UserDataException] alır ve dosya işaretlenir ([UserDataSuspicion]).
  /// Dosya [attempts] denemede de okunamazsa durumu bilinmediğinden yine
  /// yazılmaz ([UserDataProblem.unavailable]).
  Future<UserDataCheck> runFullCheck({
    Future<UserDataCheck> Function(File file) check = checkWholeUserDatabase,
    int attempts = 3,
    Duration retryDelay = const Duration(seconds: 1),
  }) => _fullCheck ??= _runFullCheck(check, attempts, retryDelay);

  Future<UserDataCheck> _runFullCheck(
    Future<UserDataCheck> Function(File file) check,
    int attempts,
    Duration retryDelay,
  ) async {
    final file = _unchecked;
    if (file == null) return (problem: null, errorType: null);
    var result = await check(file);
    for (
      var attempt = 1;
      result.problem == UserDataProblem.unavailable && attempt < attempts;
      attempt++
    ) {
      await Future<void>.delayed(retryDelay);
      result = await check(file);
    }
    final suspicion = UserDataSuspicion(file.parent);
    if (result.problem case final problem?) {
      _gate.fail(UserDataException(problem));
      if (problem == UserDataProblem.corrupt) suspicion.mark();
    } else {
      suspicion.clear();
      _gate.open();
    }
    return result;
  }

  /// [action]'daki okumalar aynı anlık görüntüyü görür. Yazma içermez; yazma
  /// kapısı kapalıyken de çalışır.
  Future<T> readSnapshot<T>(Future<T> Function() action) =>
      UserWriteGate.reading(() => transaction(action));

  /// Dosyanın yolu; bellek içi veritabanında `null`.
  Future<File?> _databaseFile() async {
    final rows = await customSelect('PRAGMA database_list').get();
    for (final row in rows) {
      if (row.read<String>('name') != 'main') continue;
      final path = row.readNullable<String>('file') ?? '';
      if (path.isNotEmpty) return File(path);
    }
    return null;
  }

  /// Güncel şema sürümü.
  static const int currentSchemaVersion = 6;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // drift göçleri işlemsiz çalıştırır ve sürümü en son yazar. Kurulum ve
    // sürüm tek işlemde yazılır; yoksa yarıda kalan ilk açılış, sonraki her
    // açılışta "index already exists" hatası verir.
    onCreate: (migrator) => transaction(() async {
      await migrator.createAll();
      await customStatement('PRAGMA user_version = $schemaVersion');
    }),
    // Göçler ve sürüm de tek işlemde: yarıda kalan göç geri alınır, sonraki
    // açılışta baştan çalışır. Veri kaybı yok: sütun eklenir; yeniden kurulan
    // tek tablo (v5, badges) satırlarıyla kopyalanır.
    onUpgrade: (migrator, from, to) => transaction(() async {
      await _steps(migrator, from, to);
      await customStatement('PRAGMA user_version = $to');
    }),
    // SQLite yabancı anahtarları ve güvenli silme her bağlantıda ayrıca
    // açılır. secure_delete: silinen satırların baytları sıfırlanır (profil
    // adı dosyada kalmasın).
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA secure_delete = ON');
      // Başka bir bağlantının kısa okuması yazmayı düşürmesin. Uzun süren
      // tam denetim buna dayanmaz: yazmalar kapıda bekler.
      await customStatement('PRAGMA busy_timeout = 10000');
      final file = await _databaseFile();
      if (file != null && file.lengthSync() > _fullCheckLimit) {
        _unchecked = file;
        _gate.shut();
      }
    },
  );

  /// Sürüm adımları (`dart run drift_dev make-migrations` şemalarıyla).
  static final OnUpgrade _steps = stepByStep(
    // v2: profil başına görünüm tercihleri (varsayılanlarla).
    from1To2: (m, schema) async {
      await m.addColumn(schema.profiles, schema.profiles.camAppearance);
      await m.addColumn(schema.profiles, schema.profiles.textSize);
      await m.addColumn(schema.profiles, schema.profiles.reduceMotion);
      await m.addColumn(schema.profiles, schema.profiles.reduceTransparency);
    },
    // v3: yazı boyutu sürekli çarpan olur. Eski adlar eşlenir, ardından eski
    // sütun kaldırılır. Tablo yeniden kurulmaz (DROP COLUMN, SQLite 3.35+):
    // profile bağlı satırlar ON DELETE CASCADE'e takılmaz.
    from2To3: (m, schema) async {
      await m.addColumn(schema.profiles, schema.profiles.textScale);
      await m.database.customStatement(
        'UPDATE profiles SET text_scale = CASE text_size '
        "WHEN 'large' THEN 1.3 WHEN 'larger' THEN 1.6 "
        "WHEN 'largest' THEN 2.0 ELSE 1.0 END",
      );
      await m.database.customStatement(
        'ALTER TABLE profiles DROP COLUMN text_size',
      );
    },
    // v4: her tur kendi puanlama ayarını taşır (A4 karar 15). Eski satırlar
    // puanlama v2 ile yazılmıştır: sütun varsayılanları (sürüm 2, ceza
    // toplamı 0, adım 3, tavan 5) onlara uyar; ortalama süre ve c bilinmez,
    // NULL kalır. Eksi puan bayrağı eski `config_json.penalty` değerinden
    // gelir. Tablo yeniden kurulmaz: bağlı cevaplar ve giden kutusu
    // satırları ON DELETE CASCADE'e takılmaz.
    from3To4: (m, schema) async {
      final rounds = schema.rounds;
      await m.addColumn(rounds, rounds.scoringVersion);
      await m.addColumn(rounds, rounds.penaltyPoints);
      await m.addColumn(rounds, rounds.averageResponseMs);
      await m.addColumn(rounds, rounds.guaranteePercent);
      await m.addColumn(rounds, rounds.penaltyEnabled);
      await m.addColumn(rounds, rounds.streakStep);
      await m.addColumn(rounds, rounds.streakCap);
      await m.database.customStatement(
        // Bozuk JSON göçü düşürmesin: geçersizse kapalı sayılır.
        'UPDATE rounds SET penalty_enabled = CASE WHEN json_valid(config_json) '
        "THEN coalesce(json_extract(config_json, '\$.penalty'), 0) = 1 "
        'ELSE 0 END',
      );
    },
    // v5 (A5): konu/zorluk ve cevap zamanı, tur bayrakları, yerel gün, rozet
    // ayrıntısı ve indeksler. topic_id, difficulty, local_day ve geçmiş
    // rozetler content.db ve saat dilimi gerektirir: açılışta A5Backfill
    // doldurur.
    from4To5: (m, schema) async {
      final rounds = schema.rounds;
      final answers = schema.roundAnswers;
      await m.addColumn(rounds, rounds.countsTowardScore);
      await m.addColumn(rounds, rounds.speedEligible);
      await m.addColumn(rounds, rounds.localDay);
      await m.addColumn(answers, answers.topicId);
      await m.addColumn(answers, answers.difficulty);
      await m.addColumn(answers, answers.answeredAt);
      await m.database.customStatement(
        'UPDATE round_answers SET answered_at = (SELECT finished_at FROM '
        'rounds WHERE rounds.run_id = round_answers.run_id)',
      );
      // RoundRules.countsTowardScore.
      await m.database.customStatement(
        'UPDATE rounds SET counts_toward_score = '
        "(source <> 'review' AND mode <> 'untimed')",
      );
      // RoundRules.qualifiesForFastest. guarantee_percent NULL (v4 öncesi)
      // satırda ara verme bilgisi güvenilir değildir: hız adayı olamaz.
      await m.database.customStatement(
        'UPDATE rounds SET speed_eligible = CASE WHEN json_valid(config_json) '
        "THEN source <> 'review' AND mode = 'classic' AND paused = 0 "
        'AND guarantee_percent IS NOT NULL '
        "AND coalesce(json_extract(config_json, '\$.question_count'), 0) = "
        '${RoundRules.fastestQuestionCount} '
        'AND correct_count >= ${RoundRules.fastestMinCorrect} '
        'ELSE 0 END',
      );
      // SQLite birincil anahtar değiştiremez: tablo yeniden kurulur, satırlar
      // kopyalanır (detail ve run_id varsayılanı boş).
      await m.alterTable(
        TableMigration(
          schema.badges,
          newColumns: [schema.badges.runId, schema.badges.detail],
        ),
      );
      // Yeni geçmiş indeksinin öneki; ayrıca tutulmaz.
      await m.database.customStatement('DROP INDEX IF EXISTS rounds_profile');
      await m.create(schema.roundsProfileHistory);
      await m.create(schema.roundsFinished);
      await m.create(schema.roundsProfileScore);
      await m.create(schema.answersQuestionTime);
    },
    // v6 (A6): ses, sesli okuma, titreşim ve yüksek kontrast tercihleri.
    // Yalnız sütun eklenir; eski satırlar sütun varsayılanlarını alır
    // (SoundPrefs varsayılanları, read_aloud NULL = yaş varsayılanı).
    from5To6: (m, schema) async {
      final profiles = schema.profiles;
      await m.addColumn(profiles, profiles.soundMuted);
      await m.addColumn(profiles, profiles.sfxEnabled);
      await m.addColumn(profiles, profiles.sfxCorrect);
      await m.addColumn(profiles, profiles.sfxWrong);
      await m.addColumn(profiles, profiles.sfxTap);
      await m.addColumn(profiles, profiles.sfxStreak);
      await m.addColumn(profiles, profiles.sfxBadge);
      await m.addColumn(profiles, profiles.sfxRoundEnd);
      await m.addColumn(profiles, profiles.sfxVolume);
      await m.addColumn(profiles, profiles.backgroundSound);
      await m.addColumn(profiles, profiles.backgroundVolume);
      await m.addColumn(profiles, profiles.readAloud);
      await m.addColumn(profiles, profiles.haptics);
      await m.addColumn(profiles, profiles.instrumentFree);
      await m.addColumn(profiles, profiles.highContrast);
    },
  );
}
