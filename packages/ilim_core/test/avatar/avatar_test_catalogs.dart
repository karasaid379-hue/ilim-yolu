import 'package:ilim_core/ilim_core.dart';

/// Puanlanan alanlarında istenen sayıda değer bulunan test kataloğu.
///
/// [accessoryParts] aynı katman grubunda olduğundan aksesuar KÜMESİ değeri
/// sayısı `accessoryParts + 1`'dir (boş küme dahil). Kimlikler yalnız test
/// içindir.
AvatarCatalog buildTestCatalog({
  required int outfits,
  required int accessoryParts,
  required int backgrounds,
  required int motifs,
  required int patterns,
  required int frames,
  int version = 90,
}) {
  AvatarPart p(
    String prefix,
    int i,
    AvatarSlot slot,
    String group, {
    bool device = false,
  }) => AvatarPart('$prefix.v$i', slot, group, deviceOnly: device);
  return AvatarCatalog(
    version: version,
    parts: [
      for (var i = 0; i < backgrounds; i++)
        p('bg', i, AvatarSlot.background, 'background'),
      for (var i = 0; i < outfits; i++)
        p('outfit', i, AvatarSlot.outfit, 'outfit'),
      for (var i = 0; i < accessoryParts; i++)
        p('acc', i, AvatarSlot.accessory, 'accessory.hand'),
      p('pal', 0, AvatarSlot.palette, 'palette'),
      p('pal', 1, AvatarSlot.palette, 'palette'),
      p('skin', 0, AvatarSlot.skinTone, 'head', device: true),
      p('figure', 0, AvatarSlot.figure, 'figure', device: true),
      p('haircolor', 0, AvatarSlot.hairColor, 'hair', device: true),
      p('hair', 0, AvatarSlot.hair, 'hair', device: true),
      p('headwear', 0, AvatarSlot.headwear, 'headwear', device: true),
      p('beard', 0, AvatarSlot.facialHair, 'facialHair', device: true),
      p('face', 0, AvatarSlot.face, 'face', device: true),
      for (var i = 0; i < motifs; i++) p('motif', i, AvatarSlot.motif, 'motif'),
      for (var i = 0; i < patterns; i++)
        p('pat', i, AvatarSlot.pattern, 'pattern'),
      for (var i = 0; i < frames; i++) p('frame', i, AvatarSlot.frame, 'frame'),
    ],
  );
}

/// Katalogdaki bütün karakter taslakları (palet sabit: ilk palet).
List<CharacterDraft> allCharacterDrafts(AvatarCatalog catalog) {
  final outfits = catalog.draftIdsIn(AvatarSlot.outfit);
  final backgrounds = catalog.draftIdsIn(AvatarSlot.background);
  final accessories = catalog.draftIdsIn(AvatarSlot.accessory);
  final sets = <List<String>>[
    const [],
    for (final a in accessories) [a],
  ];
  for (var i = 0; i < accessories.length; i++) {
    for (var j = i + 1; j < accessories.length; j++) {
      if (catalog.byId(accessories[i])!.layerGroup !=
          catalog.byId(accessories[j])!.layerGroup) {
        sets.add([accessories[i], accessories[j]]);
      }
    }
  }
  return [
    for (final o in outfits)
      for (final s in sets)
        for (final b in backgrounds)
          CharacterDraft(
            outfitId: o,
            accessoryIds: s,
            backgroundId: b,
            paletteId: catalog.defaultFor(AvatarSlot.palette),
          ),
  ];
}

/// Katalogdaki bütün amblem taslakları.
List<EmblemDraft> allEmblemDrafts(AvatarCatalog catalog) => [
  for (final m in catalog.draftIdsIn(AvatarSlot.motif))
    for (final p in catalog.draftIdsIn(AvatarSlot.pattern))
      for (final f in catalog.draftIdsIn(AvatarSlot.frame))
        EmblemDraft(
          motifId: m,
          patternId: p,
          frameId: f,
          paletteId: catalog.defaultFor(AvatarSlot.palette),
        ),
];
