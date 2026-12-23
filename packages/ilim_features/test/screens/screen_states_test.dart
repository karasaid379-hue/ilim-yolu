// Ekran × durum matrisinin (docs/10) boşluklarını kapatan testler: 320×568 +
// ×2.0 + uzun ad, boş, hata, yükleniyor ve Arapça metin. Yerleşim testidir;
// golden üretmez.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/all_screens.dart';
import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart';
import '../support/stats_cases.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('tr'));

/// En geniş harflerle en uzun ad (24 karakter).
final String _longName = 'W' * AgeRules.maxNameLength;

/// Her çağrısı hata veren ya da hiç bitmeyen depo (tur, sıralama, rozet).
final class _BadRepository implements RoundStatsRepository, BadgeRepository {
  _BadRepository({required this.hang});

  final bool hang;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      hang ? Completer<Never>().future : Future<Never>.error(StateError('x'));
}

/// Arapça kukla metin: harfler ve hareke dizileri (dini metin değildir).
const _arabic = 'ا ب ت ث ج ح خ د ذ ر ز س ش ص ض ط ظ ع غ ف ق';
const _arabicChoices = ['بَ بَّ', 'تِ تِّ', 'ثُ ثُّ', 'جْ جَ'];

void main() {
  group('320×568, ×2.0 ve en uzun ad', () {
    for (final palette in IyPalette.values) {
      for (final item in allScreens) {
        testWidgets('${item.name} · ${palette.name}', (tester) async {
          await item.pump(tester, (
            palette: palette,
            size: const Size(320, 568),
            textScale: 2,
            name: _longName,
          ));
          expect(tester.takeException(), isNull);
          await scrollAllToEnd(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('boş', () {
    for (final palette in IyPalette.values) {
      testWidgets('sıralama ve rozetler · ${palette.name}', (tester) async {
        await pumpApp(
          tester,
          palette: palette,
          profile: sampleProfile(age: ageForPalette(palette)),
          initialLocation: leaderboardPath,
        );
        await tester.tap(find.text(_l10n.boardTabFastest));
        await settle(tester);
        expect(find.text(_l10n.boardEmpty), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        await pumpApp(
          tester,
          palette: palette,
          profile: sampleProfile(age: ageForPalette(palette)),
          initialLocation: badgesPath,
        );
        expect(find.byType(BadgesScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('yarışma ayarlarında konu araması sonuçsuz', (tester) async {
      await pumpApp(
        tester,
        profile: sampleProfile(),
        initialLocation: settingsPath,
      );
      final open = find.bySemanticsLabel(_l10n.settingsSearch);
      await tester.ensureVisible(open);
      await tester.tap(open);
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'zzzz');
      await settle(tester);

      expect(find.text(_l10n.settingsSearchEmpty), findsOneWidget);
    });
  });

  testWidgets('lisanslar: uzun paket adı ve paragraf, 320×568 ×2.0', (
    tester,
  ) async {
    final name = 'kukla_paket_${'w' * 60}';
    await pumpApp(
      tester,
      profile: sampleProfile(),
      initialLocation: licensesPath,
      size: const Size(320, 568),
      textScale: 2,
      overrides: [
        licenseGroupsProvider.overrideWith(
          (ref) async => [
            LicenseGroup(name, ['Kukla lisans cümlesi. ' * 200, 'W' * 300]),
          ],
        ),
      ],
    );
    await tester.tap(find.byKey(licenseGroupKey(name)));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await scrollAllToEnd(tester);
    expect(tester.takeException(), isNull);
  });

  for (final hang in [false, true]) {
    group(hang ? 'yükleniyor' : 'hata', () {
      for (final (name, location) in [
        ('ana ekran', homePath),
        ('geçmiş', historyPath),
        ('rozetler', badgesPath),
        ('sıralama', leaderboardPath),
        ('sonuç', sonucLocation('yok')),
        ('yanlış inceleme', reviewLocation('yok')),
      ]) {
        testWidgets('$name çökmez, ham hata göstermez', (tester) async {
          final bad = _BadRepository(hang: hang);
          await pumpApp(
            tester,
            profile: sampleProfile(),
            initialLocation: location,
            roundStats: bad,
            badgeRepository: bad,
            settleFirst: false,
          );
          await tester.pump(const Duration(seconds: 30));

          expect(tester.takeException(), isNull);
          expect(find.textContaining('StateError'), findsNothing);
          // Sayfa iskeleti durur: kullanıcı ekrandan ayrılabilir.
          expect(find.byType(IlimPage), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 30));
        });
      }
    });
  }

  group('yazma hatası bildirilir, ekran açık kalır', () {
    testWidgets('profil düzenleme', (tester) async {
      final profiles = FakeProfiles(profiles: [sampleProfile()])
        ..failUpdates = true;
      final app = await pumpApp(
        tester,
        profile: sampleProfile(),
        profiles: profiles,
        initialLocation: profileEditLocation(1),
      );
      await tester.enterText(find.byType(TextField).first, 'Yeni Ad');
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
      await tester.ensureVisible(find.byKey(profileEditSaveKey));
      await tester.tap(find.byKey(profileEditSaveKey));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(app.location, profileEditLocation(1));
    });

    testWidgets('profil oluşturma', (tester) async {
      final profiles = FakeProfiles()..failWrites = true;
      final app = await pumpApp(
        tester,
        profiles: profiles,
        initialLocation: profileCreatePath,
      );
      await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
      await tester.enterText(find.byKey(profileAgeFieldKey), '19');
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
      await tester.ensureVisible(find.byKey(profileStartKey));
      await tester.tap(find.byKey(profileStartKey));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(_l10n.profileSaveError), findsOneWidget);
      expect(app.location, profileCreatePath);
    });

    testWidgets('yarışma ayarları', (tester) async {
      final profiles = FakeProfiles(profiles: [sampleProfile()])
        ..failWrites = true;
      final app = await pumpApp(
        tester,
        profile: sampleProfile(),
        profiles: profiles,
        initialLocation: settingsPath,
      );
      await tester.ensureVisible(find.byKey(settingsSaveKey));
      await tester.tap(find.byKey(settingsSaveKey));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(app.location, settingsPath);
    });

    testWidgets('görünüm', (tester) async {
      final profiles = FakeProfiles(profiles: [sampleProfile()])
        ..failUpdates = true;
      final app = await pumpApp(
        tester,
        profile: sampleProfile(),
        profiles: profiles,
        initialLocation: appearancePath,
      );
      final toggle = find.descendant(
        of: find.byKey(appearanceHighContrastKey),
        matching: find.byType(IySwitch),
        matchRoot: true,
      );
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(app.location, appearancePath);
    });

    testWidgets('profil değiştirme', (tester) async {
      final profiles = FakeProfiles(profiles: [sampleProfile(), ...statsOthers])
        ..failWrites = true;
      final app = await pumpApp(
        tester,
        profile: sampleProfile(),
        profiles: profiles,
        initialLocation: profilePath,
        overrides: gateOverrides(),
      );
      final other = find.text(statsOthers.first.name);
      await tester.ensureVisible(other);
      await tester.tap(other);
      await settle(tester);
      final question = ProviderScope.containerOf(
        tester.element(find.byType(ParentGateDialog)),
      ).read(parentGateLogicProvider).question!;
      await tester.enterText(
        find.byKey(parentGateAnswerKey),
        '${question.answer}',
      );
      await tester.pump();
      await tester.tap(find.byKey(parentGateConfirmKey));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(app.location, profilePath);
    });
  });

  group('Arapça soru metni · 320×568 ×2.0', () {
    for (final palette in IyPalette.values) {
      testWidgets('soru ve geri bildirim · ${palette.name}', (tester) async {
        final rig = await ScreenRig.open(
          tester,
          palette: palette,
          size: const Size(320, 568),
          textScale: 2,
          questionList: [
            for (var i = 0; i < 10; i++)
              kuklaQuestion(i, text: _arabic, choiceTexts: _arabicChoices),
          ],
        );
        await rig.toAsking();
        expect(tester.takeException(), isNull);
        final question = tester.widget<Text>(find.text(_arabic));
        expect(question.textDirection, TextDirection.rtl);
        expect(question.style!.fontFamilyFallback, ['packages/ilim_ui/Amiri']);
        await scrollAllToEnd(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
