import 'package:drift/drift.dart' show Value;
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:ilim_offline_data/src/user/user_database.dart'
    show AppMetaCompanion, BadgesCompanion;
import 'package:test/test.dart';

import 'user_support.dart';

void main() {
  late UserDatabase database;
  late FakeClock clock;
  late DriftProfileRepository profiles;

  setUp(() {
    database = memoryUserDatabase();
    clock = FakeClock();
    profiles = DriftProfileRepository(database, clock: clock);
  });

  Future<Profile> create(String name, {int age = 9}) =>
      profiles.create(name: name, age: age, avatarId: 'kukla-avatar');

  test('profil oluşturur ve okur', () async {
    expect(await profiles.all(), isEmpty);
    expect(await profiles.lastUsed(), isNull);

    final created = await profiles.create(
      name: 'Kukla',
      age: 9,
      avatarId: 'kukla-avatar',
      themeChoice: ThemeChoice.cam,
    );

    expect(
      created,
      Profile(
        id: created.id,
        name: 'Kukla',
        age: 9,
        avatarId: 'kukla-avatar',
        createdAt: clock.time,
        lastUsedAt: clock.time,
        themeChoice: ThemeChoice.cam,
      ),
    );
    expect(await profiles.byId(created.id), created);
    expect(await profiles.all(), [created]);
    expect(await profiles.byId(created.id + 1), isNull);
    final row = await database.select(database.profiles).getSingle();
    expect(row.level, AgeLevel.filiz.name);
    expect(row.themeMode, 'cam');
  });

  test('günceller; oluşturulma ve son kullanım anı değişmez', () async {
    final created = await create('Kukla');
    clock.advance();
    await profiles.markUsed(created.id);
    final used = (await profiles.byId(created.id))!.lastUsedAt;
    clock.advance();

    // Eski kopyayla (oluşturulma anındaki lastUsedAt) güncellenir.
    await profiles.update(
      created.copyWith(
        name: 'Yeni Kukla',
        age: 16,
        avatarId: 'baska',
        themeChoice: ThemeChoice.modern,
      ),
    );

    final updated = (await profiles.byId(created.id))!;
    expect(updated.name, 'Yeni Kukla');
    expect(updated.level, AgeLevel.yetiskin);
    expect(updated.avatarId, 'baska');
    expect(updated.themeChoice, ThemeChoice.modern);
    expect(updated.createdAt, created.createdAt);
    expect(updated.lastUsedAt, used);
    expect(updated.lastUsedAt, isNot(created.lastUsedAt));
    final row = await database.select(database.profiles).getSingle();
    expect(row.level, AgeLevel.yetiskin.name);
  });

  test('markUsed son kullanılanı değiştirir', () async {
    final first = await create('Bir');
    clock.advance();
    final second = await create('İki');
    expect((await profiles.lastUsed())!.id, second.id);

    clock.advance();
    await profiles.markUsed(first.id);

    expect((await profiles.lastUsed())!.id, first.id);
    expect((await profiles.byId(first.id))!.lastUsedAt, clock.time);
  });

  test('silinen profilin kimliği yeniden kullanılmaz', () async {
    final first = await create('Bir');
    await profiles.delete(first.id);

    expect((await create('İki')).id, greaterThan(first.id));
  });

  test('yaş düzenlenince seviye de güncellenir (1–3 yaş fidan)', () async {
    final created = await create('Kukla', age: 16);
    for (final (age, level) in [
      (2, AgeLevel.fidan),
      (8, AgeLevel.filiz),
      (12, AgeLevel.genc),
      (40, AgeLevel.yetiskin),
    ]) {
      await profiles.update(created.copyWith(age: age));
      expect((await profiles.byId(created.id))!.level, level, reason: '$age');
      final row = await database.select(database.profiles).getSingle();
      expect(row.level, level.name, reason: '$age');
    }
  });

  test(
    'ayar kaydı yoksa null (ilk kullanım); kaydedilen geri okunur',
    () async {
      final profile = await create('Kukla');
      expect(await profiles.settingsFor(profile.id), isNull);
      expect(await profiles.settingsFor(profile.id + 99), isNull);

      final settings = ProfileSettings(
        topics: SelectedTopics(const ['kukla.ilk', 'ornek.iki']),
        difficulty: Difficulty.mixed,
        count: 25,
        mode: QuizMode.untimed,
        penalty: true,
        remember: false,
      );
      await profiles.saveSettings(profile.id, ProfileSettings(count: 15));
      await profiles.saveSettings(profile.id, settings);

      expect(await profiles.settingsFor(profile.id), settings);
      expect(await rowCount(database, 'profile_settings'), 1);
    },
  );

  test('hatırla tercihi profil başınadır ve kapalıyken de kalır', () async {
    final rules = AgeRules.forAge(9);
    final first = await create('Bir');
    final second = await create('İki');

    // Birinci profil: önce hatırla açık 30 soru, sonra hatırla kapalı.
    await profiles.saveSettings(
      first.id,
      SettingsPolicy.toPersist(
        current: ProfileSettings(count: 30),
        rules: rules,
        stored: await profiles.settingsFor(first.id),
      ),
    );
    await profiles.saveSettings(
      first.id,
      SettingsPolicy.toPersist(
        current: ProfileSettings(count: 45, remember: false),
        rules: rules,
        stored: await profiles.settingsFor(first.id),
      ),
    );
    // İkinci profil: hatırla açık 20 soru.
    await profiles.saveSettings(
      second.id,
      SettingsPolicy.toPersist(
        current: ProfileSettings(count: 20),
        rules: rules,
        stored: await profiles.settingsFor(second.id),
      ),
    );

    final storedFirst = await profiles.settingsFor(first.id);
    final storedSecond = await profiles.settingsFor(second.id);
    // Kapalı tercih yazıldı; yarışma ayarı son "açık" kayıttaki gibi kaldı.
    expect(storedFirst, ProfileSettings(count: 30, remember: false));
    expect(storedSecond, ProfileSettings(count: 20));
    // Oturum başı: birinci varsayılanlarla ve hatırla kapalı gelir;
    // ikinci kendi kaydıyla gelir.
    expect(
      SettingsPolicy.initialFor(rules: rules, stored: storedFirst),
      ProfileSettings(remember: false),
    );
    expect(
      SettingsPolicy.initialFor(rules: rules, stored: storedSecond),
      ProfileSettings(count: 20),
    );
  });

  test('olmayan profile ayar kaydedilemez', () async {
    await expectLater(
      profiles.saveSettings(42, ProfileSettings()),
      throwsA(anything),
    );
    expect(await rowCount(database, 'profile_settings'), 0);
  });

  test('profil silinince bütün verisi silinir, diğerinki kalır', () async {
    final rounds = DriftRoundRepository(database, clock: clock);
    final deleted = await create('Silinecek');
    final kept = await create('Kalacak');
    for (final (index, profile) in [deleted, kept].indexed) {
      await profiles.saveSettings(profile.id, ProfileSettings(count: 20));
      await rounds.saveFinished(
        sampleRound(profileId: profile.id, runId: 'tur-$index'),
      );
      await database
          .into(database.badges)
          .insert(
            BadgesCompanion.insert(
              profileId: profile.id,
              badgeId: 'kukla-rozet',
              detail: const Value('kukla'),
              runId: Value('tur-$index'),
              earnedAt: 0,
            ),
          );
    }
    await database
        .into(database.appMeta)
        .insert(AppMetaCompanion.insert(key: 'kukla', value: '1'));

    await profiles.delete(deleted.id);

    for (final table in ['profiles', 'profile_settings', 'rounds', 'badges']) {
      expect(await rowCount(database, table), 1, reason: table);
    }
    expect(await rowCount(database, 'round_answers'), 3);
    expect(await rowCount(database, 'outbox'), 1);
    expect(await rowCount(database, 'app_meta'), 1);
    final outbox = await database.select(database.outbox).getSingle();
    expect(outbox.profileId, kept.id);
    expect(outbox.sentAt, isNull);
    expect(await rounds.byRunId('tur-0'), isNull);
    expect(await rounds.byRunId('tur-1'), isNotNull);
  });

  test(
    'görünüm tercihleri profil başınadır, kalıcıdır ve profille silinir',
    () async {
      final first = await create('Bir');
      final second = await create('İki');
      expect(first.appearance, const AppearancePrefs());

      const prefs = AppearancePrefs(
        camAppearance: CamAppearance.day,
        textScale: 1.7,
        reduceMotion: true,
        reduceTransparency: true,
      );
      await profiles.update(first.copyWith(appearance: prefs));

      expect((await profiles.byId(first.id))!.appearance, prefs);
      expect(
        (await profiles.byId(second.id))!.appearance,
        const AppearancePrefs(),
      );
      // Yeniden açılış: aynı veritabanından yeni depo.
      final reopened = DriftProfileRepository(database, clock: clock);
      expect((await reopened.byId(first.id))!.appearance, prefs);
      expect((await reopened.all()).first.appearance, prefs);

      await profiles.delete(first.id);
      final left = await database.select(database.profiles).get();
      expect([for (final row in left) row.id], [second.id]);
      expect(left.single.textScale, 1.0);
    },
  );
}
