/// Bütün Dal 1 ekranlarını tek yerden açan liste: geniş ekran, sistem
/// çubuğu payı ve uzun metin testleri aynı ekranları gezer.
library;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'assistant.dart';
import 'composer.dart';
import 'fakes.dart';
import 'harness.dart';
import 'round_support.dart';
import 'stats_cases.dart';

/// Ekranın bir açılışı: palet, boyut, metin ölçeği ve profil adı.
typedef ScreenOpen = ({
  IyPalette palette,
  Size size,
  double textScale,
  String name,
});

/// Ekran adı ve açıcısı.
typedef ScreenCase = ({
  String name,
  Future<void> Function(WidgetTester tester, ScreenOpen open) pump,
});

Future<Harness> _app(
  WidgetTester tester,
  ScreenOpen open,
  String location, {
  bool withProfile = true,
  List<Override> overrides = const [],
  ContentPackState? contentPackState,
}) {
  final profile = sampleProfile(
    age: ageForPalette(open.palette),
    name: open.name,
  );
  return pumpApp(
    tester,
    palette: open.palette,
    size: open.size,
    textScale: open.textScale,
    profile: withProfile ? profile : null,
    profiles: FakeProfiles(
      profiles: [
        if (withProfile) ...[profile, ...statsOthers],
      ],
    ),
    initialLocation: location,
    overrides: overrides,
    contentPackState: contentPackState,
  );
}

/// Kurulu paket, uzun kaynak künyesiyle (Hakkında).
final ContentPackState sourcedPackState = ContentPackState.ready(
  ContentPackManifest(
    packVersion: '9.9.9',
    schemaVersion: contentSchemaVersion,
    questionCount: 100,
    sha256: '0' * 64,
    createdAt: DateTime.utc(2026),
    dev: false,
    contentHash: '0' * 64,
    sources: const [
      PackSourceCredit(
        title: 'Kukla kaynak eserinin oldukça uzun adı, birinci cilt',
        publisher: 'Kukla Yayınevi',
        edition: '3. baskı',
        license: 'Kukla kullanım izni',
        attribution: 'Kukla atıf metni; izinle kullanılmıştır.',
      ),
      PackSourceCredit(title: 'Yalnız adı bilinen kukla eser'),
    ],
  ),
);

/// Sahte lisanslar (gerçek kayıt testte boştur).
final List<Override> licenseOverrides = [
  licenseGroupsProvider.overrideWith(
    (ref) async => const [
      LicenseGroup('kukla_paket', ['Kukla lisans paragrafı.']),
      LicenseGroup('Kukla yazı tipi (yazı tipi)', ['Kukla metin.']),
    ],
  ),
];

/// Eski kayıt kopyası varmış gibi.
final class PresentOldData implements OldUserDataStore {
  @override
  Future<bool> exists() async => true;

  @override
  Future<void> remove() async {}
}

/// Kullanılamayan soru paketi.
const ContentPackState missingPackState = ContentPackState.unavailable(
  ContentPackProblem.missing,
);

Future<ScreenRig> _round(WidgetTester tester, ScreenOpen open) =>
    ScreenRig.open(
      tester,
      palette: open.palette,
      size: open.size,
      textScale: open.textScale,
    );

/// Bütün Dal 1 ekranları ve katmanları.
final List<ScreenCase> allScreens = [
  (
    name: 'profil_olustur',
    pump: (t, o) => _app(t, o, profileCreatePath, withProfile: false),
  ),
  (name: 'ana_ekran', pump: (t, o) => _app(t, o, homePath)),
  (
    name: 'ana_ekran_paket_hatasi',
    pump: (t, o) => _app(
      t,
      o,
      homePath,
      contentPackState: missingPackState,
      overrides: [contentReloadProvider.overrideWithValue(() async {})],
    ),
  ),
  (name: 'yarisma_ayarlari', pump: (t, o) => _app(t, o, settingsPath)),
  (
    name: 'profil_sekmesi',
    pump: (t, o) => _app(
      t,
      o,
      profilePath,
      overrides: [oldUserDataStoreProvider.overrideWithValue(PresentOldData())],
    ),
  ),
  (name: 'profil_duzenle', pump: (t, o) => _app(t, o, profileEditLocation(1))),
  (name: 'gorunum', pump: (t, o) => _app(t, o, appearancePath)),
  (name: 'ses', pump: (t, o) => _app(t, o, soundPath)),
  (
    name: 'hakkinda',
    pump: (t, o) => _app(
      t,
      o,
      aboutPath,
      contentPackState: sourcedPackState,
      overrides: [
        appVersionProvider.overrideWithValue('1.0.0+1'),
        oldUserDataStoreProvider.overrideWithValue(PresentOldData()),
      ],
    ),
  ),
  (
    name: 'lisanslar',
    pump: (t, o) => _app(t, o, licensesPath, overrides: licenseOverrides),
  ),
  for (final item in statsCases)
    (
      name: item.name,
      pump: (t, o) async {
        await pumpStatsCase(
          t,
          item,
          o.palette,
          size: o.size,
          textScale: o.textScale,
        );
      },
    ),
  (
    name: 'tur_geri_sayim',
    pump: (t, o) async {
      await _round(t, o);
    },
  ),
  (
    name: 'tur_soru',
    pump: (t, o) async {
      await (await _round(t, o)).toAsking();
    },
  ),
  (
    name: 'tur_cikis_onayi',
    pump: (t, o) async {
      final rig = await _round(t, o);
      await rig.toAsking();
      await rig.systemBack();
      await rig.elapse(400);
    },
  ),
  (
    name: 'tur_ara',
    pump: (t, o) async {
      final rig = await _round(t, o);
      await rig.toAsking();
      await rig.backgroundAndReturn();
      await rig.elapse(400);
    },
  ),
  (
    name: 'rehber',
    pump: (t, o) async {
      await openAssistant(
        t,
        age: ageForPalette(o.palette),
        palette: o.palette,
        size: o.size,
        textScale: o.textScale,
      );
    },
  ),
  (
    name: 'avatar_olusturucu',
    pump: (t, o) async {
      await _app(t, o, profileEditLocation(1));
      await openComposer(t);
    },
  ),
  (
    name: 'ebeveyn_kapisi',
    pump: (t, o) async {
      await _app(t, o, profilePath, overrides: gateOverrides());
      await t.ensureVisible(find.byKey(profileAddKey));
      await t.pump();
      await t.tap(find.byKey(profileAddKey));
      await settle(t);
    },
  ),
];

/// Ağaçtaki dikey kaydırıcıları sonuna götürür (alttaki öğeler de
/// denetlensin).
Future<void> scrollAllToEnd(WidgetTester tester) async {
  for (var round = 0; round < 12; round++) {
    var moved = false;
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      final position = state.position;
      if (axisDirectionToAxis(state.axisDirection) != Axis.vertical ||
          !position.hasContentDimensions) {
        continue;
      }
      final target = position.axisDirection == AxisDirection.up
          ? position.minScrollExtent
          : position.maxScrollExtent;
      if ((position.pixels - target).abs() > 0.5) {
        position.jumpTo(target);
        moved = true;
      }
    }
    if (!moved) break;
    await tester.pump(const Duration(milliseconds: 100));
  }
}
