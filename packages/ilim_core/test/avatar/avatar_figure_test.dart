import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'avatar_fixtures.dart';

const _kiz = 'figure.kiz';
const _oglan = 'figure.erkek_cocuk';
const _kadin = 'figure.kadin';
const _erkek = 'figure.erkek';
const _all = [_kiz, _oglan, _kadin, _erkek];
const _female = [_kiz, _kadin];
const _male = [_oglan, _erkek];

/// Tür × parça uyum tablosu (bildirimden bağımsız ikinci kaynak).
const Map<String, List<String>> _table = {
  'hair.uzun': _female,
  'hair.dalgali': _female,
  'hair.topuz': _female,
  'hair.kare': _female,
  'hair.orgu': _female,
  'hair.atkuyrugu': _female,
  'hair.yarim_topuz': _female,
  'hair.kivircik_uzun': _female,
  'hair.percemli': _female,
  'hair.kisa': _male,
  'hair.yan_ayrik': _male,
  'hair.kume': _male,
  'hair.dazlak': _male,
  'hair.tarak': _male,
  'hair.dalgali_kisa': _male,
  'hair.kivircik': _all,
  'hair.afro': _all,
  'headwear.basortusu': _female,
  'headwear.basortusu_ince': _female,
  'headwear.basortusu_sal': _female,
  'headwear.basortusu_bagli': _female,
  'headwear.takke': _male,
  'headwear.takke_islemeli': _male,
  'headwear.yok': _all,
  'headwear.bere': _all,
  'headwear.kasket': _all,
  'headwear.hasir': _all,
  'headwear.bandana': _all,
  'beard.yok': _all,
  'beard.kisa': [_erkek],
  'beard.dolgun': [_erkek],
  'beard.biyik': [_erkek],
  'beard.keci': [_erkek],
  'beard.kirli': [_erkek],
};

/// Her türde geçerli bir tabana [partId] parçasını takar.
CharacterSpec _with(String figure, String partId) {
  final base = sampleCharacter(
    figure: figure,
    hair: 'hair.kivircik',
    headwear: 'headwear.yok',
  );
  return switch (AvatarSlot.forId(partId)!) {
    AvatarSlot.hair => base.copyWith(hairId: partId),
    AvatarSlot.headwear => base.copyWith(headwearId: partId),
    AvatarSlot.facialHair => base.copyWith(facialHairId: partId),
    AvatarSlot.face => base.copyWith(faceId: partId),
    AvatarSlot.skinTone => base.copyWith(skinToneId: partId),
    AvatarSlot.hairColor => base.copyWith(hairColorId: partId),
    _ => throw StateError(partId),
  };
}

AvatarPart _p(String id, AvatarSlot slot, {List<String> figures = const []}) =>
    AvatarPart(id, slot, 'g', deviceOnly: slot.deviceOnly, figures: figures);

/// Her yuvada bir parça ve iki kişi türü (`figure.a`, `figure.b`).
List<AvatarPart> _parts([List<AvatarPart> extra = const []]) => [
  for (final slot in AvatarSlot.values) _p('${slot.idPrefix}.a', slot),
  _p('figure.b', AvatarSlot.figure),
  ...extra,
];

void main() {
  final catalog = AvatarCatalog.current;
  final validator = AvatarSpecValidator(catalog);

  test('dört kişi türü ve yedi saç rengi; ikisi de cihazda kalır', () {
    expect([for (final p in catalog.partsIn(AvatarSlot.figure)) p.id], _all);
    expect(
      [for (final p in catalog.partsIn(AvatarSlot.hairColor)) p.id],
      [
        'haircolor.siyah',
        'haircolor.koyu_kahve',
        'haircolor.kahve',
        'haircolor.kumral',
        'haircolor.kizil',
        'haircolor.sari',
        'haircolor.kir',
      ],
    );
    expect(AvatarSlot.figure.deviceOnly, isTrue);
    expect(AvatarSlot.hairColor.deviceOnly, isTrue);
  });

  group('tür × parça uyumu (tam tablo)', () {
    test('tablo saç, başlık ve sakalın tamamını kapsar', () {
      final ids = {
        for (final slot in [
          AvatarSlot.hair,
          AvatarSlot.headwear,
          AvatarSlot.facialHair,
        ])
          for (final p in catalog.partsIn(slot)) p.id,
      };
      expect(_table.keys.toSet(), ids);
    });

    for (final figure in _all) {
      test('$figure: doğrulayıcı ve partsFor tabloyla aynı', () {
        for (final entry in _table.entries) {
          final allowed = entry.value.contains(figure);
          expect(
            validator.validateSpec(_with(figure, entry.key)).issues,
            allowed ? isEmpty : [AvatarIssue.figureMismatch],
            reason: '$figure ${entry.key}',
          );
          final slot = AvatarSlot.forId(entry.key)!;
          expect(
            catalog.partsFor(slot, figure).any((p) => p.id == entry.key),
            allowed,
            reason: '$figure ${entry.key}',
          );
        }
        // Yüzler, tenler ve saç renkleri her türde kullanılır.
        for (final slot in [
          AvatarSlot.face,
          AvatarSlot.skinTone,
          AvatarSlot.hairColor,
        ]) {
          expect(
            catalog.partsFor(slot, figure),
            hasLength(catalog.offeredIn(slot).length),
          );
          for (final p in catalog.partsIn(slot)) {
            expect(validator.validateSpec(_with(figure, p.id)).isValid, isTrue);
          }
        }
      });

      test('$figure: tür varsayılanları geçerli bir avatar verir', () {
        final local = ResolvedLocalAvatar.defaults(catalog, figureId: figure);
        expect(local.hairColorId, 'haircolor.koyu_kahve');
        expect(
          local.hairId,
          _female.contains(figure) ? 'hair.uzun' : 'hair.kisa',
        );
        expect(local.headwearId, 'headwear.yok');
        expect(local.facialHairId, 'beard.yok');
      });
    }

    test('uyumsuz kayıt yazılamaz; gösterimde tür varsayılanıyla çözülür', () {
      final spec = sampleCharacter(facialHair: 'beard.dolgun');
      expect(encodeComposedForWrite(spec), isNull);
      final raw = AvatarCodec.encodeSpec(spec);
      expect(isWritableAvatarValue(raw), isFalse);
      final stored = StoredAvatar.parse(raw) as StoredComposed;
      final shown =
          (stored.toDisplaySource() as ComposedAvatar).spec as CharacterSpec;
      expect(shown.facialHairId, 'beard.yok');
      expect(shown.headwearId, spec.headwearId);
      expect(stored.spec, spec);
    });

    test('bilinmeyen kişi türü gösterimde istisna atmaz', () {
      final spec = sampleCharacter(figure: 'figure.gelecek');
      expect(validator.validateSpec(spec).issues, [AvatarIssue.unknownPart]);
      final shown = resolveSpecForDisplay(spec) as CharacterSpec;
      expect(shown.figureId, catalog.defaultFor(AvatarSlot.figure));
      expect(validator.validateSpec(shown).isValid, isTrue);
    });
  });

  group('withFigure', () {
    test('uyumsuz parçalar yeni türün varsayılanına; uyumlular korunur', () {
      final woman = sampleCharacter(
        hairColor: 'haircolor.sari',
        hair: 'hair.orgu',
        skin: 'skin.t6',
      );
      final man = withFigure(woman, _erkek);
      expect(
        man,
        woman.copyWith(
          figureId: _erkek,
          hairId: 'hair.kisa',
          headwearId: 'headwear.yok',
        ),
      );
      expect(man.hairColorId, 'haircolor.sari');
      expect(validator.validateSpec(man).isValid, isTrue);
    });

    test('erkekten erkek çocuğa: yalnız sakal düşer', () {
      final man = sampleCharacter(
        figure: _erkek,
        hair: 'hair.kume',
        headwear: 'headwear.takke',
        facialHair: 'beard.keci',
      );
      expect(
        withFigure(man, _oglan),
        man.copyWith(figureId: _oglan, facialHairId: 'beard.yok'),
      );
    });

    test('aynı tür: belirtim değişmez; girdi de değişmez', () {
      final spec = sampleCharacter();
      expect(withFigure(spec, _kadin), spec);
      withFigure(spec, _erkek);
      expect(spec, sampleCharacter());
    });

    test('her kaynak ve hedef tür için sonuç geçerlidir', () {
      for (final from in _all) {
        for (final entry in _table.entries) {
          if (!entry.value.contains(from)) continue;
          for (final to in _all) {
            expect(
              validator
                  .validateSpec(withFigure(_with(from, entry.key), to))
                  .isValid,
              isTrue,
              reason: '$from ${entry.key} -> $to',
            );
          }
        }
      }
    });

    test('kişi türü olmayan kimlik reddedilir', () {
      for (final bad in ['figure.yok', 'hair.kisa', '']) {
        expect(
          () => withFigure(sampleCharacter(), bad),
          throwsArgumentError,
          reason: bad,
        );
      }
    });
  });

  group('katalog: figures kuralları', () {
    test('sunucuya giden yuvalarda figures yasak', () {
      for (final slot in AvatarSlot.values) {
        final parts = _parts([
          _p('${slot.idPrefix}.x', slot, figures: const ['figure.a']),
        ]);
        AvatarCatalog build() => AvatarCatalog(version: 9, parts: parts);
        if (slot.deviceOnly && slot != AvatarSlot.figure) {
          expect(build, returnsNormally, reason: slot.name);
        } else {
          expect(build, throwsArgumentError, reason: slot.name);
        }
      }
    });

    test('v1: sunucuya giden parçaların hiçbirinde figures yok', () {
      for (final part in catalog.parts) {
        if (!part.slot.deviceOnly) {
          expect(part.figures, isEmpty, reason: part.id);
        }
      }
      for (final figure in _all) {
        for (final slot in AvatarSlot.values) {
          if (slot.deviceOnly) continue;
          expect(catalog.partsFor(slot, figure), catalog.offeredIn(slot));
        }
      }
    });

    test('bilinmeyen ya da yinelenen tür ve uyumsuz varsayılan reddedilir', () {
      void bad({
        List<AvatarPart> extra = const [],
        Map<AvatarSlot, String>? defaults,
        Map<String, Map<AvatarSlot, String>>? byFigure,
      }) {
        expect(
          () => AvatarCatalog(
            version: 9,
            parts: _parts(extra),
            defaults: defaults,
            defaultsByFigure: byFigure,
          ),
          throwsArgumentError,
        );
      }

      bad(
        extra: [
          _p('hair.x', AvatarSlot.hair, figures: const ['figure.z']),
        ],
      );
      bad(
        extra: [
          _p(
            'hair.x',
            AvatarSlot.hair,
            figures: const ['figure.a', 'figure.a'],
          ),
        ],
      );
      // Genel varsayılan bir türde kullanılamıyor ve tür varsayılanı yok.
      final onlyA = _p('hair.x', AvatarSlot.hair, figures: const ['figure.a']);
      bad(extra: [onlyA], defaults: {AvatarSlot.hair: 'hair.x'});
      expect(
        AvatarCatalog(
          version: 9,
          parts: _parts([onlyA]),
          defaults: {AvatarSlot.hair: 'hair.x'},
          defaultsByFigure: {
            'figure.b': {AvatarSlot.hair: 'hair.a'},
          },
        ).defaultFor(AvatarSlot.hair, figureId: 'figure.b'),
        'hair.a',
      );
      bad(
        extra: [onlyA],
        byFigure: {
          'figure.b': {AvatarSlot.hair: 'hair.x'},
        },
      );
      bad(
        byFigure: {
          'figure.z': {AvatarSlot.hair: 'hair.a'},
        },
      );
      bad(
        byFigure: {
          'figure.a': {AvatarSlot.outfit: 'outfit.a'},
        },
      );
      bad(
        byFigure: {
          'figure.a': {AvatarSlot.hair: 'beard.a'},
        },
      );
    });
  });

  group('sızıntı: kişi türü ve saç rengi cihazdan çıkmaz', () {
    test('taslakta anahtar tanımlı değildir ve hassas sayılır', () {
      for (final key in ['figureId', 'hairColorId', 'figure', 'gender']) {
        final json = <String, Object?>{
          'outfitId': 'outfit.kazak',
          'accessoryIds': <Object?>[],
          'paletteId': 'pal.yesil',
          'backgroundId': 'bg.duz',
          key: 'figure.kadin',
        };
        expect(
          AvatarCodec.decodeDraft(AvatarKind.character, json).error,
          AvatarCodecError.sensitiveKey,
          reason: key,
        );
      }
      expect(kAvatarDeviceOnlyKeys, containsAll(['figureId', 'hairColorId']));
    });

    test('yerel birleşimden çıkan taslak çıktısı önek taşımaz', () {
      for (final figure in _all) {
        for (final color in catalog.partsIn(AvatarSlot.hairColor)) {
          final local = ResolvedLocalAvatar.resolve(
            catalog: catalog,
            session: AvatarLocalFields(figureId: figure, hairColorId: color.id),
          )!;
          final spec =
              AvatarDraftMerger(catalog).merge(
                    CharacterDraft(
                      outfitId: 'outfit.kazak',
                      paletteId: 'pal.yesil',
                      backgroundId: 'bg.duz',
                    ),
                    local,
                  )!
                  as CharacterSpec;
          final wire = AvatarCodec.encodeDraft(
            CharacterDraft(
              outfitId: spec.outfitId,
              accessoryIds: spec.accessoryIds,
              paletteId: spec.paletteId,
              backgroundId: spec.backgroundId,
            ),
          );
          for (final leak in ['figure', 'haircolor', 'hairColor']) {
            expect(wire, isNot(contains(leak)));
          }
        }
      }
    });

    test('metin ipuçları kişi türü türetmez; saç rengi yalnız söylenince', () {
      for (final text in [
        'Başörtülü bir kadınım',
        'Sakallı bir erkeğim',
        'Kız çocuğuyum, uzun saçlı',
        'Takke takan bir amcayım',
      ]) {
        final cues = stripSensitive(text).cues;
        expect(cues.figureId, isNull, reason: text);
        expect(cues.hairColorId, isNull, reason: text);
      }
      // Söylenen renk cihazda uygulanır ve metinden çıkar.
      final colored = stripSensitive('sarı saçlı');
      expect(colored.cues.figureId, isNull);
      expect(colored.cues.hairColorId, 'haircolor.sari');
      expect(colored.text, isNot(contains('sarı')));
    });
  });
}
