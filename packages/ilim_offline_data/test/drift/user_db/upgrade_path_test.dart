// Gerçek açılış yolu: her eski sürümün DOSYASI `OfflineDataEnvironment.open`
// ile güncel sürüme yükselir, geri tarama çalışır, kapanıp açılınca hiçbir şey
// değişmez. Sütun dönüşümlerinin ayrıntıları `migration_test.dart`'tadır.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import '../../support.dart';
import 'generated/schema.dart';

const _config =
    '{"topics":[],"difficulty":"mixed","question_count":10,"penalty":false}';
const _payload = '{"v":1,"run_id":"eski-1","profile_id":1,"answers":[]}';

int _at(DateTime time) => time.microsecondsSinceEpoch;

// Yerel öğle: saat dilimi ne olursa olsun iki ayrı, ardışık gün.
final _firstDay = DateTime(2026, 3, 1, 12);
final _secondDay = DateTime(2026, 3, 2, 12);

/// En geniş (güncel) satırlar; her sürümde yalnız o sürümün sütunları yazılır.
Map<String, List<Map<String, Object?>>> _rows(int version) => {
  'profiles': [
    {
      'id': 1,
      'name': 'Kukla',
      'age': 9,
      'level': 'filiz',
      'theme_mode': 'cam',
      'avatar_id': 'kiz-cocuk',
      'created_at': 10,
      'last_used_at': 40,
      'cam_appearance': 'day',
      'text_size': 'larger',
      'text_scale': 1.6,
      'reduce_motion': 1,
      'reduce_transparency': 0,
    },
    {
      'id': 2,
      'name': 'Nar',
      'age': 30,
      'level': 'yetiskin',
      'theme_mode': 'auto',
      'avatar_id': 'dede',
      'created_at': 11,
      'last_used_at': 30,
      'cam_appearance': 'system',
      'text_size': 'normal',
      'text_scale': 1.0,
      'reduce_motion': 0,
      'reduce_transparency': 1,
    },
  ],
  'profile_settings': [
    {
      'profile_id': 1,
      'mixed': 0,
      'topic_ids_json': '["kukla.ilk"]',
      'difficulty': 'medium',
      'count': 20,
      'mode': 'relaxed',
      'penalty': 0,
      'remember': 1,
    },
  ],
  'rounds': [
    for (final (runId, day) in [('eski-1', _firstDay), ('eski-2', _secondDay)])
      {
        'run_id': runId,
        'profile_id': 1,
        'config_json': _config,
        'source': 'standard',
        'mode': 'classic',
        'pack_version': '1.0.0',
        'started_at': _at(day) - 1000,
        'finished_at': _at(day),
        'paused': 0,
        'raw_score': 180,
        'streak_bonus': 6,
        'score': 186,
        'bar_capacity': 1000,
        'correct_count': 2,
        'wrong_count': 0,
        'late_count': 0,
        'best_streak': 2,
        'median_correct_ms': 1500,
        'counts_toward_score': 1,
        'speed_eligible': 0,
        'local_day': LocalDay.keyOf(day),
      },
  ],
  'round_answers': [
    for (final (runId, day) in [('eski-1', _firstDay), ('eski-2', _secondDay)])
      for (final (index, question) in ['kukla-0001', 'ornek-0001'].indexed)
        {
          'run_id': runId,
          'idx': index,
          'question_id': question,
          'choice': 1,
          'correct': 1,
          'reading_ms': 0,
          'answer_ms': 1500,
          'points': 90,
          'bonus': 0,
          'topic_id': null,
          'difficulty': null,
          'answered_at': _at(day),
        },
  ],
  'outbox': [
    {
      'id': 1,
      'profile_id': 1,
      'kind': 'round_finished',
      'payload_json': _payload,
      'created_at': 300,
      'sent_at': null,
    },
  ],
  'badges': [
    {
      'profile_id': 1,
      'badge_id': BadgeId.firstStep.code,
      'earned_at': _at(_firstDay),
      'run_id': 'eski-1',
      'detail': '',
    },
  ],
  'app_meta': [
    {'key': AppMetaKeys.visualQuality, 'value': 'balanced'},
    {'key': AppMetaKeys.parentGateFailures, 'value': '2'},
    {'key': AppMetaKeys.parentGateLockedOut, 'value': '0'},
    if (version >= 5) {'key': a5BackfillKey, 'value': '1'},
  ],
};

/// [version] şemalı bir user.db dosyası kurar ve doldurur.
Future<void> _createOld(File file, int version) async {
  final old = GeneratedHelper().databaseForVersion(
    NativeDatabase(file),
    version,
  );
  try {
    for (final MapEntry(key: table, value: rows) in _rows(version).entries) {
      final info = await old.customSelect('PRAGMA table_info($table)').get();
      final columns = {for (final row in info) row.read<String>('name')};
      for (final row in rows) {
        final names = [...row.keys.where(columns.contains)];
        await old.customStatement(
          'INSERT INTO $table (${names.map((n) => '"$n"').join(', ')}) '
          'VALUES (${List.filled(names.length, '?').join(', ')})',
          [for (final name in names) row[name]],
        );
      }
    }
    final current = await old.customSelect('PRAGMA user_version').getSingle();
    expect(current.read<int>('user_version'), version);
  } finally {
    await old.close();
  }
}

/// Dosyanın bütün satırları (tablo adı → satırlar).
Future<Map<String, List<Map<String, Object?>>>> _dump(File file) async {
  final database = UserDatabase(NativeDatabase(file));
  try {
    final result = <String, List<Map<String, Object?>>>{};
    for (final table in [..._rows(6).keys]) {
      final rows = await database
          .customSelect('SELECT * FROM $table ORDER BY 1, 2')
          .get();
      result[table] = [for (final row in rows) row.data];
    }
    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    final check = await database
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    result['pragma'] = [version.data, check.data];
    return result;
  } finally {
    await database.close();
  }
}

void main() {
  for (final version in [1, 2, 3, 4, 5]) {
    test('v$version dosyası gerçek açılış yoluyla v6 olur; veriler korunur ve '
        'ikinci açılış hiçbir şeyi değiştirmez', () async {
      final device = tempDirectory();
      final userDirectory = Directory.fromUri(device.uri.resolve('user/'))
        ..createSync();
      final file = File.fromUri(userDirectory.uri.resolve(userDbFileName));
      await _createOld(file, version);
      final assets = await FakeAssets.pack();

      Future<OfflineDataEnvironment> open() async {
        final environment = await OfflineDataEnvironment.open(
          contentDirectory: Directory.fromUri(device.uri.resolve('content/')),
          userDirectory: userDirectory,
          readAsset: assets.read,
          allowDev: false,
        );
        await environment.runDataBackfill();
        return environment;
      }

      final first = await open();
      final profiles = await first.profiles.all();
      expect(profiles.map((p) => p.name), unorderedEquals(['Kukla', 'Nar']));
      final kukla = (await first.profiles.lastUsed())!;
      expect(kukla.id, 1);
      expect(kukla.age, 9);
      expect(kukla.avatarId, 'kiz-cocuk');
      expect(kukla.themeChoice, ThemeChoice.cam);
      expect(kukla.appearance.textScale, version == 1 ? 1.0 : 1.6);
      expect(
        kukla.appearance.camAppearance,
        version == 1 ? CamAppearance.system : CamAppearance.day,
      );
      // Göç edilen profilde düğme sesi sütun varsayılanında (kapalı) kalır.
      expect(kukla.sound, const SoundPrefs(sfxTap: false));
      expect((await first.profiles.settingsFor(1))!.count, 20);

      final history = await first.rounds.history(1);
      expect(history.map((r) => r.runId), ['eski-2', 'eski-1']);
      expect(history.map((r) => r.totalScore), [186, 186]);
      expect(history.first.answers, hasLength(2));
      expect((await first.roundStats.scoreTotals())[1], 372);

      final badges = await first.badges.earned(1);
      final firstStep = badges.singleWhere((b) => b.id == BadgeId.firstStep);
      expect(firstStep.runId, version >= 5 ? 'eski-1' : '');
      expect(firstStep.earnedAt.microsecondsSinceEpoch, _at(_firstDay));
      expect(await first.badges.historyComplete(), isTrue);

      final days = await first.roundStats.localDays(1);
      final progress = DailyProgress.compute([
        for (final day in days) RoundActivity(localDay: day),
      ], today: _secondDay);
      expect(progress.streakDays, 2);
      expect(progress.roundsToday, 1);

      expect(
        await first.deviceSettings.visualQualityPreference(),
        VisualQualityPreference.balanced,
      );
      expect((await first.deviceSettings.parentGate()).failures, 2);
      expect((await first.outbox.pending()).single.payloadJson, _payload);
      await first.close();

      final before = await _dump(file);
      expect(before['pragma']!.first.values.single, 6);
      expect(before['pragma']!.last.values.single, 'ok');

      final second = await open();
      expect(await second.profiles.all(), profiles);
      await second.close();

      expect(await _dump(file), before);
    });
  }
}
