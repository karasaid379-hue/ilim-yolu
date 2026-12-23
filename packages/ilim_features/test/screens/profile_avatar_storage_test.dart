import 'package:flutter/widgets.dart' show Key, Widget;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

/// Avatarın cihazda saklanması (B6-C2): ad ya da yaş değişince ham `avatar_id`
/// değişmez; yalnız kullanıcı açıkça seçerse atomik güncelleme çağrılır;
/// çakışma kullanıcıya bildirilir; gösterim ve ekran açılışı hiç yazmaz.

/// Kanonik, doğrulayıcıdan geçen birleşik karakter avatarı.
final String _composedRaw = AvatarCodec.encodeSpec(
  CharacterSpec(
    figureId: 'figure.kadin',
    hairColorId: 'haircolor.koyu_kahve',
    skinToneId: 'skin.t4',
    hairId: 'hair.uzun',
    headwearId: 'headwear.basortusu',
    facialHairId: 'beard.yok',
    faceId: 'face.gulumseyen',
    outfitId: 'outfit.kazak',
    accessoryIds: const ['acc.kitap', 'acc.gozluk'],
    paletteId: 'pal.turkuaz',
    backgroundId: 'bg.kutuphane',
  ),
);

/// Okunamayan (bozuk) ham kayıt.
const String _unreadableRaw = '{"kind":"character","bozuk":';

/// Düzenleme ekranındaki kayıt düğmesi (anahtar ekranda tanımlı).
const Key _save = profileEditSaveKey;

void main() {
  Profile withAvatar(String raw, {int id = 1, String name = 'Kukla'}) =>
      sampleProfile(id: id, name: name).copyWith(avatarId: raw);

  Future<Harness> openEdit(WidgetTester tester, FakeProfiles profiles) async =>
      pumpApp(
        tester,
        profile: await profiles.byId(1),
        profiles: profiles,
        initialLocation: profileEditLocation(1),
      );

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pump();
    await tester.tap(find.byKey(key));
    await settle(tester);
  }

  Future<void> pickLale(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Amblem'));
    await tester.tap(find.text('Amblem'));
    await settle(tester);
    await tester.ensureVisible(find.bySemanticsLabel('Lale amblemi'));
    await tester.tap(find.bySemanticsLabel('Lale amblemi'));
    await settle(tester);
  }

  group('yalnız ad değişince ham avatar_id aynen korunur', () {
    final cases = {
      'yerleşik': 'dede',
      'geçerli birleşik': _composedRaw,
      'bozuk (okunamayan)': _unreadableRaw,
    };
    for (final entry in cases.entries) {
      testWidgets(entry.key, (tester) async {
        final profiles = FakeProfiles(profiles: [withAvatar(entry.value)]);
        final app = await openEdit(tester, profiles);

        await tester.enterText(find.byKey(profileEditNameKey), 'Kukla Can');
        await tester.pump();
        await tapKey(tester, _save);

        final saved = (await app.profiles.byId(1))!;
        expect(saved.name, 'Kukla Can');
        expect(saved.avatarId, entry.value);
        // Avatar hiç yazılmadı: ne atomik güncelleme ne de ham ezme.
        expect(profiles.avatarUpdates, isEmpty);
        // Depodan bağımsız: ekran avatarı hatem gibi bir değerle ezmeye
        // çalışmaz; yazdığı kayıt ham değeri aynen taşır.
        expect(profiles.updates.single.avatarId, entry.value);
        expect(
          app.container.read(activeProfileProvider)?.avatarId,
          entry.value,
        );
        expect(app.location, profilePath);
      });
    }

    testWidgets('yaş kapıdan sonra değişince de avatar korunur', (
      tester,
    ) async {
      final profiles = FakeProfiles(profiles: [withAvatar(_composedRaw)]);
      final app = await pumpApp(
        tester,
        profile: await profiles.byId(1),
        profiles: profiles,
        initialLocation: profileEditLocation(1),
        overrides: gateOverrides(),
      );

      await tapKey(tester, profileAgeChangeKey);
      final answer = app.container
          .read(parentGateLogicProvider)
          .question!
          .answer;
      await tester.enterText(find.byKey(parentGateAnswerKey), '$answer');
      await tester.pump();
      await tester.tap(find.byKey(parentGateConfirmKey));
      await settle(tester);
      await tester.enterText(find.byKey(profileEditAgeKey), '33');
      await tester.pump();
      await tapKey(tester, _save);

      final saved = (await app.profiles.byId(1))!;
      expect(saved.age, 33);
      expect(saved.avatarId, _composedRaw);
      expect(profiles.avatarUpdates, isEmpty);
    });
  });

  group('kullanıcı avatar seçerse', () {
    testWidgets('updateAvatarIfUnchanged çağrılır ve yeni değer yazılır', (
      tester,
    ) async {
      final profiles = FakeProfiles(profiles: [withAvatar(_composedRaw)]);
      final app = await openEdit(tester, profiles);

      await tester.enterText(find.byKey(profileEditNameKey), 'Kukla Can');
      await pickLale(tester);
      await tapKey(tester, _save);

      expect(profiles.avatarUpdates, [(1, _composedRaw, 'amblem-lale')]);
      final saved = (await app.profiles.byId(1))!;
      expect(saved.avatarId, AvatarId.amblemLale.slug);
      expect(saved.name, 'Kukla Can');
      expect(
        app.container.read(activeProfileProvider)?.avatarId,
        AvatarId.amblemLale.slug,
      );
      expect(app.location, profilePath);
    });

    testWidgets('bozuk kayıt açıkça seçilen avatarla güncellenir', (
      tester,
    ) async {
      final profiles = FakeProfiles(profiles: [withAvatar(_unreadableRaw)]);
      final app = await openEdit(tester, profiles);

      await pickLale(tester);
      await tapKey(tester, _save);

      expect(profiles.avatarUpdates, [(1, _unreadableRaw, 'amblem-lale')]);
      expect((await app.profiles.byId(1))!.avatarId, 'amblem-lale');
    });

    testWidgets('seçilen avatar kayıttakiyle aynıysa yazılmaz', (tester) async {
      final profiles = FakeProfiles(
        profiles: [withAvatar(AvatarId.amblemLale.slug)],
      );
      await openEdit(tester, profiles);

      await pickLale(tester);
      await tapKey(tester, _save);

      expect(profiles.avatarUpdates, isEmpty);
    });

    testWidgets('çakışma: ileti gösterilir, ham değer ve ad değişmez', (
      tester,
    ) async {
      final profiles = FakeProfiles(profiles: [withAvatar(_composedRaw)]);
      final app = await openEdit(tester, profiles);
      // Ekran açıldıktan sonra başka bir yazan avatarı değiştirdi.
      profiles.beforeAvatarUpdate = (id) => profiles.setRawAvatar(id, 'nine');

      await tester.enterText(find.byKey(profileEditNameKey), 'Kukla Can');
      await pickLale(tester);
      await tapKey(tester, _save);

      expect(
        find.text('Avatar başka bir yerde değişti. Yeniden seç.'),
        findsOne,
      );
      final stored = (await app.profiles.byId(1))!;
      expect(stored.avatarId, 'nine');
      expect(stored.name, 'Kukla');
      expect(profiles.updates, isEmpty);
      expect(find.byType(ProfileEditScreen), findsOneWidget);
      // Yazılan ad ekranda durur.
      expect(find.text('Kukla Can'), findsOneWidget);

      // Ekran yeni değeri yükledi: yeniden seçip kaydedince beklenen ham
      // değer artık 'nine'dır ve yazma başarılı olur.
      profiles.beforeAvatarUpdate = null;
      // İleti kayıt düğmesini örter; kaybolana kadar beklenir.
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      await pickLale(tester);
      await tapKey(tester, _save);

      expect(profiles.avatarUpdates.last, (1, 'nine', 'amblem-lale'));
      final done = (await app.profiles.byId(1))!;
      expect(done.avatarId, 'amblem-lale');
      expect(done.name, 'Kukla Can');
    });

    testWidgets(
      'profil bu arada silindiyse hata iletisi, hiçbir şey yazılmaz',
      (tester) async {
        final profiles = FakeProfiles(profiles: [withAvatar('dede')]);
        await openEdit(tester, profiles);
        profiles.beforeAvatarUpdate = (id) {
          profiles.delete(id);
        };

        await pickLale(tester);
        await tapKey(tester, _save);

        expect(find.text('Profil kaydedilemedi. Tekrar dene.'), findsOneWidget);
        expect(profiles.updates, isEmpty);
      },
    );
  });

  group('gösterim hiçbir şey yazmaz', () {
    bool isBuiltIn(Widget w, AvatarId id) =>
        w is IyAvatar && w.source == BuiltInAvatar(id);

    testWidgets('ana ekran: birleşik kayıt IyComposedAvatar çizer', (
      tester,
    ) async {
      final profiles = FakeProfiles(profiles: [withAvatar(_composedRaw)]);
      await pumpApp(
        tester,
        profile: await profiles.byId(1),
        profiles: profiles,
        initialLocation: homePath,
      );

      expect(find.byType(IyComposedAvatar), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(profiles.writeCalls, 0);
      expect((await profiles.byId(1))!.avatarId, _composedRaw);
    });

    testWidgets('ana ekran: okunamayan kayıt hatem olarak çizilir', (
      tester,
    ) async {
      final profiles = FakeProfiles(profiles: [withAvatar(_unreadableRaw)]);
      await pumpApp(
        tester,
        profile: await profiles.byId(1),
        profiles: profiles,
        initialLocation: homePath,
      );

      expect(
        find.byWidgetPredicate((w) => isBuiltIn(w, AvatarId.amblemHatem)),
        findsOneWidget,
      );
      expect(find.byType(IyComposedAvatar), findsNothing);
      expect(tester.takeException(), isNull);
      expect(profiles.writeCalls, 0);
      expect((await profiles.byId(1))!.avatarId, _unreadableRaw);
    });

    testWidgets('profil ekranı: birleşik ve okunamayan kayıtlar çizilir', (
      tester,
    ) async {
      final profiles = FakeProfiles(
        profiles: [
          withAvatar(_composedRaw),
          withAvatar(_unreadableRaw, id: 2, name: 'Nar'),
        ],
      );
      await pumpApp(
        tester,
        profile: await profiles.byId(1),
        profiles: profiles,
        initialLocation: profilePath,
      );

      // Etkin kart ve satır birleşik; ikinci satır hatem.
      expect(find.byType(IyComposedAvatar), findsNWidgets(2));
      expect(
        find.byWidgetPredicate((w) => isBuiltIn(w, AvatarId.amblemHatem)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      expect(profiles.writeCalls, 0);
      expect((await profiles.byId(1))!.avatarId, _composedRaw);
      expect((await profiles.byId(2))!.avatarId, _unreadableRaw);
    });

    testWidgets(
      'düzenleme ekranı açılışı yazmaz; birleşikte hücre seçili değil',
      (tester) async {
        final profiles = FakeProfiles(profiles: [withAvatar(_composedRaw)]);
        await openEdit(tester, profiles);

        expect(find.byType(ProfileEditScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(profiles.writeCalls, 0);
        final picker = tester.widget<IyAvatarPicker>(
          find.byType(IyAvatarPicker),
        );
        expect(picker.selected, isNull);
      },
    );
  });

  group('avatarSourceOf', () {
    test(
      'yerleşik, birleşik ve okunamayan kaydı gösterim kaynağına çevirir',
      () {
        expect(
          avatarSourceOf(withAvatar('dede')),
          const BuiltInAvatar(AvatarId.dede),
        );
        expect(avatarSourceOf(withAvatar(_composedRaw)), isA<ComposedAvatar>());
        expect(
          avatarSourceOf(withAvatar(_unreadableRaw)),
          const BuiltInAvatar(AvatarId.amblemHatem),
        );
        expect(
          avatarSourceOf(withAvatar('bilinmeyen')),
          const BuiltInAvatar(AvatarId.amblemHatem),
        );
      },
    );
  });

  group('ActiveProfile.updateAvatar', () {
    ProviderContainer container(FakeProfiles profiles, Profile profile) {
      final c = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(profiles),
          initialProfileProvider.overrideWithValue(profile),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('updated: etkin profil tazelenir', () async {
      final profile = withAvatar('dede');
      final profiles = FakeProfiles(profiles: [profile]);
      final c = container(profiles, profile);

      final result = await c
          .read(activeProfileProvider.notifier)
          .updateAvatar(1, expected: 'dede', next: _composedRaw);

      expect(result, AvatarUpdateResult.updated);
      expect(c.read(activeProfileProvider)?.avatarId, _composedRaw);
    });

    test('conflict, invalid ve notFound: durum ve kayıt değişmez', () async {
      final profile = withAvatar('dede');
      final profiles = FakeProfiles(profiles: [profile]);
      final c = container(profiles, profile);
      final notifier = c.read(activeProfileProvider.notifier);

      expect(
        await notifier.updateAvatar(1, expected: 'nine', next: 'amblem-lale'),
        AvatarUpdateResult.conflict,
      );
      expect(
        await notifier.updateAvatar(1, expected: 'dede', next: 'çöp'),
        AvatarUpdateResult.invalid,
      );
      expect(
        await notifier.updateAvatar(9, expected: 'dede', next: 'nine'),
        AvatarUpdateResult.notFound,
      );
      expect(c.read(activeProfileProvider)?.avatarId, 'dede');
      expect((await profiles.byId(1))!.avatarId, 'dede');
    });

    test('save avatara dokunmaz', () async {
      final profile = withAvatar(_unreadableRaw);
      final profiles = FakeProfiles(profiles: [profile]);
      final c = container(profiles, profile);

      await c
          .read(activeProfileProvider.notifier)
          .save(profile.copyWith(name: 'Yeni', avatarId: 'amblem-hatem'));

      expect(c.read(activeProfileProvider)?.name, 'Yeni');
      expect(c.read(activeProfileProvider)?.avatarId, _unreadableRaw);
      expect((await profiles.byId(1))!.avatarId, _unreadableRaw);
    });
  });
}
