/// "Rastgele" avatar (B6-C3): saf, tohumlanabilir ve her zaman geçerli.
///
/// Aynı [Random] tohumu aynı belirtimi verir. Kişi türü **değiştirilmez** ve
/// hiçbir zaman rastgele seçilmez: çağıran verir. Kaldırılmış parçalar
/// sunulmaz; uyum kuralları (`figures`, `incompatibleWith`, aksesuar katman
/// grubu, en çok iki aksesuar) sağlanır.
library;

import 'dart:math';

import 'avatar_catalog.dart';
import 'avatar_codec.dart' show kAvatarMaxAccessories;
import 'avatar_compat.dart';
import 'avatar_spec.dart';

T _pick<T>(Random random, List<T> values) =>
    values[random.nextInt(values.length)];

/// [figureId] kişi türünde rastgele bir karakter.
///
/// [figureId] katalogda bir kişi türü değilse [ArgumentError] atar.
CharacterSpec randomCharacterSpec(
  Random random, {
  required String figureId,
  AvatarCatalog? catalog,
}) {
  final cat = catalog ?? AvatarCatalog.current;
  if (cat.byId(figureId)?.slot != AvatarSlot.figure) {
    throw ArgumentError.value(figureId, 'figureId', 'kişi türü değil');
  }
  String pick(AvatarSlot slot) =>
      _pick(random, cat.partsFor(slot, figureId)).id;
  final base = CharacterSpec(
    catalogVersion: cat.version,
    figureId: figureId,
    hairColorId: pick(AvatarSlot.hairColor),
    skinToneId: pick(AvatarSlot.skinTone),
    hairId: pick(AvatarSlot.hair),
    headwearId: pick(AvatarSlot.headwear),
    facialHairId: pick(AvatarSlot.facialHair),
    faceId: pick(AvatarSlot.face),
    outfitId: pick(AvatarSlot.outfit),
    paletteId: pick(AvatarSlot.palette),
    backgroundId: pick(AvatarSlot.background),
  );

  final wanted = random.nextInt(kAvatarMaxAccessories + 1);
  final chosen = <AvatarPart>[];
  final pool = [
    for (final part in cat.partsFor(AvatarSlot.accessory, figureId))
      if (avatarBlockingPart(cat, base, part.id) == null) part,
  ];
  while (chosen.length < wanted && pool.isNotEmpty) {
    final next = pool.removeAt(random.nextInt(pool.length));
    final clash = chosen.any(
      (c) =>
          c.layerGroup == next.layerGroup ||
          avatarPartsClash(cat, c.id, next.id),
    );
    if (!clash) chosen.add(next);
  }
  return base.copyWith(accessoryIds: [for (final p in chosen) p.id]);
}

/// Rastgele bir amblem.
EmblemSpec randomEmblemSpec(Random random, {AvatarCatalog? catalog}) {
  final cat = catalog ?? AvatarCatalog.current;
  String pick(AvatarSlot slot) => _pick(random, cat.offeredIn(slot)).id;
  return EmblemSpec(
    catalogVersion: cat.version,
    motifId: pick(AvatarSlot.motif),
    patternId: pick(AvatarSlot.pattern),
    frameId: pick(AvatarSlot.frame),
    paletteId: pick(AvatarSlot.palette),
  );
}
