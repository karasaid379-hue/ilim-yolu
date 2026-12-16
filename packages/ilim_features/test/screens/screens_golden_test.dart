import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/round_testing.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assistant.dart';
import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart';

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
  _roundGoldens();
}

/// Yarışma ekranı golden'ları (A4 P6, G25): dört palet × metin ölçeği 1.0 ve
/// 1.6. Varsayılan "hareketi azalt" açıktır (öteki ekranlarla aynı; kare
/// kare deterministik, Cam zemini durağan). Hareketli kipin tek bir anı
/// `*_hareketli` adlarıyla ayrıca alınır: saat ve çerçeve birlikte ilerler,
/// bu yüzden kare her çalıştırmada aynıdır.
///
/// Sahne, sahte saatle kurulur: [setup] ekranı istenen ana getirir.
void _roundGoldens() {
  const reading = 9; // ≤10 yaş: okuma evresi var (bütün paletlerde)

  // Geri sayım: puan barı yok, yerinde tur bilgisi (2026-12-16). Üç satırlı
  // en dolu durum (klasik + okuma evresi + eksi puan: 19 yaş, sesli okuma
  // açık) ve süresiz (palet yaşı; Oyun'da okuma evresi var).
  roundGoldens(
    'tur_geri_sayim',
    age: 19,
    penalty: true,
    readAloud: FakeQuestionReadAloud.new,
    setup: (rig) async {
      await rig.elapse(900); // geri sayım "2"de
    },
  );
  roundGoldens(
    'tur_geri_sayim_suresiz',
    mode: QuizMode.untimed,
    setup: (rig) async {
      await rig.elapse(900);
    },
  );
  roundGoldens(
    'tur_soru_bosta',
    setup: (rig) async {
      await rig.toAsking();
      await rig.elapse(2000);
    },
  );
  roundGoldens(
    'tur_dogru_x3',
    setup: (rig) async {
      await rig.play(const PlayStep.correct(500));
      await rig.play(const PlayStep.correct(500));
      await rig.toAsking();
      await rig.correctAt(2000);
      await rig.elapse(100);
    },
  );
  // Tasarım incelemesi oyun-3: 4 basamaklı toplamda ×1.6'da "+puan" sayıyı,
  // "Taştı!" etiketini ve seri rozetini örtmez.
  roundGoldens(
    'tur_dogru_dort_basamak',
    scales: const [1.6],
    setup: (rig) async {
      for (var i = 0; i < 9; i++) {
        await rig.play(const PlayStep.correct(500));
      }
      await rig.toAsking();
      await rig.correctAt(500);
      await rig.elapse(100);
      final s = rig.state;
      expect(s.phase, RoundPhase.feedback);
      expect(s.summary.rawScore + s.shownBonus, greaterThanOrEqualTo(1000));
    },
  );
  roundGoldens(
    'tur_yanlis',
    setup: (rig) async {
      await rig.toAsking();
      await rig.wrongAt(3000);
      await rig.elapse(100);
    },
  );
  roundGoldens(
    'tur_sure_doldu',
    setup: (rig) async {
      await rig.toAsking();
      await rig.expire();
    },
  );
  roundGoldens(
    'tur_okuma',
    age: reading,
    setup: (rig) async {
      while (rig.state.phase == RoundPhase.countdown) {
        await rig.elapse(100);
      }
      await rig.elapse(500);
    },
  );
  roundGoldens(
    'tur_suresiz',
    mode: QuizMode.untimed,
    setup: (rig) async {
      await rig.toAsking();
      await rig.elapse(2000);
    },
  );
  roundGoldens(
    'tur_sonu',
    setup: (rig) async {
      await rig.playAll(exampleAB);
    },
  );
  roundGoldens(
    'tur_ara_verildi',
    setup: (rig) async {
      await rig.toAsking();
      await rig.elapse(3000);
      await rig.backgroundAndReturn();
    },
  );
  roundGoldens(
    'tur_kayit_hatasi',
    rounds: () => FakeRounds(failSaves: 1),
    setup: (rig) async {
      await rig.playAll(exampleC);
    },
  );

  // Şeffaflığı azalt (Cam): cam yüzeyler opak.
  const cam = [IyPalette.camNight, IyPalette.camDay];
  roundGoldens(
    'tur_soru_bosta_seffafsiz',
    palettes: cam,
    reduceTransparency: true,
    setup: (rig) async {
      await rig.toAsking();
      await rig.elapse(2000);
    },
  );
  roundGoldens(
    'tur_ara_verildi_seffafsiz',
    palettes: cam,
    reduceTransparency: true,
    setup: (rig) async {
      await rig.toAsking();
      await rig.elapse(3000);
      await rig.backgroundAndReturn();
    },
  );
  roundGoldens(
    'tur_sonu_seffafsiz',
    palettes: cam,
    reduceTransparency: true,
    setup: (rig) async {
      await rig.playAll(exampleAB);
    },
  );

  // Hareketli kip: tek bir an (Oyun ve Cam gece, ×1.0).
  const motion = [IyPalette.oyun, IyPalette.camNight];
  roundGoldens(
    'tur_dogru_x3_hareketli',
    palettes: motion,
    scales: const [1.0],
    reduceMotion: false,
    setup: (rig) async {
      for (var i = 0; i < 2; i++) {
        await rig.toAsking();
        await rig.correctAt(500);
        await rig.endFeedback();
      }
      await rig.toAsking();
      await rig.correctAt(2000);
      await rig.elapse(300);
    },
  );
  roundGoldens(
    'tur_yanlis_hareketli',
    palettes: motion,
    scales: const [1.0],
    reduceMotion: false,
    setup: (rig) async {
      await rig.toAsking();
      await rig.wrongAt(3000);
      await rig.elapse(300);
    },
  );
  roundGoldens(
    'tur_okuma_hareketli',
    palettes: motion,
    scales: const [1.0],
    age: reading,
    reduceMotion: false,
    setup: (rig) async {
      while (rig.state.phase == RoundPhase.countdown) {
        await rig.elapse(100);
      }
      await rig.elapse(500);
    },
  );
  roundGoldens(
    'tur_sonu_hareketli',
    palettes: motion,
    scales: const [1.0],
    reduceMotion: false,
    setup: (rig) async {
      await rig.playAll(exampleAB);
      await rig.elapse(600);
    },
  );
}

/// Bir yarışma sahnesini paletler × ölçekler için çizer ve
/// `goldens/<ad>/<palet>_<ölçek>.png` ile karşılaştırır. [setup] sahneyi
/// kurar (saat ve çerçeve [ScreenRig.elapse] ile birlikte ilerler).
void roundGoldens(
  String name, {
  required Future<void> Function(ScreenRig rig) setup,
  List<IyPalette> palettes = IyPalette.values,
  List<double> scales = goldenTextScales,
  int? age,
  QuizMode mode = QuizMode.classic,
  bool penalty = false,
  QuestionReadAloud Function()? readAloud,
  bool reduceMotion = true,
  bool reduceTransparency = false,
  FakeRounds Function()? rounds,
}) {
  for (final palette in palettes) {
    for (final scale in scales) {
      final scaleName = scale.toStringAsFixed(1);
      testWidgets('$name · ${palette.name} · ×$scaleName', tags: ['golden'], (
        tester,
      ) async {
        final rig = await ScreenRig.open(
          tester,
          palette: palette,
          age: age,
          mode: mode,
          penalty: penalty,
          readAloud: readAloud?.call(),
          textScale: scale,
          reduceMotion: reduceMotion,
          reduceTransparency: reduceTransparency,
          rounds: rounds?.call(),
        );
        await setup(rig);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$name/${palette.name}_$scaleName.png'),
        );
      });
    }
  }
}
