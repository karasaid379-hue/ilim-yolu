import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

ProviderContainer _container({
  Profile? profile,
  FakeProfiles? profiles,
  FakeRounds? rounds,
  FakeDeviceSettings? device,
}) {
  final container = ProviderContainer(
    overrides: [
      profileRepositoryProvider.overrideWithValue(
        profiles ?? FakeProfiles(profiles: [?profile]),
      ),
      roundRepositoryProvider.overrideWithValue(rounds ?? FakeRounds()),
      roundStatsRepositoryProvider.overrideWithValue(rounds ?? FakeRounds()),
      mistakeRepositoryProvider.overrideWithValue(FakeMistakes(FakeRounds())),
      questionRepositoryProvider.overrideWithValue(FakeQuestions()),
      contentRepositoryProvider.overrideWithValue(FakeContent(sampleCatalog())),
      deviceSettingsRepositoryProvider.overrideWithValue(
        device ?? FakeDeviceSettings(),
      ),
      initialProfileProvider.overrideWithValue(profile),
      clockProvider.overrideWithValue(() => testNow),
    ],
  );
  addTearDown(container.dispose);
  // Test ortamında platform açık renklidir; gece varsayılan alınır.
  container.read(platformBrightnessProvider.notifier).update(Brightness.dark);
  return container;
}

IyPalette _palette(ProviderContainer c) =>
    c.read(themeDataProvider).extension<IyColors>()!.palette;

void main() {
  group('tema', () {
    test('profil yokken Cam', () {
      expect(_palette(_container()), IyPalette.camNight);
    });

    test('yaşa göre tema', () {
      for (final (age, palette) in [
        (2, IyPalette.oyun),
        (14, IyPalette.oyun),
        (15, IyPalette.camNight),
        (29, IyPalette.camNight),
        (30, IyPalette.modern),
      ]) {
        expect(
          _palette(_container(profile: sampleProfile(age: age))),
          palette,
          reason: '$age',
        );
      }
    });

    test('tema tercihi yaşın önüne geçer', () {
      final profile = Profile(
        id: 1,
        name: 'Kukla',
        age: 8,
        avatarId: 'dede',
        createdAt: DateTime.utc(2026),
        lastUsedAt: DateTime.utc(2026),
        themeChoice: ThemeChoice.modern,
      );
      expect(_palette(_container(profile: profile)), IyPalette.modern);
    });

    test('Cam, platform parlaklığına göre gece ya da gündüz', () {
      final c = _container(profile: sampleProfile(age: 20));
      c.read(platformBrightnessProvider.notifier).update(Brightness.light);
      expect(_palette(c), IyPalette.camDay);
      c.read(platformBrightnessProvider.notifier).update(Brightness.dark);
      expect(_palette(c), IyPalette.camNight);
    });
  });

  test('görsel kalite tercihi cihaz ayarına yazılır (K15)', () async {
    final device = FakeDeviceSettings();
    final c = _container(device: device);
    // Kayıt yoksa Otomatik; öğrenilmiş kademe yoksa Dengeli.
    expect(
      await c.read(visualQualityPreferenceProvider.future),
      VisualQualityPreference.auto,
    );
    await c.read(autoVisualQualityProvider.future);
    expect(c.read(visualQualityProvider), VisualQuality.balanced);

    await c
        .read(visualQualityPreferenceProvider.notifier)
        .set(VisualQualityPreference.batterySaver);
    expect(device.preference, VisualQualityPreference.batterySaver);
    expect(c.read(visualQualityProvider), VisualQuality.batterySaver);
  });

  test('Otomatik öğrenilmiş kademeden başlar', () async {
    final device = FakeDeviceSettings()..autoQuality = VisualQuality.high;
    final c = _container(device: device);
    await c.read(visualQualityPreferenceProvider.future);
    await c.read(autoVisualQualityProvider.future);
    expect(c.read(visualQualityProvider), VisualQuality.high);

    // El ile seçim öğrenilmiş kademeyi geçersiz kılar, silmez.
    await c
        .read(visualQualityPreferenceProvider.notifier)
        .set(VisualQualityPreference.balanced);
    expect(c.read(visualQualityProvider), VisualQuality.balanced);
    expect(device.autoQuality, VisualQuality.high);
  });

  test('Otomatik kare sürelerine göre kademe değiştirir ve kaydeder', () async {
    final device = FakeDeviceSettings();
    final c = _container(device: device);
    await c.read(visualQualityPreferenceProvider.future);
    await c.read(autoVisualQualityProvider.future);
    final policy = c.read(autoQualityPolicyProvider);
    final notifier = c.read(autoVisualQualityProvider.notifier);
    // Isınmadan sonra hızlı kareler.
    var t = Duration.zero;
    for (var i = 0; i < 180 + policy.minSamples(60); i++) {
      t += const Duration(milliseconds: 17);
      notifier.addFrame(
        const FrameSample(buildMicros: 1000, rasterMicros: 2000),
        elapsed: t,
        refreshRate: 60,
      );
    }
    expect(c.read(visualQualityProvider), VisualQuality.high);
    await pumpEventQueue();
    expect(device.autoQuality, VisualQuality.high);
  });

  test('günlük hedef ve seri tur kayıtlarından hesaplanır', () async {
    final c = _container(
      profile: sampleProfile(),
      rounds: FakeRounds(
        times: [
          DateTime(2026, 12, 15, 8).toUtc(),
          DateTime(2026, 12, 14, 22).toUtc(),
        ],
      ),
    );
    expect(
      await c.read(dailyProgressProvider.future),
      const DailyProgress(roundsToday: 1, streakDays: 2),
    );
    expect(
      await _container().read(dailyProgressProvider.future),
      DailyProgress.empty,
    );
  });

  group('etkin profil', () {
    test('oluşturma adı kırpar ve geçersiz adı/yaşı reddeder', () async {
      final profiles = FakeProfiles();
      final c = _container(profiles: profiles);
      final notifier = c.read(activeProfileProvider.notifier);
      await expectLater(
        notifier.create(name: '   ', age: 9, avatar: AvatarId.dede),
        throwsArgumentError,
      );
      await expectLater(
        notifier.create(name: 'Kukla', age: 0, avatar: AvatarId.dede),
        throwsRangeError,
      );
      expect(await profiles.all(), isEmpty);
      final p = await notifier.create(
        name: ' Kukla ',
        age: 9,
        avatar: AvatarId.dede,
      );
      expect(p.name, 'Kukla');
      expect(c.read(activeProfileProvider), p);
      expect(c.read(ageRulesProvider), AgeRules.forAge(9));
    });

    test('profil değişince oturum ayarı o profilin kaydından gelir', () async {
      final a = sampleProfile();
      final b = sampleProfile(id: 2, name: 'Diger', age: 2);
      final profiles = FakeProfiles(profiles: [a, b]);
      profiles.settings[1] = ProfileSettings(count: 35);
      final c = _container(profile: a, profiles: profiles);
      expect(
        await c.read(sessionSettingsProvider.future),
        ProfileSettings(count: 35),
      );
      c.read(roundOverrideProvider.notifier).set(ProfileSettings(count: 50));

      await c
          .read(activeProfileProvider.notifier)
          .select(
            2,
            gate: const ParentGatePassed.forTesting(
              ParentGateAction.switchProfile,
            ),
          );
      expect(
        await c.read(sessionSettingsProvider.future),
        ProfileSettings(mode: QuizMode.untimed),
      );
      expect(c.read(roundOverrideProvider), isNull);
    });

    test('son profil silinince etkin profil kalmaz', () async {
      final a = sampleProfile();
      final profiles = FakeProfiles(profiles: [a]);
      final c = _container(profile: a, profiles: profiles);
      await c.read(activeProfileProvider.notifier).delete(1);
      expect(c.read(activeProfileProvider), isNull);
    });

    test('select: profil bulunamazsa hata, etkin profil değişmez', () async {
      final a = sampleProfile();
      final profiles = FakeProfiles(profiles: [a]);
      final c = _container(profile: a, profiles: profiles);
      await expectLater(
        c
            .read(activeProfileProvider.notifier)
            .select(
              9,
              gate: const ParentGatePassed.forTesting(
                ParentGateAction.switchProfile,
              ),
            ),
        throwsStateError,
      );
      expect(c.read(activeProfileProvider), a);
    });

    test('save beklerken profil değişirse eski profil geri yazılmaz', () async {
      final a = sampleProfile();
      final b = sampleProfile(id: 2, name: 'Nar', age: 8);
      final profiles = FakeProfiles(profiles: [a, b]);
      final c = _container(profile: a, profiles: profiles);
      final notifier = c.read(activeProfileProvider.notifier);
      final hold = Completer<void>();
      var holding = true;
      profiles.beforeById = (id) =>
          holding && id == 1 ? hold.future : Future<void>.value();

      final saving = notifier.save(a.copyWith(name: 'Kukla2'));
      await pumpEventQueue();
      holding = false;
      await notifier.select(
        2,
        gate: const ParentGatePassed.forTesting(ParentGateAction.switchProfile),
      );
      expect(c.read(activeProfileProvider)?.id, 2);
      hold.complete();
      await saving;
      expect(c.read(activeProfileProvider)?.id, 2);
    });
  });

  test('ana ekran planı seviye ve kayıtlı ayarla çözülür', () async {
    final c = _container(profile: sampleProfile(age: 8));
    final plan = await c.read(homeRoundPlanProvider.future);
    expect(plan, isA<RoundPlan>());
    final config = (plan! as RoundPlan).config;
    expect(config.level, AgeLevel.filiz);
    expect(config.agePreset, AgePreset.upToTen);
    expect(await _container().read(homeRoundPlanProvider.future), isNull);
  });

  group('profil işlemleri', () {
    final a = sampleProfile();
    final b = sampleProfile(id: 2, age: 8, name: 'Nar');

    test('save geçersiz ad ve yaşı reddeder, yazmaz', () async {
      final profiles = FakeProfiles(profiles: [a]);
      final c = _container(profile: a, profiles: profiles);
      final notifier = c.read(activeProfileProvider.notifier);
      await expectLater(
        notifier.save(a.copyWith(name: '   ')),
        throwsArgumentError,
      );
      await expectLater(notifier.save(a.copyWith(age: 100)), throwsA(anything));
      expect(await profiles.byId(1), a);
    });

    test(
      'save adı kırpar; etkin olmayan profil etkin profili değiştirmez',
      () async {
        final profiles = FakeProfiles(profiles: [a, b]);
        final c = _container(profile: a, profiles: profiles);
        await c
            .read(activeProfileProvider.notifier)
            .save(b.copyWith(name: ' Su '));
        expect((await profiles.byId(2))!.name, 'Su');
        expect(c.read(activeProfileProvider), a);
      },
    );

    test('etkin olmayan profil silinince etkin profil kalır', () async {
      final profiles = FakeProfiles(profiles: [a, b]);
      final c = _container(profile: a, profiles: profiles);
      await c.read(activeProfileProvider.notifier).delete(2);
      expect(c.read(activeProfileProvider), a);
      expect(await c.read(profileListProvider.future), [a]);
    });

    test('son profil silinince etkin profil yok', () async {
      final profiles = FakeProfiles(profiles: [a]);
      final c = _container(profile: a, profiles: profiles);
      await c.read(activeProfileProvider.notifier).delete(1);
      expect(c.read(activeProfileProvider), isNull);
      expect(await c.read(profileListProvider.future), isEmpty);
    });

    test('profil listesi oluşturulma sırasıyla', () async {
      final later = Profile(
        id: 1,
        name: 'Son',
        age: 30,
        avatarId: 'dede',
        createdAt: DateTime.utc(2026, 12, 9),
        lastUsedAt: DateTime.utc(2026, 12, 9),
      );
      final c = _container(
        profile: later,
        profiles: FakeProfiles(profiles: [later, b]),
      );
      final list = await c.read(profileListProvider.future);
      expect(list.map((p) => p.id), [2, 1]);
    });
  });

  test('kapı mantığı uygulama boyunca tek örnektir', () {
    final c = _container();
    expect(
      c.read(parentGateLogicProvider),
      same(c.read(parentGateLogicProvider)),
    );
    expect(c.read(parentGateProvider), isA<ClosedParentGate>());
  });
}
