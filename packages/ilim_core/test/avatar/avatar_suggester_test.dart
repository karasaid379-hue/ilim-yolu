import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'avatar_fixtures.dart';
import 'avatar_test_catalogs.dart';

final _catalog = AvatarCatalog.current;
const _suggester = LocalAvatarSuggester.new;

LocalAvatarSuggester _s([AvatarCatalog? c]) =>
    _suggester(c ?? AvatarCatalog.current);

AvatarSuggestion _ai(AvatarSpec spec) =>
    AvatarSuggestion(spec: spec, source: AvatarSuggestionSource.ai);

CharacterSpec _character({
  String outfit = 'outfit.kazak',
  List<String> acc = const [],
  String bg = 'bg.duz',
  String palette = 'pal.yesil',
}) => sampleCharacter(
  outfit: outfit,
  accessories: acc,
  background: bg,
  palette: palette,
  figure: 'figure.erkek',
  skin: 'skin.t3',
  hair: 'hair.kisa',
  headwear: 'headwear.yok',
  facialHair: 'beard.yok',
  face: 'face.sakin',
);

void _expectPairwiseDistinct(List<AvatarSuggestion> list) {
  expect(
    AvatarDistinctness.allPairsDistinct([for (final s in list) s.spec.scored]),
    isTrue,
  );
}

void main() {
  group('imza kilidi: serbest metin yok', () {
    test('fromPreferences imzasında String yok', () {
      final suggester = _s();
      // Derleme zamanı: tam bu işlev türüne atanabilmeli.
      final List<AvatarSuggestion> Function(
        AvatarKind,
        AvatarPreferences,
        ResolvedLocalAvatar,
      )
      fn = suggester.fromPreferences;
      final type = fn.runtimeType.toString();
      expect(type, isNot(contains('String')));
      expect(type, contains('AvatarKind'));
      expect(type, contains('AvatarPreferences'));
      expect(type, contains('ResolvedLocalAvatar'));
    });

    test('fillDistinct ve neutral imzasında String yok', () {
      final suggester = _s();
      final neutralType = suggester.neutral.runtimeType.toString();
      final fillType = suggester.fillDistinct.runtimeType.toString();
      expect(neutralType, isNot(contains('String')));
      expect(fillType, isNot(contains('String')));
    });

    test('AvatarPreferences yalnız enum alanları taşır', () {
      const prefs = AvatarPreferences(
        hobbies: [AvatarHobby.books],
        colors: [AvatarColor.green],
        style: AvatarStyle.cozy,
      );
      expect(prefs.hobbies.single, isA<AvatarHobby>());
      expect(prefs.colors.single, isA<AvatarColor>());
      expect(prefs.style, isA<AvatarStyle>());
    });

    test('hobi kümesi plan §4.1 ile aynı 10 uğraş', () {
      expect(AvatarHobby.values.map((e) => e.name).toSet(), {
        'books',
        'garden',
        'sports',
        'music',
        'technology',
        'art',
        'cooking',
        'craft',
        'nature',
        'animals',
      });
      expect(AvatarColor.values.length, 8);
    });

    test('AvatarPreferences eşitliği', () {
      const a = AvatarPreferences(hobbies: [AvatarHobby.books]);
      const b = AvatarPreferences(hobbies: [AvatarHobby.books]);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const AvatarPreferences(hobbies: [AvatarHobby.garden])));
      expect(a, isNot(const AvatarPreferences()));
      expect(const AvatarPreferences().isEmpty, isTrue);
      expect(a.isEmpty, isFalse);
    });
  });

  group('neutral', () {
    for (final kind in AvatarKind.values) {
      test('${kind.name}: 3 farklı, hepsi localDefault ve geçerli', () {
        final result = _s().neutral(
          kind,
          resolvedLocal: kind == AvatarKind.character ? defaultLocal() : null,
        );
        expect(result.length, 3);
        _expectPairwiseDistinct(result);
        final validator = AvatarSpecValidator(_catalog);
        for (final s in result) {
          expect(s.source, AvatarSuggestionSource.localDefault);
          expect(s.spec.kind, kind);
          expect(validator.validateSpec(s.spec).isValid, isTrue);
        }
      });
    }

    test('karakter: cihazda kalan alanlar tür varsayılanı', () {
      final result = _s().neutral(
        AvatarKind.character,
        resolvedLocal: defaultLocal('figure.kiz'),
      );
      expect(result, hasLength(3));
      for (final s in result) {
        final c = s.spec as CharacterSpec;
        expect(c.figureId, 'figure.kiz');
        expect(c.hairId, 'hair.uzun');
        expect(c.skinToneId, _catalog.defaultFor(AvatarSlot.skinTone));
        expect(c.headwearId, 'headwear.yok');
        expect(c.facialHairId, 'beard.yok');
      }
    });

    test('verilen yerel alanlar korunur', () {
      const local = ResolvedLocalAvatar(
        figureId: 'figure.kadin',
        hairColorId: 'haircolor.sari',
        skinToneId: 'skin.t5',
        hairId: 'hair.topuz',
        headwearId: 'headwear.basortusu',
        facialHairId: 'beard.yok',
        faceId: 'face.nese',
      );
      for (final s in _s().neutral(
        AvatarKind.character,
        resolvedLocal: local,
      )) {
        final c = s.spec as CharacterSpec;
        expect(c.figureId, 'figure.kadin');
        expect(c.hairColorId, 'haircolor.sari');
        expect(c.headwearId, 'headwear.basortusu');
        expect(c.skinToneId, 'skin.t5');
        expect(c.faceId, 'face.nese');
      }
    });

    test('deterministik: iki çağrı aynı sonucu verir', () {
      List<AvatarSpec> specs() => [
        for (final s in _s().neutral(
          AvatarKind.character,
          resolvedLocal: defaultLocal(),
        ))
          s.spec,
      ];
      expect(specs(), isNotEmpty);
      expect(specs(), specs());
    });
  });

  group('kişi türü seçilmeden karakter önerisi yok', () {
    test('neutral ve fromPreferences boş döner', () {
      expect(_s().neutral(AvatarKind.character), isEmpty);
      expect(
        _s().fromPreferences(
          AvatarKind.character,
          const AvatarPreferences(hobbies: [AvatarHobby.books]),
          null,
        ),
        isEmpty,
      );
    });

    test('fillDistinct figureRequired ile reddeder; kabul edilen de yok', () {
      final result = _s().fillDistinct(
        [_ai(_character())],
        AvatarKind.character,
        const AvatarPreferences(),
        null,
        reason: AvatarSuggestReason.unavailable,
      );
      expect(result.status, AvatarSuggestStatus.rejected);
      expect(result.reason, AvatarSuggestReason.figureRequired);
      expect(result.suggestions, isEmpty);
    });

    test('amblem kişi türü istemez', () {
      expect(_s().neutral(AvatarKind.emblem), hasLength(3));
      final result = _s().fillDistinct(
        const [],
        AvatarKind.emblem,
        const AvatarPreferences(),
        null,
      );
      expect(result.status, AvatarSuggestStatus.fallbackLocal);
      expect(result.suggestions, hasLength(3));
    });
  });

  group('fromPreferences', () {
    final local = defaultLocal();

    test('kitap + müzik tercihi: kitap ve kulaklık öne alınır', () {
      final result = _s().fromPreferences(
        AvatarKind.character,
        const AvatarPreferences(
          hobbies: [AvatarHobby.books, AvatarHobby.music],
          colors: [AvatarColor.turquoise],
        ),
        local,
      );
      expect(result.length, 3);
      _expectPairwiseDistinct(result);
      final first = result.first.spec as CharacterSpec;
      expect(first.accessoryIds, ['acc.kitap', 'acc.kulaklik']);
      expect(first.backgroundId, 'bg.kutuphane');
      expect(first.paletteId, 'pal.turkuaz');
      expect(result.first.source, AvatarSuggestionSource.ruleBased);
    });

    test('renk tercihleri sırayla döner', () {
      final result = _s().fromPreferences(
        AvatarKind.character,
        const AvatarPreferences(
          colors: [AvatarColor.turquoise, AvatarColor.purple],
        ),
        local,
      );
      expect(result.map((s) => (s.spec as CharacterSpec).paletteId).toList(), [
        'pal.turkuaz',
        'pal.mor',
        'pal.turkuaz',
      ]);
      expect(
        result.every((s) => s.source == AvatarSuggestionSource.ruleBased),
        isTrue,
      );
    });

    test('tarz tercihi kıyafeti belirler', () {
      for (final entry in {
        AvatarStyle.formal: ['outfit.gomlek', 'outfit.ceket', 'outfit.takim'],
        AvatarStyle.sporty: ['outfit.spor', 'outfit.kapusonlu'],
        AvatarStyle.workwear: ['outfit.onluk', 'outfit.tulum'],
        AvatarStyle.cozy: ['outfit.kazak', 'outfit.yelek'],
        AvatarStyle.casual: ['outfit.tisort', 'outfit.kapusonlu'],
      }.entries) {
        final result = _s().fromPreferences(
          AvatarKind.character,
          AvatarPreferences(style: entry.key),
          local,
        );
        expect(
          entry.value,
          contains((result.first.spec as CharacterSpec).outfitId),
          reason: entry.key.name,
        );
      }
    });

    test('her uğraş için öneri kurulur ve geçerlidir', () {
      final validator = AvatarSpecValidator(_catalog);
      for (final hobby in AvatarHobby.values) {
        for (final kind in AvatarKind.values) {
          final result = _s().fromPreferences(
            kind,
            AvatarPreferences(hobbies: [hobby]),
            local,
          );
          expect(result.length, 3, reason: '$hobby $kind');
          _expectPairwiseDistinct(result);
          for (final s in result) {
            expect(validator.validateSpec(s.spec).isValid, isTrue);
          }
        }
      }
    });

    test('üç öneride kıyafet farklı; uğraşlar dağılır', () {
      final result = _s().fromPreferences(
        AvatarKind.character,
        const AvatarPreferences(
          hobbies: [AvatarHobby.books, AvatarHobby.sports, AvatarHobby.music],
        ),
        local,
      );
      final specs = [for (final s in result) s.spec as CharacterSpec];
      expect(specs.map((s) => s.outfitId).toList(), [
        'outfit.kazak',
        'outfit.spor',
        'outfit.ceket',
      ]);
      expect(specs[1].accessoryIds, contains('acc.top'));
      expect(specs[2].accessoryIds, contains('acc.kulaklik'));
      _expectPairwiseDistinct(result);
    });

    test('tercih yokken de kıyafetler ve motifler farklı', () {
      final characters = _s().neutral(
        AvatarKind.character,
        resolvedLocal: local,
      );
      expect({
        for (final s in characters) (s.spec as CharacterSpec).outfitId,
      }, hasLength(3));
      final emblems = _s().neutral(AvatarKind.emblem);
      expect({
        for (final s in emblems) (s.spec as EmblemSpec).motifId,
      }, hasLength(3));
    });

    test('farklı kıyafet yoksa bugünkü sıraya dönülür', () {
      final tiny = buildTestCatalog(
        outfits: 1,
        accessoryParts: 2,
        backgrounds: 3,
        motifs: 1,
        patterns: 1,
        frames: 1,
      );
      final result = _s(tiny).fromPreferences(
        AvatarKind.character,
        const AvatarPreferences(),
        ResolvedLocalAvatar.defaults(tiny, figureId: 'figure.v0'),
      );
      expect(result.length, 3);
      _expectPairwiseDistinct(result);
    });

    test('tur sayacı sıradaki farklı üçlüyü belirlenimci getirir', () {
      const preferences = AvatarPreferences(
        hobbies: [AvatarHobby.books, AvatarHobby.music],
      );
      for (final kind in AvatarKind.values) {
        List<AvatarSpec> round(int n) => [
          for (final s in _s().fromPreferences(
            kind,
            preferences,
            local,
            round: n,
          ))
            s.spec,
        ];
        expect(round(0), [
          for (final s in _s().fromPreferences(kind, preferences, local))
            s.spec,
        ]);
        expect(round(1), round(1));
        final seen = <AvatarSpec>{...round(0)};
        for (var n = 1; n <= 3; n++) {
          final next = round(n);
          expect(next.length, 3, reason: '$kind $n');
          expect(seen.intersection(next.toSet()), isEmpty, reason: '$kind $n');
          seen.addAll(next);
        }
      }
    });

    test('adaylar tükenince tur başa döner', () {
      final single = buildTestCatalog(
        outfits: 1,
        accessoryParts: 1,
        backgrounds: 1,
        motifs: 1,
        patterns: 1,
        frames: 1,
      );
      final singleLocal = ResolvedLocalAvatar.defaults(
        single,
        figureId: 'figure.v0',
      );
      List<AvatarSuggestion> round(int n) => _s(single).fromPreferences(
        AvatarKind.character,
        const AvatarPreferences(),
        singleLocal,
        round: n,
      );
      expect(round(1), round(0));
      expect(round(7), round(0));
    });

    test('amblem: motif tercihi öne alınır', () {
      final result = _s().fromPreferences(
        AvatarKind.emblem,
        const AvatarPreferences(hobbies: [AvatarHobby.animals]),
        local,
      );
      expect((result.first.spec as EmblemSpec).motifId, 'motif.kedi');
      expect(result.first.source, AvatarSuggestionSource.ruleBased);
    });

    test('tercihten bağımsız (hobi motifi yok) amblem adayı localDefault', () {
      final result = _s().fromPreferences(
        AvatarKind.emblem,
        const AvatarPreferences(hobbies: [AvatarHobby.sports]),
        local,
      );
      expect(result.length, 3);
      expect(result.first.source, AvatarSuggestionSource.localDefault);
    });

    test('iki aksesuar tercihi: aynı katman grubundan ikisi alınmaz', () {
      final result = _s().fromPreferences(
        AvatarKind.character,
        const AvatarPreferences(
          hobbies: [AvatarHobby.books, AvatarHobby.art, AvatarHobby.music],
        ),
        local,
      );
      final first = result.first.spec as CharacterSpec;
      // kitap + fırça ikisi de el; kitap + kulaklık seçilir.
      expect(first.accessoryIds, ['acc.kitap', 'acc.kulaklik']);
    });

    test('cihazda kalan alanlar aynen korunur (başörtüsü, ten)', () {
      const hijab = ResolvedLocalAvatar(
        figureId: 'figure.kadin',
        hairColorId: 'haircolor.kahve',
        skinToneId: 'skin.t2',
        hairId: 'hair.uzun',
        headwearId: 'headwear.basortusu',
        facialHairId: 'beard.yok',
        faceId: 'face.merakli',
      );
      final result = _s().fromPreferences(
        AvatarKind.character,
        const AvatarPreferences(hobbies: [AvatarHobby.books]),
        hijab,
      );
      for (final s in result) {
        final c = s.spec as CharacterSpec;
        expect(c.headwearId, 'headwear.basortusu');
        expect(c.skinToneId, 'skin.t2');
        expect(c.hairId, 'hair.uzun');
        expect(c.faceId, 'face.merakli');
      }
    });
  });

  group('kulaklık ile hasır/kasket hiç önerilmez', () {
    for (final hat in ['headwear.hasir', 'headwear.kasket']) {
      test('$hat: tercih kulaklık olsa bile çift üretilmez', () {
        final local = ResolvedLocalAvatar.resolve(
          catalog: _catalog,
          session: AvatarLocalFields(figureId: 'figure.kadin', headwearId: hat),
        )!;
        const prefs = AvatarPreferences(
          hobbies: [AvatarHobby.music, AvatarHobby.books],
        );
        final result = _s().fromPreferences(AvatarKind.character, prefs, local);
        expect(result, hasLength(3));
        _expectPairwiseDistinct(result);
        for (final s in result) {
          final c = s.spec as CharacterSpec;
          expect(c.headwearId, hat);
          expect(c.accessoryIds, isNot(contains('acc.kulaklik')));
          expect(AvatarSpecValidator(_catalog).validateSpec(c).isValid, isTrue);
        }
        expect((result.first.spec as CharacterSpec).accessoryIds, [
          'acc.kitap',
        ]);
      });
    }

    test('uyumlu başlıkta müzik tercihi kulaklık getirir', () {
      final result = _s().fromPreferences(
        AvatarKind.character,
        const AvatarPreferences(hobbies: [AvatarHobby.music]),
        defaultLocal(),
      );
      expect((result.first.spec as CharacterSpec).accessoryIds, [
        'acc.kulaklik',
      ]);
    });
  });

  group('başörtüsü ile atkı hiç önerilmez', () {
    const prefs = AvatarPreferences(
      hobbies: [AvatarHobby.animals, AvatarHobby.books],
    );

    for (final scarf in [
      'headwear.basortusu',
      'headwear.basortusu_ince',
      'headwear.basortusu_sal',
      'headwear.basortusu_bagli',
    ]) {
      test('$scarf: tercih atkı olsa bile çift üretilmez', () {
        final local = ResolvedLocalAvatar.resolve(
          catalog: _catalog,
          session: AvatarLocalFields(
            figureId: 'figure.kadin',
            headwearId: scarf,
          ),
        )!;
        final result = _s().fromPreferences(AvatarKind.character, prefs, local);
        expect(result, hasLength(3));
        _expectPairwiseDistinct(result);
        for (final s in result) {
          final c = s.spec as CharacterSpec;
          expect(c.headwearId, scarf);
          expect(c.accessoryIds, isNot(contains('acc.atki')));
          expect(AvatarSpecValidator(_catalog).validateSpec(c).isValid, isTrue);
        }
      });
    }

    test('başlıksız karakterde hayvan tercihi atkı getirir', () {
      final result = _s().fromPreferences(
        AvatarKind.character,
        prefs,
        defaultLocal('figure.kadin'),
      );
      expect(
        (result.first.spec as CharacterSpec).accessoryIds,
        contains('acc.atki'),
      );
    });
  });

  group('fillDistinct (§5.4 testleri)', () {
    final local = defaultLocal();
    const prefs = AvatarPreferences(hobbies: [AvatarHobby.books]);

    test('2 YZ önerisi + 1 farklı yerel öneri -> complete', () {
      final a = _ai(_character(outfit: 'outfit.kazak', bg: 'bg.duz'));
      final b = _ai(
        _character(outfit: 'outfit.tisort', acc: ['acc.kitap'], bg: 'bg.duz'),
      );
      final result = _s().fillDistinct(
        [a, b],
        AvatarKind.character,
        prefs,
        local,
      );
      expect(result.status, AvatarSuggestStatus.complete);
      expect(result.suggestions.length, 3);
      expect(result.suggestions[0], a);
      expect(result.suggestions[1], b);
      expect(result.suggestions[2].source, isNot(AvatarSuggestionSource.ai));
      _expectPairwiseDistinct(result.suggestions);
      expect(result.reason, isNull);
    });

    test('3 farklı YZ önerisi -> complete, yerel ekleme yok', () {
      final list = [
        _ai(_character(outfit: 'outfit.kazak', bg: 'bg.duz')),
        _ai(
          _character(outfit: 'outfit.tisort', acc: ['acc.top'], bg: 'bg.duz'),
        ),
        _ai(
          _character(outfit: 'outfit.gomlek', acc: ['acc.atki'], bg: 'bg.dag'),
        ),
      ];
      final result = _s().fillDistinct(
        list,
        AvatarKind.character,
        prefs,
        local,
      );
      expect(result.status, AvatarSuggestStatus.complete);
      expect(result.suggestions, list);
    });

    test(
      'yalnız rengi değişmiş yerel kopya reddedilir (YZ önerisinin kopyası)',
      () {
        final a = _ai(
          _character(
            outfit: 'outfit.kazak',
            bg: 'bg.duz',
            palette: 'pal.yesil',
          ),
        );
        final b = _ai(
          _character(outfit: 'outfit.tisort', acc: ['acc.top'], bg: 'bg.dag'),
        );
        // Kopya: a ile aynı kıyafet/aksesuar/zemin, yalnız palet farklı.
        final copy = AvatarSuggestion(
          spec: (a.spec as CharacterSpec).copyWith(paletteId: 'pal.mor'),
          source: AvatarSuggestionSource.localDefault,
        );
        final result = _s().fillDistinct(
          [a, b, copy],
          AvatarKind.character,
          prefs,
          local,
        );
        expect(result.suggestions.contains(copy), isFalse);
        expect(result.suggestions.length, 3);
        expect(result.status, AvatarSuggestStatus.complete);
        _expectPairwiseDistinct(result.suggestions);
      },
    );

    test('kopya reddedilir; başka aday yoksa partial', () {
      // Kıyafet 2, aksesuar kümesi 2, zemin 1 değerli katalog: en çok 2
      // birbirinden farklı öneri vardır.
      final tiny = buildTestCatalog(
        outfits: 2,
        accessoryParts: 1,
        backgrounds: 1,
        motifs: 2,
        patterns: 1,
        frames: 1,
      );
      final suggester = _s(tiny);
      final tinyLocal = ResolvedLocalAvatar.defaults(
        tiny,
        figureId: 'figure.v0',
      );
      final first = _ai(
        CharacterSpec(
          catalogVersion: tiny.version,
          figureId: tinyLocal.figureId,
          hairColorId: tinyLocal.hairColorId,
          skinToneId: tinyLocal.skinToneId,
          hairId: tinyLocal.hairId,
          headwearId: tinyLocal.headwearId,
          facialHairId: tinyLocal.facialHairId,
          faceId: tinyLocal.faceId,
          outfitId: 'outfit.v0',
          accessoryIds: const [],
          paletteId: 'pal.v0',
          backgroundId: 'bg.v0',
        ),
      );
      // Yalnız rengi değişmiş kopya.
      final colorCopy = AvatarSuggestion(
        spec: (first.spec as CharacterSpec).copyWith(paletteId: 'pal.v1'),
        source: AvatarSuggestionSource.ai,
      );
      final result = suggester.fillDistinct(
        [first, colorCopy],
        AvatarKind.character,
        const AvatarPreferences(),
        tinyLocal,
      );
      expect(result.status, AvatarSuggestStatus.partial);
      expect(result.suggestions.length, 2);
      expect(result.suggestions.contains(colorCopy), isFalse);
      _expectPairwiseDistinct(result.suggestions);
      // Uydurma yok: her öneri katalogdan ve geçerli.
      final validator = AvatarSpecValidator(tiny);
      for (final s in result.suggestions) {
        expect(validator.validateSpec(s.spec).isValid, isTrue);
      }
    });

    test('hiç farklı aday yoksa uydurma yapılmaz', () {
      // Her puanlanan alanda tek değer: yalnız 1 öneri kurulabilir.
      final single = buildTestCatalog(
        outfits: 1,
        accessoryParts: 1,
        backgrounds: 1,
        motifs: 1,
        patterns: 1,
        frames: 1,
      );
      final suggester = _s(single);
      final singleLocal = ResolvedLocalAvatar.defaults(
        single,
        figureId: 'figure.v0',
      );
      final neutral = suggester.neutral(
        AvatarKind.character,
        resolvedLocal: singleLocal,
      );
      expect(neutral.length, 1);
      final result = suggester.fillDistinct(
        const [],
        AvatarKind.character,
        const AvatarPreferences(),
        singleLocal,
        reason: AvatarSuggestReason.unavailable,
      );
      expect(result.status, AvatarSuggestStatus.fallbackLocal);
      expect(result.suggestions.length, 1);
      expect(result.reason, AvatarSuggestReason.unavailable);
      // Aynı tek aday YZ'den geldiyse: yeni aday yok, sonuç partial (1).
      final ai = _ai(neutral.single.spec);
      final partial = suggester.fillDistinct(
        [ai],
        AvatarKind.character,
        const AvatarPreferences(),
        singleLocal,
      );
      expect(partial.status, AvatarSuggestStatus.partial);
      expect(partial.suggestions, [ai]);
    });

    test('hiçbir öneri kurulamazsa rejected ve metinsiz neden', () {
      // Cihazdaki yerel parça katalogda yok -> hiçbir aday geçerli olmaz.
      const broken = ResolvedLocalAvatar(
        figureId: 'figure.erkek',
        hairColorId: 'haircolor.kahve',
        skinToneId: 'skin.yok',
        hairId: 'hair.kisa',
        headwearId: 'headwear.yok',
        facialHairId: 'beard.yok',
        faceId: 'face.sakin',
      );
      final result = _s().fillDistinct(
        const [],
        AvatarKind.character,
        const AvatarPreferences(),
        broken,
        reason: AvatarSuggestReason.nothingToSend,
      );
      expect(result.status, AvatarSuggestStatus.rejected);
      expect(result.suggestions, isEmpty);
      expect(result.reason, AvatarSuggestReason.nothingToSend);
      final defaultReason = _s().fillDistinct(
        const [],
        AvatarKind.character,
        const AvatarPreferences(),
        broken,
      );
      expect(defaultReason.reason, AvatarSuggestReason.unavailable);
    });

    test('YZ önerisi yokken fallbackLocal ve neden korunur', () {
      final result = _s().fillDistinct(
        const [],
        AvatarKind.character,
        prefs,
        local,
        reason: AvatarSuggestReason.nothingToSend,
      );
      expect(result.status, AvatarSuggestStatus.fallbackLocal);
      expect(result.suggestions.length, 3);
      expect(result.reason, AvatarSuggestReason.nothingToSend);
      expect(
        result.suggestions.every((s) => s.source != AvatarSuggestionSource.ai),
        isTrue,
      );
    });

    test('farklı türdeki kabul edilmiş öneri yok sayılır', () {
      final emblem = _ai(sampleEmblem());
      final result = _s().fillDistinct(
        [emblem],
        AvatarKind.character,
        prefs,
        local,
      );
      expect(result.suggestions.any((s) => s.spec is EmblemSpec), isFalse);
      expect(result.status, AvatarSuggestStatus.fallbackLocal);
    });

    test('3 öneriden fazla kabul edilen kırpılır', () {
      final many = [
        for (var i = 0; i < 4; i++)
          _ai(
            _character(
              outfit: [
                'outfit.kazak',
                'outfit.tisort',
                'outfit.gomlek',
                'outfit.yelek',
              ][i],
              acc: [
                <String>[],
                ['acc.top'],
                ['acc.atki'],
                ['acc.kamera'],
              ][i],
              bg: ['bg.duz', 'bg.dag', 'bg.deniz', 'bg.gece'][i],
            ),
          ),
      ];
      final result = _s().fillDistinct(
        many,
        AvatarKind.character,
        prefs,
        local,
      );
      expect(result.suggestions.length, 3);
      expect(result.status, AvatarSuggestStatus.complete);
    });

    test('sonuç listesi değiştirilemez', () {
      final result = _s().fillDistinct(
        const [],
        AvatarKind.emblem,
        prefs,
        local,
      );
      expect(
        () => result.suggestions.add(result.suggestions.first),
        throwsUnsupportedError,
      );
    });

    test('AvatarSuggestionResult.rejected ve AvatarSuggestion eşitliği', () {
      const r = AvatarSuggestionResult.rejected(AvatarSuggestReason.pii);
      expect(r.status, AvatarSuggestStatus.rejected);
      expect(r.suggestions, isEmpty);
      expect(r.reason, AvatarSuggestReason.pii);
      final s1 = _ai(sampleCharacter());
      final s2 = _ai(sampleCharacter());
      expect(s1, s2);
      expect(s1.hashCode, s2.hashCode);
      expect(
        s1,
        isNot(
          AvatarSuggestion(
            spec: sampleCharacter(),
            source: AvatarSuggestionSource.ruleBased,
          ),
        ),
      );
    });

    test('AvatarSuggestReason: plan A6 (17) + yerel figureRequired', () {
      expect(AvatarSuggestReason.values.map((e) => e.name).toSet(), {
        'pii',
        'tooLong',
        'sensitive',
        'childSignal',
        'nothingToSend',
        'inappropriate',
        'offTopic',
        'unavailable',
        'timeout',
        'invalidOutput',
        'disabled',
        'consentRequired',
        'consentInvalid',
        'disclosureOutdated',
        'catalogUnsupported',
        'rateLimited',
        'budgetExhausted',
        // Yerel: kişi türü seçilmeden karakter önerisi üretilmez.
        'figureRequired',
      });
    });
  });
}
