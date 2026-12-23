/// Avatar oluşturucunun golden'ları (onaylı taslak `B6-olustur`): kişi adımı,
/// üst, kaydırılmış, öneri açık ve amblem; 4 palet × 1.0 / 1.6.
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/composer.dart';
import '../support/harness.dart';

/// Taslaktaki gibi: Oyun'da kız çocuk, Cam'da erkek, Modern'de kadın.
AvatarSpec _start(WidgetTester tester) {
  final palette = IyTheme.of(tester.element(find.byType(Scaffold).first))
      .palette;
  return switch (palette) {
    IyPalette.oyun => avatarStarterCharacter(
      'figure.kiz',
    ).copyWith(accessoryIds: ['acc.fidan'], backgroundId: 'bg.bahce'),
    IyPalette.camNight || IyPalette.camDay => avatarStarterCharacter(
      'figure.erkek',
    ).copyWith(accessoryIds: ['acc.kulaklik'], backgroundId: 'bg.gece'),
    IyPalette.modern => avatarStarterCharacter('figure.kadin').copyWith(
      accessoryIds: ['acc.gozluk', 'acc.fincan'],
      backgroundId: 'bg.kutuphane',
    ),
  };
}

/// [step] eksi ise yukarı doğru arar.
Future<void> _scrollTo(
  WidgetTester tester,
  Key key, {
  double step = 200,
}) async {
  await tester.scrollUntilVisible(
    find.byKey(key),
    step,
    scrollable: find
        .descendant(
          of: find.byKey(composerScrollKey),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(find.byKey(key));
  await settle(tester);
}

void main() {
  void golden(String name, Future<void> Function(WidgetTester) before) =>
      screenGoldens(
        name,
        location: profileEditLocation(1),
        beforeCapture: before,
      );

  golden('avatar_kisi', (tester) async {
    await openComposer(tester);
  });

  golden('avatar_ust', (tester) async {
    await openComposer(tester, start: _start(tester));
  });

  golden('avatar_kaydirilmis', (tester) async {
    await openComposer(tester, start: _start(tester));
    await _scrollTo(tester, const ValueKey('tumu-accessory'));
    await tapKey(tester, const ValueKey('tumu-accessory'));
    await _scrollTo(tester, const ValueKey('bolum-outfit'), step: -100);
  });

  golden('avatar_oneri', (tester) async {
    await openComposer(tester, start: _start(tester));
    await tapKey(tester, const ValueKey('oner-baslik'));
    await tapKey(tester, const ValueKey('ugras-books'));
    await tapKey(tester, const ValueKey('ugras-nature'));
    await tapKey(tester, const ValueKey('renk-turquoise'));
    await tapKey(tester, const ValueKey('tarz-casual'));
    await tapKey(tester, const ValueKey('oner'));
    await _scrollTo(tester, const ValueKey('oner-baslik'), step: -100);
  });

  // Durum golden'ları: her biri tek temada.
  screenGoldens(
    'avatar_cikis',
    location: profileEditLocation(1),
    palettes: const [IyPalette.camNight],
    // "Rastgele" golden'da hep aynı avatarı versin.
    overrides: () => [avatarRandomProvider.overrideWithValue(Random(7))],
    beforeCapture: (tester) async {
      await openComposer(tester, start: _start(tester));
      await tapKey(tester, composerRandomKey);
      await tapKey(tester, composerCancelKey);
    },
  );

  screenGoldens(
    'avatar_el',
    location: profileEditLocation(1),
    palettes: const [IyPalette.oyun],
    beforeCapture: (tester) async {
      await openComposer(tester, start: _start(tester));
      await _scrollTo(tester, const ValueKey('tumu-accessory'));
      await tapKey(tester, const ValueKey('tumu-accessory'));
      await tapPart(tester, 'acc.alet');
    },
  );

  screenGoldens(
    'avatar_uyumsuz',
    location: profileEditLocation(1),
    palettes: const [IyPalette.modern],
    beforeCapture: (tester) async {
      await openComposer(tester, start: _start(tester));
      await _scrollTo(tester, const ValueKey('tumu-accessory'));
      await tapKey(tester, const ValueKey('tumu-accessory'));
      await _scrollTo(tester, const ValueKey('acc.atki'));
    },
  );

  screenGoldens(
    'avatar_yuksek_kontrast',
    location: profileEditLocation(1),
    palettes: const [IyPalette.camNight],
    highContrast: true,
    beforeCapture: (tester) async {
      await openComposer(tester, start: _start(tester));
    },
  );

  screenGoldens(
    'avatar_seffafsiz',
    location: profileEditLocation(1),
    palettes: const [IyPalette.camDay],
    reduceTransparency: true,
    beforeCapture: (tester) async {
      await openComposer(tester);
    },
  );

  golden('avatar_amblem', (tester) async {
    await openComposer(
      tester,
      start: avatarStarterEmblem().copyWith(
        motifId: 'motif.kedi',
        patternId: 'pat.nokta',
        paletteId: 'pal.turuncu',
      ),
    );
  });
}
