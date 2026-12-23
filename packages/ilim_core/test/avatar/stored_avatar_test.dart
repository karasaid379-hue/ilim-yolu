import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'avatar_fixtures.dart';

void main() {
  group('StoredAvatar.parse', () {
    test('16 yerleşik kısa ad builtIn olarak okunur', () {
      expect(AvatarId.values.length, 16);
      for (final id in AvatarId.values) {
        final stored = StoredAvatar.parse(id.slug);
        expect(stored, isA<StoredBuiltIn>(), reason: id.slug);
        expect((stored as StoredBuiltIn).id, id);
        expect(stored.toDisplaySource(), BuiltInAvatar(id));
      }
    });

    test('kanonik JSON composed olarak okunur (karakter ve amblem)', () {
      for (final spec in [sampleCharacter(), sampleEmblem()]) {
        final raw = AvatarCodec.encodeSpec(spec);
        final stored = StoredAvatar.parse(raw);
        expect(stored, isA<StoredComposed>());
        expect((stored as StoredComposed).spec, spec);
        expect(stored.toDisplaySource(), isA<ComposedAvatar>());
      }
    });

    test('bozuk kayıtlar unreadable ve ham değer korunur', () {
      for (final raw in [
        '',
        'bilinmeyen-avatar',
        '{',
        '{}',
        '[]',
        'null',
        '{"kind":"character"}',
        '${AvatarCodec.encodeSpec(sampleCharacter())} ',
        ' ${AvatarCodec.encodeSpec(sampleCharacter())}',
        AvatarCodec.encodeSpec(sampleCharacter()).replaceAll(',', ', '),
        '{"kind":"emblem","motifId":"../x"}',
        'DEDE',
        'dede ',
      ]) {
        final stored = StoredAvatar.parse(raw);
        expect(stored, isA<StoredUnreadable>(), reason: raw);
        expect((stored as StoredUnreadable).raw, raw);
      }
    });

    test('unreadable kayıt hatem olarak gösterilir', () {
      expect(
        StoredAvatar.parse('bozuk').toDisplaySource(),
        const BuiltInAvatar(AvatarId.amblemHatem),
      );
    });

    test('eşitlik ve hashCode', () {
      expect(StoredAvatar.parse('dede'), StoredAvatar.parse('dede'));
      expect(
        StoredAvatar.parse('dede').hashCode,
        StoredAvatar.parse('dede').hashCode,
      );
      expect(StoredAvatar.parse('dede'), isNot(StoredAvatar.parse('nine')));
      expect(StoredAvatar.parse('x'), StoredAvatar.parse('x'));
      expect(
        StoredAvatar.parse('x').hashCode,
        StoredAvatar.parse('x').hashCode,
      );
      expect(StoredAvatar.parse('x'), isNot(StoredAvatar.parse('y')));
      final raw = AvatarCodec.encodeSpec(sampleEmblem());
      expect(StoredAvatar.parse(raw), StoredAvatar.parse(raw));
      expect(
        StoredAvatar.parse(raw).hashCode,
        StoredAvatar.parse(raw).hashCode,
      );
    });

    test('ComposedAvatar eşitliği (AvatarSource alt türü)', () {
      final a = ComposedAvatar(sampleCharacter());
      final b = ComposedAvatar(sampleCharacter());
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(ComposedAvatar(sampleCharacter(hair: 'hair.kisa'))));
      expect(a, isA<AvatarSource>());
    });
  });

  group('gösterimde çözme (yazma yok)', () {
    test('bilinmeyen kimlik yuva varsayılanıyla çözülür; özgün değişmez', () {
      final original = sampleCharacter(
        outfit: 'outfit.gelecek',
        background: 'bg.uzay',
        palette: 'pal.pembe',
        hair: 'hair.yeni',
        headwear: 'headwear.yeni',
        accessories: ['acc.gelecek', 'acc.kitap'],
        catalogVersion: 2,
      );
      final raw = AvatarCodec.encodeSpec(original);
      final stored = StoredAvatar.parse(raw) as StoredComposed;
      final shown =
          (stored.toDisplaySource() as ComposedAvatar).spec as CharacterSpec;
      final catalog = AvatarCatalog.current;
      expect(shown.outfitId, catalog.defaultFor(AvatarSlot.outfit));
      expect(shown.backgroundId, catalog.defaultFor(AvatarSlot.background));
      expect(shown.paletteId, catalog.defaultFor(AvatarSlot.palette));
      expect(shown.figureId, 'figure.kadin');
      expect(shown.hairId, 'hair.uzun');
      expect(shown.headwearId, 'headwear.yok');
      // Bilinen alanlar aynen; bilinmeyen aksesuar atılır.
      expect(shown.skinToneId, original.skinToneId);
      expect(shown.accessoryIds, ['acc.kitap']);
      // Okunan belirtim ve ham değer değişmedi (yazma yok).
      expect(stored.spec, original);
      expect(AvatarCodec.encodeSpec(stored.spec), raw);
    });

    test('yuva uyuşmayan kimlik varsayılana çözülür', () {
      final original = sampleCharacter(
        outfit: 'bg.deniz',
        hair: 'outfit.kazak',
      );
      final shown = resolveSpecForDisplay(
        original,
        catalog: AvatarCatalog.current,
      ) as CharacterSpec;
      expect(shown.outfitId, 'outfit.tisort');
      // Varsayılan kişi türüne göredir (kayıt: figure.kadin).
      expect(shown.hairId, 'hair.uzun');
    });

    test('amblem: bilinmeyen kimlikler varsayılana', () {
      final shown = resolveSpecForDisplay(
        sampleEmblem(
          motif: 'motif.yeni',
          pattern: 'pat.yeni',
          frame: 'frame.yeni',
        ),
      ) as EmblemSpec;
      expect(shown.motifId, 'motif.hatem');
      expect(shown.patternId, 'pat.yok');
      expect(shown.frameId, 'frame.daire');
    });

    test('geçerli belirtim aynen çözülür', () {
      final spec = sampleCharacter();
      expect(resolveSpecForDisplay(spec), spec);
      final emblem = sampleEmblem();
      expect(resolveSpecForDisplay(emblem), emblem);
    });

    test('kaldırılmış (retired) parça çizimde korunur', () {
      final catalog = AvatarCatalog(
        version: 70,
        parts: [
          const AvatarPart('bg.a', AvatarSlot.background, 'background'),
          const AvatarPart('outfit.a', AvatarSlot.outfit, 'outfit'),
          const AvatarPart(
            'outfit.old',
            AvatarSlot.outfit,
            'outfit',
            retired: true,
            replacementId: 'outfit.a',
          ),
          const AvatarPart('acc.a', AvatarSlot.accessory, 'accessory.hand'),
          const AvatarPart('pal.a', AvatarSlot.palette, 'palette'),
          const AvatarPart(
            'skin.a',
            AvatarSlot.skinTone,
            'head',
            deviceOnly: true,
          ),
          const AvatarPart(
            'figure.a',
            AvatarSlot.figure,
            'figure',
            deviceOnly: true,
          ),
          const AvatarPart(
            'haircolor.a',
            AvatarSlot.hairColor,
            'hair',
            deviceOnly: true,
          ),
          const AvatarPart('hair.a', AvatarSlot.hair, 'hair', deviceOnly: true),
          const AvatarPart(
            'headwear.a',
            AvatarSlot.headwear,
            'headwear',
            deviceOnly: true,
          ),
          const AvatarPart(
            'beard.a',
            AvatarSlot.facialHair,
            'facialHair',
            deviceOnly: true,
          ),
          const AvatarPart('face.a', AvatarSlot.face, 'face', deviceOnly: true),
          const AvatarPart('motif.a', AvatarSlot.motif, 'motif'),
          const AvatarPart('pat.a', AvatarSlot.pattern, 'pattern'),
          const AvatarPart('frame.a', AvatarSlot.frame, 'frame'),
        ],
      );
      final spec = CharacterSpec(
        catalogVersion: 70,
        figureId: 'figure.a',
        hairColorId: 'haircolor.a',
        skinToneId: 'skin.a',
        hairId: 'hair.a',
        headwearId: 'headwear.a',
        facialHairId: 'beard.a',
        faceId: 'face.a',
        outfitId: 'outfit.old',
        paletteId: 'pal.a',
        backgroundId: 'bg.a',
      );
      final shown =
          resolveSpecForDisplay(spec, catalog: catalog) as CharacterSpec;
      expect(shown.outfitId, 'outfit.old');
      // replacementId otomatik uygulanmaz.
      expect(shown.outfitId, isNot('outfit.a'));
    });

    test('tanınmayan ileri katalog sürümü güncel katalogla çözülür', () {
      final spec = sampleCharacter(catalogVersion: 99, outfit: 'outfit.kazak');
      final shown = resolveSpecForDisplay(spec) as CharacterSpec;
      expect(shown.outfitId, 'outfit.kazak');
      expect(shown.catalogVersion, 99);
    });
  });

  group('yazma: encodeComposedForWrite', () {
    test('geçerli belirtim kanonik JSON olur ve yeniden okunur', () {
      final spec = sampleCharacter();
      final raw = encodeComposedForWrite(spec)!;
      expect(raw, AvatarCodec.encodeSpec(spec));
      expect((StoredAvatar.parse(raw) as StoredComposed).spec, spec);
    });

    test('geçersiz belirtim yazılmaz', () {
      expect(
        encodeComposedForWrite(sampleCharacter(outfit: 'outfit.yok')),
        isNull,
      );
      expect(
        encodeComposedForWrite(
          sampleCharacter(accessories: ['acc.kitap', 'acc.firca']),
        ),
        isNull,
      );
      expect(encodeComposedForWrite(sampleCharacter(outfit: '../x')), isNull);
    });

    test('tanınmayan katalog sürümü yazılmaz', () {
      expect(
        encodeComposedForWrite(sampleCharacter(catalogVersion: 2)),
        isNull,
      );
    });

    test('geçersiz (çok uzun kimlikli) belirtim yazılmaz', () {
      // Geçerli bir belirtim 512'yi aşamaz; kısıt uzun kimlikle sınanır:
      // kimlik uzunluk sınırı zaten geçersiz sayar.
      final long = sampleCharacter(outfit: 'outfit.${'a' * 100}');
      expect(encodeComposedForWrite(long), isNull);
    });

    test('varsayılan en uzun belirtim 512 sınırının altında', () {
      final longest = sampleCharacter(
        outfit: 'outfit.kapusonlu',
        accessories: ['acc.bilgisayar', 'acc.kulaklik'],
        headwear: 'headwear.basortusu',
        background: 'bg.kutuphane',
      );
      final raw = encodeComposedForWrite(longest)!;
      expect(raw.length, lessThan(kAvatarCanonicalMaxLength));
    });
  });

  group('kaldırılmış parça yalnız kayıtta zaten varsa yazılır', () {
    final retiring = AvatarCatalog(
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
    String encode(AvatarSpec spec) => AvatarCodec.encodeSpec(spec);
    final stored = encode(sampleCharacter());
    final changed = encode(sampleCharacter(palette: 'pal.mor'));
    final other = encode(sampleCharacter(outfit: 'outfit.gomlek'));

    test('yeni kayıtta kaldırılmış parça yazılamaz', () {
      expect(isWritableAvatarValue(stored, catalog: retiring), isFalse);
    });

    test('kayıttaki kaldırılmış parça korunarak yazılır', () {
      expect(
        isWritableAvatarValue(changed, replacing: stored, catalog: retiring),
        isTrue,
      );
      expect(
        encodeComposedForWrite(
          sampleCharacter(palette: 'pal.mor'),
          keeping: sampleCharacter(),
          catalog: retiring,
        ),
        changed,
      );
    });

    test('kayıtta olmayan kaldırılmış parça eklenemez', () {
      for (final current in [other, 'dede', '{bozuk']) {
        expect(
          isWritableAvatarValue(changed, replacing: current, catalog: retiring),
          isFalse,
          reason: current,
        );
      }
      expect(
        encodeComposedForWrite(
          sampleCharacter(),
          keeping: sampleCharacter(outfit: 'outfit.gomlek'),
          catalog: retiring,
        ),
        isNull,
      );
    });
  });

  group('isWritableAvatarValue', () {
    test('16 yerleşik kısa ad ve kanonik birleşik JSON yazılabilir', () {
      for (final id in AvatarId.values) {
        expect(isWritableAvatarValue(id.slug), isTrue, reason: id.slug);
      }
      for (final spec in [sampleCharacter(), sampleEmblem()]) {
        expect(isWritableAvatarValue(AvatarCodec.encodeSpec(spec)), isTrue);
      }
    });

    test(
      'boş, çöp, uzun, kanonik olmayan ve doğrulanamayan değer yazılamaz',
      () {
        final canonical = AvatarCodec.encodeSpec(sampleCharacter());
        for (final raw in [
          '',
          'cop',
          'DEDE',
          '{',
          'x' * 513,
          ' $canonical',
          canonical.replaceAll(',', ', '),
          AvatarCodec.encodeSpec(sampleCharacter(outfit: 'outfit.yok-boyle')),
          AvatarCodec.encodeSpec(sampleCharacter(catalogVersion: 2)),
          AvatarCodec.encodeSpec(
            sampleCharacter(accessories: ['acc.kitap', 'acc.kalem', 'acc.top']),
          ),
        ]) {
          expect(isWritableAvatarValue(raw), isFalse, reason: raw);
        }
      },
    );
  });
}
