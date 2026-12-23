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
    // `update` avatarı değiştirmez (B6-C1): yalnız create ve
    // updateAvatarIfUnchanged yazar. Çağıran 'baska' verse de kayıt korunur.
    expect(updated.avatarId, 'kukla-avatar');
    expect(updated.themeChoice, ThemeChoice.modern);
    expect(updated.createdAt, created.createdAt);
    expect(updated.lastUsedAt, used);
    expect(updated.lastUsedAt, isNot(created.lastUsedAt));
    final row = await database.select(database.profiles).getSingle();
    expect(row.level, AgeLevel.yetiskin.name);
  });

  group('ses, sesli okuma ve kontrast tercihleri (şema v6)', () {
    const custom = SoundPrefs(
      muted: true,
      sfxEnabled: false,
      sfxCorrect: false,
      sfxWrong: false,
      sfxTap: true,
      sfxStreak: false,
      sfxBadge: false,
      sfxRoundEnd: false,
      sfxVolume: 12,
      background: BackgroundSound.softTone,
      backgroundVolume: 67,
      readAloud: false,
      haptics: false,
      instrumentFree: true,
    );

    test('yeni profil varsayılan tercihlerle gelir (okuma NULL)', () async {
      final created = await create('Kukla');
      expect(created.sound, const SoundPrefs());
      expect(created.appearance.highContrast, isFalse);
      final row = await database.select(database.profiles).getSingle();
      expect(row.soundMuted, isFalse);
      expect(row.sfxEnabled, isTrue);
      expect(row.sfxCorrect, isTrue);
      expect(row.sfxWrong, isTrue);
      expect(row.sfxTap, isTrue);
      expect(row.sfxStreak, isTrue);
      expect(row.sfxBadge, isTrue);
      expect(row.sfxRoundEnd, isTrue);
      expect(row.sfxVolume, 80);
      expect(row.backgroundSound, 'off');
      expect(row.backgroundVolume, 35);
      expect(row.readAloud, isNull);
      expect(row.haptics, isTrue);
      expect(row.instrumentFree, isFalse);
      expect(row.highContrast, isFalse);
    });

    test('gidiş-dönüş: her alan kalıcıdır', () async {
      final created = await create('Kukla');
      final saved = created.copyWith(
        sound: custom,
        appearance: created.appearance.copyWith(highContrast: true),
      );
      await profiles.update(saved);

      final read = (await profiles.byId(created.id))!;
      expect(read.sound, custom);
      expect(read.appearance.highContrast, isTrue);
      expect(read, saved);
      final row = await database.select(database.profiles).getSingle();
      expect(row.backgroundSound, 'soft_tone');
      expect(row.readAloud, isFalse);
    });

    for (final value in <bool?>[null, true, false]) {
      test(
        'read_aloud=$value gidiş-dönüş yapar; NULL yaş varsayılanıdır',
        () async {
          final created = await create('Kukla', age: 5);
          // Önce açık bir değer yaz, sonra hedef değeri: NULL'a dönüş de dahil.
          await profiles.update(
            created.copyWith(sound: const SoundPrefs(readAloud: true)),
          );
          await profiles.update(
            created.copyWith(sound: SoundPrefs(readAloud: value)),
          );

          final read = (await profiles.byId(created.id))!;
          expect(read.sound.readAloud, value);
          final row = await database.select(database.profiles).getSingle();
          expect(row.readAloud, value);
          expect(
            SoundRules.effectiveReadAloud(read.sound, read.age),
            value ?? true,
          );
        },
      );
    }

    test('7+ yaşta NULL kapalı, kullanıcı açınca kalıcı', () async {
      final created = await create('Kukla', age: 9);
      expect(
        SoundRules.effectiveReadAloud(created.sound, created.age),
        isFalse,
      );
      await profiles.update(
        created.copyWith(sound: const SoundPrefs(readAloud: true)),
      );
      final read = (await profiles.byId(created.id))!;
      expect(SoundRules.effectiveReadAloud(read.sound, read.age), isTrue);
    });

    test('genel susturma alt tercihleri silmez', () async {
      final created = await create('Kukla');
      final tuned = created.sound.copyWith(
        sfxTap: true,
        sfxVolume: 40,
        background: BackgroundSound.nature,
      );
      await profiles.update(
        created.copyWith(sound: tuned.copyWith(muted: true)),
      );
      var read = (await profiles.byId(created.id))!;
      expect(read.sound.muted, isTrue);
      expect(read.sound.copyWith(muted: false), tuned);

      await profiles.update(
        read.copyWith(sound: read.sound.copyWith(muted: false)),
      );
      read = (await profiles.byId(created.id))!;
      expect(read.sound, tuned);
    });

    test('bilinmeyen background_sound off okunur', () async {
      final created = await create('Kukla');
      for (final bad in ['rain', '', 'softTone', 'NATURE']) {
        await database.customStatement(
          'UPDATE profiles SET background_sound = ? WHERE id = ?',
          [bad, created.id],
        );
        expect(
          (await profiles.byId(created.id))!.sound.background,
          BackgroundSound.off,
          reason: bad,
        );
      }
      await database.customStatement(
        "UPDATE profiles SET background_sound = 'nature' WHERE id = ?",
        [created.id],
      );
      expect(
        (await profiles.byId(created.id))!.sound.background,
        BackgroundSound.nature,
      );
    });

    test('ses düzeyi yazılırken ve okunurken 0–100 aralığına oturur', () async {
      final created = await create('Kukla');
      await profiles.update(
        created.copyWith(
          sound: const SoundPrefs(sfxVolume: 250, backgroundVolume: -30),
        ),
      );
      final row = await database.select(database.profiles).getSingle();
      expect(row.sfxVolume, 100);
      expect(row.backgroundVolume, 0);

      await database.customStatement(
        'UPDATE profiles SET sfx_volume = -5, background_volume = 900 '
        'WHERE id = ?',
        [created.id],
      );
      final read = (await profiles.byId(created.id))!;
      expect(read.sound.sfxVolume, 0);
      expect(read.sound.backgroundVolume, 100);
    });

    test('tercihler profil başınadır ve silinince gider', () async {
      final first = await create('Bir');
      final second = await create('İki');
      await profiles.update(first.copyWith(sound: custom));

      expect((await profiles.byId(first.id))!.sound, custom);
      expect((await profiles.byId(second.id))!.sound, const SoundPrefs());

      await profiles.delete(first.id);
      expect(await profiles.byId(first.id), isNull);
      expect((await profiles.byId(second.id))!.sound, const SoundPrefs());
    });

    test('tercihler giden kutusuna yazılmaz', () async {
      final created = await create('Kukla');
      await profiles.update(created.copyWith(sound: custom));
      expect(await rowCount(database, 'outbox'), 0);
    });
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
    // Cihaz anahtarı ve kalan turun rozet işareti (rozet verilmedi); profil
    // silme ikisine de dokunmaz.
    final meta = await database.select(database.appMeta).get();
    expect(
      {for (final row in meta) row.key: row.value},
      {'kukla': '1', badgesPendingKey: 'tur-1'},
    );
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
