/// 5 profil × 5.000 tur üzerinde sorgu süresi ölçümü (A7 Parça 3 madde 6).
///
/// ```bash
/// cd packages/ilim_offline_data
/// dart run tool/buyuk_gecmis_olc.dart [--tekrar 20] [--tur 5000] [--sinir 100]
/// ```
///
/// Uygulamadaki gibi arka plan isolate'inde açılmış bir dosya kullanır. Süre
/// yüke bağlıdır; bu yüzden kapıda koşmaz (kapıdaki `query_plan_test.dart`
/// süreye değil plana ve sorgu sayısına bakar). Sonuç yalnız bu bilgisayarın
/// sayısıdır, telefon sonucu değildir. Bir sorgunun p95'i sınırı aşarsa 1 ile
/// çıkar.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';

import '../test/large_history.dart';
import '../test/stats_support.dart';

int _option(List<String> args, String name, int fallback) {
  final at = args.indexOf(name);
  return at < 0 || at + 1 >= args.length ? fallback : int.parse(args[at + 1]);
}

Future<void> main(List<String> args) async {
  final repeats = _option(args, '--tekrar', 20);
  final perProfile = _option(args, '--tur', 5000);
  final limitMs = _option(args, '--sinir', 100);
  const me = 3;

  final folder = Directory.systemTemp.createTempSync('ilim_olcum_');
  try {
    final file = File.fromUri(folder.uri.resolve(userDbFileName));
    final setup = Stopwatch()..start();
    final answers = await writeLargeHistory(file, roundsPerProfile: perProfile);
    stdout.writeln(
      'Veri: 5 profil × $perProfile tur, $answers cevap, '
      '${(file.lengthSync() / 1e6).toStringAsFixed(1)} MB, '
      '${setup.elapsedMilliseconds} ms\'de yazıldı',
    );

    Future<void> check() => checkUserDatabase(
      file,
      currentVersion: UserDatabase.currentSchemaVersion,
    );

    final database = UserDatabase(NativeDatabase.createInBackground(file));
    // Büyük dosya yazmaya kapalı açılır; uygulamadaki gibi önce denetlenir.
    await database.customSelect('SELECT 1').get();
    if ((await database.runFullCheck()).problem case final problem?) {
      throw StateError('kukla veri denetimden geçmedi: ${problem.name}');
    }
    final rounds = DriftRoundRepository(database);
    final badges = DriftBadgeRepository(database);
    final mistakes = DriftMistakeRepository(database);
    final outbox = DriftOutboxReader(database);
    final now = largeHistoryNow;
    final week = IstanbulWeek.of(now);
    final last = (await rounds.page(me)).last;
    final middle = (
      finishedAt: largeHistoryNow.subtract(
        Duration(minutes: 288 * (perProfile ~/ 2)),
      ),
      runId: '~',
    );
    var saved = 0;

    Future<void> fastest(BoardFilter filter, {bool weekly = false}) async =>
        FastestBoard.rank(
          await rounds.fastestRounds(
            topicIds: filter.groupIds.isEmpty
                ? null
                : {
                    for (final MapEntry(key: topic, value: group)
                        in topicGroups.entries)
                      if (filter.groupIds.contains(group)) topic,
                  },
            since: weekly ? week.start : null,
            until: weekly ? week.end : null,
          ),
          filter: filter,
          now: now,
          groupOf: groupOf,
        );

    final cases = <String, Future<Object?> Function()>{
      'açılış: hızlı sağlık denetimi (ayrı isolate)': check,
      'açılış: son profil': () => DriftProfileRepository(database).lastUsed(),
      'geçmiş: ilk sayfa': () => rounds.page(me),
      'geçmiş: ikinci sayfa': () => rounds.page(
        me,
        before: (finishedAt: last.finishedAt, runId: last.runId),
      ),
      'geçmiş: ortadan bir sayfa': () => rounds.page(me, before: middle),
      'günlük ilerleme': () async => DailyProgress.compute([
        for (final day in await rounds.localDays(me))
          RoundActivity(localDay: day),
      ], today: now),
      'puan toplamı (genel)': rounds.scoreTotals,
      'puan toplamı (hafta)': () =>
          rounds.scoreTotals(since: week.start, until: week.end),
      'sıralama: konu süzgeci': () =>
          rounds.scoreTotals(topicIds: {'kukla.ilk', 'kukla.son'}),
      'sıralama: zorluk süzgeci': () =>
          rounds.scoreTotals(difficulty: DifficultyFilter.hard),
      'sıralama: konu + zorluk': () => rounds.scoreTotals(
        topicIds: {'kukla.ilk', 'kukla.son'},
        difficulty: DifficultyFilter.hard,
      ),
      'sıralama: karışık turlar': () =>
          rounds.scoreTotals(difficulty: DifficultyFilter.mixed),
      'en hızlı (tüm zamanlar)': () => fastest(const BoardFilter()),
      'en hızlı (konu süzgeci)': () =>
          fastest(const BoardFilter(groupIds: {'kukla'})),
      'en hızlı (hafta)': () =>
          fastest(const BoardFilter(period: BoardPeriod.week), weekly: true),
      'konu başarısı / Konu Ustası': () => rounds.topicStats(me),
      'zayıf konular (30 gün)': () => mistakes.weakTopicIds(me, now: now),
      'çözülmemiş yanlışlar': () => mistakes.unresolvedQuestionIds(me),
      'rozet: kazanılanlar': () => badges.earned(me),
      'rozet: süresiz tur sayısı': () => rounds.standardUntimedCount(me),
      'yeni tur: son 5 turun soruları': () => rounds.recentRoundQuestionIds(me),
      'sonuç: tek tur': () => rounds.byRunId('olcum-$me-000100'),
      'giden kutusu: ilk 100': outbox.pending,
      'tur kaydet (10 soru)': () => rounds.saveFinished(
        _withId(largeHistoryRound(4, profileId: me), 'yeni-${saved++}'),
      ),
      'rozet değerlendirme (kayıttan sonra)': () => BadgeAwarder(
        stats: rounds,
        badges: badges,
      ).awardAfter(largeHistoryRound(0, profileId: me), groupOf: groupOf),
    };

    var failed = false;
    stdout.writeln(
      '| Sorgu | p50 (ms) | p95 (ms) | en çok (ms) |\n|---|---|---|---|',
    );
    for (final MapEntry(key: name, value: run) in cases.entries) {
      await run(); // ısınma: önbellek ve hazır deyim
      final times = <int>[];
      for (var i = 0; i < repeats; i++) {
        final watch = Stopwatch()..start();
        await run();
        times.add(watch.elapsedMicroseconds);
      }
      times.sort();
      double ms(double p) =>
          times[((p * times.length).ceil() - 1).clamp(0, times.length - 1)] /
          1000;
      final p95 = ms(0.95);
      final over = p95 >= limitMs;
      failed = failed || over;
      stdout.writeln(
        '| $name | ${ms(0.5).toStringAsFixed(1)} | ${p95.toStringAsFixed(1)}'
        '${over ? ' (SINIR AŞILDI)' : ''} | ${ms(1).toStringAsFixed(1)} |',
      );
    }
    // Sorgu değildir ve ilk kareden sonra ayrı isolate'te koşar; sınıra
    // girmez.
    final full = <int>[];
    for (var i = 0; i < 3; i++) {
      final watch = Stopwatch()..start();
      await checkWholeUserDatabase(file);
      full.add(watch.elapsedMilliseconds);
    }
    stdout.writeln('Tam quick_check (arka planda): ${full.join(', ')} ms');
    await database.close();
    stdout.writeln('Toplam ${setup.elapsed.inSeconds} sn; yineleme $repeats.');
    if (failed) exitCode = 1;
  } finally {
    folder.deleteSync(recursive: true);
  }
}

FinishedRound _withId(FinishedRound round, String runId) => tur(
  runId,
  profileId: round.profileId,
  finishedAt: largeHistoryNow,
  answers: round.answers.take(10).toList(),
);
