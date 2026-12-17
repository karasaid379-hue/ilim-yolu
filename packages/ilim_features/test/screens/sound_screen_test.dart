import 'dart:ui' show SemanticsAction;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

/// Profil > Ses: her anahtar ve kaydırıcı profil tercihine yazılır ve geri
/// okunur; ana anahtar kapalıyken alt anahtarlar devre dışıdır ama değerleri
/// korunur; sesli okuma yaş varsayılanıyla başlar; Türkçe ses yoksa yardım
/// kartı; iOS notu yalnız iOS'ta; enstrümansız mod arayüzde yoktur.
void main() {
  FakeQuestionReadAloud capableReader() => FakeQuestionReadAloud();

  Future<Harness> open(
    WidgetTester tester, {
    int age = 19,
    SoundPrefs sound = const SoundPrefs(),
    QuestionReadAloud? reader,
    IyPalette palette = IyPalette.camNight,
    FakeProfiles? profiles,
    Profile? profile,
    bool screenReader = false,
    bool highContrast = false,
    double textScale = 1,
    List<Override> overrides = const [],
  }) => pumpApp(
    tester,
    palette: palette,
    textScale: textScale,
    profile: profile ?? sampleProfile(age: age).copyWith(sound: sound),
    profiles: profiles,
    initialLocation: soundPath,
    accessibleNavigation: screenReader,
    highContrast: highContrast,
    overrides: [
      questionReadAloudProvider.overrideWithValue(reader ?? capableReader()),
      ...overrides,
    ],
  );

  Finder switchOf(Key key) =>
      find.descendant(of: find.byKey(key), matching: find.byType(IySwitch));

  IySwitch control(WidgetTester tester, Key key) =>
      tester.widget<IySwitch>(switchOf(key));

  Future<void> toggle(WidgetTester tester, Key key) async {
    await tester.ensureVisible(switchOf(key));
    await tester.pump();
    await tester.tap(switchOf(key));
    await tester.pump();
    await tester.pump();
  }

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pump();
    await tester.tap(find.byKey(key));
    await tester.pump();
    await tester.pump();
  }

  Future<SoundPrefs> stored(Harness app) async =>
      (await app.profiles.byId(1))!.sound;

  /// Anahtar anahtarı → (profil alanı, varsayılan değer).
  final switches =
      <(Key, bool Function(SoundPrefs), SoundPrefs Function(SoundPrefs, bool))>[
        (soundMuteKey, (p) => p.muted, (p, v) => p.copyWith(muted: v)),
        (soundSfxKey, (p) => p.sfxEnabled, (p, v) => p.copyWith(sfxEnabled: v)),
        (
          soundSfxSubKey(SoundCategory.correct),
          (p) => p.sfxCorrect,
          (p, v) => p.copyWith(sfxCorrect: v),
        ),
        (
          soundSfxSubKey(SoundCategory.wrong),
          (p) => p.sfxWrong,
          (p, v) => p.copyWith(sfxWrong: v),
        ),
        (
          soundSfxSubKey(SoundCategory.tap),
          (p) => p.sfxTap,
          (p, v) => p.copyWith(sfxTap: v),
        ),
        (
          soundSfxSubKey(SoundCategory.streak),
          (p) => p.sfxStreak,
          (p, v) => p.copyWith(sfxStreak: v),
        ),
        (
          soundSfxSubKey(SoundCategory.badge),
          (p) => p.sfxBadge,
          (p, v) => p.copyWith(sfxBadge: v),
        ),
        (
          soundSfxSubKey(SoundCategory.roundEnd),
          (p) => p.sfxRoundEnd,
          (p, v) => p.copyWith(sfxRoundEnd: v),
        ),
        (soundHapticsKey, (p) => p.haptics, (p, v) => p.copyWith(haptics: v)),
      ];

  group('içerik ve varsayılanlar', () {
    testWidgets('başlıklar, varsayılan değerler ve sayılar', (tester) async {
      await open(tester);
      for (final text in [
        'Ses',
        'Sesleri kapat',
        'Efekt sesleri',
        'Doğru cevap',
        'Yanlış cevap',
        'Yumuşak bir uyarı.',
        'Düğme ve şık sesi',
        'Seri bonusu',
        'Rozet',
        'Tur sonu',
        'Efekt ses düzeyi',
        'Arka plan sesi',
        'Kapalı',
        'Doğa',
        'Yumuşak ton',
        'Arka plan ses düzeyi',
        'Yalnız soru çözerken çalar; ekran okuyucu açıkken çalmaz.',
        'Sesli okuma',
        'Titreşim',
        '%80',
        '%35',
      ]) {
        expect(find.text(text), findsAtLeastNWidgets(1), reason: text);
      }
      // Varsayılanlar: düğme ve şık sesi kapalı, ötekiler açık.
      expect(control(tester, soundMuteKey).value, isFalse);
      expect(control(tester, soundSfxKey).value, isTrue);
      expect(control(tester, soundSfxSubKey(SoundCategory.tap)).value, isFalse);
      for (final category in [
        SoundCategory.correct,
        SoundCategory.wrong,
        SoundCategory.streak,
        SoundCategory.badge,
        SoundCategory.roundEnd,
      ]) {
        expect(
          control(tester, soundSfxSubKey(category)).value,
          isTrue,
          reason: category.name,
        );
      }
      expect(control(tester, soundHapticsKey).value, isTrue);
      expect(
        tester
            .widget<IySegmented<BackgroundSound>>(
              find.byKey(soundBackgroundKey),
            )
            .selected,
        BackgroundSound.off,
      );
      final sfx = tester.widget<IySlider>(find.byKey(soundSfxVolumeKey));
      expect((sfx.min, sfx.max, sfx.step, sfx.value), (0, 100, 10, 80));
      final bg = tester.widget<IySlider>(find.byKey(soundBackgroundVolumeKey));
      expect((bg.min, bg.max, bg.step, bg.value), (0, 100, 5, 35));
    });

    testWidgets('enstrümansız mod arayüzde yoktur (karar bekliyor)', (
      tester,
    ) async {
      await open(tester);
      expect(find.textContaining('nstrüman'), findsNothing);
      expect(find.textContaining('nstrument'), findsNothing);
      // 10 anahtar: sessiz, efekt, 6 alt anahtar, sesli okuma, titreşim.
      expect(find.byType(IySwitch), findsNWidgets(10));
      expect(find.byType(IySlider), findsNWidgets(2));
    });

    testWidgets('Modern: "siz" dili', (tester) async {
      await open(tester, palette: IyPalette.modern, age: 38);
      expect(
        find.text(
          'Efekt ve arka plan sesi susar. Sesli okuma ve titreşim '
          'etkilenmez; diğer ses tercihleriniz silinmez.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Efekt ve arka plan sesi susar. Sesli okuma ve titreşim '
          'etkilenmez; diğer ses tercihlerin silinmez.',
        ),
        findsNothing,
      );
    });

    testWidgets('ilk açılış yazma yapmaz', (tester) async {
      final app = await open(tester);
      expect(app.profiles.updates, isEmpty);
    });
  });

  group('anahtarlar profil tercihine yazılır ve geri okunur', () {
    for (final (key, read, write) in switches) {
      testWidgets((key as ValueKey<String>).value, (tester) async {
        final app = await open(tester);
        const base = SoundPrefs();
        final first = read(base);
        await toggle(tester, key);
        expect(control(tester, key).value, !first);
        expect(await stored(app), write(base, !first));
        await toggle(tester, key);
        expect(control(tester, key).value, first);
        expect(await stored(app), base);
      });
    }

    testWidgets('anahtar ses servisine de uygulanır (kök)', (tester) async {
      final app = await open(tester);
      await toggle(tester, soundMuteKey);
      expect(app.container.read(soundPrefsProvider).muted, isTrue);
    });

    testWidgets('yeniden açılışta korunur', (tester) async {
      final profiles = FakeProfiles(profiles: [sampleProfile()]);
      await open(tester, profiles: profiles, profile: sampleProfile());
      await toggle(tester, soundSfxSubKey(SoundCategory.tap));
      await toggle(tester, soundHapticsKey);
      await tapKey(tester, soundBackgroundOptionKey(BackgroundSound.softTone));

      await tester.pumpWidget(const SizedBox());
      final app = await open(
        tester,
        profiles: profiles,
        profile: await profiles.byId(1),
      );
      expect(control(tester, soundSfxSubKey(SoundCategory.tap)).value, isTrue);
      expect(control(tester, soundHapticsKey).value, isFalse);
      expect(
        tester
            .widget<IySegmented<BackgroundSound>>(
              find.byKey(soundBackgroundKey),
            )
            .selected,
        BackgroundSound.softTone,
      );
      expect(app.container.read(soundPrefsProvider).haptics, isFalse);
    });

    testWidgets('tercihler profil başınadır', (tester) async {
      final other = sampleProfile(id: 2, age: 38, name: 'Nar');
      final profiles = FakeProfiles(profiles: [sampleProfile(), other]);
      final app = await open(
        tester,
        profiles: profiles,
        profile: sampleProfile(),
      );
      await toggle(tester, soundMuteKey);
      expect((await profiles.byId(1))!.sound.muted, isTrue);
      expect((await profiles.byId(2))!.sound, const SoundPrefs());

      await app.container
          .read(activeProfileProvider.notifier)
          .select(
            2,
            gate: const ParentGatePassed.forTesting(
              ParentGateAction.switchProfile,
            ),
          );
      await tester.pump();
      await tester.pump();
      expect(control(tester, soundMuteKey).value, isFalse);
    });
  });

  group('Sesleri kapat', () {
    testWidgets('açılıp kapanınca alt tercihler aynen döner', (tester) async {
      const custom = SoundPrefs(
        sfxEnabled: true,
        sfxWrong: false,
        sfxTap: true,
        sfxVolume: 40,
        background: BackgroundSound.nature,
        backgroundVolume: 55,
        readAloud: true,
        haptics: false,
      );
      final app = await open(tester, sound: custom);
      await toggle(tester, soundMuteKey);
      expect(await stored(app), custom.copyWith(muted: true));
      // Alt anahtarlar mute iken de kullanılabilir ve değerlerini korur.
      expect(control(tester, soundSfxSubKey(SoundCategory.tap)).value, isTrue);
      expect(
        control(tester, soundSfxSubKey(SoundCategory.tap)).onChanged,
        isNotNull,
      );
      await toggle(tester, soundMuteKey);
      expect(await stored(app), custom);
    });

    testWidgets('açıkken efekt ve arka plan kartlarında "Sesler kapalı" notu '
        'var, satırlar kullanılabilir kalır', (tester) async {
      await open(tester);
      expect(find.byKey(soundSfxMutedNoteKey), findsNothing);
      expect(find.byKey(soundBackgroundMutedNoteKey), findsNothing);
      await toggle(tester, soundMuteKey);
      await tester.ensureVisible(find.byKey(soundBackgroundMutedNoteKey));
      expect(find.byKey(soundSfxMutedNoteKey), findsOneWidget);
      expect(find.byKey(soundBackgroundMutedNoteKey), findsOneWidget);
      expect(find.text('Sesler kapalı'), findsNWidgets(2));
      // Düzenlenebilir: devre dışı değil.
      expect(control(tester, soundSfxKey).onChanged, isNotNull);
      expect(
        control(tester, soundSfxSubKey(SoundCategory.wrong)).onChanged,
        isNotNull,
      );
      // Soluk: anahtar yarı saydam, başlık soluk renk.
      final fade = find.ancestor(
        of: switchOf(soundSfxKey),
        matching: find.byType(Opacity),
      );
      expect(fade, findsWidgets);
      await toggle(tester, soundMuteKey);
      expect(find.byKey(soundSfxMutedNoteKey), findsNothing);
    });

    testWidgets('yüksek kontrastta soluklaşma yok (3:1 kenar), not var', (
      tester,
    ) async {
      await open(
        tester,
        sound: const SoundPrefs(muted: true),
        highContrast: true,
      );
      expect(find.byKey(soundSfxMutedNoteKey), findsOneWidget);
      final opacities = tester.widgetList<Opacity>(
        find.ancestor(
          of: switchOf(soundSfxKey),
          matching: find.byType(Opacity),
        ),
      );
      expect(
        opacities.where((o) => o.opacity < 1),
        isEmpty,
        reason: 'yüksek kontrastta solukluk çizilmez',
      );
    });

    testWidgets('sesli okuma ve titreşim susturmadan etkilenmez', (
      tester,
    ) async {
      final app = await open(
        tester,
        sound: const SoundPrefs(readAloud: true, haptics: true),
      );
      await toggle(tester, soundMuteKey);
      final prefs = await stored(app);
      expect(prefs.muted, isTrue);
      expect(prefs.readAloud, isTrue);
      expect(prefs.haptics, isTrue);
      expect(control(tester, soundReadAloudKey).value, isTrue);
      expect(control(tester, soundHapticsKey).value, isTrue);
    });
  });

  group('efekt ana anahtarı ve alt anahtarlar', () {
    final subKeys = [
      for (final category in [
        SoundCategory.correct,
        SoundCategory.wrong,
        SoundCategory.tap,
        SoundCategory.streak,
        SoundCategory.badge,
        SoundCategory.roundEnd,
      ])
        soundSfxSubKey(category),
    ];

    testWidgets('ana anahtar kapalıyken alt anahtarlar devre dışı, değerleri '
        'korunur ve etiketli', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await open(
        tester,
        sound: const SoundPrefs(sfxWrong: false, sfxTap: true),
      );
      expect(find.text('Efekt sesleri kapalı'), findsNothing);
      await toggle(tester, soundSfxKey);
      expect((await stored(app)).sfxEnabled, isFalse);

      // Görünür not ve devre dışı anahtarlar.
      expect(find.text('Efekt sesleri kapalı'), findsOneWidget);
      for (final key in subKeys) {
        expect(control(tester, key).onChanged, isNull, reason: '$key');
      }
      // Değerler korunur (kapalıydı → kapalı, açıktı → açık).
      expect(
        control(tester, soundSfxSubKey(SoundCategory.wrong)).value,
        isFalse,
      );
      expect(control(tester, soundSfxSubKey(SoundCategory.tap)).value, isTrue);
      expect(
        control(tester, soundSfxSubKey(SoundCategory.correct)).value,
        isTrue,
      );
      // Ekran okuyucu nedenini okur.
      expect(
        find.bySemanticsLabel(
          'Doğru cevap. Efekt sesleri kapalı olduğu için şu an '
          'değiştirilemez.',
        ),
        findsOneWidget,
      );
      // Devre dışı anahtara dokunmak bir şey yazmaz.
      final before = app.profiles.updates.length;
      await tester.ensureVisible(
        switchOf(soundSfxSubKey(SoundCategory.correct)),
      );
      await tester.pump();
      await tester.tap(switchOf(soundSfxSubKey(SoundCategory.correct)));
      await tester.pump();
      expect(app.profiles.updates.length, before);
      expect((await stored(app)).sfxCorrect, isTrue);

      // Ana anahtar geri açılınca her şey aynen döner.
      await toggle(tester, soundSfxKey);
      expect(find.text('Efekt sesleri kapalı'), findsNothing);
      for (final key in subKeys) {
        expect(control(tester, key).onChanged, isNotNull, reason: '$key');
      }
      expect(
        await stored(app),
        const SoundPrefs(sfxWrong: false, sfxTap: true),
      );
      semantics.dispose();
    });

    testWidgets('alt anahtar yalnız kendi alanını yazar', (tester) async {
      final app = await open(tester);
      await toggle(tester, soundSfxSubKey(SoundCategory.badge));
      expect(await stored(app), const SoundPrefs(sfxBadge: false));
    });
  });

  group('kaydırıcılar', () {
    Future<void> act(
      WidgetTester tester,
      Key slider,
      SemanticsAction action,
    ) async {
      tester.semantics.performAction(
        find.semantics.byPredicate(
          (n) => n.id == tester.getSemantics(find.byKey(slider)).id,
        ),
        action,
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('efekt düzeyi 10\'ar adım; sınırlarda durur; ekran okuyucu '
        'yüzde okur', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await open(tester);
      await tester.ensureVisible(find.byKey(soundSfxVolumeKey));
      await tester.pump();
      expect(
        tester.getSemantics(find.byKey(soundSfxVolumeKey)),
        matchesSemantics(
          isSlider: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          label: 'Efekt ses düzeyi',
          value: 'yüzde 80',
          increasedValue: 'yüzde 90',
          decreasedValue: 'yüzde 70',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      await act(tester, soundSfxVolumeKey, SemanticsAction.increase);
      expect((await stored(app)).sfxVolume, 90);
      expect(find.text('%90'), findsOneWidget);
      await act(tester, soundSfxVolumeKey, SemanticsAction.increase);
      expect((await stored(app)).sfxVolume, 100);
      expect(
        tester.getSemantics(find.byKey(soundSfxVolumeKey)),
        matchesSemantics(
          isSlider: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          label: 'Efekt ses düzeyi',
          value: 'yüzde 100',
          decreasedValue: 'yüzde 90',
          hasDecreaseAction: true,
        ),
      );
      await act(tester, soundSfxVolumeKey, SemanticsAction.decrease);
      expect((await stored(app)).sfxVolume, 90);
      // Başka alan değişmedi.
      expect(await stored(app), const SoundPrefs(sfxVolume: 90));
      semantics.dispose();
    });

    testWidgets('arka plan düzeyi 5\'er adım; varsayılan 35 ızgarada', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await open(tester);
      await tester.ensureVisible(find.byKey(soundBackgroundVolumeKey));
      await tester.pump();
      expect(
        tester.getSemantics(find.byKey(soundBackgroundVolumeKey)),
        matchesSemantics(
          isSlider: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          label: 'Arka plan ses düzeyi',
          value: 'yüzde 35',
          increasedValue: 'yüzde 40',
          decreasedValue: 'yüzde 30',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      await act(tester, soundBackgroundVolumeKey, SemanticsAction.increase);
      expect((await stored(app)).backgroundVolume, 40);
      await act(tester, soundBackgroundVolumeKey, SemanticsAction.decrease);
      await act(tester, soundBackgroundVolumeKey, SemanticsAction.decrease);
      expect((await stored(app)).backgroundVolume, 30);
      semantics.dispose();
    });

    for (final (name, key, read) in [
      ('efekt', soundSfxVolumeKey, (SoundPrefs p) => p.sfxVolume),
      (
        'arka plan',
        soundBackgroundVolumeKey,
        (SoundPrefs p) => p.backgroundVolume,
      ),
    ]) {
      testWidgets('$name: sürüklerken değer anında değişir, kayıt yalnız '
          'bırakınca', (tester) async {
        final app = await open(tester);
        await tester.ensureVisible(find.byKey(key));
        await tester.pump();
        final rect = tester.getRect(find.byKey(key));
        final before = app.profiles.updates.length;
        final gesture = await tester.startGesture(rect.centerLeft);
        final seen = <double>{};
        for (var i = 1; i <= 6; i++) {
          await gesture.moveTo(
            rect.centerLeft + Offset(rect.width * i / 10, 0),
          );
          await tester.pump();
          final value = tester.widget<IySlider>(find.byKey(key)).value;
          seen.add(value);
          expect(find.text('%${value.round()}'), findsAtLeastNWidgets(1));
          expect(app.profiles.updates.length, before);
        }
        expect(seen.length, greaterThan(2));
        final dropped = tester.widget<IySlider>(find.byKey(key)).value;
        await gesture.up();
        await tester.pump();
        await tester.pump();
        expect(app.profiles.updates.length, before + 1);
        expect(read(await stored(app)), dropped.round());
        expect(tester.widget<IySlider>(find.byKey(key)).value, dropped);
      });

      testWidgets('$name: uçlara sürükleyince 0 ve 100', (tester) async {
        final app = await open(tester);
        await tester.ensureVisible(find.byKey(key));
        await tester.pump();
        var rect = tester.getRect(find.byKey(key));
        await tester.dragFrom(
          rect.centerLeft + const Offset(2, 0),
          Offset(rect.width * 2, 0),
        );
        await tester.pump();
        await tester.pump();
        expect(read(await stored(app)), 100);
        rect = tester.getRect(find.byKey(key));
        await tester.dragFrom(
          rect.centerRight - const Offset(2, 0),
          Offset(-rect.width * 2, 0),
        );
        await tester.pump();
        await tester.pump();
        expect(read(await stored(app)), 0);
        expect(find.text('%0'), findsAtLeastNWidgets(1));
      });
    }
  });

  group('arka plan sesi', () {
    testWidgets('seçim profile yazılır; yalnız seçilinin açıklaması görünür', (
      tester,
    ) async {
      final app = await open(tester);
      const off = 'Soru çözerken arka planda ses çalmaz.';
      const nature = 'Kayıtlı rüzgâr, su ve kuş sesi.';
      const soft = 'Sakin, sentezlenmiş bir ambiyans.';
      expect(find.text(off), findsOneWidget);
      expect(find.text(nature), findsNothing);
      expect(find.text(soft), findsNothing);

      await tapKey(tester, soundBackgroundOptionKey(BackgroundSound.nature));
      expect((await stored(app)).background, BackgroundSound.nature);
      expect(find.text(nature), findsOneWidget);
      expect(find.text(off), findsNothing);
      expect(find.text(soft), findsNothing);

      await tapKey(tester, soundBackgroundOptionKey(BackgroundSound.softTone));
      expect((await stored(app)).background, BackgroundSound.softTone);
      expect(find.text(soft), findsOneWidget);
      expect(find.text(nature), findsNothing);

      await tapKey(tester, soundBackgroundOptionKey(BackgroundSound.off));
      expect((await stored(app)).background, BackgroundSound.off);
      expect(find.text(off), findsOneWidget);
    });

    testWidgets('"yalnız soru çözerken" notu her seçenekte durur', (
      tester,
    ) async {
      await open(
        tester,
        sound: const SoundPrefs(background: BackgroundSound.nature),
      );
      expect(
        find.text('Yalnız soru çözerken çalar; ekran okuyucu açıkken çalmaz.'),
        findsOneWidget,
      );
    });
  });

  group('sesli okuma (otomatik)', () {
    bool shown(WidgetTester tester) => control(tester, soundReadAloudKey).value;

    for (final (age, expected) in [
      (1, true),
      (3, true),
      (4, true),
      (6, true),
      (7, false),
      (10, false),
      (14, false),
      (19, false),
      (38, false),
    ]) {
      testWidgets(
        'yaş $age, kayıt yok (NULL): anahtar ${expected ? "açık" : "kapalı"}',
        (tester) async {
          final app = await open(tester, age: age);
          expect(shown(tester), expected);
          // NULL yaş varsayılanı demektir; başka bir ayar değişince de NULL kalır.
          await toggle(tester, soundHapticsKey);
          expect((await stored(app)).readAloud, isNull);
          expect(shown(tester), expected);
        },
      );
    }

    testWidgets('kullanıcı açınca kalıcı bool olur (yaş 10)', (tester) async {
      final profiles = FakeProfiles(profiles: [sampleProfile(age: 10)]);
      final app = await open(
        tester,
        profiles: profiles,
        profile: sampleProfile(age: 10),
      );
      expect(shown(tester), isFalse);
      await toggle(tester, soundReadAloudKey);
      expect(shown(tester), isTrue);
      expect((await stored(app)).readAloud, isTrue);
      expect(app.container.read(effectiveReadAloudProvider), isTrue);

      await tester.pumpWidget(const SizedBox());
      await open(
        tester,
        age: 10,
        profiles: profiles,
        profile: await profiles.byId(1),
      );
      expect(shown(tester), isTrue);
    });

    testWidgets('1–6 yaşta kullanıcı kapatınca kalıcıdır; yaş varsayılanı '
        'geri gelmez', (tester) async {
      final profiles = FakeProfiles(profiles: [sampleProfile(age: 5)]);
      final app = await open(
        tester,
        profiles: profiles,
        profile: sampleProfile(age: 5),
      );
      expect(shown(tester), isTrue);
      await toggle(tester, soundReadAloudKey);
      expect(shown(tester), isFalse);
      expect((await stored(app)).readAloud, isFalse);
      expect(app.container.read(effectiveReadAloudProvider), isFalse);

      await tester.pumpWidget(const SizedBox());
      final again = await open(
        tester,
        age: 5,
        profiles: profiles,
        profile: await profiles.byId(1),
      );
      expect(shown(tester), isFalse);
      expect(again.container.read(effectiveReadAloudProvider), isFalse);
    });

    testWidgets('açıklama: elle okuma düğmesinden bağımsız', (tester) async {
      await open(tester);
      expect(
        find.text(
          'Soru ve şıklar kendiliğinden okunur. Soru ekranındaki “Soruyu '
          'sesli oku” düğmesi buna bağlı değildir.',
        ),
        findsOneWidget,
      );
    });
  });

  group('Oyun metinleri', () {
    testWidgets('sesli okuma açıklaması düğmeden bağımsızlığı sade söyler', (
      tester,
    ) async {
      await open(tester, palette: IyPalette.oyun, age: 9);
      expect(
        find.text(
          'Soru ve şıklar kendiliğinden okunur. Soru ekranındaki düğme bu '
          'ayardan bağımsız çalışır.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('buna bağlı değildir'), findsNothing);
    });

    testWidgets('ses yardım kartı bir büyükten yardım ister (yalnız Oyun)', (
      tester,
    ) async {
      await open(
        tester,
        palette: IyPalette.oyun,
        age: 9,
        reader: const NoQuestionReadAloud(),
      );
      expect(find.text('Bir büyüğünden yardım iste.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await open(tester, reader: const NoQuestionReadAloud());
      expect(find.text('Bir büyüğünden yardım iste.'), findsNothing);
    });
  });

  group('Türkçe ses yardım kartı', () {
    Future<void> withPlatform(
      WidgetTester tester,
      TargetPlatform platform,
      Future<void> Function() body,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        await body();
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    }

    testWidgets('yetenek varsa kart yok', (tester) async {
      await open(tester, reader: capableReader());
      expect(find.byKey(soundVoiceHelpKey), findsNothing);
      expect(find.text('Türkçe ses gerekli'), findsNothing);
    });

    testWidgets('okuyucu yoksa kart var (Android yönergesi)', (tester) async {
      await open(tester, reader: const NoQuestionReadAloud());
      expect(find.byKey(soundVoiceHelpKey), findsOneWidget);
      expect(find.text('Türkçe ses gerekli'), findsOneWidget);
      expect(
        find.text(
          'Ayarlar > Sistem > Diller ve giriş > Metin okuma çıkışı '
          'bölümünde Türkçe ses verisini yükle.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('internetsiz çalışır'), findsOneWidget);
      expect(find.text('Menü adları cihaza göre değişebilir.'), findsOneWidget);
      expect(find.textContaining('Sözlü İçerik'), findsNothing);
    });

    for (final (name, caps) in [
      (
        'Türkçe yok',
        ReadAloudCapabilities(
          available: true,
          onDevice: true,
          locales: const ['en-US'],
        ),
      ),
      (
        'cihaz üstü değil',
        ReadAloudCapabilities(
          available: true,
          onDevice: false,
          locales: const [readAloudLocaleTr],
        ),
      ),
      (
        'kullanılamıyor',
        ReadAloudCapabilities(
          available: false,
          onDevice: true,
          locales: const [readAloudLocaleTr],
        ),
      ),
    ]) {
      testWidgets('$name: kart görünür', (tester) async {
        await open(tester, reader: FakeQuestionReadAloud(capabilities: caps));
        expect(find.byKey(soundVoiceHelpKey), findsOneWidget);
      });
    }

    testWidgets('iOS yönergesi', (tester) async {
      await withPlatform(tester, TargetPlatform.iOS, () async {
        await open(tester, reader: const NoQuestionReadAloud());
        expect(
          find.text(
            'Ayarlar > Erişilebilirlik > Sözlü İçerik > Sesler > Türkçe '
            'bölümünden bir ses indir.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Metin okuma çıkışı'), findsNothing);
      });
    });

    testWidgets('diğer platformlar: genel yönerge', (tester) async {
      await withPlatform(tester, TargetPlatform.windows, () async {
        await open(tester, reader: const NoQuestionReadAloud());
        expect(
          find.text(
            'Cihazının metin okuma ayarlarından Türkçe ses verisini yükle.',
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('Modern: "siz" dili', (tester) async {
      await open(
        tester,
        palette: IyPalette.modern,
        age: 38,
        reader: const NoQuestionReadAloud(),
      );
      expect(
        find.text(
          'Ayarlar > Sistem > Diller ve giriş > Metin okuma çıkışı '
          'bölümünde Türkçe ses verisini yükleyin.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('ekran okuyucu ">" yerine virgülle okur', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, reader: const NoQuestionReadAloud());
      expect(
        find.bySemanticsLabel(
          RegExp(
            'Ayarlar, Sistem, Diller ve giriş, Metin okuma çıkışı '
            'bölümünde Türkçe ses verisini yükle.',
          ),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('yetenek sorgusu hata verirse kart görünür, ekran çökmez', (
      tester,
    ) async {
      await open(tester, reader: _ThrowingReader());
      expect(tester.takeException(), isNull);
      expect(find.byKey(soundVoiceHelpKey), findsOneWidget);
    });
  });

  group('iOS sessiz anahtar notu', () {
    const note =
        'iPhone’un sessiz anahtarı açıkken efektler, arka plan sesi ve '
        'sesli okuma duyulmaz.';

    testWidgets('Android\'de yok', (tester) async {
      await open(tester);
      expect(find.byKey(soundIosNoteKey), findsNothing);
      expect(find.text(note), findsNothing);
    });

    testWidgets('iOS\'ta var', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await open(tester);
        await tester.ensureVisible(find.byKey(soundIosNoteKey));
        expect(find.text(note), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('ekran okuyucu notu', () {
    testWidgets('kapalıyken yok', (tester) async {
      await open(tester);
      expect(find.byKey(soundScreenReaderNoteKey), findsNothing);
    });

    testWidgets('açıkken bilgi notu görünür', (tester) async {
      await open(tester, screenReader: true);
      expect(find.byKey(soundScreenReaderNoteKey), findsOneWidget);
      expect(
        find.text(
          'Ekran okuyucu açık: arka plan sesi çalmaz, sesli okuma kendiliğinden '
          'başlamaz. Soruyu elle sesli okutabilirsin.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Modern: "siz" dili', (tester) async {
      await open(
        tester,
        screenReader: true,
        palette: IyPalette.modern,
        age: 38,
      );
      expect(find.textContaining('okutabilirsiniz.'), findsOneWidget);
    });
  });

  testWidgets('yazma hatası: bildirim gösterilir, ekran çökmez', (
    tester,
  ) async {
    final app = await open(tester);
    app.profiles.failUpdates = true;
    await toggle(tester, soundHapticsKey);
    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsOneWidget);
    // Kayıtlı değere dönülür.
    await tester.pump(const Duration(milliseconds: 100));
    expect(control(tester, soundHapticsKey).value, isTrue);
    expect((await stored(app)).haptics, isTrue);
  });

  testWidgets('Profil ekranından açılır ve geri düğmesi döner', (tester) async {
    final app = await pumpApp(
      tester,
      profile: sampleProfile(),
      initialLocation: profilePath,
    );
    await tester.ensureVisible(find.byKey(profileSoundKey));
    await tester.pump();
    await tester.tap(find.byKey(profileSoundKey));
    await settle(tester);
    expect(app.location, soundPath);
    expect(find.byType(SoundScreen), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Geri').first);
    await settle(tester);
    expect(app.location, profilePath);
  });
}

/// Yetenek sorgusu hata veren okuyucu.
final class _ThrowingReader implements QuestionReadAloud {
  @override
  String get id => 'throwing';

  @override
  Future<ReadAloudCapabilities> capabilities() =>
      Future<ReadAloudCapabilities>.error(StateError('sahte'));

  @override
  Future<ReadAloudResult> speak(
    String text, {
    required String locale,
    Duration maxDuration = QuestionReadAloud.maxSpeakDuration,
  }) async => ReadAloudResult.failed;

  @override
  Future<void> stop() async {}
}
