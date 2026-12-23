import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:test/test.dart';

import 'user_support.dart';

/// Kanonik, doğrulayıcıdan geçen karakter avatarı.
final String _composed = AvatarCodec.encodeSpec(
  CharacterSpec(
    figureId: 'figure.kadin',
    hairColorId: 'haircolor.koyu_kahve',
    skinToneId: 'skin.t4',
    hairId: 'hair.uzun',
    headwearId: 'headwear.basortusu',
    facialHairId: 'beard.yok',
    faceId: 'face.gulumseyen',
    outfitId: 'outfit.kazak',
    accessoryIds: const ['acc.kitap', 'acc.gozluk'],
    paletteId: 'pal.turkuaz',
    backgroundId: 'bg.kutuphane',
  ),
);

/// Kanonik, doğrulayıcıdan geçen amblem avatarı.
final String _emblem = AvatarCodec.encodeSpec(
  const EmblemSpec(
    motifId: 'motif.kitap',
    patternId: 'pat.cini',
    frameId: 'frame.sekizgen',
    paletteId: 'pal.yesil',
  ),
);

/// Okunamayan (bozuk) ham kayıt.
const String _unreadable = '{"kind":"character","bozuk":';

void main() {
  late UserDatabase database;
  late FakeClock clock;
  late DriftProfileRepository profiles;

  setUp(() {
    database = memoryUserDatabase();
    clock = FakeClock();
    profiles = DriftProfileRepository(database, clock: clock);
  });

  Future<Profile> create(String avatarId, {String name = 'Kukla'}) =>
      profiles.create(name: name, age: 9, avatarId: avatarId);

  Future<String> rawAvatar() async =>
      (await database.select(database.profiles).getSingle()).avatarId;

  group('updateAvatarIfUnchanged', () {
    test('beklenen değer eşleşince yazar ve updated döner', () async {
      final created = await create('dede');

      final result = await profiles.updateAvatarIfUnchanged(
        created.id,
        expected: 'dede',
        next: _composed,
      );

      expect(result, AvatarUpdateResult.updated);
      expect(await rawAvatar(), _composed);
      expect((await profiles.byId(created.id))!.avatarId, _composed);
    });

    test(
      'yerleşikten yerleşiğe, birleşikten amblem birleşiğe yazılır',
      () async {
        final created = await create('dede');
        expect(
          await profiles.updateAvatarIfUnchanged(
            created.id,
            expected: 'dede',
            next: 'amblem-lale',
          ),
          AvatarUpdateResult.updated,
        );
        expect(
          await profiles.updateAvatarIfUnchanged(
            created.id,
            expected: 'amblem-lale',
            next: _emblem,
          ),
          AvatarUpdateResult.updated,
        );
        expect(await rawAvatar(), _emblem);
      },
    );

    test(
      'aynı expected ile ikinci çağrı conflict alır; değer ilkinde kalır',
      () async {
        final created = await create('dede');

        final first = await profiles.updateAvatarIfUnchanged(
          created.id,
          expected: 'dede',
          next: 'nine',
        );
        final second = await profiles.updateAvatarIfUnchanged(
          created.id,
          expected: 'dede',
          next: _composed,
        );

        expect(first, AvatarUpdateResult.updated);
        expect(second, AvatarUpdateResult.conflict);
        expect(await rawAvatar(), 'nine');
      },
    );

    test('eşzamanlı iki çağrıdan biri conflict alır', () async {
      final created = await create('dede');

      final results = await Future.wait([
        profiles.updateAvatarIfUnchanged(
          created.id,
          expected: 'dede',
          next: 'nine',
        ),
        profiles.updateAvatarIfUnchanged(
          created.id,
          expected: 'dede',
          next: _composed,
        ),
      ]);

      expect(
        results.where((r) => r == AvatarUpdateResult.updated),
        hasLength(1),
      );
      expect(
        results.where((r) => r == AvatarUpdateResult.conflict),
        hasLength(1),
      );
      // Kazanan, listede ilk başlatılan çağrıdır ve değeri korunur.
      final winner = results.indexOf(AvatarUpdateResult.updated);
      expect(await rawAvatar(), winner == 0 ? 'nine' : _composed);
    });

    test('olmayan profil notFound döner', () async {
      final created = await create('dede');

      final result = await profiles.updateAvatarIfUnchanged(
        created.id + 1,
        expected: 'dede',
        next: 'nine',
      );

      expect(result, AvatarUpdateResult.notFound);
      expect(await rawAvatar(), 'dede');
    });

    test('yazılamaz değerler invalid döner ve kayıt değişmez', () async {
      final created = await create('dede');
      final spec = AvatarCodec.decodeSpec(_composed).value!;
      final invalidValues = <String, String>{
        'çöp metin': 'cop-metin',
        'boş': '',
        'bilinmeyen kısa ad': 'DEDE',
        'kanonik olmayan JSON (boşluklu)': _composed.replaceAll(',', ', '),
        'kanonik olmayan JSON (baş boşluk)': ' $_composed',
        'okunamayan': _unreadable,
        'katalogda olmayan parça': AvatarCodec.encodeSpec(
          CharacterSpec(
            figureId: 'figure.kadin',
            hairColorId: 'haircolor.koyu_kahve',
            skinToneId: 'skin.t4',
            hairId: 'hair.uzun',
            headwearId: 'headwear.basortusu',
            facialHairId: 'beard.yok',
            faceId: 'face.gulumseyen',
            outfitId: 'outfit.yok-boyle-bir-parca',
            paletteId: 'pal.turkuaz',
            backgroundId: 'bg.kutuphane',
          ),
        ),
        'tanınmayan katalog sürümü': AvatarCodec.encodeSpec(
          CharacterSpec(
            catalogVersion: 99,
            figureId: 'figure.kadin',
            hairColorId: 'haircolor.koyu_kahve',
            skinToneId: 'skin.t4',
            hairId: 'hair.uzun',
            headwearId: 'headwear.basortusu',
            facialHairId: 'beard.yok',
            faceId: 'face.gulumseyen',
            outfitId: 'outfit.kazak',
            paletteId: 'pal.turkuaz',
            backgroundId: 'bg.kutuphane',
          ),
        ),
        '512 karakterden uzun': 'x' * 513,
        'yol enjeksiyonu': '../dede',
      };
      expect(spec, isA<CharacterSpec>());

      for (final entry in invalidValues.entries) {
        final result = await profiles.updateAvatarIfUnchanged(
          created.id,
          expected: 'dede',
          next: entry.value,
        );
        expect(result, AvatarUpdateResult.invalid, reason: entry.key);
        expect(await rawAvatar(), 'dede', reason: entry.key);
      }
    });

    test('okunamayan ham kayıt, expected ile açıkça güncellenebilir', () async {
      final created = await create(_unreadable);
      expect(StoredAvatar.parse(created.avatarId), isA<StoredUnreadable>());

      final result = await profiles.updateAvatarIfUnchanged(
        created.id,
        expected: _unreadable,
        next: 'amblem-kubbe',
      );

      expect(result, AvatarUpdateResult.updated);
      expect(await rawAvatar(), 'amblem-kubbe');
    });

    test('okunamayan kayıtta yanlış expected conflict döner', () async {
      final created = await create(_unreadable);

      final result = await profiles.updateAvatarIfUnchanged(
        created.id,
        expected: 'amblem-hatem',
        next: 'nine',
      );

      expect(result, AvatarUpdateResult.conflict);
      expect(await rawAvatar(), _unreadable);
    });

    test('yazma yalnız avatar sütununu değiştirir', () async {
      final created = await create('dede');
      final before = await database.select(database.profiles).getSingle();

      await profiles.updateAvatarIfUnchanged(
        created.id,
        expected: 'dede',
        next: _composed,
      );

      final after = await database.select(database.profiles).getSingle();
      expect(after, before.copyWith(avatarId: _composed));
    });
  });

  group('update (genel kayıt) avatarı korur', () {
    for (final entry in {
      'yerleşik': 'dede',
      'birleşik': _composed,
      'okunamayan': _unreadable,
    }.entries) {
      test('${entry.key} ham değer ad değişince aynen kalır', () async {
        final created = await create(entry.value);

        await profiles.update(
          created.copyWith(name: 'Yeni Kukla', avatarId: 'amblem-hatem'),
        );

        expect((await profiles.byId(created.id))!.name, 'Yeni Kukla');
        expect(await rawAvatar(), entry.value);
      });
    }
  });

  group('okuma yazmaz', () {
    test('byId, all ve lastUsed satırı değiştirmez', () async {
      for (final raw in ['dede', _composed, _unreadable]) {
        final created = await create(raw, name: 'K${raw.length}');
        clock.advance();
        expect(created.avatarId, raw);
      }
      final before = await database.select(database.profiles).get();

      await profiles.all();
      await profiles.lastUsed();
      for (final row in before) {
        expect((await profiles.byId(row.id))!.avatarId, row.avatarId);
      }

      final after = await database.select(database.profiles).get();
      expect(after, before);
    });
  });
}
