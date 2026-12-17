import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  group('SoundPrefs', () {
    test('varsayılanlar docs/07 ayar tablosuna uyar', () {
      const prefs = SoundPrefs();
      expect(prefs.muted, isFalse);
      expect(prefs.sfxEnabled, isTrue);
      expect(prefs.sfxCorrect, isTrue);
      expect(prefs.sfxWrong, isTrue);
      expect(prefs.sfxTap, isFalse, reason: 'düğme sesi varsayılan kapalı');
      expect(prefs.sfxStreak, isTrue);
      expect(prefs.sfxBadge, isTrue);
      expect(prefs.sfxRoundEnd, isTrue);
      expect(prefs.sfxVolume, 80);
      expect(prefs.background, BackgroundSound.off);
      expect(prefs.backgroundVolume, 35);
      expect(prefs.readAloud, isNull);
      expect(prefs.haptics, isTrue);
      expect(prefs.instrumentFree, isFalse);
    });

    test('değer eşitliği, hashCode ve copyWith her alanı değiştirir', () {
      const base = SoundPrefs();
      expect(base.copyWith(), base);
      expect(base.copyWith().hashCode, base.hashCode);
      final variants = <SoundPrefs>[
        base.copyWith(muted: true),
        base.copyWith(sfxEnabled: false),
        base.copyWith(sfxCorrect: false),
        base.copyWith(sfxWrong: false),
        base.copyWith(sfxTap: true),
        base.copyWith(sfxStreak: false),
        base.copyWith(sfxBadge: false),
        base.copyWith(sfxRoundEnd: false),
        base.copyWith(sfxVolume: 10),
        base.copyWith(background: BackgroundSound.nature),
        base.copyWith(backgroundVolume: 5),
        base.copyWith(readAloud: true),
        base.copyWith(haptics: false),
        base.copyWith(instrumentFree: true),
      ];
      for (final variant in variants) {
        expect(variant, isNot(base));
        expect(variant.hashCode, isNot(base.hashCode));
      }
      expect(variants.toSet(), hasLength(variants.length));
    });

    test(
      'copyWith: readAloud null yaş varsayılanına ancak sıfırlamayla döner',
      () {
        final on = const SoundPrefs().copyWith(readAloud: true);
        expect(on.readAloud, isTrue);
        expect(on.copyWith(muted: true).readAloud, isTrue);
        expect(on.copyWith(readAloud: false).readAloud, isFalse);
        expect(on.copyWith(resetReadAloud: true).readAloud, isNull);
      },
    );

    test('toString kişisel veri taşımaz ve özet verir', () {
      expect(const SoundPrefs().toString(), contains('SoundPrefs'));
    });

    test('Profile varsayılan ses tercihini taşır ve copyWith değiştirir', () {
      final profile = Profile(
        id: 1,
        name: 'Ad',
        age: 8,
        avatarId: 'a',
        createdAt: DateTime.utc(2026),
        lastUsedAt: DateTime.utc(2026),
      );
      expect(profile.sound, const SoundPrefs());
      final changed = profile.copyWith(sound: const SoundPrefs(muted: true));
      expect(changed.sound.muted, isTrue);
      expect(changed, isNot(profile));
      expect(changed.copyWith(name: 'Yeni').sound.muted, isTrue);
    });
  });

  group('BackgroundSound', () {
    test('saklama adları', () {
      expect(BackgroundSound.off.storageName, 'off');
      expect(BackgroundSound.nature.storageName, 'nature');
      expect(BackgroundSound.softTone.storageName, 'soft_tone');
    });

    test('bilinen adlar gidiş-dönüş yapar', () {
      for (final value in BackgroundSound.values) {
        expect(BackgroundSound.fromStorageName(value.storageName), value);
      }
    });

    test('bilinmeyen, boş ve null değer off sayılır', () {
      for (final bad in <String?>[null, '', 'rain', 'softTone', 'NATURE']) {
        expect(BackgroundSound.fromStorageName(bad), BackgroundSound.off);
      }
    });
  });

  group('SoundRules ses düzeyi', () {
    test('varsayılan sabitler', () {
      expect(SoundRules.defaultSfxVolume, 80);
      expect(SoundRules.defaultBackgroundVolume, 35);
    });

    test('0–100 aralığına oturur ve yuvarlanır', () {
      int n(num v) => SoundRules.normalizeVolume(v, fallback: 7);
      expect(n(0), 0);
      expect(n(100), 100);
      expect(n(55), 55);
      expect(n(-1), 0);
      expect(n(-1000), 0);
      expect(n(101), 100);
      expect(n(1e9), 100);
      expect(n(54.4), 54);
      expect(n(54.5), 55);
      expect(n(double.infinity), 100);
      expect(n(double.negativeInfinity), 0);
    });

    test('NaN yedek değere düşer', () {
      expect(SoundRules.normalizeVolume(double.nan, fallback: 7), 7);
      expect(SoundRules.normalizeSfxVolume(double.nan), 80);
      expect(SoundRules.normalizeBackgroundVolume(double.nan), 35);
      expect(SoundRules.normalizeSfxVolume(120), 100);
      expect(SoundRules.normalizeBackgroundVolume(-3), 0);
    });

    test('motor karşılığı 0.0–1.0', () {
      expect(SoundRules.volumeFraction(0), 0);
      expect(SoundRules.volumeFraction(80), 0.8);
      expect(SoundRules.volumeFraction(100), 1);
      expect(SoundRules.volumeFraction(250), 1);
      expect(SoundRules.volumeFraction(-5), 0);
    });
  });

  group('SoundRules.effectAudible: genel susturma, ana ve alt anahtar', () {
    // Her kategorinin kendi anahtarını kapatan tercih.
    SoundPrefs off(SoundCategory category) => switch (category) {
      SoundCategory.correct => const SoundPrefs(sfxCorrect: false),
      SoundCategory.wrong => const SoundPrefs(sfxWrong: false),
      SoundCategory.tap => const SoundPrefs(sfxTap: false),
      SoundCategory.streak => const SoundPrefs(sfxStreak: false),
      SoundCategory.badge => const SoundPrefs(sfxBadge: false),
      SoundCategory.roundEnd => const SoundPrefs(sfxRoundEnd: false),
      SoundCategory.flow => const SoundPrefs(),
    };
    // Her kategorinin kendi anahtarını açan tercih (ötekiler kapalı).
    SoundPrefs onlyThis(SoundCategory category) => SoundPrefs(
      sfxCorrect: category == SoundCategory.correct,
      sfxWrong: category == SoundCategory.wrong,
      sfxTap: category == SoundCategory.tap,
      sfxStreak: category == SoundCategory.streak,
      sfxBadge: category == SoundCategory.badge,
      sfxRoundEnd: category == SoundCategory.roundEnd,
    );

    test('varsayılan: yalnız düğme sesi sessiz', () {
      const prefs = SoundPrefs();
      for (final category in SoundCategory.values) {
        expect(
          SoundRules.effectAudible(prefs, category),
          category != SoundCategory.tap,
          reason: category.name,
        );
      }
    });

    for (final category in SoundCategory.values) {
      group(category.name, () {
        test('alt anahtar kapalıysa susar (flow\'un alt anahtarı yok)', () {
          expect(
            SoundRules.effectAudible(off(category), category),
            category == SoundCategory.flow,
          );
        });

        test('yalnız kendi alt anahtarı açıkken çalar', () {
          final prefs = onlyThis(category);
          for (final other in SoundCategory.values) {
            final expected = other == category || other == SoundCategory.flow;
            expect(
              SoundRules.effectAudible(prefs, other),
              expected,
              reason: '${category.name} açık, ${other.name} sorgusu',
            );
          }
        });

        test('ana anahtar kapalıyken alt anahtar açık olsa da susar', () {
          final prefs = onlyThis(category).copyWith(sfxEnabled: false);
          expect(SoundRules.effectAudible(prefs, category), isFalse);
        });

        test('genel susturma her şeyi susturur, tercihleri silmez', () {
          final prefs = onlyThis(category);
          final muted = prefs.copyWith(muted: true);
          expect(SoundRules.effectAudible(muted, category), isFalse);
          expect(muted.sfxCorrect, prefs.sfxCorrect);
          expect(muted.sfxTap, prefs.sfxTap);
          expect(muted.sfxVolume, prefs.sfxVolume);
          // Geri açılınca önceki tercihler aynen geçerli.
          final restored = muted.copyWith(muted: false);
          expect(restored, prefs);
          expect(
            SoundRules.effectAudible(restored, category),
            SoundRules.effectAudible(prefs, category),
          );
        });
      });
    }

    test('categoryEnabled ana anahtara ve susturmaya bakmaz', () {
      const prefs = SoundPrefs(muted: true, sfxEnabled: false, sfxTap: true);
      expect(SoundRules.categoryEnabled(prefs, SoundCategory.tap), isTrue);
      expect(SoundRules.categoryEnabled(prefs, SoundCategory.correct), isTrue);
      expect(SoundRules.categoryEnabled(prefs, SoundCategory.flow), isTrue);
    });
  });

  group('SoundRules.backgroundAudible', () {
    test('kapalıyken sessiz; seçilince çalar', () {
      expect(SoundRules.backgroundAudible(const SoundPrefs()), isFalse);
      for (final value in [BackgroundSound.nature, BackgroundSound.softTone]) {
        expect(
          SoundRules.backgroundAudible(SoundPrefs(background: value)),
          isTrue,
        );
      }
    });

    test('genel susturma arka planı da susturur, seçimi silmez', () {
      const prefs = SoundPrefs(
        background: BackgroundSound.nature,
        backgroundVolume: 20,
      );
      final muted = prefs.copyWith(muted: true);
      expect(SoundRules.backgroundAudible(muted), isFalse);
      expect(muted.background, BackgroundSound.nature);
      expect(muted.backgroundVolume, 20);
      expect(
        SoundRules.backgroundAudible(muted.copyWith(muted: false)),
        isTrue,
      );
    });

    test('efekt ana anahtarı arka planı etkilemez', () {
      const prefs = SoundPrefs(
        sfxEnabled: false,
        background: BackgroundSound.softTone,
      );
      expect(SoundRules.backgroundAudible(prefs), isTrue);
    });

    test('ekran okuyucu açıkken arka plan çalmaz', () {
      const prefs = SoundPrefs(background: BackgroundSound.nature);
      expect(SoundRules.backgroundAudible(prefs, screenReader: true), isFalse);
      expect(SoundRules.backgroundAudible(prefs), isTrue);
    });
  });

  group('SoundRules.effectiveReadAloud: seçim yoksa yaş varsayılanı', () {
    test('yaş tablosu (seçim null)', () {
      const prefs = SoundPrefs();
      for (var age = 1; age <= 99; age++) {
        expect(
          SoundRules.effectiveReadAloud(prefs, age),
          age <= 6,
          reason: 'yaş $age',
        );
      }
    });

    test('kullanıcı seçimi yaş varsayılanını ezer ve kalıcıdır', () {
      for (final age in [1, 3, 4, 6, 7, 10, 11, 15, 40, 99]) {
        expect(
          SoundRules.effectiveReadAloud(const SoundPrefs(readAloud: true), age),
          isTrue,
          reason: 'yaş $age açık',
        );
        expect(
          SoundRules.effectiveReadAloud(
            const SoundPrefs(readAloud: false),
            age,
          ),
          isFalse,
          reason: 'yaş $age kapalı',
        );
      }
    });

    test('geçersiz yaş RangeError verir (seçim yokken)', () {
      expect(
        () => SoundRules.effectiveReadAloud(const SoundPrefs(), 0),
        throwsRangeError,
      );
      expect(
        () => SoundRules.effectiveReadAloud(const SoundPrefs(), 100),
        throwsRangeError,
      );
    });
  });
}
