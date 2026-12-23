import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'avatar_fixtures.dart';

String _canonicalCharacter() => AvatarCodec.encodeSpec(sampleCharacter());

Map<String, Object?> _characterMap() =>
    (jsonDecode(_canonicalCharacter()) as Map<String, Object?>);

void _expectError(String raw, AvatarCodecError error) {
  final parsed = AvatarCodec.decodeSpec(raw);
  expect(parsed.isOk, isFalse, reason: raw);
  expect(parsed.error, error, reason: raw);
  expect(parsed.value, isNull);
}

void main() {
  group('kanonik kodlama', () {
    test(
      'karakter: anahtarlar sözlük sırasında, boşluksuz, sabit anahtar kümesi',
      () {
        final json = _canonicalCharacter();
        expect(json, isNot(contains(' ')));
        expect(json, isNot(contains('\n')));
        final keys = (jsonDecode(json) as Map<String, Object?>).keys.toList();
        expect(keys, [...keys]..sort());
        expect(keys, [
          'accessoryIds',
          'backgroundId',
          'catalogVersion',
          'faceId',
          'facialHairId',
          'figureId',
          'hairColorId',
          'hairId',
          'headwearId',
          'kind',
          'outfitId',
          'paletteId',
          'schemaVersion',
          'skinToneId',
        ]);
        expect(json.length, lessThanOrEqualTo(kAvatarCanonicalMaxLength));
      },
    );

    test('amblem: sabit anahtar kümesi ve sıra', () {
      final json = AvatarCodec.encodeSpec(sampleEmblem());
      final keys = (jsonDecode(json) as Map<String, Object?>).keys.toList();
      expect(keys, [
        'catalogVersion',
        'frameId',
        'kind',
        'motifId',
        'paletteId',
        'patternId',
        'schemaVersion',
      ]);
    });

    test('bire bir sabit çıktı (altın değer)', () {
      expect(
        AvatarCodec.encodeSpec(sampleEmblem()),
        '{"catalogVersion":1,"frameId":"frame.sekizgen","kind":"emblem",'
        '"motifId":"motif.kitap","paletteId":"pal.yesil",'
        '"patternId":"pat.cini","schemaVersion":1}',
      );
    });

    test('null yok; boş aksesuar listesi [] yazılır', () {
      final json = AvatarCodec.encodeSpec(sampleCharacter(accessories: []));
      expect(json, contains('"accessoryIds":[]'));
      expect(json, isNot(contains('null')));
    });

    test('aksesuarlar tekil ve sıralı yazılır (kurucu kanonikleştirir)', () {
      final spec = sampleCharacter(
        accessories: ['acc.kitap', 'acc.gozluk', 'acc.kitap'],
      );
      expect(spec.accessoryIds, ['acc.gozluk', 'acc.kitap']);
      expect(
        AvatarCodec.encodeSpec(spec),
        contains('"accessoryIds":["acc.gozluk","acc.kitap"]'),
      );
    });

    test('tamsayı: ondalıksız', () {
      final json = _canonicalCharacter();
      expect(json, contains('"catalogVersion":1,'));
      expect(json, contains('"schemaVersion":1,'));
    });
  });

  group('gidiş-dönüş', () {
    test('karakter', () {
      final spec = sampleCharacter();
      final parsed = AvatarCodec.decodeSpec(AvatarCodec.encodeSpec(spec));
      expect(parsed.isOk, isTrue);
      expect(parsed.value, spec);
      expect(parsed.value, isA<CharacterSpec>());
    });

    test('amblem', () {
      final spec = sampleEmblem();
      expect(AvatarCodec.decodeSpec(AvatarCodec.encodeSpec(spec)).value, spec);
    });

    test('boş aksesuar', () {
      final spec = sampleCharacter(accessories: []);
      expect(AvatarCodec.decodeSpec(AvatarCodec.encodeSpec(spec)).value, spec);
    });

    test('ileri sürüm: bilinmeyen ama biçimi geçerli kimlik okunur', () {
      final spec = sampleCharacter(outfit: 'outfit.yeni_v2', catalogVersion: 2);
      final parsed = AvatarCodec.decodeSpec(AvatarCodec.encodeSpec(spec));
      expect(parsed.value, spec);
    });

    test('eşitlik ve hashCode', () {
      expect(sampleCharacter(), sampleCharacter());
      expect(sampleCharacter().hashCode, sampleCharacter().hashCode);
      expect(sampleCharacter(), isNot(sampleCharacter(hair: 'hair.kisa')));
      expect(sampleEmblem(), sampleEmblem());
      expect(sampleEmblem().hashCode, sampleEmblem().hashCode);
      expect(sampleEmblem(), isNot(sampleEmblem(frame: 'frame.daire')));
      expect(sampleCharacter(), isNot(sampleEmblem()));
    });
  });

  group('okumada red durumları', () {
    test('512 karakterden uzun', () {
      _expectError('{"x":"${'a' * 520}"}', AvatarCodecError.tooLong);
    });

    test('bozuk JSON ve kök türü', () {
      _expectError('{', AvatarCodecError.malformedJson);
      _expectError('', AvatarCodecError.malformedJson);
      _expectError('dede', AvatarCodecError.malformedJson);
      _expectError('[]', AvatarCodecError.notAnObject);
      _expectError('"x"', AvatarCodecError.notAnObject);
      _expectError('5', AvatarCodecError.notAnObject);
      _expectError('null', AvatarCodecError.notAnObject);
    });

    test('tür yok ya da tanınmıyor', () {
      final m = _characterMap()..remove('kind');
      _expectError(jsonEncode(m), AvatarCodecError.unknownKind);
      m['kind'] = 'robot';
      _expectError(jsonEncode(m), AvatarCodecError.unknownKind);
      m['kind'] = 3;
      _expectError(jsonEncode(m), AvatarCodecError.unknownKind);
    });

    test('eksik anahtar', () {
      for (final key in _characterMap().keys.where((k) => k != 'kind')) {
        final m = _characterMap()..remove(key);
        _expectError(jsonEncode(m), AvatarCodecError.missingKey);
      }
    });

    test('fazladan anahtar', () {
      final m = _characterMap()..['extra'] = 'x';
      _expectError(jsonEncode(m), AvatarCodecError.unexpectedKey);
    });

    test('tür alanları karışmaz: karakterde motif, amblemde kıyafet', () {
      final m = _characterMap()..['motifId'] = 'motif.kitap';
      _expectError(jsonEncode(m), AvatarCodecError.unexpectedKey);
      final e = jsonDecode(
        AvatarCodec.encodeSpec(sampleEmblem()),
      ) as Map<String, Object?>..['outfitId'] = 'outfit.kazak';
      _expectError(jsonEncode(e), AvatarCodecError.unexpectedKey);
    });

    test('null değer', () {
      final m = _characterMap()..['hairId'] = null;
      _expectError(jsonEncode(m), AvatarCodecError.nullValue);
      final n = _characterMap()..['catalogVersion'] = null;
      _expectError(jsonEncode(n), AvatarCodecError.nullValue);
    });

    test('yanlış tür', () {
      final m = _characterMap()..['hairId'] = 5;
      _expectError(jsonEncode(m), AvatarCodecError.notAnInteger);
      final b = _characterMap()..['hairId'] = true;
      _expectError(jsonEncode(b), AvatarCodecError.wrongType);
      final a = _characterMap()..['accessoryIds'] = 'acc.kitap';
      _expectError(jsonEncode(a), AvatarCodecError.wrongType);
      final i = _characterMap()..['accessoryIds'] = [3];
      _expectError(jsonEncode(i), AvatarCodecError.notAnInteger);
      final o = _characterMap()..['accessoryIds'] = [true];
      _expectError(jsonEncode(o), AvatarCodecError.wrongType);
      final s = _characterMap()..['schemaVersion'] = '1';
      _expectError(jsonEncode(s), AvatarCodecError.wrongType);
    });

    test('ondalıklı sayı', () {
      final raw = _canonicalCharacter().replaceFirst(
        '"catalogVersion":1',
        '"catalogVersion":1.0',
      );
      _expectError(raw, AvatarCodecError.notAnInteger);
      final exp = _canonicalCharacter().replaceFirst(
        '"schemaVersion":1',
        '"schemaVersion":1e0',
      );
      _expectError(exp, AvatarCodecError.notAnInteger);
    });

    test('schemaVersion ve catalogVersion', () {
      final s = _characterMap()..['schemaVersion'] = 2;
      _expectError(jsonEncode(s), AvatarCodecError.unsupportedSchema);
      final c0 = _characterMap()..['catalogVersion'] = 0;
      _expectError(jsonEncode(c0), AvatarCodecError.invalidCatalogVersion);
      final big = _characterMap()..['catalogVersion'] = 100000;
      _expectError(jsonEncode(big), AvatarCodecError.invalidCatalogVersion);
    });

    test('kimlik biçimi: yol ve içerik enjeksiyonu', () {
      for (final bad in [
        '../x',
        'file:///etc',
        'http://x',
        '<svg onload=1>',
        r'a\b',
        'outfit kazak',
        '',
        'OUTFIT.kazak',
      ]) {
        final m = _characterMap()..['outfitId'] = bad;
        _expectError(jsonEncode(m), AvatarCodecError.invalidId);
      }
    });

    test('dizi: kanonik olmayan, yinelenen, fazla öğe', () {
      final unsorted = _characterMap()
        ..['accessoryIds'] = ['acc.kitap', 'acc.gozluk'];
      _expectError(jsonEncode(unsorted), AvatarCodecError.listNotCanonical);
      final dup = _characterMap()
        ..['accessoryIds'] = ['acc.kitap', 'acc.kitap'];
      _expectError(jsonEncode(dup), AvatarCodecError.listNotCanonical);
      final many = _characterMap()
        ..['accessoryIds'] = ['acc.a', 'acc.b', 'acc.c'];
      _expectError(jsonEncode(many), AvatarCodecError.tooManyItems);
      final badItem = _characterMap()..['accessoryIds'] = ['acc.kitap/..'];
      _expectError(jsonEncode(badItem), AvatarCodecError.invalidId);
    });

    test(
      'kanonik olmayan yazım: anahtar sırası, boşluk, kaçış, yinelenen anahtar',
      () {
        final m = _characterMap();
        // Anahtar sırası bozuk.
        final reversed = Map<String, Object?>.fromEntries(
          m.entries.toList().reversed,
        );
        _expectError(jsonEncode(reversed), AvatarCodecError.nonCanonical);
        // Boşluklu.
        _expectError(
          const JsonEncoder.withIndent(' ').convert(m),
          AvatarCodecError.nonCanonical,
        );
        _expectError(
          '${_canonicalCharacter()} ',
          AvatarCodecError.nonCanonical,
        );
        // Kaçış dizisi.
        final escaped = _canonicalCharacter().replaceFirst(
          '"outfit.kazak"',
          r'"\u006futfit.kazak"',
        );
        _expectError(escaped, AvatarCodecError.nonCanonical);
        // Yinelenen anahtar.
        final dupKey = _canonicalCharacter().replaceFirst(
          '"kind":"character"',
          '"kind":"character","kind":"character"',
        );
        _expectError(dupKey, AvatarCodecError.nonCanonical);
      },
    );

    test('hata nesnesi metin taşımaz', () {
      final parsed = AvatarCodec.decodeSpec('{"outfitId":"../secret"}');
      expect(parsed.error, isA<AvatarCodecError>());
      expect(parsed.toString(), isNot(contains('secret')));
    });
  });

  group('AvatarDraft.fromJson (decodeDraft)', () {
    Map<String, Object?> character() => {
      'outfitId': 'outfit.kazak',
      'accessoryIds': ['acc.kitap'],
      'paletteId': 'pal.yesil',
      'backgroundId': 'bg.bahce',
    };

    Map<String, Object?> emblem() => {
      'motifId': 'motif.kedi',
      'patternId': 'pat.yok',
      'frameId': 'frame.daire',
      'paletteId': 'pal.mor',
    };

    test('karakter taslağı okunur; dizi kanonik sıraya girer', () {
      final m = character()..['accessoryIds'] = ['acc.kitap', 'acc.gozluk'];
      final parsed = AvatarCodec.decodeDraft(AvatarKind.character, m);
      expect(parsed.isOk, isTrue);
      final draft = parsed.value! as CharacterDraft;
      expect(draft.accessoryIds, ['acc.gozluk', 'acc.kitap']);
      expect(draft.kind, AvatarKind.character);
    });

    test('amblem taslağı okunur', () {
      final parsed = AvatarCodec.decodeDraft(AvatarKind.emblem, emblem());
      expect(parsed.value, isA<EmblemDraft>());
      expect((parsed.value! as EmblemDraft).motifId, 'motif.kedi');
    });

    test('kanonik JSON gidiş-dönüş (anahtarlar sıralı)', () {
      final draft = AvatarCodec.decodeDraft(
        AvatarKind.character,
        character(),
      ).value!;
      final json = AvatarCodec.encodeDraft(draft);
      expect(
        json,
        '{"accessoryIds":["acc.kitap"],"backgroundId":"bg.bahce",'
        '"outfitId":"outfit.kazak","paletteId":"pal.yesil"}',
      );
      final back = AvatarCodec.decodeDraft(
        AvatarKind.character,
        jsonDecode(json),
      );
      expect(back.value, draft);
      final emb = AvatarCodec.decodeDraft(AvatarKind.emblem, emblem()).value!;
      expect(
        AvatarCodec.encodeDraft(emb),
        '{"frameId":"frame.daire","motifId":"motif.kedi",'
        '"paletteId":"pal.mor","patternId":"pat.yok"}',
      );
    });

    test('cihazda kalan alanlar ve faceId reddedilir (hassas anahtar)', () {
      for (final key in [
        'skinToneId',
        'hairId',
        'headwearId',
        'facialHairId',
        'faceId',
        'skin',
        'hair',
        'headwear',
        'beard',
        'face',
        'hijab',
        'Hair_Color',
        'ethnicity',
        'religion',
        'gender',
      ]) {
        final m = character()..[key] = 'x.y';
        final parsed = AvatarCodec.decodeDraft(AvatarKind.character, m);
        expect(parsed.error, AvatarCodecError.sensitiveKey, reason: key);
        final e = emblem()..[key] = 'x.y';
        expect(
          AvatarCodec.decodeDraft(AvatarKind.emblem, e).error,
          AvatarCodecError.sensitiveKey,
          reason: key,
        );
      }
    });

    test('sıradan fazla anahtar, eksik anahtar, tür karışması', () {
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..['extra'] = 1,
        ).error,
        AvatarCodecError.unexpectedKey,
      );
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..remove('outfitId'),
        ).error,
        AvatarCodecError.missingKey,
      );
      expect(
        AvatarCodec.decodeDraft(AvatarKind.emblem, character()).error,
        AvatarCodecError.unexpectedKey,
      );
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..['motifId'] = 'motif.kitap',
        ).error,
        AvatarCodecError.unexpectedKey,
      );
    });

    test('kök nesne değil, yanlış tür, null, enjeksiyon, yinelenen öğe', () {
      expect(
        AvatarCodec.decodeDraft(AvatarKind.character, 'x').error,
        AvatarCodecError.notAnObject,
      );
      expect(
        AvatarCodec.decodeDraft(AvatarKind.character, null).error,
        AvatarCodecError.notAnObject,
      );
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..['outfitId'] = null,
        ).error,
        AvatarCodecError.nullValue,
      );
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..['outfitId'] = 3,
        ).error,
        AvatarCodecError.notAnInteger,
      );
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..['outfitId'] = <String>[],
        ).error,
        AvatarCodecError.wrongType,
      );
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..['outfitId'] = '../etc/passwd',
        ).error,
        AvatarCodecError.invalidId,
      );
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..['accessoryIds'] = ['acc.kitap', 'acc.kitap'],
        ).error,
        AvatarCodecError.listNotCanonical,
      );
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..['accessoryIds'] = ['acc.a', 'acc.b', 'acc.c'],
        ).error,
        AvatarCodecError.tooManyItems,
      );
      expect(
        AvatarCodec.decodeDraft(
          AvatarKind.character,
          character()..['accessoryIds'] = 'acc.kitap',
        ).error,
        AvatarCodecError.wrongType,
      );
    });

    test('taslak eşitliği', () {
      final a = AvatarCodec.decodeDraft(AvatarKind.character, character());
      final b = AvatarCodec.decodeDraft(AvatarKind.character, character());
      expect(a.value, b.value);
      expect(a.value.hashCode, b.value.hashCode);
      final e = AvatarCodec.decodeDraft(AvatarKind.emblem, emblem());
      expect(
        e.value,
        AvatarCodec.decodeDraft(AvatarKind.emblem, emblem()).value,
      );
      expect(e.value.hashCode, isA<int>());
      expect(a.value, isNot(e.value));
    });
  });
}
