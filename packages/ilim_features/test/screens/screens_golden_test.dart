import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assistant.dart';
import '../support/fakes.dart';
import '../support/harness.dart';

/// Profil oluşturma, ana ekran, yarışma ayarları, profil sekmesi, profil
/// düzenleme, ebeveyn kapısı ve Görünüm: dört palet (Oyun, Cam gece, Cam
/// gündüz, Modern) × metin ölçeği 1.0 ve 1.6, 390 × 844.
void main() {
  screenGoldens(
    'profil_olustur',
    location: profileCreatePath,
    withProfile: false,
    beforeCapture: (tester) async {
      await tester.enterText(find.byKey(profileNameFieldKey), 'Kukla');
      await tester.enterText(find.byKey(profileAgeFieldKey), '19');
      // İmleç yanıp sönmesin: odak bırakılır.
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
    },
  );
  screenGoldens('ana_ekran', location: homePath);
  screenGoldens('yarisma_ayarlari', location: settingsPath);

  // Parça 5: profil sekmesi, düzenleme, ebeveyn kapısı ve Görünüm.
  final nar = Profile(
    id: 2,
    name: 'Nar',
    age: 8,
    avatarId: AvatarId.erkekCocuk.slug,
    createdAt: DateTime.utc(2026, 12, 2),
    lastUsedAt: DateTime.utc(2026, 11, 30),
  );
  screenGoldens('profil_sekmesi', location: profilePath, otherProfiles: [nar]);
  screenGoldens('profil_duzenle', location: profileEditLocation(1));
  screenGoldens(
    'ebeveyn_kapisi',
    location: profilePath,
    overrides: gateOverrides,
    beforeCapture: (tester) async {
      await tester.ensureVisible(find.byKey(profileAddKey));
      await tester.pump();
      await tester.tap(find.byKey(profileAddKey));
      await settle(tester);
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
    },
  );
  // Hareketi azalt uygulamadan açık (cihazda kapalı): anahtar açık ve
  // değiştirilebilir görünür.
  screenGoldens(
    'gorunum',
    location: appearancePath,
    reduceMotion: false,
    appearance: const AppearancePrefs(reduceMotion: true),
  );
  // Cihazda hareketi ve şeffaflığı azalt açık: anahtarlar kilitli, not var.
  screenGoldens(
    'gorunum_cihaz_ayari',
    location: appearancePath,
    palettes: const [IyPalette.camNight],
    reduceTransparency: true,
    beforeCapture: (tester) async {
      await tester.scrollUntilVisible(
        find.byKey(appearanceReduceTransparencyKey),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await settle(tester);
    },
  );

  // Parça 6: Akıllı Rehber alt sayfası ve kart durumları.
  Future<void> Function(WidgetTester) assistant([String? command]) =>
      (tester) async {
        await tester.ensureVisible(find.byKey(homeAssistantKey));
        await tester.tap(find.byKey(homeAssistantKey));
        await settle(tester);
        if (command != null) await say(tester, command);
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(tester);
      };
  screenGoldens(
    'rehber_sayfasi',
    location: homePath,
    beforeCapture: assistant(),
  );
  screenGoldens(
    'rehber_hazir',
    location: homePath,
    beforeCapture: assistant('Bana namazdan 20 soru sor.'),
  );
  screenGoldens(
    'rehber_anlasilamadi',
    location: homePath,
    beforeCapture: assistant('asdfgh'),
  );
  screenGoldens(
    'rehber_reddedildi',
    location: homePath,
    beforeCapture: assistant('Namazı kaçırırsam günah mı?'),
  );
  screenGoldens(
    'rehber_az_soru',
    location: homePath,
    questions: () => FakeQuestions(available: (_) => 12),
    beforeCapture: assistant('Bana namazdan 20 soru sor.'),
  );

  // Yüksek kalite (kullanıcı kararı 2026-12-15: azami kalite). Cam'da her
  // üst düzey cam gerçek bulanıklık alır; Oyun ve Modern Dengeli ile aynı
  // görünür (cam yok).
  screenGoldens(
    'ana_ekran_yuksek',
    location: homePath,
    quality: VisualQualityPreference.high,
  );
  screenGoldens(
    'profil_sekmesi_yuksek',
    location: profilePath,
    otherProfiles: [nar],
    palettes: const [IyPalette.camNight, IyPalette.camDay],
    quality: VisualQualityPreference.high,
  );
  screenGoldens(
    'rehber_hazir_yuksek',
    location: homePath,
    palettes: const [IyPalette.camNight, IyPalette.camDay],
    quality: VisualQualityPreference.high,
    beforeCapture: assistant('Bana namazdan 20 soru sor.'),
  );

  // Şeffaflığı azalt (Cam gece): cam yüzeyler opak.
  screenGoldens(
    'rehber_sayfasi_seffafsiz',
    location: homePath,
    palettes: const [IyPalette.camNight],
    reduceTransparency: true,
    beforeCapture: assistant('Bana namazdan 20 soru sor.'),
  );
  screenGoldens(
    'yarisma_ayarlari_seffafsiz',
    location: settingsPath,
    palettes: const [IyPalette.camNight],
    reduceTransparency: true,
  );

  // Diyaloglar: az soru onayı ve profil silme onayı.
  screenGoldens(
    'az_soru_diyalogu',
    location: homePath,
    settings: ProfileSettings(count: 20),
    questions: () => FakeQuestions(available: (_) => 12),
    beforeCapture: (tester) async {
      await tester.ensureVisible(find.byKey(homeStartKey));
      await tester.pump();
      await tester.tap(find.byKey(homeStartKey));
      await settle(tester);
    },
  );
  screenGoldens(
    'profil_silme_diyalogu',
    location: profileEditLocation(1),
    overrides: gateOverrides,
    beforeCapture: (tester) async {
      await tester.ensureVisible(find.byKey(profileDeleteKey));
      await tester.pump();
      await tester.tap(find.byKey(profileDeleteKey));
      await settle(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ParentGateDialog)),
      );
      final answer = container.read(parentGateLogicProvider).question!.answer;
      await tester.enterText(find.byKey(parentGateAnswerKey), '$answer');
      await tester.pump();
      await tester.tap(find.byKey(parentGateConfirmKey));
      await settle(tester);
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
    },
  );
}
