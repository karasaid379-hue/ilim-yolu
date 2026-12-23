import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_features/src/common/ilim_dialog.dart' show IlimChoiceRow;
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_module.dart';
import '../support/fakes.dart';
import '../support/harness.dart';

/// Profil sekmesi: liste, değiştirme (kapılı), düzenleme (ad/avatar kapısız,
/// yaş kapılı) ve silme (kapı → onay → zincirleme silme).
void main() {
  final kukla = sampleProfile();
  final nar = Profile(
    id: 2,
    name: 'Nar',
    age: 8,
    avatarId: AvatarId.erkekCocuk.slug,
    createdAt: DateTime.utc(2026, 12, 2),
    lastUsedAt: DateTime.utc(2026, 11, 30),
  );

  Future<Harness> open(
    WidgetTester tester, {
    List<Profile>? profiles,
    String location = profilePath,
  }) => pumpApp(
    tester,
    profile: kukla,
    profiles: FakeProfiles(profiles: profiles ?? [kukla, nar]),
    initialLocation: location,
    overrides: gateOverrides(),
  );

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pump();
    await tester.tap(find.byKey(key));
    await settle(tester);
  }

  Future<void> passGate(WidgetTester tester, Harness app) async {
    expect(find.byType(ParentGateDialog), findsOneWidget);
    final answer = app.container.read(parentGateLogicProvider).question!.answer;
    await tester.enterText(find.byKey(parentGateAnswerKey), '$answer');
    await tester.pump();
    await tester.tap(find.byKey(parentGateConfirmKey));
    await settle(tester);
  }

  testWidgets('ana ekranın alt menüsünden profil sekmesi açılır', (
    tester,
  ) async {
    final app = await open(tester, location: homePath);
    await tester.tap(find.text('Profil'));
    await settle(tester);
    expect(app.location, profilePath);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  group('modül ayar bölümleri', () {
    testWidgets('modülün bölümleri Ses satırından sonra çizilir', (
      tester,
    ) async {
      await pumpApp(
        tester,
        profile: kukla,
        profiles: FakeProfiles(profiles: [kukla, nar]),
        initialLocation: profilePath,
        overrides: [
          ...gateOverrides(),
          featureModulesProvider.overrideWithValue([
            FakeModule(
              settingsSections: [
                (context) => const Text('bölüm-1', key: ValueKey('b1')),
                (context) => const Text('bölüm-2', key: ValueKey('b2')),
              ],
            ),
          ]),
        ],
      );
      final sound = tester.getTopLeft(find.byKey(profileSoundKey)).dy;
      final first = tester.getTopLeft(find.byKey(const ValueKey('b1'))).dy;
      final second = tester.getTopLeft(find.byKey(const ValueKey('b2'))).dy;
      final history = tester.getTopLeft(find.byKey(profileHistoryKey)).dy;
      expect(sound < first && first < second && second < history, isTrue);
    });

    Future<double> soundToHistoryGap(
      WidgetTester tester,
      List<SettingsSectionBuilder>? sections,
    ) async {
      await pumpApp(
        tester,
        profile: kukla,
        profiles: FakeProfiles(profiles: [kukla, nar]),
        initialLocation: profilePath,
        overrides: [
          ...gateOverrides(),
          if (sections != null)
            featureModulesProvider.overrideWithValue([
              FakeModule(settingsSections: sections),
            ]),
        ],
      );
      final sound = tester.getBottomLeft(find.byKey(profileSoundKey)).dy;
      final history = tester.getTopLeft(find.byKey(profileHistoryKey)).dy;
      return history - sound;
    }

    testWidgets('bölüm var ama görünmez: fazladan boşluk bırakmaz', (
      tester,
    ) async {
      final none = await soundToHistoryGap(tester, null);
      final hidden = await soundToHistoryGap(tester, [
        (context) => const SizedBox.shrink(),
        (context) => const SizedBox.shrink(),
      ]);
      expect(hidden, none);
      expect(find.byKey(profileHistoryKey), findsOneWidget);
    });

    testWidgets('görünür bölümün iki yanında sayfa boşluğu var', (
      tester,
    ) async {
      final none = await soundToHistoryGap(tester, null);
      await soundToHistoryGap(tester, [
        (context) => const SizedBox(height: 40, key: ValueKey('b1')),
        (context) => const SizedBox.shrink(),
      ]);
      final sound = tester.getBottomLeft(find.byKey(profileSoundKey)).dy;
      final top = tester.getTopLeft(find.byKey(const ValueKey('b1'))).dy;
      final bottom = tester.getBottomLeft(find.byKey(const ValueKey('b1'))).dy;
      final history = tester.getTopLeft(find.byKey(profileHistoryKey)).dy;
      // Ses → bölüm ve bölüm → Geçmiş arası, modülsüz Ses → Geçmiş arası
      // ile aynı (tek sayfa boşluğu); görünmeyen ikinci bölüm eklemez.
      expect(top - sound, none);
      expect(history - bottom, none);
      // Bölüm sütunun genişliğini alır (stretch korunur).
      expect(
        tester.getSize(find.byKey(const ValueKey('b1'))).width,
        tester.getSize(find.byKey(profileHistoryKey)).width,
      );
    });

    testWidgets('modül yoksa Ses ile Geçmiş arasında bir şey yok', (
      tester,
    ) async {
      await open(tester);
      final column = tester.widget<Column>(
        find
            .ancestor(
              of: find.byKey(profileSoundKey),
              matching: find.byType(Column),
            )
            .first,
      );
      final keys = [for (final child in column.children) child.key];
      final soundIndex = column.children.indexWhere(
        (w) => w.runtimeType.toString() == '_SoundLink',
      );
      expect(soundIndex, isNonNegative);
      expect(keys[soundIndex + 1], profileHistoryKey);
    });
  });

  testWidgets('etkin profil ve bu cihazdaki profiller listelenir', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Bu cihazdaki profiller'), findsOneWidget);
    expect(find.text('Kukla'), findsNWidgets(2)); // kart + satır
    expect(find.text('Nar'), findsOneWidget);
    expect(find.text('Filiz (7–10) · 8 yaş'), findsOneWidget);
    expect(
      tester.widget<IlimChoiceRow>(find.byKey(profileRowKey(1))).selected,
      isTrue,
    );
  });

  group('profil değiştirme ebeveyn kapısından geçer', () {
    bool selected(WidgetTester tester, int id) =>
        tester.widget<IlimChoiceRow>(find.byKey(profileRowKey(id))).selected;

    Future<void> answer(WidgetTester tester, String text) async {
      await tester.enterText(find.byKey(parentGateAnswerKey), text);
      await tester.pump();
      await tester.tap(find.byKey(parentGateConfirmKey));
      await settle(tester);
    }

    testWidgets('başka profile dokununca kapı açılır; nedeni yazılıdır', (
      tester,
    ) async {
      final app = await open(tester);
      await tapKey(tester, profileRowKey(2));

      expect(find.byType(ParentGateDialog), findsOneWidget);
      expect(
        tester.widget<ParentGateDialog>(find.byType(ParentGateDialog)).action,
        ParentGateAction.switchProfile,
      );
      expect(find.text('Profil değiştirmek için'), findsOneWidget);
      // Kapı açıkken henüz geçilmedi.
      expect(app.container.read(activeProfileProvider)?.id, 1);
    });

    testWidgets('doğru cevapta etkin profil değişir', (tester) async {
      final app = await open(tester);
      await tapKey(tester, profileRowKey(2));
      await passGate(tester, app);

      expect(find.byType(ParentGateDialog), findsNothing);
      expect(app.container.read(activeProfileProvider)?.id, 2);
      expect((await app.profiles.lastUsed())?.id, 2);
      expect(selected(tester, 2), isTrue);
    });

    testWidgets('yanlış cevapta etkin profil değişmez', (tester) async {
      final app = await open(tester);
      final before = (await app.profiles.byId(2))!.lastUsedAt;
      await tapKey(tester, profileRowKey(2));
      final logic = app.container.read(parentGateLogicProvider);
      await answer(tester, '${logic.question!.answer + 1}');
      expect(find.byType(ParentGateDialog), findsOneWidget);
      await tester.tap(find.byKey(parentGateCancelKey));
      await settle(tester);

      expect(app.container.read(activeProfileProvider)?.id, 1);
      expect((await app.profiles.byId(2))!.lastUsedAt, before);
      expect(selected(tester, 1), isTrue);
      // Yanlış sayacı kalıcıdır (öteki kapılı işlemlerle ortak).
      expect(app.deviceSettings.gate.failures, 1);
    });

    testWidgets('Vazgeç ile etkin profil değişmez', (tester) async {
      final app = await open(tester);
      await tapKey(tester, profileRowKey(2));
      await tester.tap(find.byKey(parentGateCancelKey));
      await settle(tester);

      expect(find.byType(ParentGateDialog), findsNothing);
      expect(app.container.read(activeProfileProvider)?.id, 1);
      expect(selected(tester, 1), isTrue);
    });

    testWidgets('beklemedeyken geçiş yapılamaz', (tester) async {
      final device = FakeDeviceSettings()
        ..gate = const ParentGateRecord(failures: 3, lockedOut: true);
      final app = await pumpApp(
        tester,
        profile: kukla,
        profiles: FakeProfiles(profiles: [kukla, nar]),
        deviceSettings: device,
        initialLocation: profilePath,
        overrides: gateOverrides(),
      );
      await tapKey(tester, profileRowKey(2));

      expect(find.textContaining('saniye bekleyin'), findsOneWidget);
      expect(find.byKey(parentGateAnswerKey), findsNothing);
      expect(
        tester.widget<IyButton>(find.byKey(parentGateConfirmKey)).onPressed,
        isNull,
      );
      await tester.tap(find.byKey(parentGateCancelKey));
      await settle(tester);
      expect(app.container.read(activeProfileProvider)?.id, 1);
    });

    testWidgets('varsayılan (kurulmamış) kapı geçişi reddeder', (tester) async {
      final app = await pumpApp(
        tester,
        profile: kukla,
        profiles: FakeProfiles(profiles: [kukla, nar]),
        initialLocation: profilePath,
      );
      await tapKey(tester, profileRowKey(2));
      expect(find.byType(ParentGateDialog), findsNothing);
      expect(app.container.read(activeProfileProvider)?.id, 1);
    });

    testWidgets('etkin profile dokunmak kapı açmaz (geçiş yok)', (
      tester,
    ) async {
      await open(tester);
      expect(
        tester.widget<IlimChoiceRow>(find.byKey(profileRowKey(1))).onPressed,
        isNull,
      );
    });

    test('select kapı yükü olarak yalnız switchProfile kabul eder', () async {
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            FakeProfiles(profiles: [kukla, nar]),
          ),
          initialProfileProvider.overrideWithValue(kukla),
        ],
      );
      addTearDown(container.dispose);
      final notifier = container.read(activeProfileProvider.notifier);
      for (final action in ParentGateAction.values) {
        if (action == ParentGateAction.switchProfile) continue;
        await expectLater(
          notifier.select(2, gate: ParentGatePassed.forTesting(action)),
          throwsArgumentError,
          reason: action.name,
        );
      }
      expect(container.read(activeProfileProvider)?.id, 1);
    });
  });

  testWidgets('ad ve avatar kapısız değişir', (tester) async {
    final app = await open(tester);
    await tapKey(tester, profileEditKey);
    expect(find.byType(ProfileEditScreen), findsOneWidget);
    expect(app.location, profileEditLocation(1));

    await tester.enterText(find.byKey(profileEditNameKey), '  Kukla Can ');
    await tester.ensureVisible(find.text('Amblem'));
    await tester.tap(find.text('Amblem'));
    await settle(tester);
    await tester.ensureVisible(find.bySemanticsLabel('Lale amblemi'));
    await tester.tap(find.bySemanticsLabel('Lale amblemi'));
    await settle(tester);
    await tapKey(tester, profileEditSaveKey);

    expect(find.byType(ParentGateDialog), findsNothing);
    final saved = (await app.profiles.byId(1))!;
    expect(saved.name, 'Kukla Can');
    expect(saved.avatarId, AvatarId.amblemLale.slug);
    expect(saved.age, kukla.age);
    expect(app.container.read(activeProfileProvider)?.name, 'Kukla Can');
    expect(app.location, profilePath);
  });

  testWidgets('yaş kilitlidir; kapıdan geçilmezse değişmez', (tester) async {
    await open(tester);
    await tapKey(tester, profileEditKey);
    expect(find.byKey(profileEditAgeKey), findsNothing);
    expect(find.text('Yaş: 19'), findsOneWidget);

    await tapKey(tester, profileAgeChangeKey);
    await tester.tap(find.byKey(parentGateCancelKey));
    await settle(tester);

    expect(find.byKey(profileEditAgeKey), findsNothing);
  });

  testWidgets('yaş kapıdan sonra değişir; Otomatik tema yaşa göre yenilenir', (
    tester,
  ) async {
    final app = await open(tester);
    expect(app.container.read(appThemeProvider), AppTheme.cam);
    await tapKey(tester, profileEditKey);
    await tapKey(tester, profileAgeChangeKey);
    await passGate(tester, app);

    await tester.ensureVisible(find.byKey(profileEditAgeKey));
    await tester.enterText(find.byKey(profileEditAgeKey), '35');
    await tester.pump();
    expect(find.text('Modern teması'), findsOneWidget);
    await tapKey(tester, profileEditSaveKey);

    final saved = (await app.profiles.byId(1))!;
    expect(saved.age, 35);
    expect(saved.level, AgeLevel.yetiskin);
    expect(app.container.read(activeProfileProvider)?.age, 35);
    expect(app.container.read(appThemeProvider), AppTheme.modern);
  });

  testWidgets('elle seçilmiş tema yaş değişince korunur', (tester) async {
    final oyunlu = kukla.copyWith(themeChoice: ThemeChoice.oyun);
    final app = await open(tester, profiles: [oyunlu, nar]);
    await app.container
        .read(activeProfileProvider.notifier)
        .select(
          1,
          gate: const ParentGatePassed.forTesting(
            ParentGateAction.switchProfile,
          ),
        );
    await tapKey(tester, profileEditKey);
    await tapKey(tester, profileAgeChangeKey);
    await passGate(tester, app);
    await tester.enterText(find.byKey(profileEditAgeKey), '40');
    await tester.pump();
    await tapKey(tester, profileEditSaveKey);

    expect(app.container.read(appThemeProvider), AppTheme.oyun);
  });

  testWidgets('silme: kapı → onay → silinir, başka profile geçilir', (
    tester,
  ) async {
    final app = await open(tester);
    app.profiles.settings[1] = ProfileSettings();
    await tapKey(tester, profileEditKey);
    await tapKey(tester, profileDeleteKey);
    await passGate(tester, app);

    const body =
        'Kukla profili ve bu profile ait tur kayıtları bu cihazdaki '
        'veritabanından kaldırılır.';
    expect(find.text('Profil silinsin mi?'), findsOneWidget);
    expect(find.text(body), findsOneWidget);
    expect(find.textContaining('kalıcı'), findsNothing);
    expect(find.textContaining('kesin'), findsNothing);
    await tapKey(tester, profileDeleteConfirmKey);

    expect(await app.profiles.byId(1), isNull);
    expect(app.profiles.settings.containsKey(1), isFalse);
    expect(app.container.read(activeProfileProvider)?.id, 2);
    expect(app.location, profilePath);
    expect(find.text('Kukla'), findsNothing);
  });

  testWidgets('silme onayından vazgeçilirse profil kalır', (tester) async {
    final app = await open(tester);
    await tapKey(tester, profileEditKey);
    await tapKey(tester, profileDeleteKey);
    await passGate(tester, app);
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);

    expect(await app.profiles.byId(1), isNotNull);
    expect(app.location, profileEditLocation(1));
  });

  testWidgets('kapıdan geçilmezse silme onayı açılmaz', (tester) async {
    final app = await open(tester);
    await tapKey(tester, profileEditKey);
    await tapKey(tester, profileDeleteKey);
    await tester.tap(find.byKey(parentGateCancelKey));
    await settle(tester);

    expect(find.text('Profil silinsin mi?'), findsNothing);
    expect(await app.profiles.byId(1), isNotNull);
  });

  testWidgets('son profil silinince kapısız profil oluşturma açılır', (
    tester,
  ) async {
    final app = await open(tester, profiles: [kukla]);
    await tapKey(tester, profileEditKey);
    await tapKey(tester, profileDeleteKey);
    await passGate(tester, app);
    await tapKey(tester, profileDeleteConfirmKey);

    expect(app.container.read(activeProfileProvider), isNull);
    expect(app.location, profileCreatePath);
    // İlk profil kapısızdır; geri düğmesi yok.
    await tester.enterText(find.byKey(profileNameFieldKey), 'Yeni');
    await tester.enterText(find.byKey(profileAgeFieldKey), '9');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester);
    await tester.tap(find.byKey(profileStartKey));
    await settle(tester);
    expect(find.byType(ParentGateDialog), findsNothing);
    expect(app.location, homePath);
    expect(app.container.read(activeProfileProvider)?.name, 'Yeni');
  });

  testWidgets('Görünüm satırı özet gösterir ve Görünüm sayfasını açar', (
    tester,
  ) async {
    final app = await open(tester);
    expect(
      find.text('Otomatik (yaşa göre) · Otomatik (Dengeli)'),
      findsOneWidget,
    );
    await tapKey(tester, profileAppearanceKey);
    expect(app.location, appearancePath);
    expect(find.byType(AppearanceScreen), findsOneWidget);
  });

  testWidgets('Ses satırı özet gösterir ve Ses sayfasını açar', (tester) async {
    final app = await open(tester);
    expect(find.text('Efekt sesleri açık · Arka plan: Kapalı'), findsOneWidget);
    await tapKey(tester, profileSoundKey);
    expect(app.location, soundPath);
    expect(find.byType(SoundScreen), findsOneWidget);
  });

  testWidgets('Ses satırı özeti: sesler kapalı, efektler kapalı, arka plan', (
    tester,
  ) async {
    final app = await open(tester);
    final sound = app.container.read(soundPrefsProvider.notifier);
    await sound.update(
      (p) => p.copyWith(sfxEnabled: false, background: BackgroundSound.nature),
    );
    await tester.pump();
    expect(find.text('Efekt sesleri kapalı · Arka plan: Doğa'), findsOneWidget);
    await sound.setMuted(muted: true);
    await tester.pump();
    expect(find.text('Sesler kapalı'), findsOneWidget);
  });

  testWidgets('alt menüden ana ekrana dönülür', (tester) async {
    final app = await open(tester);
    await tester.tap(find.text('Ana sayfa'));
    await settle(tester);
    expect(app.location, homePath);
  });

  testWidgets('dokunma hedefleri en az 48 dp', (tester) async {
    await open(tester);
    for (final element in find.byType(IyPressable).hitTestable().evaluate()) {
      final size = (element.renderObject! as RenderBox).size;
      expect(size.width, greaterThanOrEqualTo(48), reason: '$element');
      expect(size.height, greaterThanOrEqualTo(48), reason: '$element');
    }
  });
}
