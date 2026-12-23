import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'avatar_fixtures.dart';

final _catalog = AvatarCatalog.current;
final _merger = AvatarDraftMerger(_catalog);

CharacterDraft _draft({
  String outfit = 'outfit.gomlek',
  List<String> acc = const ['acc.firca'],
  String palette = 'pal.bordo',
  String bg = 'bg.atolye',
}) => CharacterDraft(
  outfitId: outfit,
  accessoryIds: acc,
  paletteId: palette,
  backgroundId: bg,
);

void main() {
  group(
    'avatar_draft_merge_test: cihazda kalan alanlar taslaktan değişmez',
    () {
      test('turkuaz başörtüsü, ten, yüz, saç rengi: birleştirmede aynı', () {
        final existing = sampleCharacter(
          hairColor: 'haircolor.kizil',
          skin: 'skin.t5',
          hair: 'hair.topuz',
          headwear: 'headwear.basortusu',
          face: 'face.merakli',
          palette: 'pal.turkuaz',
        );
        final merged =
            _merger.mergeResolving(_draft(), existing: existing)!
                as CharacterSpec;
        expect(merged.figureId, 'figure.kadin');
        expect(merged.hairColorId, 'haircolor.kizil');
        expect(merged.skinToneId, 'skin.t5');
        expect(merged.hairId, 'hair.topuz');
        expect(merged.headwearId, 'headwear.basortusu');
        expect(merged.facialHairId, 'beard.yok');
        expect(merged.faceId, 'face.merakli');
        // Taslağın kendi alanları uygulanır.
        expect(merged.outfitId, 'outfit.gomlek');
        expect(merged.accessoryIds, ['acc.firca']);
        expect(merged.paletteId, 'pal.bordo');
        expect(merged.backgroundId, 'bg.atolye');
        expect(merged.catalogVersion, 1);
      });

      test('türe uygun bütün cihaz alanı birleşimlerinde değişmez', () {
        Iterable<String> ids(AvatarSlot slot, String figure) =>
            _catalog.partsFor(slot, figure).map((p) => p.id);
        final counts = <String, int>{};
        for (final figure in _catalog.partsIn(AvatarSlot.figure)) {
          final f = figure.id;
          var count = 0;
          // Ten ile saç rengi birbirinden bağımsızdır; ikisi birlikte
          // döndürülerek her değer en az bir kez denenir.
          final colors = ids(AvatarSlot.hairColor, f).toList();
          for (final skin in ids(AvatarSlot.skinTone, f)) {
            for (final hair in ids(AvatarSlot.hair, f)) {
              for (final hat in ids(AvatarSlot.headwear, f)) {
                for (final beard in ids(AvatarSlot.facialHair, f)) {
                  for (final face in ids(AvatarSlot.face, f)) {
                    final color = colors[count % colors.length];
                    final local = ResolvedLocalAvatar(
                      figureId: f,
                      hairColorId: color,
                      skinToneId: skin,
                      hairId: hair,
                      headwearId: hat,
                      facialHairId: beard,
                      faceId: face,
                    );
                    final merged =
                        _merger.merge(_draft(), local)! as CharacterSpec;
                    expect(merged.figureId, f);
                    expect(merged.hairColorId, color);
                    expect(merged.skinToneId, skin);
                    expect(merged.hairId, hair);
                    expect(merged.headwearId, hat);
                    expect(merged.facialHairId, beard);
                    expect(merged.faceId, face);
                    count++;
                  }
                }
              }
            }
          }
          counts[f] = count;
        }
        expect(counts, {
          'figure.kiz': 6 * 11 * 9 * 1 * 8,
          'figure.erkek_cocuk': 6 * 8 * 7 * 1 * 8,
          'figure.kadin': 6 * 11 * 9 * 1 * 8,
          'figure.erkek': 6 * 8 * 7 * 6 * 8,
        });
      });

      test(
        'taslak kimliği yerel alanları değiştiremez; taslakta yer almaz',
        () {
          // Taslak türünde yerel alan yok: toJson'da hassas anahtar bulunmaz.
          final keys = _draft().toJson().keys;
          for (final sensitive in kAvatarDeviceOnlyKeys) {
            expect(keys, isNot(contains(sensitive)));
          }
        },
      );
    },
  );

  group('öncelik: oturum tercihi > mevcut avatar > tür varsayılanı', () {
    final existing = sampleCharacter(
      figure: 'figure.erkek',
      skin: 'skin.t2',
      hair: 'hair.kume',
      headwear: 'headwear.takke',
      facialHair: 'beard.kisa',
      face: 'face.nese',
    );

    test('oturumdaki açık tercih mevcut avatarı geçer', () {
      const session = AvatarLocalFields(
        headwearId: 'headwear.bere',
        skinToneId: 'skin.t6',
      );
      final merged =
          _merger.mergeResolving(
                _draft(),
                session: session,
                existing: existing,
              )!
              as CharacterSpec;
      expect(merged.headwearId, 'headwear.bere');
      expect(merged.skinToneId, 'skin.t6');
      // Tercih edilmeyenler mevcut avatardan.
      expect(merged.figureId, 'figure.erkek');
      expect(merged.hairId, 'hair.kume');
      expect(merged.facialHairId, 'beard.kisa');
      expect(merged.faceId, 'face.nese');
    });

    test('türle uyumsuz ipucu yok sayılır; kişi türü değişmez', () {
      const session = AvatarLocalFields(
        headwearId: 'headwear.basortusu',
        hairId: 'hair.uzun',
      );
      final merged =
          _merger.mergeResolving(
                _draft(),
                session: session,
                existing: existing,
              )!
              as CharacterSpec;
      expect(merged.figureId, 'figure.erkek');
      expect(merged.headwearId, 'headwear.takke');
      expect(merged.hairId, 'hair.kume');
      // Kadında sakal ipucu da yok sayılır, mevcut yoksa tür varsayılanı.
      final woman =
          _merger.mergeResolving(
                _draft(),
                session: const AvatarLocalFields(
                  figureId: 'figure.kadin',
                  facialHairId: 'beard.dolgun',
                  headwearId: 'headwear.takke',
                ),
              )!
              as CharacterSpec;
      expect(woman.figureId, 'figure.kadin');
      expect(woman.facialHairId, 'beard.yok');
      expect(woman.headwearId, 'headwear.yok');
    });

    test('oturumda tür değişirse uyumsuz mevcut parçalar varsayılana', () {
      final merged =
          _merger.mergeResolving(
                _draft(),
                session: const AvatarLocalFields(figureId: 'figure.kiz'),
                existing: existing,
              )!
              as CharacterSpec;
      expect(merged.figureId, 'figure.kiz');
      expect(merged.hairId, 'hair.uzun');
      expect(merged.headwearId, 'headwear.yok');
      expect(merged.facialHairId, 'beard.yok');
      // Uyumlular korunur.
      expect(merged.skinToneId, 'skin.t2');
      expect(merged.faceId, 'face.nese');
    });

    test('kişi türü hiç verilmemişse karakter kurulmaz', () {
      expect(ResolvedLocalAvatar.resolve(catalog: _catalog), isNull);
      expect(
        ResolvedLocalAvatar.resolve(
          catalog: _catalog,
          session: const AvatarLocalFields(
            headwearId: 'headwear.basortusu',
            facialHairId: 'beard.dolgun',
          ),
        ),
        isNull,
      );
      expect(
        ResolvedLocalAvatar.resolve(
          catalog: _catalog,
          session: const AvatarLocalFields(figureId: 'figure.yok'),
        ),
        isNull,
      );
      expect(_merger.mergeResolving(_draft()), isNull);
      expect(_merger.merge(_draft(), null), isNull);
    });

    test('mevcut avatar yoksa seçilen türün varsayılanı', () {
      final merged =
          _merger.mergeResolving(
                _draft(),
                session: const AvatarLocalFields(figureId: 'figure.erkek'),
              )!
              as CharacterSpec;
      expect(merged.hairColorId, 'haircolor.koyu_kahve');
      expect(merged.skinToneId, _catalog.defaultFor(AvatarSlot.skinTone));
      expect(merged.hairId, _catalog.defaultFor(AvatarSlot.hair));
      expect(merged.headwearId, 'headwear.yok');
      expect(merged.facialHairId, 'beard.yok');
      expect(merged.faceId, _catalog.defaultFor(AvatarSlot.face));
    });

    test('yalnız oturum tercihi: kalanlar varsayılan', () {
      const session = AvatarLocalFields(
        figureId: 'figure.erkek',
        facialHairId: 'beard.dolgun',
      );
      final resolved = ResolvedLocalAvatar.resolve(
        catalog: _catalog,
        session: session,
      )!;
      expect(resolved.facialHairId, 'beard.dolgun');
      expect(resolved.headwearId, 'headwear.yok');
    });

    test('AvatarLocalFields: orElse, isEmpty, eşitlik', () {
      const a = AvatarLocalFields(hairId: 'hair.kisa');
      const b = AvatarLocalFields(hairId: 'hair.uzun', faceId: 'face.nese');
      final merged = a.orElse(b);
      expect(merged.hairId, 'hair.kisa');
      expect(merged.faceId, 'face.nese');
      expect(const AvatarLocalFields().isEmpty, isTrue);
      expect(a.isEmpty, isFalse);
      expect(a, const AvatarLocalFields(hairId: 'hair.kisa'));
      expect(a.hashCode, const AvatarLocalFields(hairId: 'hair.kisa').hashCode);
      expect(a, isNot(b));
      const session = AvatarLocalFields(skinToneId: 'skin.t1');
      expect(session.orElse(const AvatarLocalFields()).skinToneId, 'skin.t1');
      expect(const AvatarLocalFields().orElse(session).skinToneId, 'skin.t1');
      const f = AvatarLocalFields(figureId: 'figure.kiz');
      expect(f.isEmpty, isFalse);
      expect(f.orElse(a).figureId, 'figure.kiz');
      expect(f, isNot(const AvatarLocalFields()));
      final r1 = defaultLocal();
      final r2 = defaultLocal();
      expect(r1, isNot(defaultLocal('figure.kiz')));
      expect(r1, r2);
      expect(r1.hashCode, r2.hashCode);
    });
  });

  group('amblem taslağı', () {
    test('yalnız kendi alanları; yerel alan kavramı yok', () {
      const draft = EmblemDraft(
        motifId: 'motif.kus',
        patternId: 'pat.nokta',
        frameId: 'frame.kemer',
        paletteId: 'pal.mor',
      );
      // Amblem kişi türü istemez.
      expect(_merger.merge(draft, null), isA<EmblemSpec>());
      expect(_merger.mergeResolving(draft), isA<EmblemSpec>());
      final merged = _merger.merge(draft, defaultLocal())! as EmblemSpec;
      expect(merged.motifId, 'motif.kus');
      expect(merged.patternId, 'pat.nokta');
      expect(merged.frameId, 'frame.kemer');
      expect(merged.paletteId, 'pal.mor');
    });
  });

  group('cihazdaki başlıkla uyumsuz aksesuar', () {
    for (final hat in ['headwear.hasir', 'headwear.kasket']) {
      test('$hat: başlık korunur, yalnız kulaklık düşer', () {
        final local = ResolvedLocalAvatar.resolve(
          catalog: _catalog,
          session: AvatarLocalFields(figureId: 'figure.erkek', headwearId: hat),
        )!;
        expect(_merger.conflictsWithLocal('acc.kulaklik', local), isTrue);
        expect(_merger.conflictsWithLocal('acc.kitap', local), isFalse);
        final merged =
            _merger.merge(_draft(acc: ['acc.kulaklik', 'acc.kitap']), local)!
                as CharacterSpec;
        expect(merged.headwearId, hat);
        expect(merged.accessoryIds, ['acc.kitap']);
        // Taslağın öteki alanları uygulanır.
        expect(merged.outfitId, 'outfit.gomlek');
        expect(merged.backgroundId, 'bg.atolye');
        expect(
          AvatarSpecValidator(_catalog).validateSpec(merged).isValid,
          isTrue,
        );
      });
    }

    for (final scarf in [
      'headwear.basortusu',
      'headwear.basortusu_ince',
      'headwear.basortusu_sal',
      'headwear.basortusu_bagli',
    ]) {
      test('$scarf: başörtüsü korunur, yalnız atkı düşer', () {
        final local = ResolvedLocalAvatar.resolve(
          catalog: _catalog,
          session: AvatarLocalFields(
            figureId: 'figure.kadin',
            headwearId: scarf,
          ),
        )!;
        expect(_merger.conflictsWithLocal('acc.atki', local), isTrue);
        final merged =
            _merger.merge(_draft(acc: ['acc.atki', 'acc.kitap']), local)!
                as CharacterSpec;
        expect(merged.headwearId, scarf);
        expect(merged.accessoryIds, ['acc.kitap']);
        expect(merged.outfitId, 'outfit.gomlek');
        expect(
          AvatarSpecValidator(_catalog).validateSpec(merged).isValid,
          isTrue,
        );
      });
    }

    test('uyumlu başlıkta kulaklık korunur; çift elle kurulursa geçersiz', () {
      final local = defaultLocal();
      final merged =
          _merger.merge(_draft(acc: ['acc.kulaklik']), local)! as CharacterSpec;
      expect(merged.accessoryIds, ['acc.kulaklik']);
      expect(
        AvatarSpecValidator(_catalog)
            .validateSpec(merged.copyWith(headwearId: 'headwear.hasir'))
            .issues,
        [AvatarIssue.incompatible],
      );
    });
  });

  group('geçersiz birleşim atılır', () {
    test('uyumsuz aksesuar düşer; uyumsuz kıyafet taslağı düşürür', () {
      AvatarPart p(
        String id,
        AvatarSlot slot,
        String group, {
        bool device = false,
        List<String> incompat = const [],
      }) => AvatarPart(
        id,
        slot,
        group,
        deviceOnly: device,
        incompatibleWith: incompat,
      );
      final catalog = AvatarCatalog(
        version: 61,
        parts: [
          p('bg.a', AvatarSlot.background, 'background'),
          p('outfit.a', AvatarSlot.outfit, 'outfit'),
          p('outfit.b', AvatarSlot.outfit, 'outfit'),
          p('acc.a', AvatarSlot.accessory, 'accessory.head'),
          p('pal.a', AvatarSlot.palette, 'palette'),
          p('skin.a', AvatarSlot.skinTone, 'head', device: true),
          p('figure.a', AvatarSlot.figure, 'figure', device: true),
          p('haircolor.a', AvatarSlot.hairColor, 'hair', device: true),
          p('hair.a', AvatarSlot.hair, 'hair', device: true),
          p(
            'headwear.a',
            AvatarSlot.headwear,
            'headwear',
            device: true,
            incompat: ['acc.a', 'outfit.b'],
          ),
          p('beard.a', AvatarSlot.facialHair, 'facialHair', device: true),
          p('face.a', AvatarSlot.face, 'face', device: true),
          p('motif.a', AvatarSlot.motif, 'motif'),
          p('pat.a', AvatarSlot.pattern, 'pattern'),
          p('frame.a', AvatarSlot.frame, 'frame'),
        ],
      );
      final merger = AvatarDraftMerger(catalog);
      final local = ResolvedLocalAvatar.defaults(catalog, figureId: 'figure.a');
      final dropped =
          merger.merge(
                CharacterDraft(
                  outfitId: 'outfit.a',
                  accessoryIds: const ['acc.a'],
                  paletteId: 'pal.a',
                  backgroundId: 'bg.a',
                ),
                local,
              )!
              as CharacterSpec;
      expect(dropped.accessoryIds, isEmpty);
      expect(
        merger.merge(
          CharacterDraft(
            outfitId: 'outfit.b',
            paletteId: 'pal.a',
            backgroundId: 'bg.a',
          ),
          local,
        ),
        isNull,
      );
      expect(
        merger.merge(
          CharacterDraft(
            outfitId: 'outfit.a',
            paletteId: 'pal.a',
            backgroundId: 'bg.a',
          ),
          local,
        ),
        isNotNull,
      );
    });

    test('bilinmeyen parça içeren taslak null döner', () {
      expect(
        _merger.merge(_draft(outfit: 'outfit.yok'), defaultLocal()),
        isNull,
      );
      expect(
        _merger.merge(_draft(acc: ['acc.kitap', 'acc.firca']), defaultLocal()),
        isNull,
      );
    });

    test(
      'kaldırılmış taslak parçası reddedilir; yerel kaldırılmış parça korunur',
      () {
        final catalog = AvatarCatalog(
          version: 60,
          parts: [
            const AvatarPart('bg.a', AvatarSlot.background, 'background'),
            const AvatarPart('outfit.a', AvatarSlot.outfit, 'outfit'),
            const AvatarPart(
              'outfit.old',
              AvatarSlot.outfit,
              'outfit',
              retired: true,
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
              'skin.old',
              AvatarSlot.skinTone,
              'head',
              deviceOnly: true,
              retired: true,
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
            const AvatarPart(
              'hair.a',
              AvatarSlot.hair,
              'hair',
              deviceOnly: true,
            ),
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
            const AvatarPart(
              'face.a',
              AvatarSlot.face,
              'face',
              deviceOnly: true,
            ),
            const AvatarPart('motif.a', AvatarSlot.motif, 'motif'),
            const AvatarPart('pat.a', AvatarSlot.pattern, 'pattern'),
            const AvatarPart('frame.a', AvatarSlot.frame, 'frame'),
          ],
        );
        final merger = AvatarDraftMerger(catalog);
        final local = const ResolvedLocalAvatar(
          figureId: 'figure.a',
          hairColorId: 'haircolor.a',
          skinToneId: 'skin.old',
          hairId: 'hair.a',
          headwearId: 'headwear.a',
          facialHairId: 'beard.a',
          faceId: 'face.a',
        );
        // Cihazdaki kaldırılmış ten korunur.
        final ok = merger.merge(
          CharacterDraft(
            outfitId: 'outfit.a',
            paletteId: 'pal.a',
            backgroundId: 'bg.a',
          ),
          local,
        );
        expect((ok! as CharacterSpec).skinToneId, 'skin.old');
        // Taslakta kaldırılmış parça sunulmaz.
        expect(
          merger.merge(
            CharacterDraft(
              outfitId: 'outfit.old',
              paletteId: 'pal.a',
              backgroundId: 'bg.a',
            ),
            local,
          ),
          isNull,
        );
      },
    );
  });
}
