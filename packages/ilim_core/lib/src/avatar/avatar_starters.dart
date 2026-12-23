/// Oluşturucunun başlangıç avatarları (B6-C3).
///
/// Kişi seçimi kartında görülen örnek ile "Devam et"ten sonra açılan avatar
/// aynıdır (onaylı taslak `B6-olustur.dc.html`). Kullanıcı kartı kendisi
/// seçer; hiçbir kart önceden seçili değildir ve kişi türü profilden tahmin
/// edilmez.
library;

import 'avatar_catalog.dart';
import 'avatar_spec.dart';

/// [figureId] kişi türünün başlangıç karakteri.
///
/// [figureId] bilinen bir kişi türü değilse [ArgumentError] atar.
CharacterSpec avatarStarterCharacter(String figureId) => switch (figureId) {
  'figure.kiz' => CharacterSpec(
    figureId: figureId,
    skinToneId: 'skin.t2',
    hairColorId: 'haircolor.kahve',
    hairId: 'hair.orgu',
    headwearId: 'headwear.yok',
    facialHairId: 'beard.yok',
    faceId: 'face.nese',
    outfitId: 'outfit.tulum',
    paletteId: 'pal.mor',
    backgroundId: 'bg.duz',
  ),
  'figure.erkek_cocuk' => CharacterSpec(
    figureId: figureId,
    skinToneId: 'skin.t4',
    hairColorId: 'haircolor.siyah',
    hairId: 'hair.kume',
    headwearId: 'headwear.yok',
    facialHairId: 'beard.yok',
    faceId: 'face.nese',
    outfitId: 'outfit.kapusonlu',
    paletteId: 'pal.turuncu',
    backgroundId: 'bg.duz',
  ),
  'figure.kadin' => CharacterSpec(
    figureId: figureId,
    skinToneId: 'skin.t3',
    hairColorId: 'haircolor.koyu_kahve',
    hairId: 'hair.uzun',
    headwearId: 'headwear.basortusu',
    facialHairId: 'beard.yok',
    faceId: 'face.gulumseyen',
    outfitId: 'outfit.hirka',
    paletteId: 'pal.turkuaz',
    backgroundId: 'bg.duz',
  ),
  'figure.erkek' => CharacterSpec(
    figureId: figureId,
    skinToneId: 'skin.t2',
    hairColorId: 'haircolor.koyu_kahve',
    hairId: 'hair.tarak',
    headwearId: 'headwear.yok',
    facialHairId: 'beard.kisa',
    faceId: 'face.gulumseyen',
    outfitId: 'outfit.gomlek',
    paletteId: 'pal.lacivert',
    backgroundId: 'bg.duz',
  ),
  _ => throw ArgumentError.value(figureId, 'figureId', 'kişi türü değil'),
};

/// Amblem sekmesinin başlangıç belirtimi: katalogun varsayılanları.
EmblemSpec avatarStarterEmblem([AvatarCatalog? catalog]) {
  final cat = catalog ?? AvatarCatalog.current;
  return EmblemSpec(
    catalogVersion: cat.version,
    motifId: cat.defaultFor(AvatarSlot.motif),
    patternId: cat.defaultFor(AvatarSlot.pattern),
    frameId: cat.defaultFor(AvatarSlot.frame),
    paletteId: cat.defaultFor(AvatarSlot.palette),
  );
}
