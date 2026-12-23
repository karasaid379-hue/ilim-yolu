import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'avatar_fixtures.dart';

AvatarSpecValidator _v() => AvatarSpecValidator(AvatarCatalog.current);

AvatarPart _p(
  String id,
  AvatarSlot slot,
  String group, {
  bool retired = false,
  bool deviceOnly = false,
  List<String> compat = const [],
  List<String> incompat = const [],
}) => AvatarPart(
  id,
  slot,
  group,
  retired: retired,
  deviceOnly: deviceOnly,
  compatibleWith: compat,
  incompatibleWith: incompat,
);

/// Kuralları denemek için küçük katalog.
AvatarCatalog _rules({
  List<String> hatIncompat = const [],
  List<String> hatCompat = const [],
  bool oldOutfitRetired = true,
}) => AvatarCatalog(
  version: 50,
  parts: [
    _p('bg.a', AvatarSlot.background, 'background'),
    _p('outfit.a', AvatarSlot.outfit, 'outfit'),
    _p('outfit.old', AvatarSlot.outfit, 'outfit', retired: oldOutfitRetired),
    _p('acc.face', AvatarSlot.accessory, 'accessory.face'),
    _p('acc.hand1', AvatarSlot.accessory, 'accessory.hand'),
    _p('acc.hand2', AvatarSlot.accessory, 'accessory.hand'),
    _p('acc.neck', AvatarSlot.accessory, 'accessory.neck'),
    _p('pal.a', AvatarSlot.palette, 'palette'),
    _p('skin.a', AvatarSlot.skinTone, 'head', deviceOnly: true),
    _p('figure.a', AvatarSlot.figure, 'figure', deviceOnly: true),
    _p('haircolor.a', AvatarSlot.hairColor, 'hair', deviceOnly: true),
    _p('hair.a', AvatarSlot.hair, 'hair', deviceOnly: true),
    _p(
      'headwear.a',
      AvatarSlot.headwear,
      'headwear',
      deviceOnly: true,
      incompat: hatIncompat,
      compat: hatCompat,
    ),
    _p('beard.a', AvatarSlot.facialHair, 'facialHair', deviceOnly: true),
    _p('face.a', AvatarSlot.face, 'face', deviceOnly: true),
    _p('motif.a', AvatarSlot.motif, 'motif'),
    _p('pat.a', AvatarSlot.pattern, 'pattern'),
    _p('frame.a', AvatarSlot.frame, 'frame'),
  ],
);

CharacterSpec _char({
  String outfit = 'outfit.a',
  List<String> acc = const [],
  int version = 50,
}) => CharacterSpec(
  catalogVersion: version,
  figureId: 'figure.a',
  hairColorId: 'haircolor.a',
  skinToneId: 'skin.a',
  hairId: 'hair.a',
  headwearId: 'headwear.a',
  facialHairId: 'beard.a',
  faceId: 'face.a',
  outfitId: outfit,
  accessoryIds: acc,
  paletteId: 'pal.a',
  backgroundId: 'bg.a',
);

void main() {
  group('AvatarSpec doğrulama (v1)', () {
    test('geçerli karakter ve amblem', () {
      expect(_v().validateSpec(sampleCharacter()).isValid, isTrue);
      expect(_v().validateSpec(sampleEmblem()).isValid, isTrue);
    });

    test('0, 1 ve 2 aksesuar geçerli', () {
      for (final acc in [
        <String>[],
        ['acc.kitap'],
        ['acc.gozluk', 'acc.kitap'],
        ['acc.atki', 'acc.kulaklik'],
      ]) {
        // Atkı başörtüsüyle takılmaz; çiftler başlıksız sınanır.
        expect(
          _v()
              .validateSpec(
                sampleCharacter(headwear: 'headwear.yok', accessories: acc),
              )
              .isValid,
          isTrue,
          reason: '$acc',
        );
      }
    });

    test('forVersion: v1 var, tanınmayan sürüm yok', () {
      expect(AvatarSpecValidator.forVersion(1), isNotNull);
      expect(AvatarSpecValidator.forVersion(2), isNull);
      expect(AvatarSpecValidator.forVersion(-1), isNull);
      expect(AvatarSpecValidator.forVersion(1)!.catalog.version, 1);
    });

    test('katalog sürümü uyuşmazlığı', () {
      final result = _v().validateSpec(sampleCharacter(catalogVersion: 2));
      expect(result.issues, contains(AvatarIssue.catalogVersionMismatch));
      expect(result.isValid, isFalse);
    });

    test('katalogda olmayan kimlik', () {
      final r = _v().validateSpec(sampleCharacter(outfit: 'outfit.yok'));
      expect(r.issues, [AvatarIssue.unknownPart]);
    });

    test('geçersiz enum / biçim: yol ve içerik enjeksiyonu', () {
      for (final bad in [
        '../etc/passwd',
        'file:///etc/passwd',
        'http://evil.example/x',
        '<svg onload=alert(1)>',
        r'outfit.\kazak',
        'outfit kazak',
        'outfit.kazak ',
        '',
        'OUTFIT.KAZAK',
        'x' * 100,
      ]) {
        final r = _v().validateSpec(sampleCharacter(outfit: bad));
        expect(r.issues, [AvatarIssue.invalidId], reason: bad);
      }
    });

    test('yuva uyuşmazlığı: başka yuvanın kimliği', () {
      expect(_v().validateSpec(sampleCharacter(outfit: 'bg.deniz')).issues, [
        AvatarIssue.slotMismatch,
      ]);
      expect(_v().validateSpec(sampleCharacter(skin: 'hair.kisa')).issues, [
        AvatarIssue.slotMismatch,
      ]);
      expect(_v().validateSpec(sampleEmblem(motif: 'outfit.kazak')).issues, [
        AvatarIssue.slotMismatch,
      ]);
      expect(
        _v()
            .validateSpec(sampleCharacter(accessories: ['outfit.kazak']))
            .issues,
        [AvatarIssue.slotMismatch],
      );
    });

    test('amblemde motif zorunlu: boş ya da yanlış motif geçersiz', () {
      expect(_v().validateSpec(sampleEmblem(motif: '')).issues, [
        AvatarIssue.invalidId,
      ]);
      expect(_v().validateSpec(sampleEmblem(motif: 'pat.cini')).issues, [
        AvatarIssue.slotMismatch,
      ]);
    });

    test('en çok 2 aksesuar', () {
      final r = _v().validateSpec(
        sampleCharacter(
          accessories: ['acc.gozluk', 'acc.atki', 'acc.kulaklik'],
        ),
      );
      expect(r.issues, contains(AvatarIssue.tooManyAccessories));
    });

    test('iki gözlük birlikte olmaz (yüz aksesuarı en çok bir)', () {
      for (final pair in [
        ['acc.gozluk', 'acc.gunes_gozlugu'],
        ['acc.gozluk_kose', 'acc.gunes_gozlugu_damla'],
        ['acc.gunes_gozlugu_kare', 'acc.gunes_gozlugu_yuvarlak'],
        ['acc.gunes_gozlugu_spor', 'acc.gozluk'],
      ]) {
        final r = _v().validateSpec(sampleCharacter(accessories: pair));
        expect(r.issues, [AvatarIssue.accessoryLayerConflict], reason: '$pair');
      }
    });

    test('atkı dört başörtüsünün hiçbiriyle takılmaz', () {
      for (final headwear in [
        'headwear.basortusu',
        'headwear.basortusu_ince',
        'headwear.basortusu_sal',
        'headwear.basortusu_bagli',
      ]) {
        final r = _v().validateSpec(
          sampleCharacter(headwear: headwear, accessories: ['acc.atki']),
        );
        expect(r.issues, [AvatarIssue.incompatible], reason: headwear);
      }
    });

    test('atkı başörtüsü yokken boğazlı ve palto ile serbest', () {
      for (final outfit in ['outfit.bogazli', 'outfit.palto']) {
        final r = _v().validateSpec(
          sampleCharacter(
            headwear: 'headwear.yok',
            accessories: ['acc.atki'],
          ).copyWith(outfitId: outfit),
        );
        expect(r.issues, isEmpty, reason: outfit);
      }
    });

    test(
      'aynı katman grubundan iki aksesuar olmaz (el aksesuarı en çok bir)',
      () {
        final r = _v().validateSpec(
          sampleCharacter(accessories: ['acc.kitap', 'acc.firca']),
        );
        expect(r.issues, [AvatarIssue.accessoryLayerConflict]);
        // Farklı gruplar geçerli.
        expect(
          _v()
              .validateSpec(
                sampleCharacter(accessories: ['acc.kitap', 'acc.gozluk']),
              )
              .isValid,
          isTrue,
        );
      },
    );

    test('kaldırılmış parça: yeni seçimde reddedilir, mevcutta korunur', () {
      final catalog = _rules();
      final v = AvatarSpecValidator(catalog);
      final spec = _char(outfit: 'outfit.old');
      expect(v.validateSpec(spec).issues, [AvatarIssue.retiredPart]);
      expect(v.validateSpec(spec, allowRetired: true).isValid, isTrue);
    });
  });

  group('uyum kuralları (compatibleWith / incompatibleWith)', () {
    test('incompatibleWith: yasaklı birleşim reddedilir', () {
      final v = AvatarSpecValidator(_rules(hatIncompat: ['acc.neck']));
      expect(v.validateSpec(_char(acc: ['acc.neck'])).issues, [
        AvatarIssue.incompatible,
      ]);
      expect(v.validateSpec(_char(acc: ['acc.face'])).isValid, isTrue);
      expect(v.validateSpec(_char()).isValid, isTrue);
    });

    test('incompatibleWith: önek kalıbı', () {
      final v = AvatarSpecValidator(_rules(hatIncompat: ['acc.*']));
      expect(v.validateSpec(_char(acc: ['acc.face'])).issues, [
        AvatarIssue.incompatible,
      ]);
      expect(v.validateSpec(_char()).isValid, isTrue);
    });

    test('incompatibleWith her iki yönde de uygulanır', () {
      final catalog = AvatarCatalog(
        version: 51,
        parts: [
          _p('bg.a', AvatarSlot.background, 'background'),
          _p('outfit.a', AvatarSlot.outfit, 'outfit'),
          _p(
            'acc.neck',
            AvatarSlot.accessory,
            'accessory.neck',
            incompat: ['outfit.a'],
          ),
          _p('pal.a', AvatarSlot.palette, 'palette'),
          _p('skin.a', AvatarSlot.skinTone, 'head', deviceOnly: true),
          _p('figure.a', AvatarSlot.figure, 'figure', deviceOnly: true),
          _p('haircolor.a', AvatarSlot.hairColor, 'hair', deviceOnly: true),
          _p('hair.a', AvatarSlot.hair, 'hair', deviceOnly: true),
          _p('headwear.a', AvatarSlot.headwear, 'headwear', deviceOnly: true),
          _p('beard.a', AvatarSlot.facialHair, 'facialHair', deviceOnly: true),
          _p('face.a', AvatarSlot.face, 'face', deviceOnly: true),
          _p('motif.a', AvatarSlot.motif, 'motif'),
          _p('pat.a', AvatarSlot.pattern, 'pattern'),
          _p('frame.a', AvatarSlot.frame, 'frame'),
        ],
      );
      final v = AvatarSpecValidator(catalog);
      expect(v.validateSpec(_char(acc: ['acc.neck'], version: 51)).issues, [
        AvatarIssue.incompatible,
      ]);
    });

    test('compatibleWith: yalnız adı geçen yuvayı kısıtlar', () {
      final v = AvatarSpecValidator(_rules(hatCompat: ['acc.face']));
      // Aksesuar yuvası kısıtlı: yalnız acc.face kabul.
      expect(v.validateSpec(_char(acc: ['acc.face'])).isValid, isTrue);
      expect(v.validateSpec(_char(acc: ['acc.neck'])).issues, [
        AvatarIssue.notCompatible,
      ]);
      // Aksesuarsız: kısıt uygulanmaz; öteki yuvalar serbest.
      expect(v.validateSpec(_char()).isValid, isTrue);
    });

    test('compatibleWith önek kalıbı', () {
      final v = AvatarSpecValidator(_rules(hatCompat: ['outfit.*']));
      expect(v.validateSpec(_char(outfit: 'outfit.a')).isValid, isTrue);
    });
  });

  group('AvatarDraft doğrulama', () {
    CharacterDraft draft({
      String outfit = 'outfit.kazak',
      List<String> acc = const ['acc.kitap'],
      String palette = 'pal.yesil',
      String bg = 'bg.bahce',
    }) => CharacterDraft(
      outfitId: outfit,
      accessoryIds: acc,
      paletteId: palette,
      backgroundId: bg,
    );

    test('geçerli taslak', () {
      expect(_v().validateDraft(draft()).isValid, isTrue);
      expect(
        _v()
            .validateDraft(
              const EmblemDraft(
                motifId: 'motif.kus',
                patternId: 'pat.yok',
                frameId: 'frame.daire',
                paletteId: 'pal.mor',
              ),
            )
            .isValid,
        isTrue,
      );
    });

    test('bilinmeyen parça', () {
      expect(_v().validateDraft(draft(outfit: 'outfit.uydurma')).issues, [
        AvatarIssue.unknownPart,
      ]);
      expect(_v().validateDraft(draft(palette: 'pal.pembe')).issues, [
        AvatarIssue.unknownPart,
      ]);
    });

    test('cihazda kalan parça taslakta reddedilir', () {
      // Palet yuvasına ten kimliği: yuva uyuşmazlığı; aksesuar yuvasına
      // başlık kimliği de.
      expect(_v().validateDraft(draft(palette: 'skin.t1')).issues, [
        AvatarIssue.slotMismatch,
      ]);
    });

    test('deviceOnly parça aynı yuvada bile reddedilir', () {
      final catalog = AvatarCatalog(
        version: 52,
        parts: [
          _p('bg.a', AvatarSlot.background, 'background'),
          _p('outfit.a', AvatarSlot.outfit, 'outfit', deviceOnly: true),
          _p('pal.a', AvatarSlot.palette, 'palette'),
          _p('skin.a', AvatarSlot.skinTone, 'head', deviceOnly: true),
          _p('figure.a', AvatarSlot.figure, 'figure', deviceOnly: true),
          _p('haircolor.a', AvatarSlot.hairColor, 'hair', deviceOnly: true),
          _p('hair.a', AvatarSlot.hair, 'hair', deviceOnly: true),
          _p('headwear.a', AvatarSlot.headwear, 'headwear', deviceOnly: true),
          _p('beard.a', AvatarSlot.facialHair, 'facialHair', deviceOnly: true),
          _p('face.a', AvatarSlot.face, 'face', deviceOnly: true),
          _p('acc.a', AvatarSlot.accessory, 'accessory.hand'),
          _p('motif.a', AvatarSlot.motif, 'motif'),
          _p('pat.a', AvatarSlot.pattern, 'pattern'),
          _p('frame.a', AvatarSlot.frame, 'frame'),
        ],
      );
      final v = AvatarSpecValidator(catalog);
      expect(
        v
            .validateDraft(
              CharacterDraft(
                outfitId: 'outfit.a',
                paletteId: 'pal.a',
                backgroundId: 'bg.a',
              ),
            )
            .issues,
        [AvatarIssue.deviceOnlyPartInDraft],
      );
    });

    test('kaldırılmış parça taslakta reddedilir', () {
      final v = AvatarSpecValidator(_rules());
      expect(
        v
            .validateDraft(
              CharacterDraft(
                outfitId: 'outfit.old',
                paletteId: 'pal.a',
                backgroundId: 'bg.a',
              ),
            )
            .issues,
        [AvatarIssue.retiredPart],
      );
    });

    test('aksesuar kuralları ve enjeksiyon taslakta da geçerli', () {
      expect(
        _v().validateDraft(draft(acc: ['acc.kitap', 'acc.firca'])).issues,
        [AvatarIssue.accessoryLayerConflict],
      );
      expect(
        _v().validateDraft(draft(acc: ['acc.a', 'acc.b', 'acc.c'])).issues,
        containsAll([AvatarIssue.tooManyAccessories, AvatarIssue.unknownPart]),
      );
      expect(_v().validateDraft(draft(bg: '../x')).issues, [
        AvatarIssue.invalidId,
      ]);
    });

    test('doğrulama sonucu değiştirilemez ve yinelenen sorun içermez', () {
      final r = _v().validateDraft(
        draft(outfit: 'a.b', palette: 'a.c', bg: '../x'),
      );
      expect(r.issues.toSet().length, r.issues.length);
      expect(() => r.issues.add(AvatarIssue.invalidId), throwsUnsupportedError);
    });
  });
}
