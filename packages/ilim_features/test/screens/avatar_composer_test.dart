import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_features/src/profile/avatar/composer_widgets.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../support/composer.dart';
import '../support/fakes.dart';
import '../support/harness.dart';

/// Bütün bölümlerin ve karoların aynı anda kurulduğu geniş ve uzun ekran.
const Size _wide = Size(1600, 7000);

Future<ComposerResult> _open(
  WidgetTester tester, {
  AvatarSpec? start,
  AvatarCatalog? catalog,
  Size size = _wide,
  double textScale = 1,
  IyPalette palette = IyPalette.camNight,
  Profile? profile,
}) async {
  await pumpApp(
    tester,
    size: size,
    textScale: textScale,
    palette: palette,
    profile: profile ?? sampleProfile(),
    overrides: [avatarRandomProvider.overrideWithValue(Random(7))],
  );
  return openComposer(tester, start: start, catalog: catalog);
}

CharacterSpec _starter(String figure) => avatarStarterCharacter(figure);

Finder _tile(String id) => find.byKey(ValueKey(id));

/// Karonun seçilebilir olup olmadığı.
bool _enabled(WidgetTester tester, String id) =>
    tester
        .widget<IyPressable>(
          find.descendant(of: _tile(id), matching: find.byType(IyPressable)),
        )
        .onPressed !=
    null;

Future<void> _expand(WidgetTester tester, AvatarSlot slot) async {
  final link = find.byKey(ValueKey('tumu-${slot.name}'));
  if (link.evaluate().isNotEmpty) {
    await tapKey(tester, ValueKey('tumu-${slot.name}'));
  }
}

void main() {
  group('kişi adımı', () {
    testWidgets('ön seçim yok; seçilmeden Devam et kapalı', (tester) async {
      await _open(tester);
      expect(find.text('Avatarın kim olsun?'), findsOneWidget);
      expect(find.text('Devam etmek için birini seç.'), findsOneWidget);
      final next = tester.widget<IyButton>(find.byKey(composerContinueKey));
      expect(next.onPressed, isNull);
      // Profil yaşından tür tahmin edilmez: hiçbir kart seçili değildir.
      for (final figure in [
        'figure.kiz',
        'figure.erkek_cocuk',
        'figure.kadin',
        'figure.erkek',
      ]) {
        expect(
          tester.widget<IyPressable>(find.byKey(ValueKey(figure))).selected,
          isFalse,
        );
      }

      await tapKey(tester, const ValueKey('figure.erkek'));
      expect(
        tester.widget<IyButton>(find.byKey(composerContinueKey)).onPressed,
        isNotNull,
      );
      await tapKey(tester, composerContinueKey);
      expect(previewCharacter(tester), _starter('figure.erkek'));
    });

    testWidgets('var olan karakterde atlanır', (tester) async {
      await _open(tester, start: _starter('figure.kiz'));
      expect(find.byKey(composerContinueKey), findsNothing);
      expect(find.byKey(composerUseKey), findsOneWidget);
    });

    testWidgets('amblem sekmesinde kişi sorulmaz', (tester) async {
      final result = await _open(tester);
      await tester.tap(find.text('Amblem'));
      await settle(tester);
      expect(find.text('Avatarın kim olsun?'), findsNothing);
      expect(find.byKey(composerFigureKey), findsNothing);
      await tapPart(tester, 'motif.kedi');
      await tapKey(tester, composerUseKey);
      expect((result.spec! as EmblemSpec).motifId, 'motif.kedi');
    });
  });

  group('türe göre süzme', () {
    for (final figure in [
      'figure.kiz',
      'figure.erkek_cocuk',
      'figure.kadin',
      'figure.erkek',
    ]) {
      testWidgets(figure, (tester) async {
        await _open(tester, start: _starter(figure));
        await _expand(tester, AvatarSlot.headwear);
        final female = figure == 'figure.kiz' || figure == 'figure.kadin';
        for (final id in [
          'headwear.basortusu',
          'headwear.basortusu_ince',
          'headwear.basortusu_sal',
          'headwear.basortusu_bagli',
        ]) {
          expect(_tile(id), female ? findsOneWidget : findsNothing, reason: id);
        }
        for (final id in ['headwear.takke', 'headwear.takke_islemeli']) {
          expect(_tile(id), female ? findsNothing : findsOneWidget, reason: id);
        }
        final beard = figure == 'figure.erkek';
        expect(_tile('beard.kisa'), beard ? findsOneWidget : findsNothing);
        expect(find.text('Sakal'), beard ? findsOneWidget : findsNothing);
      });
    }

    testWidgets(
      'Kişiyi değiştir: uymayan parça varsayılana döner ve söylenir',
      (tester) async {
        final start = _starter('figure.kadin')
            .copyWith(outfitId: 'outfit.palto');
        await _open(tester, start: start);
        await tapKey(tester, composerFigureKey);
        expect(find.text('Kişiyi değiştir'), findsOneWidget);
        // Şimdiki kişi işaretlidir.
        expect(
          tester
              .widget<IyPressable>(find.byKey(const ValueKey('figure.kadin')))
              .selected,
          isTrue,
        );
        await chooseFigure(tester, 'figure.erkek');

        final after = previewCharacter(tester);
        expect(after.figureId, 'figure.erkek');
        expect(after.headwearId, 'headwear.yok');
        expect(after.hairId, 'hair.kisa');
        expect(after.outfitId, 'outfit.palto');
        expect(find.text('Kişi değişti: Erkek'), findsOneWidget);
        expect(
          find.text(
            'Saç ve başlık başlangıç hâline döndü. '
            'Öteki seçimlerin duruyor.',
          ),
          findsOneWidget,
        );

        await tapKey(tester, composerUndoKey);
        expect(previewCharacter(tester), start);
      },
    );

    testWidgets('Kişiyi değiştirmekten vazgeçmek avatarı değiştirmez', (
      tester,
    ) async {
      final result = await _open(tester, start: _starter('figure.kiz'));
      await tapKey(tester, composerFigureKey);
      await tapKey(tester, const ValueKey('figure.erkek'));
      await tapKey(tester, composerCancelKey);
      expect(previewCharacter(tester), _starter('figure.kiz'));
      expect(result.closed, isFalse);
    });
  });

  group('uyumsuzluklar iki yönlü', () {
    for (final hat in ['headwear.kasket', 'headwear.hasir']) {
      testWidgets('$hat ile kulaklık', (tester) async {
        final reason = hat == 'headwear.kasket'
            ? 'Kasketle takılamaz'
            : 'Hasır şapkayla takılamaz';
        await _open(tester, start: _starter('figure.erkek'));
        await _expand(tester, AvatarSlot.headwear);
        await _expand(tester, AvatarSlot.accessory);
        await tapPart(tester, hat);
        expect(_enabled(tester, 'acc.kulaklik'), isFalse);
        expect(
          find.descendant(
            of: _tile('acc.kulaklik'),
            matching: find.text(reason),
          ),
          findsOneWidget,
        );

        await tapPart(tester, 'headwear.yok');
        await tapPart(tester, 'acc.kulaklik');
        expect(_enabled(tester, hat), isFalse);
        expect(
          find.descendant(
            of: _tile(hat),
            matching: find.text('Kulaklıkla takılamaz'),
          ),
          findsOneWidget,
        );
      });
    }

    testWidgets('başörtüsü ile atkı', (tester) async {
      await _open(tester, start: _starter('figure.kadin'));
      await _expand(tester, AvatarSlot.headwear);
      await _expand(tester, AvatarSlot.accessory);
      // Başlangıç avatarında başörtüsü vardır.
      expect(_enabled(tester, 'acc.atki'), isFalse);
      expect(find.text('Başörtüsüyle takılamaz'), findsOneWidget);
      // Saç saklanır; bilgi notu görünür.
      expect(
        find.text('Saç başörtüsünün altında kalır; seçimin saklanır.'),
        findsOneWidget,
      );

      await tapPart(tester, 'headwear.yok');
      await tapPart(tester, 'acc.atki');
      for (final id in [
        'headwear.basortusu',
        'headwear.basortusu_ince',
        'headwear.basortusu_sal',
        'headwear.basortusu_bagli',
      ]) {
        expect(_enabled(tester, id), isFalse, reason: id);
      }
      expect(find.text('Atkıyla takılamaz'), findsNWidgets(4));
    });
  });

  group('aksesuar kuralları', () {
    testWidgets('ikinci el aksesuarı sorar; değiştirir ya da kalır', (
      tester,
    ) async {
      await _open(tester, start: _starter('figure.kiz'));
      await _expand(tester, AvatarSlot.accessory);
      await tapPart(tester, 'acc.kitap');
      await tapPart(tester, 'acc.top');
      expect(find.text('Bir elde yalnız bir şey tutulur.'), findsOneWidget);
      expect(find.text('Avatarın elinde şu an Kitap var.'), findsOneWidget);
      expect(previewCharacter(tester).accessoryIds, ['acc.kitap']);

      await tapKey(tester, const ValueKey('el-kalsin'));
      expect(previewCharacter(tester).accessoryIds, ['acc.kitap']);
      expect(find.text('Bir elde yalnız bir şey tutulur.'), findsNothing);

      await tapPart(tester, 'acc.top');
      await tapKey(tester, const ValueKey('el-degistir'));
      expect(previewCharacter(tester).accessoryIds, ['acc.top']);
    });

    testWidgets('en çok 2; gözlük gözlükle değişir; dokunuş çıkarır', (
      tester,
    ) async {
      await _open(tester, start: _starter('figure.kiz'));
      await _expand(tester, AvatarSlot.accessory);
      await tapPart(tester, 'acc.gozluk');
      await tapPart(tester, 'acc.gozluk_kose');
      expect(previewCharacter(tester).accessoryIds, ['acc.gozluk_kose']);
      await tapPart(tester, 'acc.kitap');
      await tapPart(tester, 'acc.atki');
      expect(previewCharacter(tester).accessoryIds, [
        'acc.gozluk_kose',
        'acc.kitap',
      ]);
      expect(
        find.text('En çok 2 aksesuar seçilir. Önce birini kaldır.'),
        findsOneWidget,
      );
      await tapPart(tester, 'acc.kitap');
      expect(previewCharacter(tester).accessoryIds, ['acc.gozluk_kose']);
    });
  });

  group('geri al, rastgele, öneri', () {
    testWidgets('Geri al yalnız son değişikliği geri alır', (tester) async {
      await _open(tester, start: _starter('figure.kiz'));
      ComposerAction undo() =>
          tester.widget<ComposerAction>(find.byKey(composerUndoKey));
      expect(undo().onPressed, isNull);
      await tapPart(tester, 'skin.t5');
      await tapPart(tester, 'face.sakin');
      await tapKey(tester, composerUndoKey);
      final spec = previewCharacter(tester);
      expect(spec.faceId, _starter('figure.kiz').faceId);
      expect(spec.skinToneId, 'skin.t5');
      expect(undo().onPressed, isNull);
    });

    testWidgets('Rastgele kişiyi değiştirmez ve geçerli kalır', (tester) async {
      await _open(tester, start: _starter('figure.kadin'));
      for (var i = 0; i < 5; i++) {
        await tapKey(tester, composerRandomKey);
        final spec = previewCharacter(tester);
        expect(spec.figureId, 'figure.kadin');
        expect(encodeComposedForWrite(spec), isNotNull);
      }
      await tapKey(tester, composerUndoKey);
      expect(previewCharacter(tester).figureId, 'figure.kadin');
    });

    testWidgets('öneri varsayılan kapalı; uygulamak hassas alana dokunmaz', (
      tester,
    ) async {
      final start = _starter('figure.erkek').copyWith(
        skinToneId: 'skin.t6',
        hairId: 'hair.afro',
        hairColorId: 'haircolor.kir',
        headwearId: 'headwear.takke',
        facialHairId: 'beard.dolgun',
        faceId: 'face.sakin',
      );
      final result = await _open(tester, start: start);
      expect(find.byKey(const ValueKey('oner')), findsNothing);
      await tapKey(tester, const ValueKey('oner-baslik'));
      await tapKey(tester, const ValueKey('ugras-books'));
      await tapKey(tester, const ValueKey('renk-green'));
      await tapKey(tester, const ValueKey('tarz-casual'));
      await tapKey(tester, const ValueKey('oner'));
      expect(find.text('Seçimine göre'), findsWidgets);
      await tapKey(tester, const ValueKey('oner-uygula-0'));
      expect(find.text('Öneri uygulandı.'), findsOneWidget);
      await tapKey(tester, composerUseKey);

      final spec = result.spec! as CharacterSpec;
      expect(spec, isNot(start));
      expect(spec.figureId, start.figureId);
      expect(spec.skinToneId, start.skinToneId);
      expect(spec.hairId, start.hairId);
      expect(spec.hairColorId, start.hairColorId);
      expect(spec.headwearId, start.headwearId);
      expect(spec.facialHairId, start.facialHairId);
      expect(spec.faceId, start.faceId);
      expect(spec.paletteId, 'pal.yesil');
      expect(encodeComposedForWrite(spec), isNotNull);
    });
  });

  group('çıkış', () {
    testWidgets('değişiklik yoksa Vazgeç sormadan kapatır', (tester) async {
      final result = await _open(tester, start: _starter('figure.kiz'));
      await tapKey(tester, composerCancelKey);
      expect(result.closed, isTrue);
      expect(result.spec, isNull);
    });

    testWidgets('değişiklik varsa sorar; geri tuşu da aynı yolu izler', (
      tester,
    ) async {
      final result = await _open(tester, start: _starter('figure.kiz'));
      await tapPart(tester, 'skin.t4');
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Değişiklikler atılsın mı?'), findsOneWidget);
      await tapKey(tester, const ValueKey('cikis-don'));
      expect(result.closed, isFalse);
      expect(previewCharacter(tester).skinToneId, 'skin.t4');

      await tapKey(tester, composerCancelKey);
      await tapKey(tester, const ValueKey('cikis-at'));
      expect(result.closed, isTrue);
      expect(result.spec, isNull);
    });

    testWidgets('değiştirmeden "Bu avatarı kullan" forma dokunmaz', (
      tester,
    ) async {
      final result = await _open(tester, start: _starter('figure.kiz'));
      await tapKey(tester, composerUseKey);
      expect(result.closed, isTrue);
      expect(result.spec, isNull);
    });
  });

  group('kaldırılmış parça', () {
    final catalog = AvatarCatalog(
      version: 1,
      parts: [
        for (final part in AvatarCatalog.current.parts)
          part.id == 'outfit.kazak'
              ? AvatarPart(part.id, part.slot, part.layerGroup, retired: true)
              : part,
      ],
      defaults: {
        for (final slot in AvatarSlot.values)
          slot: AvatarCatalog.current.defaultFor(slot),
      },
      defaultsByFigure: AvatarCatalog.current.defaultsByFigure,
    );
    final start = _starter('figure.kiz').copyWith(outfitId: 'outfit.kazak');

    testWidgets('not gösterilir; Değiştir varsayılanı koyar', (tester) async {
      await _open(tester, start: start, catalog: catalog);
      expect(
        find.text('Bu parça artık yok, yerine şunu önerelim'),
        findsOneWidget,
      );
      expect(previewCharacter(tester).outfitId, 'outfit.kazak');
      await tapKey(tester, const ValueKey('kaldirilmis-degistir'));
      expect(
        previewCharacter(tester).outfitId,
        catalog.defaultFor(AvatarSlot.outfit, figureId: 'figure.kiz'),
      );
    });

    testWidgets('önerilen parçanın adı söylenir', (tester) async {
      await _open(tester, start: start, catalog: catalog);
      final name = avatarPartName(
        lookupAppLocalizations(const Locale('tr')),
        catalog.defaultFor(AvatarSlot.outfit, figureId: 'figure.kiz'),
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('kaldirilmis')),
          matching: find.textContaining('Yerine öneri: $name'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Böyle kalsın avatarı olduğu gibi bırakır', (tester) async {
      final result = await _open(tester, start: start, catalog: catalog);
      await tapKey(tester, const ValueKey('kaldirilmis-kalsin'));
      expect(find.byKey(const ValueKey('kaldirilmis')), findsNothing);
      await tapKey(tester, composerUseKey);
      expect(result.spec, isNull);
    });
  });

  testWidgets('metni olmayan uyumsuz çiftte genel neden okunur', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final clashing = AvatarCatalog(
      version: 1,
      parts: [
        for (final part in AvatarCatalog.current.parts)
          part.id == 'outfit.kazak'
              ? AvatarPart(
                  part.id,
                  part.slot,
                  part.layerGroup,
                  incompatibleWith: const ['headwear.yok'],
                )
              : part,
      ],
      defaults: {
        for (final slot in AvatarSlot.values)
          slot: AvatarCatalog.current.defaultFor(slot),
      },
      defaultsByFigure: AvatarCatalog.current.defaultsByFigure,
    );
    await _open(tester, start: _starter('figure.kiz'), catalog: clashing);
    await _expand(tester, AvatarSlot.outfit);
    expect(
      find.bySemanticsLabel(
        RegExp('seçilemez. Başka bir parçayla birlikte kullanılamaz'),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  group('erişilebilirlik ve düzen', () {
    testWidgets('karo tek düğme: ad, seçili ve neden okunur', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, start: _starter('figure.kadin'));
      await _expand(tester, AvatarSlot.accessory);
      expect(
        find.bySemanticsLabel(
          'Aksesuar: Atkı, seçilemez. Başörtüsüyle takılamaz',
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Ten: 3. ton')),
        matchesSemantics(
          label: 'Ten: 3. ton',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Avatar önizlemesi\. Kadın\. ')),
        findsOneWidget,
      );
      handle.dispose();
    });

    for (final palette in IyPalette.values) {
      testWidgets('dokunma hedefleri en az 48 dp: ${palette.name}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _open(
          tester,
          size: const Size(390, 844),
          palette: palette,
          start: _starter('figure.erkek'),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }

    for (final scale in [1.0, 1.6, 2.0]) {
      testWidgets('320 × 568 ×$scale taşmaz', (tester) async {
        for (final palette in [IyPalette.oyun, IyPalette.modern]) {
          await _open(
            tester,
            size: const Size(320, 568),
            textScale: scale,
            palette: palette,
          );
          await chooseFigure(tester, 'figure.kadin');
          await tapKey(tester, const ValueKey('oner-baslik'));
          await tapKey(tester, const ValueKey('oner'));
          final scrollable = find
              .descendant(
                of: find.byKey(composerScrollKey),
                matching: find.byType(Scrollable),
              )
              .first;
          final position = tester.state<ScrollableState>(scrollable).position;
          while (position.pixels < position.maxScrollExtent) {
            position.jumpTo(
              min(position.pixels + 250, position.maxScrollExtent),
            );
            await settle(tester);
            expect(tester.takeException(), isNull);
          }
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    }
  });
}
