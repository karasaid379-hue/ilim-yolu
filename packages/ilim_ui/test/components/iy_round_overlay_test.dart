import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/round_expectations.dart';
import '../helpers/scene.dart';
import '../score/score_test_helpers.dart';

/// Tam ekran tur katmanı: tur sonu, ara verildi ve kayıt hatası.
///
/// - **Tur sonu** (tuval `isEnd`): yıldızlar, başlık, "N doğru · N yanlış · N
///   boş", toplam puan, "Sonucu gör" (yalnız kayıt başarılıysa etkin) ve
///   "Tekrar oyna". Arkası yarı saydam örtü (Cam: bulanık) ile karartılır.
/// - **Ara verildi** (A4 karar 13): "Devam Et" ve "Turu bırak". Soru ve
///   şıklar bu katmanın altında görünmez: örtü opaktır ve altındaki anlamsal
///   ağaç gizlenir (ekranın kendisi de soruyu çizmez; bu P6 testidir).
/// - **Kayıt hatası**: "Tekrar dene" ve "Çık" ("Çık"ın onayı ekranın işidir).
///
/// Katmanlar modaldir: örtüye dokunmak hiçbir şey yapmaz, altına geçmez.
/// "Şeffaflığı azalt" açıkken bütün örtüler opaktır. Yüksek kalitede Cam
/// örtüsü `IyGlassBackdrop.overlay` bulanıklığını alır.
const _size = Size(390, 844);

enum _Kind { roundEnd, paused, saveError }

/// Katman ve düğme geri çağrılarının kaydı.
class _Calls {
  final List<String> log = [];
  int count(String name) => log.where((e) => e == name).length;
}

Widget _overlay(
  _Kind kind,
  _Calls calls, {
  bool saved = true,
  bool? saving,
  int score = 715,
  int stars = 2,
}) => switch (kind) {
  _Kind.roundEnd => IyRoundOverlay.roundEnd(
    correct: 8,
    wrong: 1,
    empty: 1,
    score: score,
    stars: stars,
    saved: saved,
    saving: saving ?? !saved,
    onViewResult: () => calls.log.add('view'),
    onPlayAgain: () => calls.log.add('again'),
  ),
  _Kind.paused => IyRoundOverlay.paused(
    onResume: () => calls.log.add('resume'),
    onQuit: () => calls.log.add('quit'),
  ),
  _Kind.saveError => IyRoundOverlay.saveError(
    onRetry: () => calls.log.add('retry'),
    onExit: () => calls.log.add('exit'),
  ),
};

/// Katmanın altındaki "ekran": ayırt edilebilir zemin ve soru metni.
Widget _under(Color color, String text) => ColoredBox(
  color: color,
  child: Center(
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w900,
        color: Color(0xFFFF00FF),
      ),
    ),
  ),
);

Widget _stack(Widget under, Widget overlay) => SizedBox.expand(
  child: Stack(fit: StackFit.expand, children: [under, overlay]),
);

Future<void> _show(
  WidgetTester tester,
  IyPalette palette,
  _Kind kind,
  _Calls calls, {
  Color under = const Color(0xFF00AA55),
  String underText = 'Kukla soru metni',
  bool saved = true,
  bool? saving,
  int score = 715,
  int stars = 2,
  bool reduceTransparency = false,
  bool reduceMotion = true,
  double textScale = 1,
  VisualQuality quality = VisualQuality.balanced,
  bool glassScope = false,
}) async {
  Widget body = _stack(
    _under(under, underText),
    _overlay(
      kind,
      calls,
      saved: saved,
      saving: saving,
      score: score,
      stars: stars,
    ),
  );
  if (glassScope) body = IyGlassScope(child: body);
  await pumpIy(
    tester,
    body,
    palette: palette,
    size: _size,
    reduceTransparency: reduceTransparency,
    reduceMotion: reduceMotion,
    textScale: textScale,
    quality: quality,
  );
  await tester.pump();
}

void main() {
  group('A4 inceleme: erişilebilirlik ve kontrast', () {
    final l10n = lookupAppLocalizations(const Locale('tr'));

    Finder routeNode() => find
        .descendant(
          of: find.byType(IyRoundOverlay),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.scopesRoute ?? false),
          ),
        )
        .first;

    for (final palette in allPalettes) {
      for (final kind in _Kind.values) {
        testWidgets('${palette.name} · ${kind.name}: yol kapsamı ve adı; '
            'başlık canlı bölge', (tester) async {
          final handle = tester.ensureSemantics();
          await _show(tester, palette, kind, _Calls());
          final title = switch (kind) {
            _Kind.roundEnd =>
              palette == IyPalette.modern
                  ? l10n.roundEndTitleModern
                  : l10n.roundEndTitle,
            _Kind.paused => l10n.roundPausedTitle,
            _Kind.saveError => l10n.roundSaveErrorTitle,
          };
          expect(
            tester.getSemantics(routeNode()),
            isSemantics(scopesRoute: true, namesRoute: true, label: title),
          );
          expect(
            tester.getSemantics(findTextCI(title)),
            isSemantics(isHeader: true, isLiveRegion: true),
          );
          handle.dispose();
        });
      }

      testWidgets('${palette.name}: kayıt sürerken "Sonucu gör" '
          '"Kaydediliyor…" ipucu taşır; kaydedilince ve hatada taşımaz', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _show(tester, palette, _Kind.roundEnd, _Calls(), saved: false);
        expect(semanticsHints(tester), contains(l10n.roundSavingHint));

        await _show(tester, palette, _Kind.roundEnd, _Calls());
        expect(semanticsHints(tester), isNot(contains(l10n.roundSavingHint)));

        await _show(
          tester,
          palette,
          _Kind.roundEnd,
          _Calls(),
          saved: false,
          saving: false,
        );
        expect(semanticsHints(tester), isNot(contains(l10n.roundSavingHint)));
        handle.dispose();
      });

      testWidgets('${palette.name}: yanan ve sönük yıldız zeminden en az 3:1 '
          'ayrışır', (tester) async {
        await _show(tester, palette, _Kind.roundEnd, _Calls(), stars: 1);
        final stars = find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter.runtimeType.toString() == '_StarPainter',
        );
        expect(stars, findsNWidgets(3));
        final data = await captureScreen(tester);
        final width = tester.view.physicalSize.width.round();
        for (var i = 0; i < 3; i++) {
          final rect = tester.getRect(stars.at(i));
          final best = bestShapeContrast(data, width, rect);
          expect(
            best,
            greaterThanOrEqualTo(3.0),
            reason:
                '${i == 0 ? 'yanan' : 'sönük'} yıldız ${i + 1} kontrastı '
                '${best.toStringAsFixed(2)}',
          );
        }
      });
    }

    for (final palette in allPalettes) {
      testWidgets('${palette.name}: kayıt hatası açıklaması paletin hitabıyla '
          '(Modern "siz")', (tester) async {
        await _show(tester, palette, _Kind.saveError, _Calls());
        final modern = palette == IyPalette.modern;
        expect(
          findTextCI(
            modern ? l10n.roundSaveErrorBodyModern : l10n.roundSaveErrorBody,
          ),
          findsOneWidget,
        );
        expect(
          findTextCI(
            modern ? l10n.roundSaveErrorBody : l10n.roundSaveErrorBodyModern,
          ),
          findsNothing,
        );
      });
    }

    testWidgets('Modern: ara verildi örtüsü zeminin tonuna yakın, opak', (
      tester,
    ) async {
      await _show(tester, IyPalette.modern, _Kind.paused, _Calls());
      final iy = IyTheme.of(tester.element(find.byType(IyRoundOverlay)));
      final data = await captureScreen(tester);
      final corner = pixel(tester, data, const Offset(2, 2));
      expect(corner, iy.colors.border.withValues(alpha: 1));
      expect(
        contrastRatio(corner, iy.colors.bgMid),
        lessThan(1.3),
        reason: 'gri levha değil, zemine yakın',
      );
    });
  });

  for (final palette in allPalettes) {
    group('IyRoundOverlay · ${palette.name}', () {
      group('tur sonu', () {
        testWidgets('başlık, sayılar, puan ve yıldızlar', (tester) async {
          final handle = tester.ensureSemantics();
          await _show(tester, palette, _Kind.roundEnd, _Calls());
          final text = visibleText(tester, find.byType(IyRoundOverlay));
          expect(text, contains('TUR BİTTİ'));
          expect(text, contains('8 DOĞRU'));
          expect(text, contains('1 YANLIŞ'));
          expect(text, contains('1 BOŞ'));
          expect(text, contains('715'));
          expect(find.bySemanticsLabel(RegExp('2 yıldız')), findsOneWidget);
          handle.dispose();
        });

        testWidgets('en yüksek puan ve yüzde gösterilmez; binlik ayraç', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await _show(tester, palette, _Kind.roundEnd, _Calls(), score: 1105);
          expect(
            visibleText(tester, find.byType(IyRoundOverlay)),
            contains('1.105'),
          );
          expectNoPercentOrMax(tester);
          handle.dispose();
        });

        testWidgets('"Sonucu gör" kayıt başarılıysa etkin ve çağrılır', (
          tester,
        ) async {
          final calls = _Calls();
          await _show(tester, palette, _Kind.roundEnd, calls, saved: true);
          final button = pressableLabelled('Sonucu gör');
          expect(button, findsOneWidget);
          expect(tester.widget<IyPressable>(button).onPressed, isNotNull);
          await tester.tap(button);
          await tester.pump();
          expect(calls.log, ['view']);
        });

        testWidgets('kayıt sürerken "Sonucu gör" etkin değil: dokunuş boşa', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          final calls = _Calls();
          await _show(tester, palette, _Kind.roundEnd, calls, saved: false);
          final button = pressableLabelled('Sonucu gör');
          expect(button, findsOneWidget, reason: 'düğme görünür kalır');
          expect(tester.widget<IyPressable>(button).onPressed, isNull);
          final data = tester.getSemantics(button).getSemanticsData();
          expect(data.flagsCollection.isEnabled, Tristate.isFalse);
          await tester.tap(button, warnIfMissed: false);
          await tester.pump();
          expect(calls.count('view'), 0);
          handle.dispose();
        });

        testWidgets('kayıt bitince düğme etkinleşir', (tester) async {
          final saved = ValueNotifier<bool>(false);
          addTearDown(saved.dispose);
          final calls = _Calls();
          await pumpIy(
            tester,
            ValueListenableBuilder<bool>(
              valueListenable: saved,
              builder: (context, value, _) => _stack(
                _under(const Color(0xFF00AA55), 'Kukla soru metni'),
                _overlay(_Kind.roundEnd, calls, saved: value),
              ),
            ),
            palette: palette,
            size: _size,
            reduceMotion: true,
          );
          expect(
            tester
                .widget<IyPressable>(pressableLabelled('Sonucu gör'))
                .onPressed,
            isNull,
          );
          saved.value = true;
          await tester.pump();
          expect(
            tester
                .widget<IyPressable>(pressableLabelled('Sonucu gör'))
                .onPressed,
            isNotNull,
          );
          await tester.tap(pressableLabelled('Sonucu gör'));
          expect(calls.log, ['view']);
        });

        testWidgets('"Tekrar oyna" çağrılır', (tester) async {
          final calls = _Calls();
          await _show(tester, palette, _Kind.roundEnd, calls);
          await tester.tap(pressableLabelled('Tekrar oyna'));
          await tester.pump();
          expect(calls.log, ['again']);
        });
      });

      group('ara verildi', () {
        testWidgets('başlık ve iki seçenek; çağrılar', (tester) async {
          final calls = _Calls();
          await _show(tester, palette, _Kind.paused, calls);
          expect(
            visibleText(tester, find.byType(IyRoundOverlay)),
            contains('ARA VERİLDİ'),
          );
          await tester.tap(pressableLabelled('Devam Et'));
          await tester.pump();
          await tester.tap(pressableLabelled('Turu bırak'));
          await tester.pump();
          expect(calls.log, ['resume', 'quit']);
        });

        testWidgets('opak örtü: alttaki ekran hiçbir pikselde görünmez', (
          tester,
        ) async {
          final calls = _Calls();
          await _show(tester, palette, _Kind.paused, calls);
          final a = await captureScreen(tester);
          await _show(
            tester,
            palette,
            _Kind.paused,
            calls,
            under: const Color(0xFFFFCC00),
            underText: 'Başka bir soru metni, başka bir yerde',
          );
          final b = await captureScreen(tester);
          expect(sameImage(a, b), isTrue, reason: 'altındaki ekran sızmamalı');
        });

        testWidgets('Yüksek kalite ve şeffaflığı azaltta da opak', (
          tester,
        ) async {
          for (final (quality, reduce) in [
            (VisualQuality.high, false),
            (VisualQuality.high, true),
            (VisualQuality.batterySaver, false),
          ]) {
            final calls = _Calls();
            await _show(
              tester,
              palette,
              _Kind.paused,
              calls,
              quality: quality,
              reduceTransparency: reduce,
              glassScope: true,
            );
            final a = await captureScreen(tester);
            await _show(
              tester,
              palette,
              _Kind.paused,
              calls,
              under: const Color(0xFFFFCC00),
              underText: 'Başka bir soru metni, başka bir yerde',
              quality: quality,
              reduceTransparency: reduce,
              glassScope: true,
            );
            expect(
              sameImage(a, await captureScreen(tester)),
              isTrue,
              reason: '$quality reduceTransparency: $reduce',
            );
          }
        });
      });

      group('kayıt hatası', () {
        testWidgets('"Tekrar dene" ve "Çık"; çağrılar', (tester) async {
          final calls = _Calls();
          await _show(tester, palette, _Kind.saveError, calls);
          expect(pressableLabelled('Tekrar dene'), findsOneWidget);
          expect(pressableLabelled('Çık'), findsOneWidget);
          await tester.tap(pressableLabelled('Tekrar dene'));
          await tester.pump();
          await tester.tap(pressableLabelled('Çık'));
          await tester.pump();
          expect(calls.log, ['retry', 'exit']);
        });

        testWidgets('hata kendiliğinden kapanmaz', (tester) async {
          final calls = _Calls();
          await _show(
            tester,
            palette,
            _Kind.saveError,
            calls,
            reduceMotion: false,
          );
          await tester.pump(const Duration(seconds: 30));
          expect(pressableLabelled('Tekrar dene'), findsOneWidget);
          expect(calls.log, isEmpty);
        });
      });

      for (final kind in _Kind.values) {
        group(kind.name, () {
          testWidgets('bütün ekranı kaplar', (tester) async {
            await _show(tester, palette, kind, _Calls());
            expect(tester.getSize(find.byType(IyRoundOverlay)), _size);
          });

          testWidgets(
            'düğmeler ≥ 48 × 48 dp (metin ölçeği 1.0 ve 1.6), taşma yok',
            (tester) async {
              for (final scale in [1.0, 1.6]) {
                await _show(tester, palette, kind, _Calls(), textScale: scale);
                expectMinTarget(tester, within: find.byType(IyRoundOverlay));
                expect(tester.takeException(), isNull, reason: '×$scale');
              }
            },
          );

          testWidgets('modal: altındaki ekran anlamsal ağaçta yok, örtüye '
              'dokunmak hiçbir şey yapmaz ve altına geçmez', (tester) async {
            final handle = tester.ensureSemantics();
            var underTaps = 0;
            final calls = _Calls();
            await pumpIy(
              tester,
              SizedBox.expand(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => underTaps++,
                      child: Semantics(
                        label: 'Kukla soru metni',
                        button: true,
                        child: const ColoredBox(color: Color(0xFF00AA55)),
                      ),
                    ),
                    _overlay(kind, calls),
                  ],
                ),
              ),
              palette: palette,
              size: _size,
              reduceMotion: true,
            );
            await tester.pump();
            expect(find.bySemanticsLabel('Kukla soru metni'), findsNothing);
            expect(
              semanticsLabels(tester),
              isNotEmpty,
              reason: 'katmanın kendisi okunur',
            );
            await tester.tapAt(const Offset(8, 8));
            await tester.pump();
            expect(underTaps, 0, reason: 'örtü dokunuşu altına geçirmemeli');
            expect(
              calls.log,
              isEmpty,
              reason: 'örtüye dokunmak seçenek sayılmaz',
            );
            handle.dispose();
          });

          testWidgets('hareketi azalt: animasyon çalışmaz', (tester) async {
            await _show(tester, palette, kind, _Calls());
            expect(tester.hasRunningAnimations, isFalse);
          });

          testWidgets('hareket açıkken giriş sonrası düğmeler çalışır', (
            tester,
          ) async {
            final calls = _Calls();
            await _show(tester, palette, kind, calls, reduceMotion: false);
            await tester.pump(const Duration(seconds: 2));
            expect(tester.takeException(), isNull);
            final label = switch (kind) {
              _Kind.roundEnd => 'Tekrar oyna',
              _Kind.paused => 'Devam Et',
              _Kind.saveError => 'Tekrar dene',
            };
            await tester.tap(pressableLabelled(label));
            expect(calls.log, hasLength(1));
          });

          testWidgets(
            'metin kontrastı ≥ 4.5:1 (başlık, sayılar, düğme etiketleri)',
            (tester) async {
              final c = IyColors.forPalette(palette);
              await pumpIy(
                tester,
                _stack(ColoredBox(color: c.bgMid), _overlay(kind, _Calls())),
                palette: palette,
                size: _size,
                reduceMotion: true,
              );
              await tester.pump();
              final data = await captureScreen(tester);
              var checked = 0;
              final elements = find
                  .descendant(
                    of: find.byType(IyRoundOverlay),
                    matching: find.byType(Text),
                  )
                  .evaluate()
                  .toList();
              final rects = [
                for (final e in elements)
                  tester.getRect(find.byElementPredicate((x) => x == e)),
              ];
              final buttonRects = [
                for (final e in find.byType(IyPressable).evaluate())
                  tester.getRect(find.byElementPredicate((x) => x == e)),
              ];
              for (var n = 0; n < elements.length; n++) {
                final element = elements[n];
                final finder = find.byElementPredicate((e) => e == element);
                final text = tester.widget<Text>(finder);
                // Süs glifleri (yıldızlar) okunacak metin değildir.
                if ((text.data ?? '').trim().isEmpty ||
                    (text.data ?? '').contains('★')) {
                  continue;
                }
                final worst = worstRingContrast(
                  data,
                  _size.width.round(),
                  _size.height.round(),
                  rects[n],
                  textColorOf(tester, finder),
                  overhang: 0.3,
                  exclude: [
                    for (var k = 0; k < rects.length; k++)
                      if (k != n) rects[k],
                    // Komşu düğmelerin kendi yüzeyi başka bir ölçümün konusu.
                    for (final r in buttonRects)
                      if (!r.contains(rects[n].center)) r,
                  ],
                );
                expect(
                  worst,
                  greaterThanOrEqualTo(kBodyContrast),
                  reason: '"${text.data}": ${worst.toStringAsFixed(2)}:1',
                );
                checked++;
              }
              expect(checked, greaterThanOrEqualTo(3));
            },
          );
        });
      }

      group('şeffaflığı azalt', () {
        for (final kind in [_Kind.roundEnd, _Kind.saveError]) {
          testWidgets('${kind.name}: örtü hareket açıkken yarı saydam, azaltta '
              'opak', (tester) async {
            // Normal: alttaki ekran örtüden görünür.
            final calls = _Calls();
            await _show(tester, palette, kind, calls);
            final normalA = await captureScreen(tester);
            await _show(
              tester,
              palette,
              kind,
              calls,
              under: const Color(0xFFFFCC00),
              underText: 'Başka bir soru metni, başka bir yerde',
            );
            expect(
              sameImage(normalA, await captureScreen(tester)),
              isFalse,
              reason: 'tuvaldeki gibi yarı saydam örtü',
            );

            // Şeffaflığı azalt: hiçbir şey sızmaz.
            await _show(tester, palette, kind, calls, reduceTransparency: true);
            final a = await captureScreen(tester);
            await _show(
              tester,
              palette,
              kind,
              calls,
              under: const Color(0xFFFFCC00),
              underText: 'Başka bir soru metni, başka bir yerde',
              reduceTransparency: true,
            );
            expect(
              sameImage(a, await captureScreen(tester)),
              isTrue,
              reason: 'örtü opak olmalı',
            );
          });
        }
      });
    });
  }

  group('Yüksek kalite: örtü bulanıklığı (IyGlassBackdrop.overlay)', () {
    List<BackdropFilter> filters(WidgetTester tester) =>
        tester.widgetList<BackdropFilter>(find.byType(BackdropFilter)).toList();

    for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
      for (final kind in [_Kind.roundEnd, _Kind.saveError]) {
        testWidgets(
          '${palette.name} ${kind.name}: Yüksek\'te 10 sigma bulanıklık, '
          'Dengeli ve şeffaflığı azaltta yok',
          (tester) async {
            await _show(
              tester,
              palette,
              kind,
              _Calls(),
              quality: VisualQuality.high,
              glassScope: true,
            );
            expect(
              filters(tester).any((f) => f.filter.toString().contains('10.0')),
              isTrue,
              reason: 'örtü ${IyGlassBackdrop.overlay.blur} sigma',
            );
            for (final (quality, reduce) in [
              (VisualQuality.balanced, false),
              (VisualQuality.batterySaver, false),
              (VisualQuality.high, true),
            ]) {
              await _show(
                tester,
                palette,
                kind,
                _Calls(),
                quality: quality,
                reduceTransparency: reduce,
                glassScope: true,
              );
              expect(
                find.byType(BackdropFilter),
                findsNothing,
                reason: '$quality reduceTransparency: $reduce',
              );
            }
          },
        );
      }
    }

    testWidgets('Oyun ve Modern: cam yok, Yüksek\'te de bulanıklık yok', (
      tester,
    ) async {
      for (final palette in [IyPalette.oyun, IyPalette.modern]) {
        for (final kind in _Kind.values) {
          await _show(
            tester,
            palette,
            kind,
            _Calls(),
            quality: VisualQuality.high,
            glassScope: true,
          );
          expect(
            find.byType(BackdropFilter),
            findsNothing,
            reason: '${palette.name} ${kind.name}',
          );
        }
      }
    });
  });

  // ---- golden ----
  Widget underScene(BuildContext context) => IyScene(
    children: [
      const IyQuestionCard(
        topic: 'Kukla konu',
        difficulty: 'Orta',
        text: 'Kukla soru metni nedir?',
      ),
      IyAnswerTile(letter: 'A', label: 'Kukla şık bir', onPressed: () {}),
      IyAnswerTile(
        letter: 'B',
        label: 'Kukla şık iki',
        onPressed: () {},
        index: 1,
      ),
    ],
  );

  Widget golden(BuildContext context, Widget overlay) =>
      Stack(fit: StackFit.expand, children: [underScene(context), overlay]);

  goldenMatrix(
    'iy_round_overlay/round_end',
    (context) => golden(context, _overlay(_Kind.roundEnd, _Calls())),
  );
  goldenMatrix(
    'iy_round_overlay/round_end_saving',
    (context) =>
        golden(context, _overlay(_Kind.roundEnd, _Calls(), saved: false)),
  );
  goldenMatrix(
    'iy_round_overlay/paused',
    (context) => golden(context, _overlay(_Kind.paused, _Calls())),
  );
  goldenMatrix(
    'iy_round_overlay/save_error',
    (context) => golden(context, _overlay(_Kind.saveError, _Calls())),
  );

  // Şeffaflığı azalt: yalnız Cam gece ve gündüz (Oyun ve Modern zaten düz).
  for (final kind in _Kind.values) {
    goldenMatrix(
      'iy_round_overlay/${_golden(kind)}_reduce_transparency',
      (context) => golden(context, _overlay(kind, _Calls())),
      reduceTransparency: true,
      palettes: const [IyPalette.camNight, IyPalette.camDay],
    );
  }
}

String _golden(_Kind kind) => switch (kind) {
  _Kind.roundEnd => 'round_end',
  _Kind.paused => 'paused',
  _Kind.saveError => 'save_error',
};
