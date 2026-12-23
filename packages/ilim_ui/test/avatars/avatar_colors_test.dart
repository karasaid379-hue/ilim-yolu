import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

void main() {
  final catalog = AvatarCatalog.current;

  group('IyAvatarColors', () {
    test('kimlikler katalogdaki ten ve palet parçalarıyla aynı', () {
      Set<String> ids(AvatarSlot slot) =>
          catalog.partsIn(slot).map((p) => p.id).toSet();
      expect(IyAvatarColors.skins.keys.toSet(), ids(AvatarSlot.skinTone));
      expect(IyAvatarColors.palettes.keys.toSet(), ids(AvatarSlot.palette));
      expect(IyAvatarColors.skins, hasLength(6));
      expect(IyAvatarColors.palettes, hasLength(8));
    });

    // Karar (2026-12-21): her ten tonunda ayrıntı rengi KOYU; göze sabit göz
    // beyazı eklenir. Koyu ayrıntı koyu ten üzerinde fiziksel olarak yetersiz
    // kalır (ölçülen: #1A0D08 ayrıntı / ten = t1 15.0, t2 12.3, t3 8.9,
    // t4 5.5, t5 3.1, t6 1.9; saf siyah bile t6'da en çok 2.1 verir). Bu
    // yüzden eşikler tona göre gerçekçi olarak şöyle sabitlenir:
    //  - t1–t4: ayrıntı/ten >= 4.5:1 (göz, kaş, ağız doğrudan okunur);
    //  - t5: ayrıntı/ten >= 3:1 (çizgi ve şekiller için yeterli);
    //  - t6: ayrıntı/ten 3:1'in altında kalır; okunurluk göz beyazı (göz) ve
    //    ayrıntı çevresi (kaş/ağız çizgilerinin altındaki göz beyazı
    //    konturu) ile sağlanır: göz beyazı/ten >= 3:1.
    //  - her tende: ayrıntı (göz bebeği) / göz beyazı >= 4.5:1.
    test(
      'ayrıntı rengi her ten tonunda koyudur (ten ve göz beyazından koyu)',
      () {
        for (final e in IyAvatarColors.skins.entries) {
          final d = relativeLuminance(e.value.detail);
          expect(d, lessThan(0.02), reason: e.key);
          expect(d, lessThan(relativeLuminance(e.value.base)), reason: e.key);
        }
        // Koyu tenlerde ayrıntı daha da koyulaşır, hiçbir zaman açılmaz.
        final details = [
          for (final id in [
            'skin.t1',
            'skin.t2',
            'skin.t3',
            'skin.t4',
            'skin.t5',
            'skin.t6',
          ])
            relativeLuminance(IyAvatarColors.skins[id]!.detail),
        ];
        for (var i = 1; i < details.length; i++) {
          expect(details[i], lessThanOrEqualTo(details[i - 1]));
        }
      },
    );

    test('göz beyazı her tende aynı sabit renktir', () {
      expect(IyAvatarColors.eyeWhite, const Color(0xFFFFFFFF));
      for (final id in IyAvatarColors.skins.keys) {
        expect(
          IyAvatarColors.resolve(skinId: id).eyeWhite,
          IyAvatarColors.eyeWhite,
          reason: id,
        );
      }
    });

    test('göz bebeği (ayrıntı) göz beyazı üzerinde en az 4.5:1', () {
      for (final e in IyAvatarColors.skins.entries) {
        expect(
          contrastRatio(e.value.detail, IyAvatarColors.eyeWhite),
          greaterThanOrEqualTo(kBodyContrast),
          reason: e.key,
        );
      }
    });

    test('yüz ayrıntısı ten üzerinde: t1–t4 en az 4.5:1, t5 en az 3:1', () {
      for (final id in ['skin.t1', 'skin.t2', 'skin.t3', 'skin.t4']) {
        final s = IyAvatarColors.skins[id]!;
        expect(
          contrastRatio(s.detail, s.base),
          greaterThanOrEqualTo(kBodyContrast),
          reason: id,
        );
      }
      final t5 = IyAvatarColors.skins['skin.t5']!;
      expect(
        contrastRatio(t5.detail, t5.base),
        greaterThanOrEqualTo(kLargeContrast),
        reason: 'skin.t5',
      );
    });

    test('t6: göz beyazı ve ayrıntı çevresi tenden en az 3:1 ayrılır', () {
      // Koyu ayrıntı t6 üzerinde tek başına yetmez (ölçülen ~1.9:1); kaş ve
      // ağız çizgilerinin altındaki göz beyazı konturu ve göz beyazı
      // okunurluğu taşır.
      final t6 = IyAvatarColors.skins['skin.t6']!;
      expect(
        contrastRatio(IyAvatarColors.eyeWhite, t6.base),
        greaterThanOrEqualTo(kLargeContrast),
      );
      expect(
        contrastRatio(t6.detail, t6.base),
        lessThan(kLargeContrast),
        reason: 'bu sınır bilinçli: koyu ayrıntı t6 üzerinde tek başına yetmez',
      );
    });

    test('her tende en az bir yol ayrıntıyı tenden 3:1 ayırır', () {
      // Doğrudan (ayrıntı/ten) ya da çevre yoluyla (göz beyazı/ten ile
      // ayrıntı/göz beyazının küçüğü).
      for (final e in IyAvatarColors.skins.entries) {
        final direct = contrastRatio(e.value.detail, e.value.base);
        final halo = [
          contrastRatio(IyAvatarColors.eyeWhite, e.value.base),
          contrastRatio(e.value.detail, IyAvatarColors.eyeWhite),
        ].reduce((a, b) => a < b ? a : b);
        expect(
          direct > halo ? direct : halo,
          greaterThanOrEqualTo(kLargeContrast),
          reason: e.key,
        );
      }
    });

    test('ten tonları iki ucu da kapsar ve açıktan koyuya sıralıdır', () {
      final lum = [
        for (final id in [
          'skin.t1',
          'skin.t2',
          'skin.t3',
          'skin.t4',
          'skin.t5',
          'skin.t6',
        ])
          relativeLuminance(IyAvatarColors.skins[id]!.base),
      ];
      for (var i = 1; i < lum.length; i++) {
        expect(lum[i], lessThan(lum[i - 1]), reason: 'skin.t${i + 1}');
      }
      expect(lum.first, greaterThan(0.6), reason: 'en açık ton');
      expect(lum.last, lessThan(0.1), reason: 'en koyu ton');
    });

    test('vurgu rengi ana renk üzerinde en az 3:1', () {
      for (final e in IyAvatarColors.palettes.entries) {
        expect(
          contrastRatio(e.value.accent, e.value.primary),
          greaterThanOrEqualTo(kLargeContrast),
          reason: e.key,
        );
        expect(e.value.primary, isNot(e.value.secondary), reason: e.key);
      }
    });

    test('paletler birbirinden ayırt edilir (ana renkler tekil)', () {
      final primaries = IyAvatarColors.palettes.values.map((p) => p.primary);
      expect(primaries.toSet(), hasLength(IyAvatarColors.palettes.length));
    });

    test('saç renkleri katalogdaki haircolor kimlikleriyle aynı ve tekil', () {
      expect(
        IyAvatarColors.hairColors.keys.toSet(),
        catalog.partsIn(AvatarSlot.hairColor).map((p) => p.id).toSet(),
      );
      expect(IyAvatarColors.hairColors, hasLength(7));
      expect(IyAvatarColors.hairColors.values.toSet(), hasLength(7));
    });

    // Saç bilgi taşımaz; siluet ayrımı için 1.5:1 aranır. Saç rengi
    // kullanıcının seçimidir ve doğal tonlar bazı tenlerle yakın parlaklıkta
    // olabilir; güvence siyah ve varsayılan renk için verilir.
    test('siyah ve varsayılan saç rengi her tenden ayırt edilir (siluet)', () {
      final checked = [
        'haircolor.siyah',
        catalog.defaultFor(AvatarSlot.hairColor),
      ];
      for (final color in checked) {
        for (final e in IyAvatarColors.skins.entries) {
          expect(
            contrastRatio(IyAvatarColors.hairColors[color]!, e.value.base),
            greaterThanOrEqualTo(1.5),
            reason: '$color ${e.key}',
          );
        }
      }
    });

    test('resolve kimliklerden renkleri çözer', () {
      final c = IyAvatarColors.resolve(
        skinId: 'skin.t5',
        paletteId: 'pal.bordo',
      );
      expect(c.skin, IyAvatarColors.skins['skin.t5']!.base);
      expect(c.detail, IyAvatarColors.skins['skin.t5']!.detail);
      expect(c.primary, IyAvatarColors.palettes['pal.bordo']!.primary);
      expect(c.secondary, IyAvatarColors.palettes['pal.bordo']!.secondary);
      expect(c.accent, IyAvatarColors.palettes['pal.bordo']!.accent);
      expect(c.hair, IyAvatarColors.hairColors['haircolor.koyu_kahve']);
      expect(
        IyAvatarColors.resolve(hairColorId: 'haircolor.sari').hair,
        IyAvatarColors.hairColors['haircolor.sari'],
      );
      expect(c.backdrop, IyAvatarColors.palettes['pal.bordo']!.backdrop);
      expect(c.backdropAlt, IyAvatarColors.palettes['pal.bordo']!.backdropAlt);
      expect(c.eyeWhite, IyAvatarColors.eyeWhite);
    });

    test('bilinmeyen ya da boş kimlik katalog varsayılanıyla çözülür', () {
      final d = IyAvatarColors.resolve(
        skinId: catalog.defaultFor(AvatarSlot.skinTone),
        paletteId: catalog.defaultFor(AvatarSlot.palette),
      );
      expect(IyAvatarColors.resolve(), d);
      expect(
        IyAvatarColors.resolve(
          skinId: 'skin.yok',
          hairColorId: 'haircolor.yok',
          paletteId: 'pal.yok',
        ),
        d,
      );
    });

    test('AvatarColors.of her yuvayı döndürür', () {
      final c = IyAvatarColors.resolve(skinId: 'skin.t2', paletteId: 'pal.mor');
      expect(c.of(AvatarColorSlot.skin), c.skin);
      expect(c.of(AvatarColorSlot.primary), c.primary);
      expect(c.of(AvatarColorSlot.secondary), c.secondary);
      expect(c.of(AvatarColorSlot.accent), c.accent);
      expect(c.of(AvatarColorSlot.hair), c.hair);
      expect(c.of(AvatarColorSlot.detail), c.detail);
      expect(c.of(AvatarColorSlot.backdrop), c.backdrop);
      expect(c.of(AvatarColorSlot.backdropAlt), c.backdropAlt);
      expect(c.of(AvatarColorSlot.eyeWhite), c.eyeWhite);
      expect(AvatarColorSlot.values, hasLength(9));
      expect(
        c.hashCode,
        IyAvatarColors.resolve(
          skinId: 'skin.t2',
          paletteId: 'pal.mor',
        ).hashCode,
      );
    });
  });
}
