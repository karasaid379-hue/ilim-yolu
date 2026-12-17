import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

void main() {
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<Harness> open(
    WidgetTester tester, {
    int age = 19,
    FakeProfiles? profiles,
    String location = settingsPath,
    IyPalette palette = IyPalette.camNight,
    bool screenReader = false,
  }) => pumpApp(
    tester,
    palette: palette,
    profile: sampleProfile(age: age),
    profiles: profiles,
    initialLocation: location,
    accessibleNavigation: screenReader,
  );

  T selectedOf<T>(WidgetTester tester) =>
      tester.widget<IySegmented<T>>(find.byType(IySegmented<T>)).selected;

  bool rememberOf(WidgetTester tester) => tester
      .widget<IySwitch>(
        find.descendant(
          of: find.byKey(settingsRememberKey),
          matching: find.byType(IySwitch),
        ),
      )
      .value;

  testWidgets('ilk kullanım: Karışık, Orta, 10, Klasik, hatırla açık', (
    tester,
  ) async {
    await open(tester);
    expect(
      tester.widget<IyChip>(find.byKey(settingsMixedKey)).selected,
      isTrue,
    );
    expect(find.text('Tüm konulardan karışık sorular gelir.'), findsOneWidget);
    expect(selectedOf<Difficulty>(tester), Difficulty.medium);
    expect(selectedOf<QuizMode>(tester), QuizMode.classic);
    expect(tester.widget<IyStepper>(find.byType(IyStepper)).value, 10);
    expect(rememberOf(tester), isTrue);
  });

  testWidgets('1–3 yaşta varsayılan süre Süresiz', (tester) async {
    await open(tester, age: 2);
    expect(selectedOf<QuizMode>(tester), QuizMode.untimed);
    expect(find.text('Sıralamaya girmez'), findsOneWidget);
  });

  testWidgets('konu seçilip kaydedilir; özet ve ana ekran güncellenir', (
    tester,
  ) async {
    final app = await open(tester);
    await tapVisible(tester, find.byKey(settingsTopicKey('ilmihal.namaz')));
    expect(find.text('Seçili: Namaz'), findsOneWidget);
    await tapVisible(tester, find.byKey(settingsTopicKey('ilmihal.oruc')));
    expect(find.text('Seçili: Namaz, Oruç'), findsOneWidget);
    await tapVisible(tester, find.byKey(settingsTopicKey('ilmihal.oruc')));
    await tapVisible(tester, find.text('Zor'));
    await tapVisible(tester, find.bySemanticsLabel('Soru sayısını artır'));
    await tester.tap(find.byKey(settingsSaveKey));
    await settle(tester);

    final expected = ProfileSettings(
      topics: SelectedTopics(['ilmihal.namaz']),
      difficulty: Difficulty.hard,
      count: 15,
    );
    expect(app.profiles.settings[1], expected);
    expect(app.container.read(sessionSettingsProvider).value, expected);
    expect(app.location, homePath);
    expect(find.text('Namaz · Zor · 15 soru'), findsOneWidget);
  });

  testWidgets('seçim boşalınca Karışık olur; Karışık seçimi temizler', (
    tester,
  ) async {
    await open(tester);
    await tapVisible(tester, find.byKey(settingsTopicKey('ilmihal.namaz')));
    await tapVisible(tester, find.byKey(settingsTopicKey('ilmihal.namaz')));
    expect(find.text('Tüm konulardan karışık sorular gelir.'), findsOneWidget);
    await tapVisible(tester, find.byKey(settingsTopicKey('ilmihal.namaz')));
    await tapVisible(tester, find.byKey(settingsMixedKey));
    expect(
      tester.widget<IyChip>(find.byKey(settingsMixedKey)).selected,
      isTrue,
    );
  });

  group('hatırla tablosu (K3, K16)', () {
    testWidgets('hatırla açık: sonraki oturumda kayıtlı ayar gelir', (
      tester,
    ) async {
      final profiles = FakeProfiles(profiles: [sampleProfile()]);
      final first = await open(tester, profiles: profiles);
      await tapVisible(tester, find.text('Kolay'));
      await tester.tap(find.byKey(settingsSaveKey));
      await settle(tester);
      expect(
        first.container.read(sessionSettingsProvider).value!.difficulty,
        Difficulty.easy,
      );

      // Yeni oturum: aynı depo, yeni sağlayıcı kabı.
      final second = await open(tester, profiles: profiles);
      expect(
        second.container.read(sessionSettingsProvider).value,
        ProfileSettings(difficulty: Difficulty.easy),
      );
    });

    testWidgets('hatırla kapalı: oturumda geçerli, sonra varsayılanlar', (
      tester,
    ) async {
      final profiles = FakeProfiles(profiles: [sampleProfile()]);
      profiles.settings[1] = ProfileSettings(count: 30);
      final first = await open(tester, profiles: profiles);
      expect(tester.widget<IyStepper>(find.byType(IyStepper)).value, 30);
      await tapVisible(tester, find.text('Zor'));
      await tapVisible(
        tester,
        find.descendant(
          of: find.byKey(settingsRememberKey),
          matching: find.byType(IySwitch),
        ),
      );
      await tester.tap(find.byKey(settingsSaveKey));
      await settle(tester);

      // Oturum: yeni ayar; depo: hatırla kapalı, yarışma ayarı eskisi.
      expect(
        first.container.read(sessionSettingsProvider).value,
        ProfileSettings(
          count: 30,
          difficulty: Difficulty.hard,
          remember: false,
        ),
      );
      expect(profiles.settings[1], ProfileSettings(count: 30, remember: false));

      final second = await open(tester, profiles: profiles);
      expect(
        second.container.read(sessionSettingsProvider).value,
        ProfileSettings(remember: false),
      );
      expect(rememberOf(tester), isFalse);
    });

    testWidgets('iki profilin tercihi birbirini etkilemez', (tester) async {
      final other = sampleProfile(id: 2, name: 'Diger', age: 40);
      final profiles = FakeProfiles(profiles: [sampleProfile(), other]);
      profiles.settings[2] = ProfileSettings(count: 45);
      await open(tester, profiles: profiles);
      await tapVisible(
        tester,
        find.descendant(
          of: find.byKey(settingsRememberKey),
          matching: find.byType(IySwitch),
        ),
      );
      await tester.tap(find.byKey(settingsSaveKey));
      await settle(tester);
      expect(profiles.settings[1]!.remember, isFalse);
      expect(profiles.settings[2], ProfileSettings(count: 45));
    });

    testWidgets('"Bu tur için" kayıtlı ayarı değiştirmez', (tester) async {
      final profiles = FakeProfiles(profiles: [sampleProfile()]);
      profiles.settings[1] = ProfileSettings(count: 20);
      final app = await open(
        tester,
        profiles: profiles,
        location: settingsThisRoundLocation,
      );
      expect(find.text('Bu tur için'), findsOneWidget);
      expect(find.byKey(settingsRememberKey), findsNothing);
      expect(find.text('Bu turda kullan'), findsOneWidget);

      await tapVisible(tester, find.bySemanticsLabel('Soru sayısını artır'));
      await tapVisible(tester, find.text('Süresiz'));
      await tester.tap(find.byKey(settingsSaveKey));
      await settle(tester);

      expect(
        app.container.read(roundOverrideProvider),
        ProfileSettings(count: 25, mode: QuizMode.untimed),
      );
      expect(profiles.settings[1], ProfileSettings(count: 20));
      expect(profiles.saved, isEmpty);
      expect(
        app.container.read(sessionSettingsProvider).value,
        ProfileSettings(count: 20),
      );
    });
  });

  testWidgets('eksi puan 13 yaş altında gizli, 13 ve üstünde görünür', (
    tester,
  ) async {
    await open(tester, age: 12);
    expect(find.text('Yanlışa eksi puan'), findsNothing);
    await open(tester, age: 13);
    expect(find.text('Yanlışa eksi puan'), findsOneWidget);
  });

  testWidgets('okuma süresi bilgisi 10 yaş ve altında', (tester) async {
    await open(tester, age: 10);
    expect(
      find.text(
        'Şıklar, soruyu okuman için uzunluğuna göre birkaç saniye sonra '
        "açılır; hazırsan Hazırım'a dokun.",
      ),
      findsOneWidget,
    );
    await open(tester, age: 11);
    expect(
      find.text(
        'Şıklar, soruyu okuman için uzunluğuna göre birkaç saniye sonra '
        "açılır; hazırsan Hazırım'a dokun.",
      ),
      findsNothing,
    );
  });

  testWidgets('seviyeye uygun olmayan konular listelenmez', (tester) async {
    await open(tester, age: 9);
    await tapVisible(tester, find.text('Risale-i Nur'));
    expect(find.byKey(settingsTopicKey('risale.hayat')), findsOneWidget);
    expect(find.byKey(settingsTopicKey('risale.sozler')), findsNothing);
    await tapVisible(tester, find.text('İman'));
    expect(find.byKey(settingsTopicKey('iman.melekler')), findsOneWidget);
    expect(find.byKey(settingsTopicKey('iman.kader')), findsNothing);
  });

  testWidgets('arama Türkçe harf duyarsız süzer', (tester) async {
    await open(tester);
    await tapVisible(tester, find.bySemanticsLabel('Konu ara'));
    await tester.enterText(find.byType(TextField), 'ORU');
    await tester.pump();
    expect(find.byKey(settingsTopicKey('ilmihal.oruc')), findsOneWidget);
    expect(find.byKey(settingsTopicKey('ilmihal.namaz')), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('Eşleşen konu yok.'), findsOneWidget);
  });

  testWidgets('Sıfırla yaşa göre varsayılanlara döner, kaydetmez', (
    tester,
  ) async {
    final profiles = FakeProfiles(profiles: [sampleProfile()]);
    profiles.settings[1] = ProfileSettings(
      count: 40,
      difficulty: Difficulty.hard,
    );
    await open(tester, profiles: profiles);
    await tester.tap(find.byKey(settingsResetKey));
    await tester.pump();
    expect(tester.widget<IyStepper>(find.byType(IyStepper)).value, 10);
    expect(selectedOf<Difficulty>(tester), Difficulty.medium);
    expect(profiles.saved, isEmpty);
  });

  testWidgets('Oyun başlığı "Ayarlar"', (tester) async {
    await open(tester, age: 9, palette: IyPalette.oyun);
    expect(find.text('Ayarlar'), findsOneWidget);
    expect(find.text('Konular'), findsOneWidget);
  });

  group('ekran okuyucu ve Süresiz (A6)', () {
    const sen =
        'Soruyu dilediğin kadar dinleyebilirsin; cevap süresi seçtiğin '
        'moda göre başlar. Süresiz mod sıralamaya girmez.';
    const siz =
        'Soruyu dilediğiniz kadar dinleyebilirsiniz; cevap süresi seçtiğiniz '
        'moda göre başlar. Süresiz mod sıralamaya girmez.';

    testWidgets('ekran okuyucu kapalıyken bilgi satırı yok', (tester) async {
      await open(tester);
      expect(find.byKey(settingsScreenReaderNoteKey), findsNothing);
      expect(find.text(sen), findsNothing);
    });

    testWidgets('ekran okuyucu açıkken bilgi satırı görünür (sen)', (
      tester,
    ) async {
      await open(tester, screenReader: true);
      expect(find.byKey(settingsScreenReaderNoteKey), findsOneWidget);
      expect(find.text(sen), findsOneWidget);
      expect(find.text(siz), findsNothing);
    });

    testWidgets('Modern: bilgi satırı "siz" dilinde', (tester) async {
      await open(
        tester,
        age: 38,
        palette: IyPalette.modern,
        screenReader: true,
      );
      expect(find.text(siz), findsOneWidget);
      expect(find.text(sen), findsNothing);
    });

    testWidgets('"bu tur için" kipinde de görünür', (tester) async {
      await open(
        tester,
        screenReader: true,
        location: settingsThisRoundLocation,
      );
      expect(find.byKey(settingsScreenReaderNoteKey), findsOneWidget);
    });

    for (final (age, expected) in [
      (2, QuizMode.untimed),
      (5, QuizMode.classic),
      (19, QuizMode.classic),
    ]) {
      testWidgets('ekran okuyucu cevap modunu sessizce değiştirmez '
          '(yaş $age: $expected)', (tester) async {
        final app = await open(tester, age: age, screenReader: true);
        expect(selectedOf<QuizMode>(tester), expected);
        // "Süresiz önerilir" gibi bir yönlendirme yok.
        expect(find.textContaining('önerilir'), findsNothing);
        await tester.tap(find.byKey(settingsSaveKey));
        await settle(tester);
        expect(app.profiles.settings[1]!.mode, expected);
        expect(
          app.container.read(sessionSettingsProvider).value!.mode,
          expected,
        );
      });
    }

    // WCAG 2.2.1: süreyi kapatma. Süresiz her yaş bandında ve her profilde
    // tur başlamadan önce seçilebilir.
    for (final age in [1, 2, 3, 4, 6, 7, 10, 11, 14, 15, 19, 38, 99]) {
      for (final screenReader in const [false, true]) {
        testWidgets('Süresiz seçilebilir ve kaydedilir: yaş $age'
            '${screenReader ? ', ekran okuyucu açık' : ''}', (tester) async {
          final app = await open(tester, age: age, screenReader: screenReader);
          // Önce klasiğe geçilir (1–3 yaşta varsayılan zaten Süresiz).
          await tapVisible(tester, find.text('10 sn'));
          expect(selectedOf<QuizMode>(tester), QuizMode.classic);
          expect(find.text('Sıralamaya girmez'), findsNothing);

          await tapVisible(tester, find.text('Süresiz'));
          expect(selectedOf<QuizMode>(tester), QuizMode.untimed);
          // Not her durumda, ekran okuyucudan bağımsız gösterilir.
          expect(find.text('Sıralamaya girmez'), findsOneWidget);
          await tester.tap(find.byKey(settingsSaveKey));
          await settle(tester);
          expect(app.profiles.settings[1]!.mode, QuizMode.untimed);
          expect(
            app.container.read(sessionSettingsProvider).value!.mode,
            QuizMode.untimed,
          );
        });
      }
    }

    testWidgets('"bu tur için" kipinde Süresiz seçilebilir', (tester) async {
      final app = await open(
        tester,
        age: 5,
        screenReader: true,
        location: settingsThisRoundLocation,
      );
      await tapVisible(tester, find.text('Süresiz'));
      expect(find.text('Sıralamaya girmez'), findsOneWidget);
      await tester.tap(find.byKey(settingsSaveKey));
      await settle(tester);
      expect(app.container.read(roundOverrideProvider)!.mode, QuizMode.untimed);
    });
  });
}
