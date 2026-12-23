/// Artımlı rozet değerlendirmesi (gerçek SQL sayaçları) = baştan oynatma.
library;

import 'package:drift/native.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'stats_support.dart';

typedef _Row = (int, BadgeId, String, String, DateTime);

void main() {
  final now = DateTime.utc(2026, 12, 16, 12);
  late UserDatabase database;
  late DriftRoundRepository rounds;
  late DriftBadgeRepository badges;
  late BadgeAwarder awarder;
  late List<int> profileIds;

  setUp(() async {
    database = UserDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    rounds = DriftRoundRepository(database);
    badges = DriftBadgeRepository(database);
    awarder = BadgeAwarder(stats: rounds, badges: badges);
    // Artımlı değerlendirme geri tarama tamamlandıktan sonra çalışır.
    await database.customStatement(
      "INSERT INTO app_meta (key, value) VALUES ('$a5BackfillKey', '1')",
    );
    final profiles = DriftProfileRepository(database);
    profileIds = [
      (await profiles.create(name: 'Kukla', age: 30, avatarId: 'a')).id,
      (await profiles.create(name: 'Örnek', age: 9, avatarId: 'a')).id,
    ];
  });

  test('geri tarama beklerken artımlı rozet verilmez', () async {
    await badges.markHistoryIncomplete();
    final round = tur('ilk', profileId: profileIds.first, finishedAt: now);
    await rounds.saveFinished(round);

    final awarded = await awarder.awardAfter(round, groupOf: (_) => null);

    expect(awarded, isEmpty);
    expect(await badges.earned(profileIds.first), isEmpty);
  });

  for (final seed in [1, 2, 3]) {
    test('karışık geçmiş (tohum $seed): artımlı = geri tarama', () async {
      final history =
          [
            ...randomHistory(seed, profileIds: profileIds, now: now),
            // Konu Ustası kesin oluşsun: 60 farklı soru, hepsi doğru.
            for (var n = 0; n < 6; n++)
              tur(
                'usta-$n',
                profileId: profileIds.first,
                finishedAt: now.add(Duration(hours: n)),
                answers: [
                  for (var i = 0; i < 10; i++)
                    cevap(i, 'usta-$n-$i', topicId: 'deneme.uc'),
                ],
              ),
            // Sabırlı Okuyucu kesin oluşsun.
            for (var n = 0; n < 10; n++)
              tur(
                'sabir-$n',
                profileId: profileIds.first,
                finishedAt: now.add(Duration(hours: n)),
                mode: QuizMode.untimed,
              ),
          ]..sort((a, b) {
            final byTime = a.finishedAt.compareTo(b.finishedAt);
            return byTime != 0 ? byTime : a.runId.compareTo(b.runId);
          });

      for (final round in history) {
        await rounds.saveFinished(round);
        await awarder.awardAfter(round, groupOf: groupOf);
      }

      final expected = <_Row>{
        for (final id in profileIds)
          for (final MapEntry(key: (badge, detail), value: award)
              in BadgeRules.firstEarned(
                await rounds.datedRounds(id),
                profileId: id,
                groupOf: groupOf,
              ).entries)
            (id, badge, detail, award.runId, award.at),
      };
      final actual = <_Row>{
        for (final id in profileIds)
          for (final badge in await badges.earned(id))
            (
              badge.profileId,
              badge.id,
              badge.detail,
              badge.runId,
              badge.earnedAt,
            ),
      };
      expect(actual, expected);
      expect({for (final row in actual) row.$2}, BadgeId.values.toSet());

      // Aynı turla yeniden değerlendirme bir şey yazmaz.
      expect(await awarder.awardAfter(history.last, groupOf: groupOf), isEmpty);

      for (final id in profileIds) {
        expect(
          await rounds.standardUntimedCount(id),
          history
              .where((r) => r.profileId == id)
              .where(RoundRules.isStandardUntimed)
              .length,
        );
      }
    });
  }
}
