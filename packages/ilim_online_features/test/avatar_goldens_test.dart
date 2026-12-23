/// Yapay zekâ avatarı ekranlarının golden testleri: dört palet (Oyun, Cam
/// gece, Cam gündüz, Modern) × metin ölçeği 1.0 ve 1.6, 390 × 844.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_online_features/ilim_online_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'support/avatar_harness.dart';

const _scales = <double>[1.0, 1.6];
const _phone = Size(390, 844);
const _text = 'Öğretmenim, kitap okumayı ve bahçeyle uğraşmayı severim.';

/// [finder]'ı görünür alanın [alignment] oranındaki yerine kaydırır.
Future<void> _scrollTo(
  WidgetTester tester,
  Finder finder, {
  double alignment = 0,
}) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: alignment);
  await tester.pumpAndSettle();
}

void main() {
  void goldens(
    String name,
    Future<void> Function(WidgetTester tester, IyPalette palette, double scale)
    build,
  ) {
    for (final palette in IyPalette.values) {
      for (final scale in _scales) {
        final scaleName = scale.toStringAsFixed(1);
        testWidgets('$name · ${palette.name} · ×$scaleName', tags: ['golden'], (
          tester,
        ) async {
          await build(tester, palette, scale);
          expect(tester.takeException(), isNull, reason: 'taşma yok');
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/$name/${palette.name}_$scaleName.png'),
          );
        });
      }
    }
  }

  Future<AvatarUi> tab(
    WidgetTester tester,
    IyPalette palette,
    double scale, {
    bool consented = true,
    bool reduceTransparency = false,
  }) async {
    final ui = AvatarUi();
    if (consented) await ui.consented();
    await pumpPicker(
      tester,
      ui,
      selected: composedWoman(),
      palette: palette,
      textScale: scale,
      reduceTransparency: reduceTransparency,
      size: _phone,
    );
    return ui;
  }

  Future<void> openDialog(WidgetTester tester) async {
    await _scrollTo(tester, find.byKey(avatarAiEnableKey), alignment: 0.8);
    await tester.tap(find.byKey(avatarAiEnableKey));
    await tester.pumpAndSettle();
  }

  Future<void> suggest(WidgetTester tester, String text) async {
    await _scrollTo(tester, find.byKey(avatarAiSuggestKey), alignment: 0.8);
    await suggestWith(tester, text);
  }

  goldens('yz_avatar_kapali', (tester, palette, scale) async {
    await tab(tester, palette, scale, consented: false);
  });
  goldens('yz_avatar_bilgilendirme', (tester, palette, scale) async {
    await tab(tester, palette, scale, consented: false);
    await openDialog(tester);
  });
  // Metin kayar, düğmeler sabittir: metnin sonu.
  goldens('yz_avatar_bilgilendirme_alt', (tester, palette, scale) async {
    await tab(tester, palette, scale, consented: false);
    await openDialog(tester);
    await tester.ensureVisible(
      find.textContaining('Profil ekranından kapatabilirsin'),
    );
    await tester.pumpAndSettle();
  });
  goldens('yz_avatar_form', (tester, palette, scale) async {
    await tab(tester, palette, scale);
  });
  goldens('yz_avatar_form_alt', (tester, palette, scale) async {
    await tab(tester, palette, scale);
    await tester.enterText(
      find.descendant(
        of: find.byKey(avatarAiTextKey),
        matching: find.byType(TextField),
      ),
      _text,
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(avatarAiSuggestKey), alignment: 1);
  });
  goldens('yz_avatar_tercihler', (tester, palette, scale) async {
    await tab(tester, palette, scale);
    await _scrollTo(tester, find.byKey(avatarAiPrefsKey), alignment: 0.5);
    await tester.tap(find.byKey(avatarAiPrefsKey));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(avatarAiPrefsKey));
  });
  goldens('yz_avatar_baslat', (tester, palette, scale) async {
    await tab(tester, palette, scale);
    await _scrollTo(tester, find.text('Yazmaya başla'));
  });
  goldens('yz_avatar_sonuc', (tester, palette, scale) async {
    await tab(tester, palette, scale);
    await suggest(tester, _text);
    await _scrollTo(tester, find.text('Öneriler'));
  });
  goldens('yz_avatar_uyari', (tester, palette, scale) async {
    await tab(tester, palette, scale);
    await suggest(tester, 'Kitap okurum, numaram 0500 000 00 01.');
    await _scrollTo(tester, find.byKey(avatarAiMessageKey), alignment: 1);
  });
  goldens('yz_avatar_bolum', (tester, palette, scale) async {
    final ui = AvatarUi();
    await ui.consented();
    await pumpSection(tester, ui, palette: palette, textScale: scale);
  });
  // "Şeffaflığı azalt" açıkken sekme (Cam'da opak yüzey).
  goldens('yz_avatar_form_seffafligi_azalt', (tester, palette, scale) async {
    await tab(tester, palette, scale, reduceTransparency: true);
  });
}
