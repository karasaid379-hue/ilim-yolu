import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'user_support.dart';

void main() {
  late UserDatabase database;
  late DriftBadgeRepository badges;
  late int first;
  late int second;

  setUp(() async {
    database = memoryUserDatabase();
    badges = DriftBadgeRepository(database);
    final profiles = DriftProfileRepository(database);
    first = (await profiles.create(name: 'Kukla', age: 30, avatarId: 'a')).id;
    second = (await profiles.create(name: 'Örnek', age: 9, avatarId: 'a')).id;
  });

  EarnedBadge badge(
    int profileId,
    BadgeId id, {
    String detail = '',
    String runId = 'tur-1',
    int day = 1,
  }) => (
    profileId: profileId,
    id: id,
    detail: detail,
    runId: runId,
    earnedAt: DateTime.utc(2026, 12, day),
  );

  test('yazar, profil ve tura göre okur', () async {
    final step = badge(first, BadgeId.firstStep);
    final other = badge(second, BadgeId.firstStep, runId: 'tur-2');
    await badges.award([step, other]);

    expect(await badges.earned(first), [step]);
    expect(await badges.earned(second), [other]);
    expect(await badges.byRunId('tur-1'), [step]);
    expect(await badges.byRunId('yok'), isEmpty);
    await badges.award(const []);
  });

  test('üç konu ustalığı ayrı satırdır; mükerrer yazılmaz', () async {
    final masters = [
      for (final (index, group) in ['ilmihal', 'iman', 'siyer'].indexed)
        badge(first, BadgeId.topicMaster, detail: group, day: index + 1),
    ];
    await badges.award(masters);

    // Aynı grup, başka tur ve tarih: ilk kazanım korunur.
    await badges.award([
      badge(
        first,
        BadgeId.topicMaster,
        detail: 'iman',
        runId: 'sonraki',
        day: 9,
      ),
    ]);

    expect(await badges.earned(first), masters);
    expect(await badges.byRunId('sonraki'), isEmpty);
    expect(await rowCount(database, 'badges'), 3);
  });

  test('tanınmayan rozet kodu gösterilmez', () async {
    await database.customStatement(
      'INSERT INTO badges (profile_id, badge_id, earned_at) '
      "VALUES ($first, 'kukla-rozet', 0)",
    );

    expect(await badges.earned(first), isEmpty);
  });
}
