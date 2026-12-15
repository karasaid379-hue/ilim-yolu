import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

void main() {
  bool startEnabled(WidgetTester tester) =>
      tester.widget<IyButton>(find.byKey(profileStartKey)).onPressed != null;

  testWidgets('profil yoksa uygulama profil oluşturmayla açılır', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    expect(find.byType(ProfileCreateScreen), findsOneWidget);
    expect(app.location, profileCreatePath);
    expect(find.text('Hoş geldin!'), findsOneWidget);
    expect(startEnabled(tester), isFalse);
  });

  testWidgets('yaş yazıldıkça bant ve tema görünür', (tester) async {
    await pumpApp(tester);
    expect(find.text('Yaşını rakamla yaz'), findsOneWidget);
    expect(find.text('Tema yaşına göre'), findsOneWidget);

    for (final (age, band, theme) in [
      ('2', 'Ebeveyn Eşliğinde (1–3)', 'Oyun teması'),
      ('5', 'Fidan (4–6)', 'Oyun teması'),
      ('10', 'Filiz (7–10)', 'Oyun teması'),
      ('14', 'Genç (11–14)', 'Oyun teması'),
      ('15', 'Yetişkin (15+)', 'Cam teması'),
      ('30', 'Yetişkin (15+)', 'Modern teması'),
    ]) {
      await tester.enterText(find.byKey(profileAgeFieldKey), age);
      await tester.pump();
      expect(find.text('$band · yaşına göre'), findsOneWidget, reason: age);
      expect(find.text(theme), findsOneWidget, reason: age);
      expect(
        find.text('Bir büyükle birlikte kullanılır.'),
        age == '2' ? findsOneWidget : findsNothing,
        reason: age,
      );
    }
  });

  testWidgets('0 yaşı reddedilir, rakam dışı girilmez, ad 24 karakter', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
    await tester.enterText(find.byKey(profileAgeFieldKey), '0');
    await tester.pump();
    expect(find.text('Yaş 1 ile 99 arasında olmalı.'), findsOneWidget);
    expect(startEnabled(tester), isFalse);

    await tester.enterText(find.byKey(profileAgeFieldKey), '1a');
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(startEnabled(tester), isTrue);

    await tester.enterText(find.byKey(profileNameFieldKey), 'a' * 30);
    await tester.pump();
    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(profileNameFieldKey),
        matching: find.byType(TextField),
      ),
    );
    expect(field.controller!.text.length, AgeRules.maxNameLength);
  });

  testWidgets('boş ad kabul edilmez ve uyarı görünür', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(profileAgeFieldKey), '19');
    await tester.enterText(find.byKey(profileNameFieldKey), 'a');
    await tester.enterText(find.byKey(profileNameFieldKey), '   ');
    await tester.pump();
    expect(find.text('Adını yaz.'), findsOneWidget);
    expect(startEnabled(tester), isFalse);
  });

  testWidgets('Başla profili kaydeder ve ana ekranı açar', (tester) async {
    final app = await pumpApp(tester);
    await tester.enterText(find.byKey(profileNameFieldKey), '  Kukla  ');
    await tester.enterText(find.byKey(profileAgeFieldKey), '9');
    await tester.tap(find.text('Amblem'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Lale amblemi'));
    await tester.pump();
    await tester.tap(find.byKey(profileStartKey));
    await settle(tester);

    final saved = (await app.profiles.all()).single;
    expect(saved.name, 'Kukla');
    expect(saved.age, 9);
    expect(saved.avatarId, AvatarId.amblemLale.slug);
    expect(app.container.read(activeProfileProvider), saved);
    expect(app.location, homePath);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('avatar seçilmezse Hatem amblemi kaydedilir', (tester) async {
    final app = await pumpApp(tester);
    await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
    await tester.enterText(find.byKey(profileAgeFieldKey), '40');
    await tester.pump();
    await tester.tap(find.byKey(profileStartKey));
    await settle(tester);
    expect(
      (await app.profiles.all()).single.avatarId,
      AvatarId.amblemHatem.slug,
    );
  });

  testWidgets('yapay zekâ avatarı satırı devre dışı ve "Yakında"', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Yakında'), findsOneWidget);
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp(r'yapay zekâ.*yakında$')),
    );
    expect(node.getSemanticsData().flagsCollection.isEnabled, isNot(true));
  });

  testWidgets('profil varken kapıdan geçmeden profil oluşturma açılmaz', (
    tester,
  ) async {
    final app = await pumpApp(tester, profile: sampleProfile());
    app.router.go(profileCreatePath);
    await settle(tester);
    expect(app.location, homePath);

    // Başka bir işlemin kanıtı profil oluşturmayı açmaz.
    for (final action in ParentGateAction.values) {
      if (action == ParentGateAction.newProfile) continue;
      app.router.go(
        profileCreatePath,
        extra: ParentGatePassed.forTesting(action),
      );
      await settle(tester);
      expect(app.location, homePath, reason: action.name);
    }

    app.router.go(
      profileCreatePath,
      extra: const ParentGatePassed.forTesting(ParentGateAction.newProfile),
    );
    await settle(tester);
    expect(app.location, profileCreatePath);
    expect(find.byType(ProfileCreateScreen), findsOneWidget);
  });

  testWidgets('Parça 5 kurulana kadar ebeveyn kapısı kapalıdır', (
    tester,
  ) async {
    final app = await pumpApp(tester, profile: sampleProfile());
    final gate = app.container.read(parentGateProvider);
    final context = tester.element(find.byType(HomeScreen));
    for (final action in ParentGateAction.values) {
      expect(await gate.confirm(context, action), isNull);
    }
  });

  testWidgets('Modern siz diliyle konuşur ve seçilen avatarı yazar', (
    tester,
  ) async {
    await pumpApp(tester, palette: IyPalette.modern);
    expect(find.text('Hoş geldiniz.'), findsOneWidget);
    expect(find.text('Adınız'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Dede'));
    await tester.pump();
    expect(find.text('Seçilen: Dede'), findsOneWidget);
  });
}
