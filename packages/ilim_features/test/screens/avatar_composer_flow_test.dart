/// Oluşturucunun profil formlarıyla akışı: kayıt yalnız Kaydet ile olur; modül
/// sekmesi yalnız modül varken görünür.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_module.dart';
import '../support/composer.dart';
import '../support/fakes.dart';
import '../support/harness.dart';

const Size _tall = Size(390, 1600);

Future<Harness> _edit(
  WidgetTester tester, {
  String? avatarId,
  int age = 19,
  List<UiFeatureModule> modules = const [],
}) async {
  var profile = sampleProfile(age: age);
  if (avatarId != null) profile = profile.copyWith(avatarId: avatarId);
  return pumpApp(
    tester,
    size: _tall,
    profile: profile,
    initialLocation: profileEditLocation(profile.id),
    overrides: [
      if (modules.isNotEmpty) featureModulesProvider.overrideWithValue(modules),
    ],
  );
}

Future<void> _openFromPicker(WidgetTester tester) async {
  // Kurulu avatarda sekme zaten açıktır.
  if (find.byKey(avatarComposeOpenKey).evaluate().isEmpty) {
    await tester.tap(find.text('Elle oluştur'));
    await settle(tester);
  }
  await tapKey(tester, avatarComposeOpenKey);
}

/// Sekme ekleyen sahte modül (yaş koşulu modülündür).
final class _TabModule extends FakeModule implements AvatarTabModule {
  _TabModule() : super(id: 'sekme', path: '/sekme');

  /// Son istek (testler seçim geri çağrısını sonradan çağırır).
  AvatarTabRequest? last;

  @override
  String? avatarTabNote(BuildContext context, AvatarTabRequest request) => null;

  @override
  IyAvatarExtraTab? avatarTab(BuildContext context, AvatarTabRequest request) {
    last = request;
    if ((request.age ?? 0) < 18) return null;
    return IyAvatarExtraTab(
      label: 'Deneme',
      builder: (context) => TextButton(
        onPressed: () =>
            request.onSelected(const BuiltInAvatar(AvatarId.amblemLale)),
        child: const Text('modul-sec'),
      ),
    );
  }
}

/// Yeni profilde sekme vermeyip açıklama yazan sahte modül.
final class _NoteModule extends FakeModule implements AvatarTabModule {
  _NoteModule() : super(id: 'aciklama', path: '/aciklama');

  @override
  IyAvatarExtraTab? avatarTab(BuildContext context, AvatarTabRequest request) =>
      null;

  @override
  String? avatarTabNote(BuildContext context, AvatarTabRequest request) =>
      request.profileKey == null && (request.age ?? 0) >= 18
      ? 'modul-aciklama'
      : null;
}

void main() {
  testWidgets('Kaydet edilene kadar depoya yazılmaz; Kaydet yazar', (
    tester,
  ) async {
    final h = await _edit(tester);
    await _openFromPicker(tester);
    await chooseFigure(tester, 'figure.kiz');
    await tapKey(tester, composerUseKey);

    expect(find.text('Kurduğun avatar seçili'), findsOneWidget);
    expect(h.profiles.writeCalls, 0);

    await tapKey(tester, profileEditSaveKey);
    expect(h.profiles.avatarUpdates, [
      (
        1,
        AvatarId.kizBasortulu.slug,
        encodeComposedForWrite(avatarStarterCharacter('figure.kiz'))!,
      ),
    ]);
  });

  testWidgets('Vazgeç forma ve kayda dokunmaz', (tester) async {
    final h = await _edit(tester);
    await _openFromPicker(tester);
    await chooseFigure(tester, 'figure.kiz');
    await tapKey(tester, composerCancelKey);
    await tapKey(tester, const ValueKey('cikis-at'));

    expect(find.text('Parçaları kendin seç'), findsOneWidget);
    await tapKey(tester, profileEditSaveKey);
    expect(h.profiles.avatarUpdates, isEmpty);
    expect((await h.profiles.byId(1))!.avatarId, AvatarId.kizBasortulu.slug);
  });

  testWidgets('kurulu avatar oluşturucuda aynen açılır', (tester) async {
    final spec = avatarStarterCharacter('figure.erkek')
        .copyWith(outfitId: 'outfit.palto');
    final h = await _edit(tester, avatarId: encodeComposedForWrite(spec));
    await _openFromPicker(tester);
    expect(find.byKey(composerContinueKey), findsNothing);
    expect(previewCharacter(tester), spec);
    await tapKey(tester, composerUseKey);
    await tapKey(tester, profileEditSaveKey);
    expect(h.profiles.avatarUpdates, isEmpty);
  });

  testWidgets('bozuk kayıt: kişi adımı açılır, hiçbir şey yazılmaz', (
    tester,
  ) async {
    final h = await _edit(tester, avatarId: '{bozuk');
    await _openFromPicker(tester);
    expect(find.byKey(composerContinueKey), findsOneWidget);
    await tapKey(tester, composerCancelKey);
    expect(h.profiles.writeCalls, 0);
  });

  testWidgets('yeni profil elle kurulan avatarla oluşur', (tester) async {
    final h = await pumpApp(tester, size: _tall);
    await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
    await tester.enterText(find.byKey(profileAgeFieldKey), '9');
    await settle(tester);
    await _openFromPicker(tester);
    // Yaştan ya da addan tür tahmin edilmez.
    expect(
      tester.widget<IyButton>(find.byKey(composerContinueKey)).onPressed,
      isNull,
    );
    await chooseFigure(tester, 'figure.erkek_cocuk');
    await tapKey(tester, composerUseKey);
    expect(await h.profiles.all(), isEmpty);

    await tapKey(tester, profileStartKey);
    final created = (await h.profiles.all()).single;
    expect(
      created.avatarId,
      encodeComposedForWrite(avatarStarterCharacter('figure.erkek_cocuk')),
    );
  });

  testWidgets('yeni profilde modül açıklaması "Yakında" yerine yazılır', (
    tester,
  ) async {
    await pumpApp(
      tester,
      size: _tall,
      overrides: [
        featureModulesProvider.overrideWithValue([_NoteModule()]),
      ],
    );
    final soon = find.text('Yakında');
    await tester.enterText(find.byKey(profileAgeFieldKey), '9');
    await settle(tester);
    expect(find.text('modul-aciklama'), findsNothing);
    expect(soon, findsOneWidget);

    await tester.enterText(find.byKey(profileAgeFieldKey), '30');
    await settle(tester);
    expect(find.text('modul-aciklama'), findsOneWidget);
    expect(soon, findsNothing);
  });

  group('kurulan avatar formda saklanır', () {
    Future<void> pickBuiltIn(WidgetTester tester) async {
      await tester.tap(find.text('Karakter'));
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Dede'));
      await settle(tester);
      await tester.tap(find.text('Elle oluştur'));
      await settle(tester);
    }

    testWidgets('yerleşik seçilince oluşturucu sıfırlanmaz', (tester) async {
      final h = await _edit(tester);
      await _openFromPicker(tester);
      await chooseFigure(tester, 'figure.kiz');
      await tapPart(tester, 'skin.t5');
      await tapKey(tester, composerUseKey);
      await pickBuiltIn(tester);

      expect(find.text('Kurduğun avatarı kullan'), findsOneWidget);
      await tapKey(tester, avatarComposeOpenKey);
      expect(find.byKey(composerContinueKey), findsNothing);
      expect(previewCharacter(tester).skinToneId, 'skin.t5');
      // Değiştirmeden "kullan" kurulan avatarı yeniden seçer.
      await tapKey(tester, composerUseKey);
      await tapKey(tester, profileEditSaveKey);
      expect(h.profiles.avatarUpdates.single.$3, contains('skin.t5'));
    });

    testWidgets('düzenlemede kayıttaki avatar geri seçilir; yazma olmaz', (
      tester,
    ) async {
      final spec = avatarStarterCharacter('figure.erkek');
      final h = await _edit(tester, avatarId: encodeComposedForWrite(spec));
      await pickBuiltIn(tester);
      await tapKey(tester, avatarComposeReuseKey);
      expect(find.text('Kurduğun avatar seçili'), findsOneWidget);
      await tapKey(tester, profileEditSaveKey);
      expect(h.profiles.avatarUpdates, isEmpty);
    });

    testWidgets('yeni profilde de geri seçilir', (tester) async {
      final h = await pumpApp(tester, size: _tall);
      await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
      await tester.enterText(find.byKey(profileAgeFieldKey), '9');
      await settle(tester);
      expect(find.byKey(avatarComposeReuseKey), findsNothing);
      await _openFromPicker(tester);
      await chooseFigure(tester, 'figure.erkek_cocuk');
      await tapKey(tester, composerUseKey);
      await pickBuiltIn(tester);
      await tapKey(tester, avatarComposeReuseKey);
      await tapKey(tester, profileStartKey);
      expect(
        (await h.profiles.all()).single.avatarId,
        encodeComposedForWrite(avatarStarterCharacter('figure.erkek_cocuk')),
      );
    });
  });

  testWidgets('kayıttaki tür katalogda yoksa kişi adımı açılır', (
    tester,
  ) async {
    final raw = AvatarCodec.encodeSpec(
      avatarStarterCharacter('figure.kiz')
          .copyWith(figureId: 'figure.bilinmiyor'),
    );
    final h = await _edit(tester, avatarId: raw);
    await _openFromPicker(tester);
    expect(find.byKey(composerContinueKey), findsOneWidget);
    await tapKey(tester, composerCancelKey);
    await tapKey(tester, profileEditSaveKey);
    expect(h.profiles.avatarUpdates, isEmpty);
    expect((await h.profiles.byId(1))!.avatarId, raw);
  });

  testWidgets('ekran kapandıktan sonra gelen seçim hata vermez', (
    tester,
  ) async {
    for (final create in [false, true]) {
      final module = _TabModule();
      final h = create
          ? await pumpApp(
              tester,
              size: _tall,
              overrides: [
                featureModulesProvider.overrideWithValue([module]),
              ],
            )
          : await _edit(tester, modules: [module]);
      final select = module.last!.onSelected;
      await tester.pumpWidget(const SizedBox());
      select(const BuiltInAvatar(AvatarId.amblemLale));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$create ${h.location}');
    }
  });

  group('modül sekmesi (B6-C4)', () {
    testWidgets('modül yokken görünmez', (tester) async {
      await _edit(tester);
      expect(find.text('Deneme'), findsNothing);
      expect(find.text('Elle oluştur'), findsOneWidget);
    });

    testWidgets('sekme eklemeyen modülde görünmez', (tester) async {
      await _edit(tester, modules: [_TabModule()], age: 12);
      expect(find.text('Deneme'), findsNothing);
    });

    testWidgets('modül varken görünür; seçim Kaydet ile yazılır', (
      tester,
    ) async {
      final module = _TabModule();
      final h = await _edit(tester, modules: [module]);
      await tester.tap(find.text('Deneme'));
      await settle(tester);
      // Profile bağlı ayar tutan modül için anahtar verilir.
      expect(
        module.last!.profileKey,
        startsWith('p${module.last!.profileId}-'),
      );
      await tester.tap(find.text('modul-sec'));
      await settle(tester);
      expect(h.profiles.writeCalls, 0);
      await tapKey(tester, profileEditSaveKey);
      expect(h.profiles.avatarUpdates.single.$3, AvatarId.amblemLale.slug);
    });

    testWidgets('yeni profilde "Yakında" satırının yerini alır', (
      tester,
    ) async {
      final module = _TabModule();
      await pumpApp(
        tester,
        size: _tall,
        overrides: [
          featureModulesProvider.overrideWithValue([module]),
        ],
      );
      expect(find.text('Yakında'), findsOneWidget);
      await tester.enterText(find.byKey(profileAgeFieldKey), '30');
      await settle(tester);
      expect(find.text('Deneme'), findsOneWidget);
      expect(find.text('Yakında'), findsNothing);
      // Henüz kaydedilmemiş profilin anahtarı yoktur.
      expect(module.last!.profileKey, isNull);
    });
  });
}
