import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'large_history.dart';
import 'stats_support.dart';

/// Çalışan SELECT'leri ve yazma çağrılarını toplar.
final class _Recorder extends QueryInterceptor {
  final List<(String, List<Object?>)> selects = [];
  int writes = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    selects.add((statement, List.of(args)));
    return executor.runSelect(statement, args);
  }

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    writes++;
    return executor.runInsert(statement, args);
  }

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) {
    writes++;
    return executor.runBatched(statements);
  }
}

/// Gerileme kapısı: büyüyen tablolarda (turlar, cevaplar, giden kutusu) tam
/// tarama yok ve sorgu sayısı geçmişin boyuyla artmaz. Süreye bakmaz;
/// süreyi `tool/buyuk_gecmis_olc.dart` ölçer.
void main() {
  // Her açılış ayrı bir dosyadır; veri kümesi şemayı ayrı bağlantıyla kurar.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const me = 2;

  late _Recorder recorder;
  late UserDatabase database;
  late DriftRoundRepository rounds;
  late DriftBadgeRepository badges;
  late DriftMistakeRepository mistakes;

  Future<void> open(int roundsPerProfile) async {
    final folder = Directory.systemTemp.createTempSync('ilim_plan_');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File.fromUri(folder.uri.resolve(userDbFileName));
    await writeLargeHistory(
      file,
      profiles: 3,
      roundsPerProfile: roundsPerProfile,
    );
    recorder = _Recorder();
    database = UserDatabase(NativeDatabase(file).interceptWith(recorder));
    addTearDown(database.close);
    rounds = DriftRoundRepository(database);
    badges = DriftBadgeRepository(database);
    mistakes = DriftMistakeRepository(database);
    await database.customSelect('SELECT 1').get();
  }

  final week = IstanbulWeek.of(largeHistoryNow);
  final cursor = (finishedAt: largeHistoryNow, runId: '~');
  const topics = {'kukla.ilk', 'kukla.son'};

  /// Ekranların ve açılışın okuma işlemleri; SELECT sayısı sabittir.
  final reads = <String, (int, Future<Object?> Function())>{
    'son profil': (1, () => DriftProfileRepository(database).lastUsed()),
    'geçmiş: ilk sayfa': (1, () => rounds.page(me)),
    'geçmiş: sonraki sayfa': (1, () => rounds.page(me, before: cursor)),
    'günlük ilerleme': (1, () => rounds.localDays(me)),
    'puan toplamı': (1, () => rounds.scoreTotals()),
    'puan toplamı: hafta': (
      1,
      () => rounds.scoreTotals(since: week.start, until: week.end),
    ),
    'sıralama: konu': (1, () => rounds.scoreTotals(topicIds: topics)),
    'sıralama: zorluk': (
      1,
      () => rounds.scoreTotals(difficulty: DifficultyFilter.hard),
    ),
    'sıralama: karışık': (
      1,
      () => rounds.scoreTotals(difficulty: DifficultyFilter.mixed),
    ),
    'sıralama: konu, zorluk, hafta': (
      1,
      () => rounds.scoreTotals(
        topicIds: topics,
        difficulty: DifficultyFilter.hard,
        since: week.start,
        until: week.end,
      ),
    ),
    // Seçim, seçilen turlar ve onların cevapları.
    'en hızlı': (3, () => rounds.fastestRounds()),
    'en hızlı: konu, zorluk': (
      3,
      () => rounds.fastestRounds(
        topicIds: topics,
        difficulty: DifficultyFilter.easy,
      ),
    ),
    'en hızlı: hafta': (
      3,
      () => rounds.fastestRounds(since: week.start, until: week.end),
    ),
    'konu başarısı': (1, () => rounds.topicStats(me)),
    'zayıf konular': (1, () => mistakes.weakTopicIds(me, now: largeHistoryNow)),
    'çözülmemiş yanlışlar': (1, () => mistakes.unresolvedQuestionIds(me)),
    'kazanılan rozetler': (1, () => badges.earned(me)),
    'süresiz tur sayısı': (1, () => rounds.standardUntimedCount(me)),
    'son 5 turun soruları': (2, () => rounds.recentRoundQuestionIds(me)),
    'tek tur': (2, () => rounds.byRunId('olcum-2-000003')),
    'giden kutusu': (1, () => DriftOutboxReader(database).pending()),
  };

  /// Kaydedilen SELECT'lerin planları; deyim başına satırlar.
  Future<List<List<String>>> plans() async {
    final all = <List<String>>[];
    for (final (statement, args) in List.of(recorder.selects)) {
      final rows = await database
          .customSelect(
            'EXPLAIN QUERY PLAN $statement',
            variables: [for (final arg in args) Variable<Object>(arg)],
          )
          .get();
      all.add([for (final row in rows) row.read<String>('detail')]);
    }
    return all;
  }

  /// Turla büyüyen tabloların (sorgulardaki kısa adlarıyla) tam taramaları.
  /// Aynı adlı bir alt sorgunun satırlarını gezmek tarama sayılmaz: tabloya
  /// nasıl ulaştığı planda ayrıca yazar.
  List<String> fullScans(List<List<String>> plans) {
    final scan = RegExp(r'^SCAN (rounds|round_answers|outbox|r|a)\b');
    return [
      for (final plan in plans)
        for (final line in plan)
          if (scan.firstMatch(line)?.group(1) case final name?
              when !plan.contains('CO-ROUTINE $name') &&
                  !plan.contains('MATERIALIZE $name'))
            line,
    ];
  }

  test('tam tarama yok', () async {
    await open(30);
    for (final MapEntry(key: name, value: (_, run)) in reads.entries) {
      recorder.selects.clear();
      await run();
      final plan = await plans();
      expect(plan, isNotEmpty, reason: name);
      expect(
        fullScans(plan),
        isEmpty,
        reason: '$name:\n${plan.expand((p) => p).join('\n')}',
      );
    }
  });

  test('denetim tam taramayı yakalar', () async {
    await open(5);
    recorder.selects.clear();
    for (final sql in [
      'SELECT COUNT(points) FROM round_answers a WHERE a.points > 0',
      'SELECT payload_json FROM outbox',
    ]) {
      await database.customSelect(sql).get();
    }
    expect(fullScans(await plans()), hasLength(2));
  });

  test('sorgu sayısı geçmişin boyuyla artmaz', () async {
    for (final size in [8, 60]) {
      await open(size);
      for (final MapEntry(key: name, value: (count, run)) in reads.entries) {
        recorder.selects.clear();
        await run();
        expect(recorder.selects, hasLength(count), reason: '$name, $size tur');
      }
    }
  });

  test('tur kaydı cevap sayısından bağımsız sayıda yazma çağrısıdır', () async {
    await open(5);
    for (final size in [10, 50]) {
      recorder
        ..selects.clear()
        ..writes = 0;
      await rounds.saveFinished(
        tur(
          'yeni-$size',
          profileId: me,
          finishedAt: largeHistoryNow,
          questionCount: size,
          answers: [for (var i = 0; i < size; i++) cevap(i, 'soru-$i')],
        ),
      );
      expect(recorder.selects, hasLength(1), reason: '$size soru');
      // Tur, cevaplar, giden kutusu ve rozet işareti.
      expect(recorder.writes, 4, reason: '$size soru');
    }
  });

  test('kayıttan sonraki rozet değerlendirmesi geçmişin boyuyla '
      'artmaz', () async {
    final counts = <int>[];
    for (final size in [8, 60]) {
      await open(size);
      recorder.selects.clear();
      await BadgeAwarder(
        stats: rounds,
        badges: badges,
      ).awardAfter(largeHistoryRound(0, profileId: me), groupOf: groupOf);
      counts.add(recorder.selects.length);
      expect(fullScans(await plans()), isEmpty);
    }
    expect(counts.toSet(), hasLength(1), reason: '$counts');
  });
}
