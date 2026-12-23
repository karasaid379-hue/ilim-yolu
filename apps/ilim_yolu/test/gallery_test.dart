import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:ilim_yolu/app_router.dart';
import 'package:ilim_yolu/dev/gallery_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// Gerçek bulanıklık geçişi (BackdropFilter) sayısı.
int _backdropFilters(WidgetTester tester) =>
    find.byType(BackdropFilter).evaluate().length;

/// Bulanıklığın sahibi: en yakın cam bileşeni ([IyGlassPane] ya da
/// [IyBackdropBlur]); bulanıklık onun arka katmanıdır, içeriğin kardeşidir.
bool _isGlass(Widget widget) =>
    widget is IyGlassPane || widget is IyBackdropBlur;

/// Başka bir gerçek bulanıklıklı camın içinde duran gerçek bulanıklık sayısı
/// (iç içe cam ikinci bulanıklık çizmemeli): sahibinin üstünde, kendisi de
/// bulanıklık sahibi olan bir cam bileşeni varsa iç içedir.
int _nestedBackdropFilters(WidgetTester tester) {
  Element? ownerOf(Element filter) {
    Element? owner;
    filter.visitAncestorElements((a) {
      if (!_isGlass(a.widget)) return true;
      owner = a;
      return false;
    });
    return owner;
  }

  final filters = find.byType(BackdropFilter).evaluate().toList();
  final owners = {for (final f in filters) ?ownerOf(f)};
  var nested = 0;
  for (final f in filters) {
    final own = ownerOf(f);
    var inside = false;
    f.visitAncestorElements((a) {
      if (a != own && owners.contains(a)) inside = true;
      return !inside;
    });
    if (inside) nested++;
  }
  return nested;
}

Finder _switchFor(String label) =>
    find.byWidgetPredicate((w) => w is IySwitch && w.semanticLabel == label);

Future<void> _toggle(WidgetTester tester, String label) async {
  final finder = _switchFor(label);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 400));
}

bool _isOn(WidgetTester tester, String label) =>
    tester.widget<IySwitch>(_switchFor(label)).value;

Future<void> _openGallery(
  WidgetTester tester,
  IyPalette palette,
  double scale,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(GalleryScreen(initialPalette: palette, initialTextScale: scale)),
  );
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  for (final palette in IyPalette.values) {
    for (final scale in const [1.0, 1.6]) {
      testWidgets('galeri ${palette.name} ×$scale taşmadan açılır', (
        tester,
      ) async {
        await _openGallery(tester, palette, scale);
        // Her bölüm ölçülür: sayfayı baştan sona kaydırıp yeniden çizer.
        final scroll = find.byType(SingleChildScrollView).first;
        for (var i = 0; i < 6; i++) {
          await tester.drag(scroll, const Offset(0, -2000));
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(tester.takeException(), isNull);
        expect(find.text('Bileşen galerisi'), findsOneWidget);
      });
    }
  }

  for (final palette in IyPalette.values) {
    for (final scale in const [1.0, 1.6, 2.0]) {
      testWidgets('${palette.name} ×$scale: Akıllı Rehber örneğinde kart iç '
          'kaydırmasız sığar ve alt köşeler yuvarlak', (tester) async {
        await _openGallery(tester, palette, scale);
        final sheet = find.byType(IyAssistantSheet);
        await tester.scrollUntilVisible(
          sheet,
          600,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump(const Duration(milliseconds: 100));
        final inner = find.descendant(
          of: sheet,
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        );
        expect(inner, findsOneWidget);
        final position = tester.state<ScrollableState>(inner).position;
        expect(
          position.maxScrollExtent,
          0,
          reason: 'kart iç kaydırma istiyor (Başla ve Değiştir görünmüyor)',
        );
        final clip = tester.widget<ClipRRect>(
          find.ancestor(of: sheet, matching: find.byType(ClipRRect)).first,
        );
        final radius = clip.borderRadius.resolve(TextDirection.ltr);
        expect(radius.bottomLeft.x, greaterThan(0));
        expect(radius.bottomRight.x, greaterThan(0));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('hareketi azalt açılınca döngüsel animasyon kalmaz', (
    tester,
  ) async {
    await _openGallery(tester, IyPalette.camNight, 1);
    expect(_isOn(tester, 'Hareketi azalt'), isFalse);

    await _toggle(tester, 'Hareketi azalt');

    expect(_isOn(tester, 'Hareketi azalt'), isTrue);
    expect(tester.takeException(), isNull);
    // Döngü olsaydı her kare yeni bir kare isterdi.
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('şeffaflığı azalt açılınca BackdropFilter kalmaz', (
    tester,
  ) async {
    await _openGallery(tester, IyPalette.camNight, 1);
    await tester.tap(find.text('Yüksek'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_backdropFilters(tester), greaterThan(2));

    await _toggle(tester, 'Şeffaflığı azalt');

    expect(_isOn(tester, 'Şeffaflığı azalt'), isTrue);
    expect(tester.takeException(), isNull);
    expect(_backdropFilters(tester), 0);
  });

  for (final palette in IyPalette.values) {
    for (final scale in const [1.0, 1.6]) {
      testWidgets(
        '${palette.name} ×$scale: seri rozetleri satırı sarılınca alttaki '
        'rozetin çizimi üsttekine binmez',
        (tester) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _app(
              GalleryScreen(initialPalette: palette, initialTextScale: scale),
            ),
          );
          await tester.pump(const Duration(milliseconds: 200));
          final wrap = find.ancestor(
            of: find.byWidgetPredicate(
              (w) => w is IyStreakBadge && w.streak == 2,
            ),
            matching: find.byType(Wrap),
          );
          await tester.ensureVisible(wrap.first);
          await tester.pump(const Duration(milliseconds: 100));
          final badges = find.descendant(
            of: wrap.first,
            matching: find.byType(IyStreakBadge),
          );
          expect(badges, findsNWidgets(5));
          final ink = IyStreakBadge.inkOverflow(tester.element(badges.first));
          final rects = [
            for (var i = 0; i < 5; i++) tester.getRect(badges.at(i)),
          ];
          for (final a in rects) {
            for (final b in rects) {
              if (b.top <= a.top + 0.5) continue; // aynı ya da üst satır
              expect(
                b.top - ink.top,
                greaterThanOrEqualTo(a.bottom + ink.bottom - 0.01),
                reason: '$a / $b',
              );
            }
          }
          // Çizim payı, sarmalayan bölümün dışına da taşmaz.
          final area = tester.getRect(wrap.first);
          final padded = tester.getRect(
            find.ancestor(of: wrap.first, matching: find.byType(Padding)).first,
          );
          expect(area.top - padded.top, greaterThanOrEqualTo(ink.top - 0.01));
          expect(
            padded.bottom - area.bottom,
            greaterThanOrEqualTo(ink.bottom - 0.01),
          );
        },
      );
    }
  }

  for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
    // Kullanıcı kararı 2026-12-15: Yüksek azami kalitedir, bütçe yoktur;
    // her üst düzey cam bulanır, iç içe cam ikinci bulanıklık çizmez.
    testWidgets('${palette.name}: Yüksek\'te her üst düzey cam bulanır, '
        'bulanıklık içinde bulanıklık yok', (tester) async {
      await _openGallery(tester, palette, 1);
      expect(_backdropFilters(tester), 0, reason: 'Dengeli: taklit');
      await tester.tap(find.text('Yüksek'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(_backdropFilters(tester), greaterThan(2), reason: 'bütçe yok');
      expect(_nestedBackdropFilters(tester), 0);
    });
  }

  testWidgets('kalite, şeffaflık ve palet değişince hata olmaz', (
    tester,
  ) async {
    await _openGallery(tester, IyPalette.camNight, 1);
    for (final label in ['Pil dostu', 'Modern', 'Oyun', 'Cam gündüz']) {
      // Palet adları zemin önizlemelerinin başlığında da geçer; ayar
      // kartındaki hapa dokunulur.
      await tester.tap(
        find.descendant(
          of: find.byKey(galleryControlsKey),
          matching: find.text(label),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(tester.takeException(), isNull);
  });

  group('rota', () {
    ({GoRouter router, ProviderContainer container}) build({
      required bool enableGallery,
      bool openGallery = false,
    }) => routerFor(enableGallery: enableGallery, openGallery: openGallery);

    Widget app(({GoRouter router, ProviderContainer container}) built) =>
        UncontrolledProviderScope(
          container: built.container,
          child: MaterialApp.router(
            routerConfig: built.router,
            theme: buildIyTheme(AppTheme.cam),
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        );

    bool hasGalleryRoute(GoRouter router) => router.configuration.routes
        .whereType<GoRoute>()
        .any((route) => route.path == galleryPath);

    test('derleme sabitleri: varsayılan yapıda tanım kapalı, debug açık', () {
      // Testler debug yapıda ve ILIM_GALERI tanımsız koşar.
      expect(kGalleryDefine, isFalse);
      expect(kDebugMode, isTrue);
      expect(kGalleryBuildAllowed, isTrue);
    });

    test('varsayılan yapıda yönlendirici / ile açılır', () {
      final router = build(enableGallery: true).router;
      expect(router.routeInformationProvider.value.uri.path, '/');
      expect(hasGalleryRoute(router), isTrue);
    });

    testWidgets('openGallery: true iken uygulama galeride açılır', (
      tester,
    ) async {
      final built = build(enableGallery: true, openGallery: true);
      expect(built.router.routeInformationProvider.value.uri.path, galleryPath);
      // Profil yokken de galeri açılır (yönlendirme galeriyi korumaz).
      await tester.pumpWidget(app(built));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(GalleryScreen), findsOneWidget);
    });

    test('enableGallery: false iken openGallery ana sayfayı açar', () {
      final router = build(enableGallery: false, openGallery: true).router;
      expect(router.routeInformationProvider.value.uri.path, '/');
      expect(hasGalleryRoute(router), isFalse);
    });

    test('enableGallery: false iken /galeri rotası yok', () {
      expect(hasGalleryRoute(build(enableGallery: false).router), isFalse);
    });

    test('enableGallery: true iken /galeri rotası var', () {
      expect(hasGalleryRoute(build(enableGallery: true).router), isTrue);
    });

    testWidgets('/galeri açılır', (tester) async {
      reduceMotion(tester);
      final built = build(enableGallery: true);
      final router = built.router;
      await tester.pumpWidget(app(built));
      await tester.pumpAndSettle();
      router.go(galleryPath);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(GalleryScreen), findsOneWidget);
    });

    testWidgets('enableGallery: false iken /galeri ekranı açılmaz', (
      tester,
    ) async {
      reduceMotion(tester);
      final built = build(enableGallery: false);
      final router = built.router;
      await tester.pumpWidget(app(built));
      await tester.pumpAndSettle();
      router.go(galleryPath);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(GalleryScreen), findsNothing);
    });
  });
}
