// Kurtarma ekranı, soru paketi sorunu ve eski kayıt kopyası (A7 veri
// dayanıklılığı).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/round_support.dart' show kuklaConfig;

/// Sahte eski kopya.
final class _FakeOldData implements OldUserDataStore {
  _FakeOldData({this.present = true, this.fails = false});

  bool present;
  final bool fails;
  int removals = 0;

  @override
  Future<bool> exists() async => present;

  @override
  Future<void> remove() async {
    if (fails) throw StateError('kukla');
    removals++;
    present = false;
  }
}

/// Kurtarma ekranının çağırdıkları.
final class _Calls {
  final List<String> log = [];
  bool fail = false;

  /// Verilirse işlem bu tamamlanana kadar sürer.
  Completer<void>? pending;

  Future<void> call(String name) async {
    log.add(name);
    await pending?.future;
    if (fail) throw StateError('kukla');
  }
}

Widget _recovery(
  _Calls calls, {
  bool hasOldCopy = false,
  int readableProfiles = 0,
  IyPalette palette = IyPalette.modern,
  double textScale = 1,
  bool highContrast = false,
}) => ProviderScope(
  overrides: [
    deviceSettingsRepositoryProvider.overrideWithValue(FakeDeviceSettings()),
    ...gateOverrides(),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: highContrast
        ? buildIyThemeForPalette(palette, highContrast: true)
        : themeForPalette(palette),
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: true,
      ),
      child: IyVisualSettings(
        reduceMotion: true,
        camBrightness: palette == IyPalette.camDay
            ? Brightness.light
            : Brightness.dark,
        child: child!,
      ),
    ),
    home: DataRecoveryScreen(
      hasOldCopy: hasOldCopy,
      readableProfiles: readableProfiles,
      onRetry: () => calls('retry'),
      onStartFresh: () => calls('fresh'),
      onRemove: () => calls('remove'),
    ),
  ),
);

Future<void> _tapKey(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

/// Açık ebeveyn kapısını doğru ya da yanlış cevaplar.
Future<void> _gate(WidgetTester tester, {bool correct = true}) async {
  final element = tester.element(find.byType(ParentGateDialog));
  final question = ProviderScope.containerOf(element)
      .read(parentGateLogicProvider)
      .question!;
  await tester.enterText(
    find.byKey(parentGateAnswerKey),
    '${correct ? question.answer : question.answer + 1}',
  );
  await tester.pump();
  await _tapKey(tester, parentGateConfirmKey);
}

void main() {
  group('kurtarma ekranı', () {
    testWidgets('açıklar, geri yükleme vaat etmez; yeniden dene kapısızdır', (
      tester,
    ) async {
      final calls = _Calls();
      await tester.pumpWidget(_recovery(calls));

      expect(find.text('Kayıtlar okunamıyor'), findsOneWidget);
      expect(find.textContaining('geri gelmeyebilir'), findsOneWidget);
      // Eski dosyanın yeri onay kutusunda okunur.
      expect(find.textContaining('Profil bölümünden'), findsNothing);
      expect(find.textContaining('profil var'), findsNothing);
      expect(find.textContaining('saklanan eski kopya'), findsNothing);
      expect(calls.log, isEmpty);

      await _tapKey(tester, recoveryRetryKey);

      expect(find.byType(ParentGateDialog), findsNothing);
      expect(calls.log, ['retry']);
    });

    testWidgets('okunabilen profil ve var olan kopya söylenir', (tester) async {
      await tester.pumpWidget(
        _recovery(_Calls(), hasOldCopy: true, readableProfiles: 2),
      );

      expect(find.textContaining('2 profil var'), findsOneWidget);
      expect(find.textContaining('saklanan eski kopya'), findsNothing);
    });

    testWidgets('sıra: yeniden dene, ayrıntı, yeni başla, en altta kaldır', (
      tester,
    ) async {
      await tester.pumpWidget(_recovery(_Calls(), readableProfiles: 2));

      final tops = [
        find.text('Kayıtlar okunamıyor'),
        find.byKey(recoveryRetryKey),
        find.textContaining('2 profil var'),
        find.byKey(recoveryStartFreshKey),
        find.byType(Divider),
        find.byKey(recoveryRemoveKey),
      ].map((finder) => tester.getTopLeft(finder).dy).toList();
      expect(tops, [...tops]..sort());
      expect(
        find.descendant(
          of: find.byKey(recoveryRemoveKey),
          matching: find.byType(IyGlyphIcon),
        ),
        findsOneWidget,
      );
    });

    for (final size in const [Size(320, 568), Size(390, 844)]) {
      testWidgets('1.6 yazıda ${size.width.toInt()}×${size.height.toInt()} ilk '
          'ekranda Yeniden dene görünür', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final palette in IyPalette.values) {
          await tester.pumpWidget(
            _recovery(
              _Calls(),
              hasOldCopy: true,
              readableProfiles: 2,
              palette: palette,
              textScale: 1.6,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.getRect(find.byKey(recoveryRetryKey)).bottom,
            lessThanOrEqualTo(size.height),
            reason: palette.name,
          );
        }
      });
    }

    testWidgets('onay kutusunda birincil ve ilk düğme vazgeçmektir', (
      tester,
    ) async {
      await tester.pumpWidget(_recovery(_Calls()));
      await _tapKey(tester, recoveryRemoveKey);
      await _gate(tester);

      final cancel = tester.widget<IyButton>(find.byKey(confirmCancelKey));
      final accept = tester.widget<IyButton>(find.byKey(confirmAcceptKey));
      expect(cancel.variant, IyButtonVariant.primary);
      expect(accept.variant, IyButtonVariant.secondary);
      expect(
        tester.getTopLeft(find.byKey(confirmCancelKey)).dy,
        lessThan(tester.getTopLeft(find.byKey(confirmAcceptKey)).dy),
      );
    });

    for (final (key, name) in [
      (recoveryStartFreshKey, 'fresh'),
      (recoveryRemoveKey, 'remove'),
    ]) {
      testWidgets('$name: kapı ve açık onay olmadan yapılmaz', (tester) async {
        final calls = _Calls();
        await tester.pumpWidget(_recovery(calls, hasOldCopy: true));

        // Kapıdan vazgeçmek.
        await _tapKey(tester, key);
        await _tapKey(tester, parentGateCancelKey);
        expect(find.byKey(confirmAcceptKey), findsNothing);
        // Yanlış cevap.
        await _tapKey(tester, key);
        await _gate(tester, correct: false);
        expect(find.byKey(confirmAcceptKey), findsNothing);
        await _tapKey(tester, parentGateCancelKey);
        // Kapı geçildi, onaydan vazgeçildi.
        await _tapKey(tester, key);
        await _gate(tester);
        if (name == 'fresh') {
          // Eski dosyanın yeri ve eski kopyanın kaldırılacağı onayda yazar.
          expect(find.textContaining('Profil bölümünden'), findsOneWidget);
          expect(find.textContaining('saklanan eski kopya'), findsOneWidget);
        } else {
          expect(find.textContaining('geri alınamaz'), findsOneWidget);
        }
        await _tapKey(tester, confirmCancelKey);
        expect(calls.log, isEmpty);

        await _tapKey(tester, key);
        await _gate(tester);
        await _tapKey(tester, confirmAcceptKey);

        expect(calls.log, [name]);
      });
    }

    testWidgets('başarısız işlem ekranda söylenir; ekran açık kalır', (
      tester,
    ) async {
      final calls = _Calls()..fail = true;
      await tester.pumpWidget(_recovery(calls));

      await _tapKey(tester, recoveryRetryKey);

      expect(find.textContaining('İşlem tamamlanamadı'), findsOneWidget);
      expect(find.text('Yine açılamadı.'), findsNothing);
      expect(find.byType(DataRecoveryScreen), findsOneWidget);
      expect(
        tester.widget<IyButton>(find.byKey(recoveryRetryKey)).onPressed,
        isNotNull,
      );
    });

    testWidgets('işlem sürerken düğmeler devre dışıdır', (tester) async {
      final pending = Completer<void>();
      await tester.pumpWidget(_recovery(_Calls()..pending = pending));

      await _tapKey(tester, recoveryRetryKey);

      for (final key in [recoveryRetryKey, recoveryStartFreshKey]) {
        expect(tester.widget<IyButton>(find.byKey(key)).onPressed, isNull);
      }
      expect(find.text('Deneniyor…'), findsOneWidget);
      pending.complete();
      await tester.pumpAndSettle();
      // Ekran hâlâ duruyorsa açılış yine başarısızdır.
      expect(
        tester.getSemantics(find.text('Yine açılamadı.')),
        isSemantics(isLiveRegion: true),
      );
      expect(
        tester.widget<IyButton>(find.byKey(recoveryRetryKey)).onPressed,
        isNotNull,
      );
    });

    for (final palette in IyPalette.values) {
      for (final highContrast in [false, true]) {
        testWidgets('${palette.name}${highContrast ? ' yüksek kontrast' : ''}: '
            'kontrast ve dokunma hedefleri (ekran ve onay)', (tester) async {
          final handle = tester.ensureSemantics();
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _recovery(
              _Calls(),
              hasOldCopy: true,
              readableProfiles: 2,
              palette: palette,
              highContrast: highContrast,
            ),
          );
          await tester.pumpAndSettle();
          Future<void> check() async {
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
          }

          await check();
          await _tapKey(tester, recoveryStartFreshKey);
          await _gate(tester);
          await check();
          handle.dispose();
        });
      }
    }

    testWidgets('320×568 ve 2.0 yazıda taşmaz; düğmeler 48 dp ve etiketli', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final palette in IyPalette.values) {
        await tester.pumpWidget(
          _recovery(
            _Calls(),
            hasOldCopy: true,
            readableProfiles: 1,
            palette: palette,
            textScale: 2,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: palette.name);
        for (final key in [
          recoveryRetryKey,
          recoveryStartFreshKey,
          recoveryRemoveKey,
        ]) {
          await tester.ensureVisible(find.byKey(key));
          await tester.pumpAndSettle();
          expect(tester.getSize(find.byKey(key)).height, greaterThan(47.9));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }
      }
    });
  });

  group('kurtarma ekranı geniş ve yatay', () {
    for (final size in const [
      Size(600, 960),
      Size(1280, 800),
      Size(844, 390),
    ]) {
      testWidgets('${size.width.toInt()}×${size.height.toInt()}: sistem '
          'çubuklarının içinde, taşmasız', (tester) async {
        const padding = FakeViewPadding(top: 32, bottom: 48);
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1
          ..padding = padding
          ..viewPadding = padding;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _recovery(_Calls(), hasOldCopy: true, textScale: 1.6),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byKey(recoveryRemoveKey));
        await tester.pumpAndSettle();
        final button = tester.getRect(find.byKey(recoveryRemoveKey));
        expect(button.bottom, lessThanOrEqualTo(size.height - 48));
        expect(button.top, greaterThanOrEqualTo(32));
      });
    }
  });

  group('soru paketi sorunu', () {
    const broken = ContentPackState.unavailable(
      ContentPackProblem.checksumMismatch,
    );

    testWidgets('ana ekran "soru yok" değil paket hatası gösterir ve yeniden '
        'dener', (tester) async {
      var retries = 0;
      await pumpApp(
        tester,
        profile: sampleProfile(),
        contentPackState: broken,
        overrides: [
          contentReloadProvider.overrideWithValue(() async => retries++),
        ],
      );

      expect(find.text('Sorular yüklenemedi'), findsOneWidget);
      expect(find.textContaining('soru yok'), findsNothing);
      expect(find.byKey(homeStartKey), findsNothing);
      // Kullanıcı verisine giden yollar açık kalır.
      expect(find.byType(IyBottomNav), findsOneWidget);

      expect(find.text('Yine açılamadı.'), findsNothing);
      await _tapKey(tester, contentRetryKey);

      expect(retries, 1);
    });

    testWidgets('yeniden deneme yoksa düğme yok; katalog okunamazsa da aynı '
        'bölüm', (tester) async {
      await pumpApp(
        tester,
        profile: sampleProfile(age: 38),
        palette: IyPalette.modern,
        overrides: [
          topicCatalogProvider.overrideWithValue(
            AsyncError(StateError('kukla'), StackTrace.empty),
          ),
        ],
      );

      expect(find.text('Sorular yüklenemedi'), findsOneWidget);
      expect(find.textContaining('Profiliniz'), findsOneWidget);
      expect(find.byKey(contentRetryKey), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('yeniden denenirken düğme devre dışıdır', (tester) async {
      final pending = Completer<void>();
      await pumpApp(
        tester,
        profile: sampleProfile(),
        contentPackState: broken,
        overrides: [
          contentReloadProvider.overrideWithValue(() => pending.future),
        ],
      );
      IyButton retry() => tester.widget<IyButton>(find.byKey(contentRetryKey));

      await _tapKey(tester, contentRetryKey);
      expect(retry().onPressed, isNull);

      pending.complete();
      await settle(tester);
      expect(retry().onPressed, isNotNull);
    });

    testWidgets('yeniden deneme hata verirse uygulama çökmez', (tester) async {
      await pumpApp(
        tester,
        profile: sampleProfile(),
        contentPackState: broken,
        overrides: [
          contentReloadProvider.overrideWithValue(
            () async => throw StateError('kukla'),
          ),
        ],
      );

      await _tapKey(tester, contentRetryKey);

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Yine açılamadı.'), findsOneWidget);
      expect(
        tester.widget<IyButton>(find.byKey(contentRetryKey)).onPressed,
        isNotNull,
      );
    });

    testWidgets('yeniden kurulumdan sonra hâlâ açılmıyorsa söylenir', (
      tester,
    ) async {
      await pumpApp(
        tester,
        profile: sampleProfile(),
        contentPackState: broken,
        overrides: [
          contentReloadProvider.overrideWithValue(() async {}),
          contentReloadedProvider.overrideWithValue(true),
        ],
      );

      expect(find.text('Yine açılamadı.'), findsOneWidget);
    });

    testWidgets('tur başlatılamazsa "soru yok" değil paket hatası; ana ekrana '
        'dönülür', (tester) async {
      final app = await pumpApp(
        tester,
        profile: sampleProfile(),
        contentPackState: broken,
        questions: FakeQuestions(available: (_) => 0),
      );
      app.container
          .read(pendingRoundProvider.notifier)
          .start(kuklaConfig(age: 19));
      app.router.go(roundPath);
      await settle(tester);

      expect(find.text('Sorular yüklenemedi'), findsOneWidget);
      expect(find.text('Tur başlatılamadı'), findsNothing);

      await _tapKey(tester, roundBackHomeKey);
      expect(app.location, homePath);
    });

    testWidgets('320×568 ve 1.6 yazıda taşmaz', (tester) async {
      await pumpApp(
        tester,
        profile: sampleProfile(),
        textScale: 1.6,
        size: const Size(320, 568),
        contentPackState: broken,
        overrides: [contentReloadProvider.overrideWithValue(() async {})],
      );

      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byKey(contentRetryKey));
    });
  });

  group('eski kayıt kopyası', () {
    Future<_FakeOldData> open(
      WidgetTester tester, {
      _FakeOldData? store,
      Size size = const Size(390, 844),
    }) async {
      final old = store ?? _FakeOldData();
      await pumpApp(
        tester,
        profile: sampleProfile(),
        initialLocation: profilePath,
        size: size,
        overrides: [
          oldUserDataStoreProvider.overrideWithValue(old),
          ...gateOverrides(),
        ],
      );
      return old;
    }

    testWidgets('kopya yokken satır yok', (tester) async {
      await open(tester, store: _FakeOldData(present: false));

      expect(find.byKey(oldDataCopyKey), findsNothing);
    });

    testWidgets('kapı ve onayla kaldırılır; satır kaybolur', (tester) async {
      final old = await open(tester);
      expect(find.text('Eski kayıt kopyasını kaldır'), findsOneWidget);
      // En altta: Hakkında satırından sonra.
      await tester.ensureVisible(find.byKey(oldDataCopyKey));
      await settle(tester);
      expect(
        tester.getTopLeft(find.byKey(oldDataCopyKey)).dy,
        greaterThan(tester.getTopLeft(find.byKey(profileAboutKey)).dy),
      );

      await _tapKey(tester, oldDataCopyKey);
      await _tapKey(tester, parentGateCancelKey);
      await _tapKey(tester, oldDataCopyKey);
      await _gate(tester);
      expect(find.textContaining('etkilenmez'), findsOneWidget);
      await _tapKey(tester, confirmCancelKey);
      expect(old.removals, 0);

      await _tapKey(tester, oldDataCopyKey);
      await _gate(tester);
      await _tapKey(tester, confirmAcceptKey);

      expect(old.removals, 1);
      expect(find.byKey(oldDataCopyKey), findsNothing);
    });

    testWidgets('kaldırma başarısızsa bildirilir ve satır kalır', (
      tester,
    ) async {
      await open(tester, store: _FakeOldData(fails: true));

      await _tapKey(tester, oldDataCopyKey);
      await _gate(tester);
      await _tapKey(tester, confirmAcceptKey);

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.byKey(oldDataCopyKey), findsOneWidget);
    });

    testWidgets('320×568: satır ulaşılır, 48 dp ve etiketli', (tester) async {
      await open(tester, size: const Size(320, 568));

      await tester.ensureVisible(find.byKey(oldDataCopyKey));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(oldDataCopyKey)).height,
        greaterThan(47.9),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
  });

  group('golden', () {
    for (final palette in IyPalette.values) {
      for (final scale in goldenTextScales) {
        final file = '${palette.name}_${scale.toStringAsFixed(1)}';
        testWidgets('data_recovery · $file', tags: ['golden'], (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _recovery(
              _Calls(),
              hasOldCopy: true,
              readableProfiles: 2,
              palette: palette,
              textScale: scale,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/data_recovery/$file.png'),
          );
        });
      }
    }
    for (final palette in IyPalette.values) {
      for (final scale in goldenTextScales) {
        final file = '${palette.name}_${scale.toStringAsFixed(1)}';
        testWidgets('onay_kutusu · $file', tags: ['golden'], (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _recovery(
              _Calls(),
              hasOldCopy: true,
              palette: palette,
              textScale: scale,
            ),
          );
          await tester.pumpAndSettle();
          await _tapKey(tester, recoveryStartFreshKey);
          await _gate(tester);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/onay_kutusu/$file.png'),
          );
        });
      }
    }
    screenGoldens(
      'home_content_problem',
      location: homePath,
      contentPackState: const ContentPackState.unavailable(
        ContentPackProblem.missing,
      ),
      overrides: () => <Override>[
        contentReloadProvider.overrideWithValue(() async {}),
      ],
    );
    screenGoldens(
      'profile_old_copy',
      location: profilePath,
      overrides: () => <Override>[
        oldUserDataStoreProvider.overrideWithValue(_FakeOldData()),
      ],
      beforeCapture: (tester) async {
        await tester.ensureVisible(find.byKey(oldDataCopyKey));
        await settle(tester);
      },
    );
  });
}
