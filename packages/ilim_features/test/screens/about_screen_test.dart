// "Hakkında" ve "Lisanslar" ekranları (A7).

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/all_screens.dart';
import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/text_contrast.dart';

/// Kaldırılınca kaybolan sahte eski kopya.
final class _OldData implements OldUserDataStore {
  bool present = true;

  @override
  Future<bool> exists() async => present;

  @override
  Future<void> remove() async => present = false;
}

Future<Harness> _open(
  WidgetTester tester, {
  String location = aboutPath,
  ContentPackState? pack,
  IyPalette palette = IyPalette.camNight,
  List<Override> overrides = const [],
}) => pumpApp(
  tester,
  palette: palette,
  profile: sampleProfile(age: ageForPalette(palette)),
  initialLocation: location,
  contentPackState: pack ?? sourcedPackState,
  overrides: [appVersionProvider.overrideWithValue('1.2.3+4'), ...overrides],
);

Future<void> _tapKey(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await settle(tester);
  await tester.tap(find.byKey(key));
  await settle(tester);
}

void main() {
  testWidgets('Profil sekmesinden açılır ve geri döner', (tester) async {
    final app = await _open(tester, location: profilePath);

    await _tapKey(tester, profileAboutKey);

    expect(app.location, aboutPath);
    expect(find.byType(AboutScreen), findsOneWidget);
    app.router.pop();
    await settle(tester);
    expect(app.location, profilePath);
  });

  testWidgets('sürüm, paket sürümü, kaynaklar ve gizlilik; dış bağlantı yok', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text('İlim Yolu'), findsOneWidget);
    expect(find.text('Sürüm 1.2.3 (4)'), findsOneWidget);
    expect(find.text('Paket sürümü 9.9.9'), findsOneWidget);
    expect(find.text('Yayınevi: Kukla Yayınevi'), findsOneWidget);
    expect(find.text('Baskı ya da çeviri: 3. baskı'), findsOneWidget);
    expect(find.text('Lisans: Kukla kullanım izni'), findsOneWidget);
    expect(
      find.text('Kukla atıf metni; izinle kullanılmıştır.'),
      findsOneWidget,
    );
    // Yalnız adı bilinen kaynakta başka alan uydurulmaz.
    expect(find.text('Yalnız adı bilinen kukla eser'), findsOneWidget);
    expect(find.textContaining('Yayınevi:'), findsOneWidget);
    expect(find.textContaining('yalnız bu cihazda'), findsOneWidget);
    expect(find.textContaining('Reklam ve izleme yok'), findsOneWidget);
    expect(
      find.textContaining('verileri temizlenirse profil ve puanlar kaybolur'),
      findsOneWidget,
    );
    expect(find.textContaining('http'), findsNothing);
    expect(find.textContaining('@'), findsNothing);
    expect(find.byKey(oldDataCopyKey), findsNothing);
  });

  testWidgets('paket kaynak taşımıyorsa açıkça söylenir', (tester) async {
    await _open(tester, pack: testPackState);

    expect(find.text('Bu pakette kaynak künyesi yok.'), findsOneWidget);
    expect(find.textContaining('Yayınevi:'), findsNothing);
  });

  testWidgets('paket kullanılamıyorsa künye gösterilmez', (tester) async {
    await _open(tester, pack: missingPackState);

    expect(find.textContaining('yüklenemediği için'), findsOneWidget);
    expect(find.textContaining('Paket sürümü'), findsNothing);
  });

  testWidgets('eski kopya burada da kapı ve onayla kaldırılır', (tester) async {
    final old = _OldData();
    await _open(
      tester,
      overrides: [
        oldUserDataStoreProvider.overrideWithValue(old),
        ...gateOverrides(),
      ],
    );

    await _tapKey(tester, oldDataCopyKey);
    final element = tester.element(find.byType(ParentGateDialog));
    final question = ProviderScope.containerOf(element)
        .read(parentGateLogicProvider)
        .question!;
    await tester.enterText(
      find.byKey(parentGateAnswerKey),
      '${question.answer}',
    );
    await tester.pump();
    await _tapKey(tester, parentGateConfirmKey);
    expect(old.present, isTrue, reason: 'onaydan önce silinmez');
    await _tapKey(tester, confirmAcceptKey);

    expect(old.present, isFalse);
    expect(find.byKey(oldDataCopyKey), findsNothing);
  });

  // Satır "Risale-" / "i Nur" diye bölünmesin: tireden sonra görünmez
  // birleştirici (U+2060) vardır. U+2011 yazı tiplerimizin çoğunda yoktur.
  testWidgets('"Risale-i" hiçbir genişlikte tirede bölünmez', (tester) async {
    await _open(tester);
    final description = find.textContaining('konularında');
    final text = tester.widget<Text>(description).data!;
    const joined = 'Risale-\u2060i';
    final start = text.indexOf(joined);
    expect(start, isNonNegative);

    for (final palette in IyPalette.values) {
      final style = IyType.forPalette(palette).body;
      TextPainter painter(String value) => TextPainter(
        text: TextSpan(text: value, style: style),
        textDirection: TextDirection.ltr,
      );
      // Birleştirici genişlik ve satır yüksekliği eklemez (yedek yazı
      // tipinden görünür bir karakter gelmez).
      final joinedPainter = painter('Risale-\u2060i')..layout();
      final plainPainter = painter('Risale-i')..layout();
      expect(joinedPainter.size, plainPainter.size, reason: palette.name);

      for (var width = plainPainter.width + 1; width <= 420; width += 3) {
        final paragraph = painter(text)..layout(maxWidth: width);
        final tops = paragraph
            .getBoxesForSelection(
              TextSelection(
                baseOffset: start,
                extentOffset: start + joined.length,
              ),
            )
            .map((box) => box.top)
            .toSet();
        expect(tops, hasLength(1), reason: '${palette.name} $width');
        paragraph.dispose();
      }
      joinedPainter.dispose();
      plainPainter.dispose();
    }
  });

  group('lisanslar', () {
    testWidgets('Hakkında\'dan açılır; ada dokununca metin açılıp kapanır', (
      tester,
    ) async {
      final app = await _open(tester, overrides: licenseOverrides);

      await _tapKey(tester, aboutLicensesKey);

      expect(app.location, licensesPath);
      expect(find.text('kukla_paket'), findsOneWidget);
      expect(find.text('Kukla lisans paragrafı.'), findsNothing);
      await _tapKey(tester, licenseGroupKey('kukla_paket'));
      expect(find.text('Kukla lisans paragrafı.'), findsOneWidget);
      await _tapKey(tester, licenseGroupKey('kukla_paket'));
      expect(find.text('Kukla lisans paragrafı.'), findsNothing);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('LicenseRegistry kayıtları ada göre gruplanıp sıralanır', (
      tester,
    ) async {
      LicenseRegistry.reset();
      addTearDown(LicenseRegistry.reset);
      LicenseRegistry.addLicense(
        () => Stream.fromIterable(const [
          LicenseEntryWithLineBreaks(['zeta'], 'Z metni'),
          LicenseEntryWithLineBreaks(['Alfa', 'zeta'], 'Ortak metin'),
        ]),
      );
      final app = await _open(tester, location: licensesPath);

      final groups = await app.container.read(licenseGroupsProvider.future);

      expect([for (final g in groups) g.name], ['Alfa', 'zeta']);
      expect(groups.last.paragraphs, ['Z metni', 'Ortak metin']);
    });

    testWidgets('yükleniyor, boş ve hata durumları yazıyla söylenir', (
      tester,
    ) async {
      for (final (override, text) in [
        (
          licenseGroupsProvider.overrideWithValue(const AsyncLoading()),
          'Lisanslar yükleniyor',
        ),
        (
          licenseGroupsProvider.overrideWithValue(const AsyncData([])),
          'Gösterilecek lisans yok.',
        ),
        (
          licenseGroupsProvider.overrideWithValue(
            AsyncError(StateError('kukla'), StackTrace.empty),
          ),
          'Lisanslar okunamadı.',
        ),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await _open(tester, location: licensesPath, overrides: [override]);

        expect(find.text(text), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('erişilebilirlik', () {
    for (final palette in IyPalette.values) {
      for (final (name, location) in const [
        ('Hakkında', aboutPath),
        ('Lisanslar', licensesPath),
      ]) {
        for (final highContrast in [false, true]) {
          testWidgets('$name · ${palette.name}'
              '${highContrast ? ' · yüksek kontrast' : ''}', (tester) async {
            await pumpApp(
              tester,
              palette: palette,
              highContrast: highContrast,
              profile: sampleProfile(age: ageForPalette(palette)),
              initialLocation: location,
              contentPackState: sourcedPackState,
              overrides: licenseOverrides,
            );
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectTextContrast(
              tester,
              meetsGuideline(textContrastGuideline),
            );
          });
        }
      }
    }
  });

  group('golden', () {
    screenGoldens(
      'hakkinda',
      location: aboutPath,
      contentPackState: sourcedPackState,
      overrides: () => [
        appVersionProvider.overrideWithValue('1.0.0+1'),
        oldUserDataStoreProvider.overrideWithValue(PresentOldData()),
      ],
    );
    screenGoldens(
      'lisanslar',
      location: licensesPath,
      overrides: () => licenseOverrides,
      beforeCapture: (tester) async {
        await tester.tap(find.byKey(licenseGroupKey('kukla_paket')));
        await settle(tester);
      },
    );
  });
}
